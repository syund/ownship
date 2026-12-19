// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Testing

@testable import OwnshipCore

/// A simulated position must never stand in for a real one, on screen or on the network, and
/// a real one must never be shown while simulating.
struct FixTests {
    private let simulated = Fix.simulated(latitude: 33.64071, longitude: -84.43751, altitude: 313, at: t0)
    private let gnss = Fix(
        latitude: 34.55, longitude: -80.11, altitude: 1200, horizontalAccuracy: 5,
        verticalAccuracy: 8, course: 90, speed: 50, timestamp: t0)

    @Test(arguments: [true, false])
    func whileSimulatingOnlyTheSimulatedPositionIsUsed(hasGNSS: Bool) {
        let fix = Fix.current(simulating: true, simulated: simulated, gnss: hasGNSS ? gnss : nil)
        #expect(fix == simulated)
    }

    @Test func otherwiseTheGNSSPositionIsUsed() {
        #expect(Fix.current(simulating: false, simulated: simulated, gnss: gnss) == gnss)
    }

    @Test func turningSimulationOffSendsNothingUntilARealFixArrives() throws {
        var builder = PacketBuilder(deviceName: "Ownship")
        let before = Fix.current(simulating: true, simulated: simulated, gnss: nil)
        try #require(builder.packet(for: before, at: t0) != nil, "a simulated position is sent")
        let after = Fix.current(simulating: false, simulated: simulated, gnss: nil)
        #expect(after == nil)
        #expect(builder.packet(for: after, at: at(1)) == nil)
    }
}
