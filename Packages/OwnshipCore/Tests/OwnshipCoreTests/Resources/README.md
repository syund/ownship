# Runway data (OpenStreetMap, ODbL)

Everything in this directory is OpenStreetMap data, not Ownship code. It is licensed under
the Open Database License (ODbL) 1.0, not under the Mozilla Public License with the Commons
Clause that covers the rest of this repository.

- Data: (c) OpenStreetMap contributors, https://www.openstreetmap.org/copyright
- License: https://opendatacommons.org/licenses/odbl/1-0/
- Contents: `runways.json`, the centerlines of the runways at the six simulated airports,
  extracted from OpenStreetMap with `Tools/generate_runway_fixtures.py`.
- Changes from the source: only ways tagged `aeroway=runway` within 6 km of each airport
  reference point, with coordinates rounded to 6 decimals.

The data is used only by the unit tests, to check that a simulated position is never on a
runway. It is not compiled into the Ownship app. If you change or extend this data and share
it, share it under the ODbL and keep this notice.
