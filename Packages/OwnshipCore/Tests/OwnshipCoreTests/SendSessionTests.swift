// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Testing

@testable import OwnshipCore

struct SendSessionTests {
    @Test func checksForOtherSendersBeforeTheFirstPacket() {
        let session = SendSession(startedAt: t0)
        #expect(session.isChecking(at: t0))
        #expect(session.isChecking(at: at(1.4)))
        #expect(session.isChecking(at: at(SendSession.checkDuration)) == false)
    }

    @Test func nothingGoesOutWhileCheckingOrWhileAnotherSenderIsActive() {
        let session = SendSession(startedAt: t0)
        #expect(session.isClearToSend(otherSenderActive: false, at: at(1)) == false, "still checking")
        #expect(session.isClearToSend(otherSenderActive: false, at: at(SendSession.checkDuration)))
        #expect(session.isClearToSend(otherSenderActive: true, at: at(5)) == false)
    }

    @Test func aSecondCountsAsSentWhenAnyAddressAcceptsIt() {
        var session = SendSession(startedAt: t0)
        let allRefused = session.recordAttempt(destinations: 3, refused: 2, at: at(2))
        #expect(allRefused == false)
        #expect(session.totalSent == 1)
    }

    @Test func aSecondEveryAddressRefusedIsAFailureAndNotCounted() {
        var session = SendSession(startedAt: t0)
        let allRefused = session.recordAttempt(destinations: 2, refused: 2, at: at(2))
        #expect(allRefused)
        #expect(session.totalSent == 0)
    }

    @Test func searchingIsLongOnlyAfterTenSeconds() {
        let session = SendSession(startedAt: t0)
        #expect(session.hasSearchedLong(at: at(10)) == false)
        #expect(session.hasSearchedLong(at: at(10.5)))
    }

    @Test func aSteadyOneHertzReadsAsOnePacketPerSecond() {
        var session = SendSession(startedAt: t0)
        for second in 2...20 {
            #expect(session.packetsPerSecond(at: at(Double(second))) <= 1, "at \(second) s")
            session.recordSend(at: at(Double(second)))
        }
        #expect(session.packetsPerSecond(at: at(21)) == 1)
        #expect(session.totalSent == 19)
    }

    @Test func theFirstSecondCountsAsAWholeOne() {
        var session = SendSession(startedAt: t0)
        session.recordSend(at: at(0.2))
        #expect(session.packetsPerSecond(at: at(0.5)) == 1)
    }

    @Test func theRateFallsToZeroFiveSecondsAfterSendingStops() {
        var session = SendSession(startedAt: t0)
        for second in 1...10 { session.recordSend(at: at(Double(second))) }
        #expect(session.packetsPerSecond(at: at(13)) == 0.6)
        #expect(session.packetsPerSecond(at: at(16)) == 0)
        #expect(session.totalSent == 10, "the total is kept")
    }
}
