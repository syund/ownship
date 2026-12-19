// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Testing

@testable import OwnshipCore

struct ForeignTrafficParserTests {
    @Test func gdl90OwnshipAndNameAreRecognised() {
        #expect(
            ForeignTrafficParser.gdl90(Frames.id(long: "Sentry Mini") + Frames.ownship) == [
                .deviceName("Sentry Mini"), .ownship,
            ])
    }

    @Test func escapedBytesAreRestoredBeforeReading() {
        // 0x7D 0x2A unescapes to 0x0A, the ownship report ID.
        #expect(ForeignTrafficParser.gdl90([0x7E, 0x7D, 0x2A, 1, 2, 0x7E]) == [.ownship])
    }

    @Test func aHeartbeatAloneIsNotOwnship() {
        #expect(ForeignTrafficParser.gdl90([0x7E, 0x00, 1, 2, 3, 0x7E]) == [])
    }

    @Test func anUnreadableSentryStreamCountsAsOwnship() {
        #expect(ForeignTrafficParser.gdl90(Frames.sentry) == [.ownship])
    }

    @Test func anUnknownIDWithABadChecksumIsIgnored() {
        var corrupt = Frames.sentry
        corrupt[5] ^= 0xFF
        #expect(ForeignTrafficParser.gdl90(corrupt) == [])
    }

    @Test func xgpsCarriesTheSendersName() {
        #expect(ForeignTrafficParser.xgps(Array("XGPSMy Sim,1,2,3,4,5".utf8)) == .deviceName("My Sim"))
        #expect(ForeignTrafficParser.xgps(Array("hello".utf8)) == nil)
    }
}
