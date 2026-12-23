# Workflows

## Build the project

    brew install xcodegen          # once
    xcodegen generate              # regenerates Ownship.xcodeproj and the Info.plist files
    open Ownship.xcodeproj         # Signing: the team is set in Config/Local.xcconfig

Re-run `xcodegen generate` after editing `project.yml` or adding files. Never edit the
generated `.xcodeproj`; changes made there are lost.

## Format

    Tools/format.sh            # formats every Swift file by the rules in .swift-format
    Tools/format.sh --check    # changes nothing; lists what breaks a rule (CI runs this)

swift-format comes with Xcode. Run the formatter after editing Swift files; CI fails on any
violation. To exempt one declaration from a rule, put `// swift-format-ignore: RuleName` above
it with a comment saying why.

## Test

    cd Packages/OwnshipCore && swift test    # the rules: packets, fix validity, formats, units
    Tools/ui_tests.sh                         # the app's logic and screens, on an iPhone simulator

All unit tests use Swift Testing; the UI tests use XCTest, which Swift Testing can't replace.
The package tests that open sockets carry the `.networking` tag, listen only on ports the
system picks, and send only to loopback, so Ownship running in a simulator can't take their
packets.
`ReadmeTests` fails when the packet layout or port in the README stops matching the code.

`Tools/ui_tests.sh` runs `Ownship.xctestplan`: the unit tests in `Tests/`, and the UI tests,
in random order. In Debug builds the unit tests run in an empty app (`TestHost`, chosen in
`App/OwnshipMain.swift`), so nothing the real app starts at launch runs around them. The UI tests check that the screens are wired up: onboarding reaches the main screen, START
sends a simulated position, and Settings changes what the main screen shows. With no argument
the script tests:

- each iOS version in CI's test matrix (27.2, 26.5, 18.6), on an iPhone. The app is built with
  every Xcode CI uses (27.2, 26.6, 26.3), since the newest Xcode accepts SwiftUI APIs that older
  SDKs lack, and tested from the Xcode 27.2 build: an older Xcode's test runner can't connect to
  simulators on a Mac that has a newer Xcode;
- iOS 27.3, which CI's runners don't have yet, built with Xcode 27.3: on an iPhone, and on the
  iPhone Duo folded and then unfolded.

`Tools/ui_tests.sh 27.3` runs only the runs for one iOS. Each Xcode goes in
`/Applications/Xcode_VERSION.app`, where CI keeps it. A simulator that is already running is
someone else's, such as another project's tests, so the script waits until it is shut down.
Location accuracy, hotspot discovery and sending to a real EFB app need a device.

The iPhone Duo (Xcode 27.3, iOS 27.3): `Tools/ci.sh simulator 27.3 "iPhone Duo"` picks it; the
iOS 27.2 Duo has the same name and its own runtime, and a plain "iPhone" never picks a Duo. Only a
running UI test can move the hinge (`XCUIDevice.shared.hinge`, 0 closed, `.pi` open), so
`XCUIApplication.ownship` folds the Duo before it launches the app, and `TEST_RUNNER_UI_HINGE=open`
unfolds it. That code builds only with Xcode 27.3 or later (`#if compiler(>=6.4.4)`); older Xcodes
leave it out. To look at the app on either screen, run `DuoHoldTests` with
`TEST_RUNNER_DUO_HOLD_SECONDS` (and `TEST_RUNNER_UI_HINGE`, `TEST_RUNNER_DUO_LAUNCH_ARGUMENTS`, one
argument per line), which holds the hinge while the app is up. A wide window (regular width, such
as the unfolded Duo) shows `WideLayout`: the numbers on one side of the fold, the picture and
messages on the other.

- The tests launch the app with `-uiTesting YES`, which only Debug builds read: each launch
  starts as a fresh install, without animations or a Live Activity, and doesn't listen for other
  senders, since a real one on the Mac's network would pause it.
- They never tap a system alert, whose buttons differ by iOS version. Location is allowed
  before they run (`Tools/ci.sh grant-location`); iOS ignores the grant until the app is
  installed. To run them in Xcode, run the app once on the simulator, then
  `xcrun simctl privacy booted grant location io.yund.ownship`, then Product > Test.
- Launching the app is the slowest step, about 6 seconds, so a test covers a whole journey, and
  the accessibility tests audit each screen they pass instead of launching once per screen.
- Wait for what the test needs with `poll` or `appears(within:)`, which look at once. XCTest's
  `waitForExistence` first looks after a full second, and a fixed `sleep` always costs its full
  length. `Tools/ui_tests.sh` names each run's slowest tests.
- They find elements by accessibility identifier, since labels change with the language. Give
  a new control an identifier when a test needs it.
- Each row of numbers on the main screen is one element: its label is the row's name and its
  value the number (`XCUIApplication.fixValue`).
- A test that hangs fails after 2 minutes, but only while the Mac is awake: the limit doesn't
  count time asleep. A MacBook sleeps with its lid closed and no display attached, even during
  the tests; the script says when that happened, and a test that slept can stall for minutes
  or fail on a tap.

## Build and install on a connected iPhone

    xcodebuild -project Ownship.xcodeproj -scheme Ownship -destination 'id=<UDID>' \
      -derivedDataPath /tmp/ownship-dd -allowProvisioningUpdates build
    xcrun devicectl device install app --device <UDID> \
      /tmp/ownship-dd/Build/Products/Debug-iphoneos/Ownship.app

`xcrun devicectl list devices` shows the UDID. The iPhone must be unlocked to launch.

## Run with the console attached

    xcrun devicectl device process launch --device <UDID> --terminate-existing --console \
      io.yund.ownship -- --autostart -simulating YES -simulatedLocationID KATL -destinationMode auto

- Put app arguments after `--`; otherwise `devicectl` reads `-simulating` as its own option.
- `--autostart` starts sending without tapping. Other `-key value` pairs set `UserDefaults`
  (for example `-coordinateFormat mgrs`, `-unicastIP <addresses>`).
- The send log is `NSLog` output prefixed `Ownship`, in Debug builds only. Wrap the command in
  `perl -e 'alarm 20; exec @ARGV' ...` to stop it; the app ends with signal 14.
- `--terminate-existing` leaves a Live Activity behind; the next launch cleans it up.

## Reproducible release build

    Tools/reproduce.sh OUT          # builds the committed source unsigned, with Xcode 27.2

It writes `OUT/Ownship.app`, its debug symbols, `OUT/manifest.txt` (the SHA-256 of each file)
and `OUT/source.txt` (the commit, tree, Xcode and macOS it was built from). On the same Xcode
and macOS builds as CI's runner, `Tools/app_manifest.py --compare OUT/Ownship.app CI.app` finds
it the same app as the one CI publishes for that commit, and the App Store build is CI's app,
signed. `Tools/app_manifest.py` says what a manifest leaves out. Xcode renders the app icons from
Icon Composer files during the build, and two renders can come out up to 2 levels apart in some
pixels, even within one CI build, so `--compare` checks the icons by their pixels.

## CI

`.github/workflows/ci.yml` runs on the `xcode-27` runner: the package tests and the
translation check on each pull request and push, and on pushes to main the release build,
published with its manifest and `source.txt`. The `tests` job builds the app for testing once
and runs the app's unit tests on each pull request and push: on iOS 27.2 while the repository
is private, and on iOS 27.2, 26.5 and 18.6, each on the runner that has that simulator, once it
is public. On pushes to main of the public repository it also runs the UI tests. When a test
fails, the job uploads the result bundles and the simulator's system log
(`Tools/ci.sh log`). A change only to documentation other than the README runs nothing;
`ReadmeTests` checks the README. CI minutes are limited, so run the tests on your Mac before
pushing.

## Translations

    Tools/check_translations.sh          # every language in the catalogs; or name one: es

It builds the app through `xcodebuild -exportLocalizations`, so it sees strings that are in
the code but not yet in a catalog, and exits 1 if any language lacks a translation. To see
the app in another language without changing the iPhone's setting, add
`-AppleLanguages "(es)"` after `--` when launching with `devicectl`.

## Check packets without ForeFlight

Join the Mac to the same network, point the app at the Mac's address (Manual IP), and run
`nc -ul 49002`.

## Regenerate generated test data

- `Tools/generate_reference_vectors.py` writes `ReferenceVectors.swift` from pyproj, mgrs and
  openlocationcode. Its docstring has the virtualenv setup.
- `Tools/airports_fetch_osm.sh DIR` downloads OpenStreetMap runway outlines for the six
  airports; `Tools/generate_runway_fixtures.py DIR` writes
  `Packages/OwnshipCore/Tests/OwnshipCoreTests/Resources/runways.json`. That file is ODbL
  data, not covered by the repository license (see `Resources/README.md` and `NOTICE.md`),
  and only the unit tests read it. Do not copy OpenStreetMap coordinates into
  `Airports.swift`: the app must contain no OpenStreetMap data. Take ramp positions from
  another source, confirm on a map that each point is on a parking ramp, and let the 300 m
  runway test check the distance to the runways.

## Themes and icons

- Palettes live in `App/Shared/Theme.swift`, which the Live Activity also compiles. The
  illustrations live in `App/ThemeScenery.swift`. To add a theme, add a `ThemeID` case
  (`App/Shared/ThemeID.swift`), a `Theme` palette with its name and tagline, a scenery case in
  `ThemeScenery`, an icon in `Tools/generate_icons.py` and its name in
  `ThemeID.alternateIconName` (`App/ThemeID+AppIcon.swift`).
- Icons (Docker): `docker run --rm -v "$PWD":/w -w /w python:3.12-slim sh -c 'pip install -q
  pillow numpy && python Tools/generate_icons.py'`. It redraws every icon and Settings preview.
  Each icon, the default `App/AppIcon.icon` and each `App/AppIcon-*.icon` alternate, is an Icon
  Composer file: the theme's scene painted flat behind a glass chevron, with light, dark and
  tinted palettes in `ICONS` (iOS 26 builds the clear look from the tinted one; Xcode flattens
  it for older iOS). Alternate icon names are also listed in `project.yml`.
- Preview an icon's looks with `ictool` from Icon Composer (`/Applications/Xcode.app/Contents/
  Applications/Icon Composer.app/Contents/Executables/ictool App/AppIcon.icon --export-image
  --output-file out.png --platform iOS --rendition Dark --width 1024 --height 1024 --scale 1`;
  renditions `Default`, `Dark`, `TintedLight`, `TintedDark`, `ClearLight`, `ClearDark`). It
  writes Display P3, so convert to sRGB before comparing pixel values with the drawing.
