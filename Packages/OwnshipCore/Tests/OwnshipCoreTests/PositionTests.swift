// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Testing

@testable import OwnshipCore

struct PositionTests {
    @Test(arguments: [
        (CoordinateFormat.utm, "18S 287168E 4313485N"),
        (.mgrs, "18S TJ 87168 13485"),
        (.plusCode, "87C4WGVV+RM4"),
    ])
    func formatsDullesInEveryCombinedFormat(_ format: CoordinateFormat, _ expected: String) {
        #expect(Position.format(latitude: 38.9445, longitude: -77.4558, as: format) == expected)
    }

    @Test func polarPositionsFallBackToDecimalDegrees() {
        #expect(Position.format(latitude: 86, longitude: 10, as: .utm) == "86.000000, 10.000000")
        #expect(Position.format(latitude: -85, longitude: 10, as: .mgrs) == "-85.000000, 10.000000")
        #expect(Position.format(latitude: 86, longitude: 10, as: .plusCode).contains(",") == false)
    }

    @Test(arguments: [CoordinateFormat.utm, .mgrs, .plusCode])
    func parsingEachCombinedFormatRoundTrips(_ format: CoordinateFormat) throws {
        let text = Position.format(latitude: 38.9445, longitude: -77.4558, as: format)
        let p = try #require(Position.parse(text, as: format, reference: (latitude: 38.9, longitude: -77.4)), "\(text)")
        expect(p.latitude, isCloseTo: 38.9445, within: 0.0001, "\(text)")
        expect(p.longitude, isCloseTo: -77.4558, within: 0.0001, "\(text)")
    }

    @Test(arguments: ["18S 287168 4313485", "18S 287168E 4313485N", "18s 287168, 4313485"])
    func utmParseAcceptsCommonSpellings(_ text: String) throws {
        expect(try #require(UTM.parse(text)).latitude, isCloseTo: 38.9445, within: 0.0001)
    }

    @Test func utmParseRejectsMissingNumbersAndBadZones() {
        #expect(UTM.parse("18S 287168") == nil)
        #expect(UTM.parse("61S 287168 4313485") == nil)
    }

    @Test func utmBandHIsSouthern() throws {
        #expect(try #require(UTM.parse("56H 334912 6252271")).latitude < 0)
    }

    @Test func perAxisFormatsDoNotParseAsPositions() {
        #expect(Position.parse("38.9, -77.4", as: .decimalDegrees, reference: (0, 0)) == nil)
    }
}
