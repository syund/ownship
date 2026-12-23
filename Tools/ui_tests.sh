#!/bin/bash
# Copyright (c) 2026 Samuel Yund.
# This Source Code Form is subject to the terms of the Mozilla Public License,
# v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
# license was not distributed with this file, see the LICENSE file at
# https://github.com/syund/ownship.

# Runs the app's tests, the unit tests in Tests/ and the UI tests in UITests/ (the plan in
# Ownship.xctestplan), on this Mac, the way CI does and on what CI can't test yet:
#
#   - each iOS version CI tests on (the public matrix in .github/workflows/ci.yml), on an iPhone.
#     The app is built with every Xcode CI uses, since the newest Xcode accepts SwiftUI APIs that
#     older SDKs lack, but tested from the build of the newest one: an older Xcode's test runner
#     can't connect to simulators on a Mac that has a newer Xcode;
#   - the newer iOS that CI's runners don't have yet (local_ios below), on an iPhone and on the
#     iPhone Duo, folded and then unfolded, built with local_xcode.
#
# Usage: Tools/ui_tests.sh [IOS...]   only the runs for these iOS versions, such as 18.6 or 27.3
#
# Each Xcode is expected where CI keeps it, /Applications/Xcode_VERSION.app (`xcodes install
# VERSION` downloads one); /Applications/Xcode.app serves when it is that version. Add a missing
# iOS in Xcode > Settings > Components (`xcodebuild -downloadPlatform` refuses iOS 18). Logs go to
# build/ui-tests-LABEL.log, and each run's result bundle, with a screen recording, to
# build/ui-tests-LABEL.xcresult.
#
# Like CI, it builds the app for testing once per Xcode and tests each simulator with its own
# xcodebuild run: one run that names several simulators stops after the first on Xcode 27. The
# runs overlap as far as the Mac has room for them; see room_for_another.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
die() { echo "error: $*" >&2; exit 1; }

# The iOS that CI's runners don't have yet, and the Xcode to test it with. When the runners get
# it, add it to ci.yml's matrix and move these on to the next one.
local_ios=27.3
local_xcode=Xcode_27.3

# CI's test matrix, one IOS|XCODE per line, newest first.
matrix="$(sed -nE "s/.*\|\| '(\[.*\])'\) \}\}/\1/p" .github/workflows/ci.yml | head -1 \
  | python3 -I -c 'import json, sys; [print(m["ios"] + "|" + m["xcode"]) for m in json.load(sys.stdin)]')"
[ -n "$matrix" ] || die "no test matrix found in .github/workflows/ci.yml"
# Every Xcode to build with, and the one that runs CI's iOS versions.
builds=($(cut -d'|' -f2 <<< "$matrix" | sort -u) "$local_xcode")
test_xcode="$(head -1 <<< "$matrix" | cut -d'|' -f2)"

# Each run: IOS|XCODE|DEVICE|HINGE, where XCODE runs the tests from its own build, DEVICE is the
# start of the simulator's name and HINGE, for the iPhone Duo, is closed or open.
runs=()
for ios in $(cut -d'|' -f1 <<< "$matrix"); do runs+=("$ios|$test_xcode|iPhone|"); done
runs+=("$local_ios|$local_xcode|iPhone|" "$local_ios|$local_xcode|iPhone Duo|closed" "$local_ios|$local_xcode|iPhone Duo|open")
if [ $# -gt 0 ]; then
  wanted=()
  for run in "${runs[@]}"; do
    for ios in "$@"; do [ "${run%%|*}" = "$ios" ] && wanted+=("$run"); done
  done
  [ "${#wanted[@]}" -gt 0 ] || die "no runs for iOS $*; they are for $(printf '%s\n' "${runs[@]}" | cut -d'|' -f1 | sort -u | tr '\n' ' ')"
  runs=("${wanted[@]}")
  builds=($(printf '%s\n' "${runs[@]}" | cut -d'|' -f2 | sort -u))
fi

# The developer folder of Xcode $1, such as Xcode_26.3.
developer_dir() {
  local app="/Applications/$1.app"
  if [ ! -d "$app" ] && [ "$(DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild -version \
    | sed -nE 's/^Xcode ([0-9.]+)$/Xcode_\1/p')" = "$1" ]; then
    app=/Applications/Xcode.app
  fi
  [ -d "$app" ] || die "the tests need $1; install it as /Applications/$1.app (xcodes install ${1#Xcode_})"
  echo "$app/Contents/Developer"
}

# xcodebuild with Xcode $1 and its own build folder; the rest of the arguments follow.
xcodebuild_with() {
  local xcode="$1"; shift
  DEVELOPER_DIR="$(developer_dir "$xcode")" xcodebuild -project Ownship.xcodeproj -scheme Ownship \
    CODE_SIGNING_ALLOWED=NO -derivedDataPath "build/DerivedData-$xcode" -test-timeouts-enabled YES \
    -maximum-test-execution-time-allowance 120 "$@"
}

# Run $1 (IOS|XCODE|DEVICE|HINGE) on simulator destination $2, logged to $3, with the result
# bundle $4. Like CI, it boots the simulator without its own background jobs (Tools/ci.sh boot and
# quiet) and allows Location first. It removes the UI test runner too: test-without-building can
# leave an earlier build's runner on a simulator and run that build's tests. The unfolded Duo runs
# only the UI tests, since the unit tests don't depend on the screen. Shuts the simulator down, and
# ends the log with how long it all took. A simulator that is already running belongs to someone
# else, such as another project's tests, so it waits for that one to be shut down first.
test_on() {
  local status=0 id="${2#*id=}" start ios xcode device hinge only=()
  IFS='|' read -r ios xcode device hinge <<< "$1"
  [ "$hinge" != open ] || only=(-only-testing:OwnshipUITests)
  if running "$id"; then
    echo "  $device, iOS $ios is already running; waiting until it is shut down"
    while running "$id"; do sleep 5; done
  fi
  start="$(date +%s)"
  Tools/ci.sh boot "$id" 2>/dev/null || true
  Tools/ci.sh quiet "$id" > "$3" 2>&1
  xcrun simctl uninstall "$id" io.yund.ownship.uitests.xctrunner 2>/dev/null || true
  rm -rf "$4"
  Tools/ci.sh grant-location "$id" "build/DerivedData-$xcode/Build/Products/Debug-iphonesimulator/Ownship.app" >> "$3" 2>&1 \
    && TEST_RUNNER_UI_HINGE="$hinge" xcodebuild_with "$xcode" -destination "$2" -resultBundlePath "$4" \
      -parallel-testing-enabled NO ${only[@]+"${only[@]}"} test-without-building >> "$3" 2>&1 \
    || status=$?
  xcrun simctl shutdown "$id" 2>/dev/null || true
  if [ "$(last_sleep)" -ge "$start" ]; then
    echo "took $(($(date +%s) - start)) s, but the Mac slept during it" >> "$3"
  else
    echo "took $(($(date +%s) - start)) s" >> "$3"
  fi
  return "$status"
}

# Whether simulator $1 is running, starting or shutting down.
running() { ! xcrun simctl list devices | grep -F "$1" | grep -q "(Shutdown)"; }

# When the Mac last went to sleep, in seconds since 1970. A MacBook sleeps when its lid is closed
# and no display is attached, even while xcodebuild runs. XCTest's time limit doesn't count the
# time asleep, so a test that slept can take 15 minutes and pass, or fail with a timed-out tap.
last_sleep() { sysctl -n kern.sleeptime | awk '{ gsub(",", "", $4); print $4 }'; }

# How many of the process IDs given are still running.
still_running() {
  local pid n=0
  for pid in "$@"; do kill -0 "$pid" 2>/dev/null && n=$((n + 1)); done
  echo "$n"
}

# The three slowest tests in log $1, such as "testSending 12 s, testAudit 9 s".
slowest() {
  sed -nE "s/^Test Case .* (test[A-Za-z0-9]+)\]' passed \(([0-9]+).*/\2 \1/p" "$1" | sort -rn | head -3 \
    | awk '{ printf "%s%s %d s", (NR > 1 ? ", " : ""), $2, $1 }'
}

# Megabytes of swap in use.
swap_used() { sysctl -n vm.swapusage | awk '{ print int($6) }'; }

# Whether the Mac has room to test on one more simulator: at least 35% of memory free, swap at
# most 1 GB above what it was when testing began ($1), and a 1-minute load below the core count.
room_for_another() {
  local free load
  free="$(memory_pressure -Q | awk '/free percentage/ { print $NF + 0 }')"
  load="$(sysctl -n vm.loadavg | awk '{ print int($2) }')"
  [ "$free" -ge 35 ] && [ $(($(swap_used) - $1)) -le 1024 ] && [ "$load" -lt "$(sysctl -n hw.ncpu)" ]
}

mkdir -p build
xcodegen generate --quiet
for xcode in "${builds[@]}"; do
  start="$(date +%s)" log="build/ui-tests-build-$xcode.log"
  # Only for this Mac's processor; a generic simulator build compiles everything for Intel too.
  xcodebuild_with "$xcode" -destination "generic/platform=iOS Simulator" ARCHS="$(uname -m)" build-for-testing > "$log" 2>&1 \
    || { grep -E "error:" "$log" | head -10 || true; die "the app does not build for testing with $xcode ($log)"; }
  echo "  built with $xcode in $(($(date +%s) - start)) s"
done

pids=() labels=() logs=() failed=0
swap_start="$(swap_used)"
for run in "${runs[@]}"; do
  IFS='|' read -r ios xcode device hinge <<< "$run"
  # The Duo's unfolded run follows its folded one on the same simulator.
  [ "$hinge" != open ] || continue
  label="$device, iOS $ios"
  destination="$(Tools/ci.sh simulator "$ios" "$device")" || die "no $label simulator"
  if [ "${#pids[@]}" -gt 0 ] && [ "$(still_running "${pids[@]}")" -gt 0 ]; then
    sleep 45  # a booting simulator takes this long to show in the load
    waiting=""
    while [ "$(still_running "${pids[@]}")" -gt 0 ] && ! room_for_another "$swap_start"; do
      [ -n "$waiting" ] || echo "  $label waits for memory or CPU to free up"
      waiting=1
      sleep 15
    done
  fi
  name="ios-$ios-${device// /-}"
  echo "  $label${hinge:+, folded and then unfolded}"
  (
    log="build/ui-tests-$name.log" result="build/ui-tests-$name.xcresult"
    test_on "$run" "$destination" "$log" "$result" || exit
    if [ "$hinge" = closed ]; then
      log="build/ui-tests-$name-unfolded.log" result="build/ui-tests-$name-unfolded.xcresult"
      test_on "$ios|$xcode|$device|open" "$destination" "$log" "$result"
    fi
  ) &
  pids+=($!) labels+=("$label") logs+=("build/ui-tests-$name.log")
done
for i in "${!pids[@]}"; do
  if wait "${pids[$i]}"; then
    echo "  ${labels[$i]}: passed, $(tail -1 "${logs[$i]}"); slowest: $(slowest "${logs[$i]}")"
    continue
  fi
  failed=1
  for log in "${logs[$i]}" "${logs[$i]%.log}-unfolded.log"; do
    [ -f "$log" ] || continue
    grep -E "error:|failed \(|exceeded execution time|encountered an error" "$log" | head -10 || true
    if tail -1 "$log" | grep -q "slept"; then
      echo "  The Mac slept during these tests, which can make them fail. Open the lid or attach a display, and run them again." >&2
    fi
  done
  echo "error: the app tests fail on ${labels[$i]} (${logs[$i]})" >&2
done
[ "$failed" -eq 0 ] || die "the app tests fail"
echo "The app tests pass."
