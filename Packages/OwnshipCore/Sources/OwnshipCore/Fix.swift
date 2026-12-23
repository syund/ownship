// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

/// A position fix, decoupled from CoreLocation so the formatting rules are testable off-device.
public struct Fix: Equatable, Sendable {
    public var latitude: Double
    public var longitude: Double
    /// Meters MSL.
    public var altitude: Double
    public var horizontalAccuracy: Double
    /// Zero or negative means the altitude is invalid.
    public var verticalAccuracy: Double
    /// Degrees true; negative means invalid.
    public var course: Double
    /// Meters per second; negative means invalid.
    public var speed: Double
    public var timestamp: Date
    /// Carried by the fix itself, so a simulated position keeps its label wherever it goes.
    public let isSimulated: Bool

    public var hasAltitude: Bool { verticalAccuracy > 0 }

    public init(
        latitude: Double, longitude: Double, altitude: Double,
        horizontalAccuracy: Double, verticalAccuracy: Double,
        course: Double, speed: Double, timestamp: Date
    ) {
        self.init(
            latitude: latitude, longitude: longitude, altitude: altitude,
            horizontalAccuracy: horizontalAccuracy, verticalAccuracy: verticalAccuracy,
            course: course, speed: speed, timestamp: timestamp, isSimulated: false)
    }

    /// Always stationary, with no track or speed: a simulated position that moved could be
    /// mistaken for a real one.
    public static func simulated(latitude: Double, longitude: Double, altitude: Double, at now: Date) -> Fix {
        Fix(
            latitude: latitude, longitude: longitude, altitude: altitude, horizontalAccuracy: 5,
            verticalAccuracy: 5, course: 0, speed: 0, timestamp: now, isSimulated: true)
    }

    /// The position to show and send. Chosen in one place, so neither source can stand in for
    /// the other: while simulating, only the simulated position; otherwise only the last one
    /// from GNSS, or none.
    public static func current(simulating: Bool, simulated: @autoclosure () -> Fix, gnss: Fix?) -> Fix? {
        simulating ? simulated() : gnss
    }

    private init(
        latitude: Double, longitude: Double, altitude: Double,
        horizontalAccuracy: Double, verticalAccuracy: Double,
        course: Double, speed: Double, timestamp: Date, isSimulated: Bool
    ) {
        self.latitude = latitude
        self.longitude = longitude
        self.altitude = altitude
        self.horizontalAccuracy = horizontalAccuracy
        self.verticalAccuracy = verticalAccuracy
        self.course = course
        self.speed = speed
        self.timestamp = timestamp
        self.isSimulated = isSimulated
    }
}
