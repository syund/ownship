// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

/// One run from START to STOP: how long it has run and when a packet last went out.
public struct SendSession: Sendable {
    /// How long to listen for another sender before the first packet.
    public static let checkDuration: TimeInterval = 1.5
    /// How long Auto mode looks before the EFB device is probably not on this network.
    public static let searchPatience: TimeInterval = 10
    /// How long without a packet before someone is told. ForeFlight itself gives up on a position
    /// source after about 5 seconds; a shorter gap is common indoors and mends by itself.
    public static let alertDelay: TimeInterval = 10
    /// How long sending must last after an alert before the next one, so each new loss is told but
    /// poor reception doesn't raise one after another.
    public static let alertRest: TimeInterval = 15

    public let startedAt: Date
    /// When there was last a device to send to.
    private var lastFoundAt: Date?
    /// When an address last accepted a packet.
    public private(set) var lastSentAt: Date?
    /// Real positions have gone out without a long gap since then.
    private var sendingSince: Date?
    private var alertIsArmed = false
    private var hasAlerted = false

    public init(startedAt: Date) {
        self.startedAt = startedAt
    }

    public func isChecking(at now: Date) -> Bool {
        // Negative after the clock is set back, which must not hold packets until it catches up.
        (0..<Self.checkDuration).contains(now.timeIntervalSince(startedAt))
    }

    public func hasSearchedLong(at now: Date) -> Bool {
        now.timeIntervalSince(lastFoundAt ?? startedAt) > Self.searchPatience
    }

    /// Call every second there is a device to send to, so a search is timed from when it was lost.
    public mutating func recordFound(at now: Date) { lastFoundAt = now }

    /// Whether this second's packet may go out: never while listening for another sender
    /// before the first packet, nor while another sender is active.
    public func isClearToSend(otherSenderActive: Bool, at now: Date) -> Bool {
        !otherSenderActive && !isChecking(at: now)
    }

    /// Records one second's packet sent to `destinations` addresses, `refused` of which
    /// refused it. The second counts as sent when any address accepted the packet. Returns
    /// whether every address refused it.
    public mutating func recordAttempt(destinations: Int, refused: Int, simulated: Bool, at now: Date) -> Bool {
        let allRefused = refused == destinations
        if !allRefused { recordSend(simulated: simulated, at: now) }
        return allRefused
    }

    public mutating func recordSend(simulated: Bool = false, at now: Date) {
        if simulated {
            // Someone chose this on the ground, so its end surprises nobody.
            sendingSince = nil
            alertIsArmed = false
        } else {
            if sendingSince == nil || secondsSinceLastSend(at: now) ?? 0 >= Self.alertDelay { sendingSince = now }
            let lasted = sendingSince.map { abs(now.timeIntervalSince($0)) } ?? 0
            if !hasAlerted || lasted >= Self.alertRest { alertIsArmed = true }
        }
        lastSentAt = now
    }

    /// Nil until the first packet. Absolute, so setting the clock back never makes an old packet
    /// look new.
    public func secondsSinceLastSend(at now: Date) -> TimeInterval? {
        lastSentAt.map { abs(now.timeIntervalSince($0)) }
    }

    /// Whether packets went out before, but none has for as long as it takes to alert. Ask after
    /// this second's send.
    public func hasStoppedSending(at now: Date) -> Bool {
        secondsSinceLastSend(at: now).map { $0 >= Self.alertDelay } ?? false
    }

    /// Whether to tell someone, now, that their real position has stopped going out. True once
    /// for each time it stops. Ask after this second's send.
    public mutating func shouldAlert(at now: Date) -> Bool {
        guard alertIsArmed, hasStoppedSending(at: now) else { return false }
        alertIsArmed = false
        hasAlerted = true
        return true
    }
}
