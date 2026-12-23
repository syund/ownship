// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import OwnshipCore
import SwiftUI

extension Theme {
    /// Green only while a real position is going out.
    func color(for status: SendStatus) -> Color {
        switch status {
        case .sending: ok
        case .simulating, .paused, .staleFix, .searching: warning
        case .stopped, .checking: secondaryText
        case .noFix, .invalidAddress, .localNetworkOff, .locationOff, .preciseLocationOff, .connectionLost, .sendFailed:
            danger
        }
    }
}

extension SendStatus {
    /// The status as a sentence, for the Live Activity. Nil where it words the state itself.
    func sentence(_ bundle: Bundle) -> String? {
        switch self {
        case .stopped: String(localized: "Not sending", bundle: bundle)
        case .invalidAddress: String(localized: "Not sending · Invalid IP address", bundle: bundle)
        case .localNetworkOff: String(localized: "Not sending · Local Network access is off", bundle: bundle)
        case .locationOff: String(localized: "Not sending · Location access is off", bundle: bundle)
        case .preciseLocationOff: String(localized: "Not sending · Precise Location is off", bundle: bundle)
        case .checking: String(localized: "Checking network for other senders…", bundle: bundle)
        case .searching: String(localized: "Looking for your EFB device…", bundle: bundle)
        case .connectionLost: String(localized: "Not sending · Connection lost", bundle: bundle)
        case .sendFailed: String(localized: "Not sending · Network error", bundle: bundle)
        case .paused, .noFix, .staleFix, .simulating, .sending: nil
        }
    }
}
