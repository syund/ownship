// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

/// Reference points for the simulated position; not for navigation.
public struct Airport: Identifiable, Equatable, Sendable {
    public var code: String
    public var name: String
    public var latitude: Double
    public var longitude: Double
    public var elevationMeters: Double

    public var id: String { code }

    /// Positions are on aircraft parking ramps beside a terminal, never on or near a runway,
    /// so a simulation cannot look like an aircraft on the runway. They are chosen by hand on a
    /// map and contain no OpenStreetMap data. A test keeps them at least 300 m from every
    /// runway, using runway data that lives only in the test resources.
    public static let all: [Airport] = [
        Airport(code: "KATL", name: "Atlanta", latitude: 33.64071, longitude: -84.43751, elevationMeters: 313),
        Airport(
            code: "KDFW", name: "Dallas/Fort Worth", latitude: 32.89763, longitude: -97.03525, elevationMeters: 185),
        Airport(code: "KDEN", name: "Denver", latitude: 39.85414, longitude: -104.67223, elevationMeters: 1655),
        Airport(code: "YSSY", name: "Sydney", latitude: -33.93381, longitude: 151.18937, elevationMeters: 6),
        Airport(code: "EGLL", name: "London Heathrow", latitude: 51.47029, longitude: -0.44158, elevationMeters: 25),
        Airport(code: "RJTT", name: "Tokyo Haneda", latitude: 35.54767, longitude: 139.76946, elevationMeters: 6),
    ]

    public static func find(_ code: String) -> Airport? {
        all.first { $0.code == code }
    }
}
