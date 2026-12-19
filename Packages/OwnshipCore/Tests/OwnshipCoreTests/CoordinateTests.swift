// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Testing

@testable import OwnshipCore

struct CoordinateTests {
    @Test(arguments: [
        ("38.9445", CoordinateAxis.latitude, 38.9445, 1e-9),
        ("-77.4558", .longitude, -77.4558, 1e-9),
        ("N 38° 56.670′", .latitude, 38.9445, 1e-6),
        ("38 56.67 N", .latitude, 38.9445, 1e-6),
        ("38°56'40.2\"N", .latitude, 38.9445, 1e-6),
        ("W77 27 20.88", .longitude, -77.4558, 1e-6),
        ("77°27′20.9″ w", .longitude, -77.45581, 1e-5),
        ("33,9425", .latitude, 33.9425, 1e-9),
        ("S 33 56", .latitude, -33.933333, 1e-6),
        ("118.4 W", .longitude, -118.4, 1e-9),
    ])
    func parsesEveryFormat(_ text: String, _ axis: CoordinateAxis, _ expected: Double, _ tolerance: Double) throws {
        expect(try #require(Coordinate.parse(text, axis: axis)), isCloseTo: expected, within: tolerance)
    }

    @Test(arguments: ["", "abc", "91", "-90.5", "38 61", "38 56 61", "38.5 30", "X38", "N N 38"])
    func rejectsMalformedLatitudes(_ text: String) {
        #expect(Coordinate.parse(text, axis: .latitude) == nil)
    }

    @Test func rejectsTheWrongAxisAndOutOfRange() {
        #expect(Coordinate.parse("181", axis: .longitude) == nil)
        #expect(Coordinate.parse("N 38", axis: .longitude) == nil, "N is not a longitude hemisphere")
        #expect(Coordinate.parse("E 38", axis: .latitude) == nil)
    }

    @Test(arguments: [
        (38.9445, CoordinateAxis.latitude, CoordinateFormat.decimalDegrees, "38.944500"),
        (38.9445, .latitude, .degreesDecimalMinutes, "N 38° 56.670′"),
        (38.9445, .latitude, .degreesMinutesSeconds, "N 38° 56′ 40.2″"),
        (-77.4558, .longitude, .degreesDecimalMinutes, "W 77° 27.348′"),
        // Rounding carries into the next unit.
        (10.99999999, .latitude, .degreesDecimalMinutes, "N 11° 00.000′"),
        (10.99999999, .latitude, .degreesMinutesSeconds, "N 11° 00′ 00.0″"),
    ])
    func formats(_ value: Double, _ axis: CoordinateAxis, _ format: CoordinateFormat, _ expected: String) {
        #expect(Coordinate.format(value, axis: axis, as: format) == expected)
    }

    @Test(arguments: CoordinateFormat.allCases)
    func formatThenParseRoundTrips(_ format: CoordinateFormat) throws {
        for (value, axis) in [(38.9445, CoordinateAxis.latitude), (-77.4558, .longitude), (-33.9461, .latitude)] {
            let text = Coordinate.format(value, axis: axis, as: format)
            expect(
                try #require(Coordinate.parse(text, axis: axis), "\(text)"), isCloseTo: value, within: 1e-4, "\(text)")
        }
    }
}
