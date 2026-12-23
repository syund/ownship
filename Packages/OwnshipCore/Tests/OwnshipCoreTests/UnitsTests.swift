// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Testing

@testable import OwnshipCore

struct UnitsTests {
    @Test(arguments: [
        (SpeedUnit.knots, 194.3844), (.mph, 223.6936), (.kph, 360), (.mps, 100),
    ])
    func speedConversionsFromOneHundredMetersPerSecond(_ unit: SpeedUnit, _ expected: Double) {
        expect(unit.convert(metersPerSecond: 100), isCloseTo: expected, within: 0.001)
    }

    @Test(arguments: [(LengthUnit.feet, 3280.84), (.meters, 1000)])
    func lengthConversionsFromOneKilometer(_ unit: LengthUnit, _ expected: Double) {
        expect(unit.convert(meters: 1000), isCloseTo: expected, within: 0.01)
    }

    @Test func formatting() {
        #expect(SpeedUnit.knots.format(metersPerSecond: 50) == "97 kt")
        #expect(SpeedUnit.mps.format(metersPerSecond: 12.34) == "12.3 m/s")
        #expect(LengthUnit.feet.format(meters: 95) == "312 ft")
        #expect(LengthUnit.feet.format(meters: -30) == "-98 ft")
        #expect(LengthUnit.feet.format(meters: -0.1) == "0 ft", "never -0")
    }
}
