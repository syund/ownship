// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

/// Open Location Code, shown by Google Maps as Plus Codes (for example `849VCWC8+R9`).
public enum PlusCode {
    private static let alphabet = Array("23456789CFGHJMPQRVWX")
    private static let separatorPosition = 8
    private static let pairDigits = 10
    /// Fixed-point units per degree at the finest supported precision (code length 15).
    private static let latUnitsPerDegree = 25_000_000.0
    private static let lonUnitsPerDegree = 8_192_000.0

    private static func settled(_ units: Double) -> Double {
        ((units * 1e6).rounded() / 1e6).rounded(.down)
    }

    /// Encodes with 10 digits (about 14 m) or 11 digits (about 3 m).
    public static func encode(latitude: Double, longitude: Double, length: Int = 11) -> String {
        precondition(length == 10 || length == 11, "only 10 and 11 digit codes are produced")
        let lat = min(max(latitude, -90), 90 - 1 / latUnitsPerDegree)
        var lon = (longitude + 180).truncatingRemainder(dividingBy: 360)
        if lon < 0 { lon += 360 }
        lon -= 180

        // Rounding away float noise first keeps a coordinate that sits exactly on a cell edge
        // (any value typed with four decimals) in the cell the specification puts it in.
        var latUnits = Int(settled((lat + 90) * latUnitsPerDegree))
        var lonUnits = Int(settled((lon + 180) * lonUnitsPerDegree))

        var grid = ""
        if length == 11 {
            let latFine = latUnits / 625
            let lonFine = lonUnits / 256
            grid = String(alphabet[(latFine % 5) * 4 + lonFine % 4])
            latUnits = latFine / 5
            lonUnits = lonFine / 4
        } else {
            latUnits /= 3125
            lonUnits /= 1024
        }

        var pairs = ""
        for _ in 0..<(pairDigits / 2) {
            pairs = String(alphabet[latUnits % 20]) + String(alphabet[lonUnits % 20]) + pairs
            latUnits /= 20
            lonUnits /= 20
        }
        let head = pairs.prefix(separatorPosition)
        return head + "+" + pairs.dropFirst(separatorPosition) + grid
    }

    /// The centre and size of the area a full code refers to. Nil for short or malformed codes.
    public static func decode(_ code: String) -> (
        latitude: Double, longitude: Double, latitudeSize: Double, longitudeSize: Double
    )? {
        let clean = code.uppercased()
        guard let plus = clean.firstIndex(of: "+"),
            clean.distance(from: clean.startIndex, to: plus) == separatorPosition
        else { return nil }
        let digits = clean[..<plus] + clean[plus...].dropFirst()
        guard digits.count >= 2, digits.count <= 15, digits.count % 2 == 0 || digits.count > pairDigits,
            let values = digits.map({ alphabet.firstIndex(of: $0) }) as? [Int]
        else { return nil }

        var lat = -90.0
        var lon = -180.0
        var latSize = 20.0
        var lonSize = 20.0
        for i in 0..<min(values.count, pairDigits) where i % 2 == 0 {
            if i > 0 {
                latSize /= 20
                lonSize /= 20
            }
            lat += Double(values[i]) * latSize
            lon += Double(values[i + 1]) * lonSize
        }
        if values.count > pairDigits {
            for grid in values[pairDigits...] {
                latSize /= 5
                lonSize /= 4
                lat += Double(grid / 4) * latSize
                lon += Double(grid % 4) * lonSize
            }
        }
        return (lat + latSize / 2, lon + lonSize / 2, latSize, lonSize)
    }

    /// Short codes such as `VVGR+86` drop the leading digits; they are placed at the full
    /// code nearest to the reference position.
    public static func recoverNearest(
        _ code: String, referenceLatitude: Double,
        referenceLongitude: Double
    ) -> (latitude: Double, longitude: Double)? {
        let clean = code.uppercased()
        guard clean.count > 1, let plus = clean.firstIndex(of: "+") else { return nil }
        let plusIndex = clean.distance(from: clean.startIndex, to: plus)
        guard plusIndex < separatorPosition, plusIndex % 2 == 0 else { return nil }

        let padding = separatorPosition - plusIndex
        let resolution = pow(20, 2 - Double(padding / 2))
        let prefix = encode(latitude: referenceLatitude, longitude: referenceLongitude, length: 10)
        guard let area = decode(String(prefix.prefix(padding)) + clean) else { return nil }

        var lat = area.latitude
        var lon = area.longitude
        if lat - referenceLatitude > resolution / 2, lat - resolution >= -90 {
            lat -= resolution
        } else if lat - referenceLatitude < -resolution / 2, lat + resolution <= 90 {
            lat += resolution
        }
        if lon - referenceLongitude > resolution / 2 {
            lon -= resolution
        } else if lon - referenceLongitude < -resolution / 2 {
            lon += resolution
        }
        // The shift can cross the antimeridian.
        if lon >= 180 { lon -= 360 } else if lon < -180 { lon += 360 }
        return (lat, lon)
    }

    /// Accepts a full code, or a short one (optionally followed by a place name, which is
    /// ignored) resolved near the reference position.
    public static func parse(_ text: String, reference: (latitude: Double, longitude: Double)) -> (
        latitude: Double, longitude: Double
    )? {
        guard let token = text.split(whereSeparator: \.isWhitespace).first.map(String.init) else { return nil }
        if let full = decode(token) { return (full.latitude, full.longitude) }
        return recoverNearest(token, referenceLatitude: reference.latitude, referenceLongitude: reference.longitude)
    }
}
