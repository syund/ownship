// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

/// One run from START to STOP: how long it has run and what went out.
public struct SendSession: Sendable {
    /// How long to listen for another sender before the first packet.
    public static let checkDuration: TimeInterval = 1.5
    /// How long Auto mode looks before the EFB device is probably not on this network.
    public static let searchPatience: TimeInterval = 10
    /// The span the send rate is averaged over.
    public static let rateWindow: TimeInterval = 5

    public let startedAt: Date
    public private(set) var totalSent = 0
    private var recentSends: [Date] = []

    public init(startedAt: Date) {
        self.startedAt = startedAt
    }

    public func isChecking(at now: Date) -> Bool {
        now.timeIntervalSince(startedAt) < Self.checkDuration
    }

    public func hasSearchedLong(at now: Date) -> Bool {
        now.timeIntervalSince(startedAt) > Self.searchPatience
    }

    /// Whether this second's packet may go out: never while listening for another sender
    /// before the first packet, nor while another sender is active.
    public func isClearToSend(otherSenderActive: Bool, at now: Date) -> Bool {
        !otherSenderActive && !isChecking(at: now)
    }

    /// Records one second's packet sent to `destinations` addresses, `refused` of which
    /// refused it. The second counts as sent when any address accepted the packet. Returns
    /// whether every address refused it.
    public mutating func recordAttempt(destinations: Int, refused: Int, at now: Date) -> Bool {
        let allRefused = refused == destinations
        if !allRefused { recordSend(at: now) }
        return allRefused
    }

    public mutating func recordSend(at now: Date) {
        totalSent += 1
        recentSends.removeAll { now.timeIntervalSince($0) > Self.rateWindow }
        recentSends.append(now)
    }

    /// Packets per second over the last five seconds, or since START when that is shorter. The
    /// first second counts as a whole one, so the rate never starts out inflated.
    public func packetsPerSecond(at now: Date) -> Double {
        let recent = recentSends.filter { now.timeIntervalSince($0) <= Self.rateWindow }.count
        let window = min(Self.rateWindow, max(now.timeIntervalSince(startedAt), 1))
        return Double(recent) / window
    }
}
