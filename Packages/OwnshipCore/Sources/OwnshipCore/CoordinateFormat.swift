// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

public enum CoordinateFormat: String, CaseIterable, Identifiable, Sendable {
    case decimalDegrees, degreesDecimalMinutes, degreesMinutesSeconds
    /// Search-and-rescue grids and Google Maps codes. These encode latitude and longitude
    /// together in one string, so they are entered and shown as a single value.
    case utm, mgrs, plusCode

    public var id: String { rawValue }

    public var isCombined: Bool {
        switch self {
        case .utm, .mgrs, .plusCode: return true
        case .decimalDegrees, .degreesDecimalMinutes, .degreesMinutesSeconds: return false
        }
    }

    public func example(for axis: CoordinateAxis) -> String {
        let value = axis == .latitude ? 38.9445 : -77.4558
        return Coordinate.format(value, axis: axis, as: self)
    }

    /// An example of the combined formats, for Washington Dulles.
    public var combinedExample: String {
        Position.format(latitude: 38.9445, longitude: -77.4558, as: self)
    }
}
