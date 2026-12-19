// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

/// Military Grid Reference System, which US civil search and rescue uses as USNG.
public enum MGRS {
    private static let bands = Array("CDEFGHJKLMNPQRSTUVWX")
    private static let columnSets = ["ABCDEFGH", "JKLMNPQR", "STUVWXYZ"].map { Array($0) }
    private static let rows = Array("ABCDEFGHJKLMNPQRSTUV")

    public static func latitudeBand(for latitude: Double) -> Character {
        bands[min(max(Int(floor((latitude + 80) / 8)), 0), bands.count - 1)]
    }

    /// Nil outside 80°S to 84°N. Digits are truncated, as the standard requires, to 1 m.
    public static func format(latitude: Double, longitude: Double) -> String? {
        guard let utm = UTM.forward(latitude: latitude, longitude: longitude) else { return nil }
        let easting = Int(utm.easting.rounded(.down))
        let northing = Int(utm.northing.rounded(.down))
        let column = columnSets[(utm.zone - 1) % 3][easting / 100_000 - 1]
        let row = rows[(northing / 100_000 + (utm.zone % 2 == 0 ? 5 : 0)) % 20]
        return String(
            format: "%02d%@ %@%@ %05d %05d", utm.zone, String(latitudeBand(for: latitude)),
            String(column), String(row), easting % 100_000, northing % 100_000)
    }

    /// Accepts 2 to 10 digits after the square letters (100 km down to 1 m) and returns the
    /// centre of the referenced cell.
    public static func parse(_ text: String) -> (latitude: Double, longitude: Double)? {
        let compact = text.uppercased().filter { !$0.isWhitespace }
        guard let m = match(#"^(\d{1,2})([C-HJ-NP-X])([A-HJ-NP-Z])([A-HJ-NP-V])(\d{0,10})$"#, in: compact),
            let zone = Int(m[0]), (1...60).contains(zone),
            let bandIndex = bands.firstIndex(of: Character(m[1])),
            let column = columnSets[(zone - 1) % 3].firstIndex(of: Character(m[2])),
            let rowLetter = rows.firstIndex(of: Character(m[3])),
            m[4].count % 2 == 0
        else { return nil }

        let half = m[4].count / 2
        let cell = pow(10, Double(5 - half))
        let digits = Array(m[4])
        let eastingOffset = half == 0 ? 0 : Double(String(digits[..<half])) ?? 0
        let northingOffset = half == 0 ? 0 : Double(String(digits[half...])) ?? 0
        let easting = Double(column + 1) * 100_000 + eastingOffset * cell + cell / 2

        // The row letter repeats every 2,000 km, so the band decides which repeat is meant.
        // A band's lowest northing is on its central meridian; a further 100 km of margin
        // covers the zone edges in the southern hemisphere.
        let southEdge = max(Double(bandIndex * 8 - 80), -80)
        guard let bandFloor = UTM.forward(latitude: southEdge, longitude: UTM.centralMeridian(zone: zone), zone: zone)
        else { return nil }
        let minimum = floor(bandFloor.northing / 100_000) * 100_000 - 100_000
        let rowBase = Double(((rowLetter - (zone % 2 == 0 ? 5 : 0)) % 20 + 20) % 20) * 100_000
        let cycles = ceil((minimum - rowBase) / 2_000_000)
        let northing = rowBase + cycles * 2_000_000 + northingOffset * cell + cell / 2

        let utm = UTMCoordinate(
            zone: zone, isNorth: southEdge >= 0,
            easting: easting, northing: northing)
        let position = UTM.inverse(utm)
        return UTM.latitudeRange.contains(position.latitude) ? position : nil
    }
}
