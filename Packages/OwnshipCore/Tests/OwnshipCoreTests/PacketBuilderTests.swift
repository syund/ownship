// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation
import Testing

@testable import OwnshipCore

struct PacketBuilderTests {
    private func fix(
        lat: Double = 34.55, lon: Double = -80.11, alt: Double = 1200.1,
        hAcc: Double = 5, vAcc: Double = 8, course: Double = 359.05, speed: Double = 55.6,
        age: TimeInterval = 0
    ) -> Fix {
        Fix(
            latitude: lat, longitude: lon, altitude: alt, horizontalAccuracy: hAcc,
            verticalAccuracy: vAcc, course: course, speed: speed, timestamp: t0.addingTimeInterval(-age))
    }

    private let simulated = Fix.simulated(latitude: 33.64071, longitude: -84.43751, altitude: 313, at: t0)

    /// The packet a builder sends for `fix`, which the test needs to exist.
    private func packet(
        _ builder: inout PacketBuilder, for fix: Fix?, at now: Date = t0,
        sourceLocation: SourceLocation = #_sourceLocation
    ) throws -> String {
        let built = builder.packet(for: fix, at: now)
        return try #require(built, sourceLocation: sourceLocation)
    }

    @Test func formatMatchesTheDocumentedLayoutAndPrecision() throws {
        var b = PacketBuilder(deviceName: "MyPhone")
        #expect(try packet(&b, for: fix()) == "XGPSMyPhone,-80.110000,34.550000,1200.1,359.05,55.6")
    }

    /// The app tells people which name to look for, so it must be the one in the packet.
    @Test(arguments: ["Ownship iPhone GNSS", " Cub, N123 "], [false, true])
    func sentNameIsTheNameInThePacket(_ name: String, _ isSimulated: Bool) {
        let sent = PacketBuilder.sentName(name, isSimulated: isSimulated)
        let packet = PacketBuilder.format(
            deviceName: sent, longitude: 0, latitude: 0, altitude: 0, track: 0, speed: 0)
        #expect(packet.hasPrefix("XGPS\(sent),0"))
        #expect(sent.hasPrefix("SIM ") == isSimulated)
        #expect(!sent.contains(","))
    }

    @Test(arguments: [
        (-33.9, 151.2, "XGPSP,151.200000,-33.900000,"),
        (40.5, -74.25, "XGPSP,-74.250000,40.500000,"),
    ])
    func hemispheresKeepTheirSigns(_ lat: Double, _ lon: Double, _ prefix: String) throws {
        var b = PacketBuilder(deviceName: "P")
        #expect(try packet(&b, for: fix(lat: lat, lon: lon)).hasPrefix(prefix))
    }

    @Test(arguments: [
        ("no fix", nil as Fix?),
        (
            "negative horizontal accuracy",
            Fix(
                latitude: 34.55, longitude: -80.11, altitude: 0, horizontalAccuracy: -1,
                verticalAccuracy: 8, course: 0, speed: 0, timestamp: t0)
        ),
        (
            "latitude out of range",
            Fix(
                latitude: 91, longitude: -80.11, altitude: 0, horizontalAccuracy: 5,
                verticalAccuracy: 8, course: 0, speed: 0, timestamp: t0)
        ),
        (
            "longitude not a number",
            Fix(
                latitude: 34.55, longitude: .nan, altitude: 0, horizontalAccuracy: 5,
                verticalAccuracy: 8, course: 0, speed: 0, timestamp: t0)
        ),
    ])
    func anInvalidFixSendsNothing(_ reason: String, _ fix: Fix?) {
        var b = PacketBuilder(deviceName: "P")
        #expect(b.packet(for: fix, at: t0) == nil, "\(reason)")
    }

    @Test func aFixOlderThanThreeSecondsSendsNothing() {
        var b = PacketBuilder(deviceName: "P")
        #expect(b.packet(for: fix(age: 3), at: t0) != nil)
        #expect(b.packet(for: fix(age: 3.5), at: t0) == nil)
        #expect(PacketBuilder.validity(of: fix(age: 4), at: t0) == .stale)
        #expect(PacketBuilder.validity(of: fix(hAcc: -1), at: t0) == .noFix)
    }

    @Test func aFixFromBeforeTheClockWasSetBackIsStale() {
        #expect(PacketBuilder.validity(of: fix(age: -1), at: t0) == .valid)
        #expect(PacketBuilder.validity(of: fix(age: -600), at: t0) == .stale)
    }

    @Test func negativeSpeedSendsZero() throws {
        var b = PacketBuilder(deviceName: "P")
        #expect(try packet(&b, for: fix(speed: -1)).hasSuffix(",0.0"))
    }

    @Test func trackIsHeldWhenTheCourseIsInvalidOrTheAircraftSlow() throws {
        var b = PacketBuilder(deviceName: "P")
        _ = try packet(&b, for: fix(course: 90, speed: 30))
        #expect(try packet(&b, for: fix(course: -1, speed: 30)).contains(",90.00,"))
        #expect(try packet(&b, for: fix(course: 270, speed: 0.2)).contains(",90.00,"))
    }

    @Test func trackIsZeroWithoutAnyValidCourse() throws {
        var b = PacketBuilder(deviceName: "P")
        #expect(try packet(&b, for: fix(course: -1, speed: 0)).contains(",0.00,0.0"))
    }

    @Test func heldValuesDoNotSurviveADropout() throws {
        var b = PacketBuilder(deviceName: "P")
        _ = try packet(&b, for: fix(alt: 500, course: 90, speed: 30))
        #expect(b.packet(for: nil, at: t0) == nil)
        #expect(try packet(&b, for: fix(vAcc: -1, course: -1, speed: 0)).contains(",0.0,0.00,0.0"))
    }

    @Test(arguments: [-1.0, 0])
    func invalidVerticalAccuracyHoldsTheLastAltitude(_ accuracy: Double) throws {
        var b = PacketBuilder(deviceName: "P")
        _ = try packet(&b, for: fix(alt: 812.3))
        #expect(try packet(&b, for: fix(alt: 9999, vAcc: accuracy)).contains(",812.3,"))
    }

    @Test func trackWrapsAndZeroIsNeverNegative() {
        let text = PacketBuilder.format(
            deviceName: "P", longitude: 0, latitude: 0, altitude: -0.04,
            track: 359.999, speed: 0)
        #expect(text.hasSuffix(",0.0,0.00,0.0"))
    }

    @Test func aCommaInTheNameCannotShiftTheFields() throws {
        var b = PacketBuilder(deviceName: "My,Phone ")
        #expect(try packet(&b, for: fix()).split(separator: ",").count == 6)
    }

    @Test func simulationIsMarkedAtTheFrontOfTheDeviceName() throws {
        var b = PacketBuilder(deviceName: PacketBuilder.defaultDeviceName)
        #expect(try packet(&b, for: simulated) == "XGPSSIM Ownship iPhone GNSS,-84.437510,33.640710,313.0,0.00,0.0")
        #expect(try packet(&b, for: fix()).hasPrefix("XGPSOwnship iPhone GNSS,"))
        // The label belongs to the position, so one left over from simulating still carries it.
        #expect(try packet(&b, for: simulated, at: at(2)).hasPrefix("XGPSSIM "))
    }

    @Test func heldValuesDoNotCrossBetweenSimulatedAndReal() throws {
        var b = PacketBuilder(deviceName: "P")
        _ = try packet(&b, for: simulated)
        #expect(
            try packet(&b, for: fix(vAcc: -1, course: -1, speed: 0)).hasSuffix(",0.0,0.00,0.0"),
            "a real packet never holds the simulated altitude")
        _ = try packet(&b, for: fix(course: 90, speed: 30))
        #expect(try packet(&b, for: simulated).hasSuffix(",313.0,0.00,0.0"), "a simulated position never has a track")
    }
}
