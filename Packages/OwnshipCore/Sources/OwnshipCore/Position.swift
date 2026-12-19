// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

/// A latitude and longitude together, in any `CoordinateFormat`.
public enum Position {
    public static func format(latitude: Double, longitude: Double, as format: CoordinateFormat) -> String {
        switch format {
        case .utm:
            if let utm = UTM.forward(latitude: latitude, longitude: longitude) {
                return UTM.format(utm, latitude: latitude)
            }
        case .mgrs:
            if let text = MGRS.format(latitude: latitude, longitude: longitude) { return text }
        case .plusCode:
            return PlusCode.encode(latitude: latitude, longitude: longitude)
        case .decimalDegrees, .degreesDecimalMinutes, .degreesMinutesSeconds:
            break
        }
        // UTM and MGRS are undefined near the poles; fall back so something is always shown.
        let lat = Coordinate.format(latitude, axis: .latitude, as: format.isCombined ? .decimalDegrees : format)
        let lon = Coordinate.format(longitude, axis: .longitude, as: format.isCombined ? .decimalDegrees : format)
        return "\(lat), \(lon)"
    }

    /// Parses the combined formats only; the per-axis formats are parsed with `Coordinate`.
    /// `reference` places short Plus Codes, which omit the leading digits.
    public static func parse(
        _ text: String, as format: CoordinateFormat,
        reference: (latitude: Double, longitude: Double)
    ) -> (latitude: Double, longitude: Double)? {
        switch format {
        case .utm: return UTM.parse(text)
        case .mgrs: return MGRS.parse(text)
        case .plusCode: return PlusCode.parse(text, reference: reference)
        case .decimalDegrees, .degreesDecimalMinutes, .degreesMinutesSeconds: return nil
        }
    }
}
