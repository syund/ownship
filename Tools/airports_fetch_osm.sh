#!/bin/sh
# Copyright (c) 2026 Samuel Yund.
# This Source Code Form is subject to the terms of the Mozilla Public License,
# v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
# license was not distributed with this file, see the LICENSE file at
# https://github.com/syund/ownship.

# Downloads runway outlines around each simulated airport from OpenStreetMap (Overpass API)
# into the directory given as $1. Used by generate_runway_fixtures.py.
# Data is ODbL, openstreetmap.org/copyright.
set -eu
dir="${1:?usage: airports_fetch_osm.sh OUTPUT_DIR}"
mkdir -p "$dir"
fetch() { # code lat lon
  curl -sf --max-time 120 -A "ownship-airport-tools" \
    --data-urlencode "data=[out:json][timeout:90];(way[\"aeroway\"=\"runway\"](around:6000,$2,$3););out geom;" \
    https://overpass-api.de/api/interpreter -o "$dir/$1.json"
}
fetch KATL 33.6367 -84.4281
fetch KDFW 32.8998 -97.0403
fetch KDEN 39.8561 -104.6737
fetch YSSY -33.9461 151.1772
fetch EGLL 51.4706 -0.4619
fetch RJTT 35.5523 139.7798
