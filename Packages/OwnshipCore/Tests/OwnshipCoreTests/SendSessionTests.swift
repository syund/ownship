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

    @Test func settingTheClockBackHoldsNothing() {
        let session = SendSession(startedAt: at(600))
        #expect(session.isClearToSend(otherSenderActive: false, at: t0))
    }

    @Test func aSecondCountsAsSentWhenAnyAddressAcceptsIt() {
        var session = SendSession(startedAt: t0)
        let allRefused = session.recordAttempt(destinations: 3, refused: 2, simulated: false, at: at(2))
        #expect(allRefused == false)
        #expect(session.lastSentAt == at(2))
    }

    @Test func aSecondEveryAddressRefusedIsAFailureAndNotCounted() {
        var session = SendSession(startedAt: t0)
        let allRefused = session.recordAttempt(destinations: 2, refused: 2, simulated: false, at: at(2))
        #expect(allRefused)
        #expect(session.lastSentAt == nil)
    }

    @Test func aSecondWithNowhereToSendIsNotCounted() {
        var session = SendSession(startedAt: t0)
        let nothingSent = session.recordAttempt(destinations: 0, refused: 0, simulated: false, at: at(2))
        #expect(nothingSent)
        #expect(session.lastSentAt == nil)
    }

    @Test func searchingIsLongOnlyAfterTenSeconds() {
        let session = SendSession(startedAt: t0)
        #expect(session.hasSearchedLong(at: at(10)) == false)
        #expect(session.hasSearchedLong(at: at(10.5)))
    }

    @Test func aSearchIsTimedFromWhenTheDeviceWasLost() {
        var session = SendSession(startedAt: t0)
        session.recordFound(at: at(60))
        #expect(session.hasSearchedLong(at: at(70)) == false)
        #expect(session.hasSearchedLong(at: at(70.5)))
    }

    @Test func sendingHasStoppedOnlyAfterItBegan() {
        var session = SendSession(startedAt: t0)
        #expect(session.hasStoppedSending(at: at(60)) == false)
        session.recordSend(at: at(60))
        #expect(session.hasStoppedSending(at: at(69)) == false)
        #expect(session.hasStoppedSending(at: at(70)))
        session.recordSend(at: at(71))
        #expect(session.hasStoppedSending(at: at(71)) == false)
    }

    @Test func theLastSendAgesFromTheLastPacketAccepted() {
        var session = SendSession(startedAt: t0)
        #expect(session.secondsSinceLastSend(at: at(5)) == nil)
        session.recordSend(at: at(5))
        #expect(session.secondsSinceLastSend(at: at(8)) == 3)
        #expect(session.secondsSinceLastSend(at: at(2)) == 3, "the clock was set back")
    }

    // MARK: - The alert

    /// Sends once a second over `seconds` and returns when an alert was due.
    private func alerts(
        in session: inout SendSession, over seconds: ClosedRange<Int>, simulated: Bool = false,
        sends: (Int) -> Bool = { _ in true }
    ) -> [Int] {
        seconds.filter { second in
            let now = at(Double(second))
            if sends(second) { session.recordSend(simulated: simulated, at: now) }
            return session.shouldAlert(at: now)
        }
    }

    @Test func alertsOnceWhenSendingStops() {
        var session = SendSession(startedAt: t0)
        #expect(alerts(in: &session, over: 2...300, sends: { $0 <= 20 }) == [30])
    }

    @Test func staysQuietWhenNothingWasEverSent() {
        var session = SendSession(startedAt: t0)
        #expect(alerts(in: &session, over: 2...300, sends: { _ in false }).isEmpty)
    }

    @Test func staysQuietThroughShortGaps() {
        var session = SendSession(startedAt: t0)
        #expect(alerts(in: &session, over: 2...300, sends: { $0 % 9 == 0 }).isEmpty)
    }

    @Test func poorReceptionDoesNotAlertAgainAndAgain() {
        var session = SendSession(startedAt: t0)
        #expect(alerts(in: &session, over: 2...300, sends: { $0 % 15 == 2 }) == [12])
    }

    @Test func alertsForEachLossOnceSendingHasLastedAgain() {
        var session = SendSession(startedAt: t0)
        let sends = { (second: Int) in second <= 20 || (100...115).contains(second) || (150...160).contains(second) }
        #expect(alerts(in: &session, over: 2...300, sends: sends) == [30, 125], "the last one lasted 10 s")
    }

    @Test func aSimulatedPositionNeverAlerts() {
        var session = SendSession(startedAt: t0)
        #expect(alerts(in: &session, over: 2...100, simulated: true, sends: { $0 <= 20 }).isEmpty)
    }

    @Test func turningSimulationOnEndsTheWatchOnTheRealPosition() {
        var session = SendSession(startedAt: t0)
        session.recordSend(at: at(2))
        session.recordSend(simulated: true, at: at(3))
        #expect(session.shouldAlert(at: at(60)) == false)
    }
}
