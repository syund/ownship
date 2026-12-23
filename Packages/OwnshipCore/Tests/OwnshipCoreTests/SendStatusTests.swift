// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Testing

@testable import OwnshipCore

struct SendStatusTests {
    /// A real position going out to a device, changed by `change`.
    private func status(_ change: (inout SendConditions) -> Void = { _ in }) -> SendStatus {
        var c = SendConditions()
        c.isRunning = true
        c.validity = .valid
        c.hasReceiver = true
        change(&c)
        return c.status
    }

    @Test func sendingNeedsEveryCondition() {
        #expect(status() == .sending)
    }

    /// Each condition on its own, broken.
    @Test(
        arguments: [
            (\SendConditions.isRunning, false, SendStatus.stopped),
            (\.otherSenderActive, true, .paused),
            (\.addressIsValid, false, .invalidAddress),
            (\.localNetworkOff, true, .localNetworkOff),
            (\.locationOff, true, .locationOff),
            (\.preciseLocationOff, true, .preciseLocationOff),
            (\.isChecking, true, .checking),
            (\.hasReceiver, false, .searching),
            (\.lastSendFailed, true, .sendFailed),
            (\.isSimulating, true, .simulating),
        ] as [(WritableKeyPath<SendConditions, Bool> & Sendable, Bool, SendStatus)])
    func eachMissingConditionIsNamed(
        _ condition: WritableKeyPath<SendConditions, Bool> & Sendable, _ value: Bool,
        _ expected: SendStatus
    ) {
        #expect(status { $0[keyPath: condition] = value } == expected)
    }

    @Test(arguments: [(FixValidity.noFix, SendStatus.noFix), (.stale, .staleFix)])
    func anUnusableFixIsNamed(_ validity: FixValidity, _ expected: SendStatus) {
        #expect(status { $0.validity = validity } == expected)
    }

    @Test func locationOffIsNamedBeforePreciseLocation() {
        #expect(
            status {
                $0.locationOff = true
                $0.preciseLocationOff = true
                $0.validity = .noFix
            } == .locationOff)
    }

    @Test func simulatingNeedsNoLocationButStillNeedsTheNetwork() {
        #expect(
            status {
                $0.isSimulating = true
                $0.locationOff = true
                $0.preciseLocationOff = true
            } == .simulating)
        #expect(
            status {
                $0.isSimulating = true
                $0.hasReceiver = false
            } == .simulating, "it is still broadcast")
        #expect(
            status {
                $0.isSimulating = true
                $0.addressIsValid = false
            } == .invalidAddress)
        #expect(
            status {
                $0.isSimulating = true
                $0.localNetworkOff = true
            } == .localNetworkOff)
        #expect(
            status {
                $0.isSimulating = true
                $0.lastSendFailed = true
            } == .sendFailed)
    }

    @Test func aFailedBroadcastBeforeADeviceJoinsIsStillSearching() {
        #expect(
            status {
                $0.lastSendFailed = true
                $0.hasReceiver = false
            } == .searching)
    }

    @Test func losingTheDeviceAfterSendingIsNotCalledSearching() {
        #expect(
            status {
                $0.lastSendFailed = true
                $0.hasReceiver = false
                $0.hasStoppedSending = true
            } == .connectionLost)
    }
}
