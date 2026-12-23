#!/bin/sh
# Copyright (c) 2026 Samuel Yund.
# This Source Code Form is subject to the terms of the Mozilla Public License,
# v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
# license was not distributed with this file, see the LICENSE file at
# https://github.com/syund/ownship.

# Lists every user-facing string that a language has no finished translation for.
# Usage: Tools/check_translations.sh [LANGUAGE...]
#   LANGUAGE  a language code such as es; defaults to every language in the string catalogs
#
# It runs Xcode's own export, which builds the app and collects the strings from the code, so a
# string added to the code but not yet in a catalog is reported too. Exits 1 if anything is
# missing. Strings marked "Don't translate" in a catalog are skipped. It also fails on a
# String(localized:) without a bundle, which in the Live Activity could be another language than
# the app's.
set -eu

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
die() { echo "error: $*" >&2; exit 1; }
command -v xcodegen >/dev/null 2>&1 || die "xcodegen is not installed (brew install xcodegen)"

status=0
# The Live Activity takes its language from its state, through these bundles.
if grep -rn 'String(localized:' App Widgets --include='*.swift' | grep -v 'bundle:' | grep -v '///'; then
  echo "error: the lines above need bundle: .appStrings (in the app) or bundle: .strings(language) (in shared widget code)" >&2
  status=1
fi

catalogs="App/Shared/Localizable.xcstrings App/InfoPlist.xcstrings"
if [ $# -eq 0 ]; then
  set -- $(python3 -I -c '
import json, sys
langs = set()
for path in sys.argv[2:]:
    data = json.load(open(path))
    for entry in data["strings"].values():
        langs.update(entry.get("localizations", {}))
    langs.discard(data["sourceLanguage"])
print(" ".join(sorted(langs)))' x $catalogs)
fi
[ $# -gt 0 ] || die "the string catalogs have no translations; name a language, for example: es"

out="$(mktemp -d)"
trap 'rm -rf "$out"' EXIT
xcodegen generate >/dev/null
args=""
for lang in "$@"; do args="$args -exportLanguage $lang"; done
# shellcheck disable=SC2086
xcodebuild -exportLocalizations -project Ownship.xcodeproj -localizationPath "$out" $args \
  > "$out/export.log" 2>&1 || { tail -20 "$out/export.log"; die "the export failed"; }

for lang in "$@"; do
  python3 -I - "$out/$lang.xcloc/Localized Contents/$lang.xliff" "$lang" <<'EOF' || status=1
import os, sys, xml.etree.ElementTree as ET
N = "{urn:oasis:names:tc:xliff:document:1.2}"
path, lang = sys.argv[1], sys.argv[2]
missing = []
for f in ET.parse(path).getroot().iter(N + "file"):
    # Xcode also lists catalogs a target could have but the repository does not use.
    if not os.path.exists(f.get("original")):
        continue
    for unit in f.iter(N + "trans-unit"):
        if unit.get("translate") == "no":
            continue
        target = unit.find(N + "target")
        if target is None or target.get("state") != "translated":
            missing.append((f.get("original"), unit.find(N + "source").text))
for original, source in missing:
    print(f"{lang}: {original}: {source}")
print(f"{lang}: {len(missing)} missing" if missing else f"{lang}: complete")
sys.exit(1 if missing else 0)
EOF
done
exit $status
