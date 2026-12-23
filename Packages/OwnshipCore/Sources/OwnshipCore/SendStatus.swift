// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

/// The one answer to "is my position reaching the EFB app?". The main screen and the Live
/// Activity both show it, so they can never disagree.
public enum SendStatus: String, CaseIterable, Codable, Sendable {
    case stopped
    /// Another device is already sending position, so this app is holding back.
    case paused
    case invalidAddress, localNetworkOff, locationOff, preciseLocationOff
    /// Listening for another sender before the first packet.
    case checking
    case noFix, staleFix
    /// No EFB device found yet.
    case searching
    /// Position was going out, and now there is no EFB device or network to send it to.
    case connectionLost
    /// The network refused the last packet for every destination.
    case sendFailed
    case simulating
    /// A real position is going out. Nothing else may look like success.
    case sending

    /// The app is holding packets back until someone acts. A lost fix or a failed send is not a
    /// hold; the app is still trying, and the state would otherwise flicker as they come and go.
    public var isHeld: Bool {
        switch self {
        case .paused, .invalidAddress, .localNetworkOff, .locationOff, .preciseLocationOff: true
        case .stopped, .checking, .noFix, .staleFix, .searching, .connectionLost, .sendFailed, .simulating, .sending:
            false
        }
    }
}
