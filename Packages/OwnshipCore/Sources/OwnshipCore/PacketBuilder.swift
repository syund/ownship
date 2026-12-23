// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

/// Turns fixes into ForeFlight `XGPS` datagrams, applying the validity rules in one place.
public struct PacketBuilder {
    public static let maxFixAge: TimeInterval = 3
    /// Below this speed GNSS course is noise, so the previous track is kept.
    public static let minTrackSpeed: Double = 1

    /// Shown in ForeFlight under More → Devices.
    public static let defaultDeviceName = "Ownship iPhone GNSS"

    /// Without the "SIM" that a simulated position adds.
    public var deviceName: String
    private var lastTrack: Double?
    private var lastAltitude: Double?
    private var lastWasSimulated = false

    public init(deviceName: String) {
        self.deviceName = deviceName
    }

    /// A fix from the future means the clock was set back after it arrived, so its age is
    /// unknown and it counts as stale.
    public static func validity(of fix: Fix?, at now: Date) -> FixValidity {
        guard let fix,
            fix.horizontalAccuracy >= 0,
            fix.latitude.isFinite, fix.longitude.isFinite,
            abs(fix.latitude) <= 90, abs(fix.longitude) <= 180
        else { return .noFix }
        return abs(now.timeIntervalSince(fix.timestamp)) > maxFixAge ? .stale : .valid
    }

    /// Returns nil when nothing should be sent. Held track and altitude are dropped on any
    /// invalid fix so a recovered fix never reports values from before the dropout, and on a
    /// change between simulated and real so neither reports the other's.
    public mutating func packet(for fix: Fix?, at now: Date) -> String? {
        guard Self.validity(of: fix, at: now) == .valid, let fix else {
            lastTrack = nil
            lastAltitude = nil
            return nil
        }
        if fix.isSimulated != lastWasSimulated {
            lastTrack = nil
            lastAltitude = nil
            lastWasSimulated = fix.isSimulated
        }
        if fix.hasAltitude { lastAltitude = fix.altitude }
        if fix.course >= 0, fix.speed >= Self.minTrackSpeed { lastTrack = fix.course }

        return Self.format(
            deviceName: Self.sentName(deviceName, isSimulated: fix.isSimulated),
            longitude: fix.longitude,
            latitude: fix.latitude,
            altitude: lastAltitude ?? 0,
            track: lastTrack ?? 0,
            speed: max(fix.speed, 0)
        )
    }

    /// The name the EFB app lists. "SIM" leads rather than trails so it survives if ForeFlight
    /// truncates a long name.
    public static func sentName(_ deviceName: String, isSimulated: Bool) -> String {
        field(isSimulated ? "SIM \(deviceName)" : deviceName)
    }

    /// A comma in the name would shift every following field.
    private static func field(_ name: String) -> String {
        name.replacingOccurrences(of: ",", with: " ").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public static func format(
        deviceName: String, longitude: Double, latitude: Double,
        altitude: Double, track: Double, speed: Double
    ) -> String {
        // Round before wrapping so 359.999 becomes 0.00, not 360.00.
        let wrappedTrack = ((track * 100).rounded() / 100)
            .truncatingRemainder(dividingBy: 360)
        return "XGPS\(field(deviceName)),\(decimal(longitude, 6)),\(decimal(latitude, 6)),"
            + "\(decimal(altitude, 1)),\(decimal(wrappedTrack, 2)),\(decimal(speed, 1))"
    }

    /// Avoids "-0.0", which would otherwise appear for tiny negative values.
    private static func decimal(_ value: Double, _ places: Int) -> String {
        let text = String(format: "%.\(places)f", value)
        return text.hasPrefix("-") && Double(text) == 0 ? String(text.dropFirst()) : text
    }
}
