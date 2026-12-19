#!/usr/bin/env python3
# Copyright (c) 2026 Samuel Yund.
# This Source Code Form is subject to the terms of the Mozilla Public License,
# v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
# license was not distributed with this file, see the LICENSE file at
# https://github.com/syund/ownship.

"""Regenerates the unit-test runway data, Packages/OwnshipCore/Tests/OwnshipCoreTests/Resources/
runways.json, from the OpenStreetMap files that airports_fetch_osm.sh downloads.
Usage: generate_runway_fixtures.py OSM_DIR

The output is OpenStreetMap data under the ODbL, not under this repository's license. Its
terms are in Resources/README.md and in the file's own "license" field."""
import json
import sys
from pathlib import Path

CODES = ["KATL", "KDFW", "KDEN", "YSSY", "EGLL", "RJTT"]
OUT = Path(__file__).resolve().parent.parent / "Packages/OwnshipCore/Tests/OwnshipCoreTests/Resources/runways.json"

HEADER = {
    "license": "Open Database License (ODbL) 1.0, https://opendatacommons.org/licenses/odbl/1-0/",
    "attribution": "(c) OpenStreetMap contributors, https://www.openstreetmap.org/copyright",
    "extract": "Ways tagged aeroway=runway within 6 km of each airport reference point, "
               "downloaded from the Overpass API; coordinates rounded to 6 decimals.",
    "format": "runways[code] is a list of centerlines; each centerline is a list of [latitude, longitude].",
}


def write(runways, out=OUT):
    """runways maps an airport code to a list of centerlines of [lat, lon] points."""
    lines = ["{"]
    for key, value in HEADER.items():
        lines.append(f"  {json.dumps(key)}: {json.dumps(value)},")
    lines.append('  "runways": {')
    codes = list(runways)
    for i, code in enumerate(codes):
        lines.append(f'    "{code}": [')
        rows = [json.dumps(r, separators=(",", ":")) for r in runways[code]]
        lines.extend(f"      {row}{',' if j < len(rows) - 1 else ''}" for j, row in enumerate(rows))
        lines.append("    ]" + ("," if i < len(codes) - 1 else ""))
    lines += ["  }", "}"]
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text("\n".join(lines) + "\n")
    return out


def main():
    runways = {}
    for code in CODES:
        elements = json.loads((Path(sys.argv[1]) / f"{code}.json").read_text())["elements"]
        runways[code] = [
            [[round(g["lat"], 6), round(g["lon"], 6)] for g in e["geometry"]]
            for e in elements if e["tags"].get("aeroway") == "runway"
        ]
    print(f"wrote {write(runways)}")


if __name__ == "__main__":
    main()
