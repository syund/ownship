#!/bin/sh
# Copyright (c) 2026 Samuel Yund.
# This Source Code Form is subject to the terms of the Mozilla Public License,
# v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
# license was not distributed with this file, see the LICENSE file at
# https://github.com/syund/ownship.

# Formats every Swift file in the repository with swift-format, by the rules in .swift-format.
# Usage: Tools/format.sh [--check]
#   --check  change nothing; list each line that breaks a rule, and exit 1 if any does (CI runs this)
#
# swift-format comes with Xcode, so the version is the one the selected Xcode has. Files that git
# ignores, such as build output, are skipped.
set -eu

cd "$(dirname "$0")/.."
die() { echo "error: $*" >&2; exit 1; }

# Tracked and new files, without ones deleted from the working tree.
swift_files() {
  git ls-files --cached --others --exclude-standard -- '*.swift' | while IFS= read -r f; do
    [ -f "$f" ] && printf '%s\0' "$f"
  done
}

case "${1:-}" in
  "") [ $# -eq 0 ] || die "usage: Tools/format.sh [--check]"
      swift_files | xargs -0 xcrun swift format format --in-place --parallel ;;
  --check) [ $# -eq 1 ] || die "usage: Tools/format.sh [--check]"
      swift_files | xargs -0 xcrun swift format lint --strict --parallel ;;
  *) die "usage: Tools/format.sh [--check]" ;;
esac
