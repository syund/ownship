// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import ActivityKit
import Foundation
import OwnshipCore

/// Shared by the app (which updates it) and the widget extension (which draws it).
/// ActivityKit reads it off the main actor.
nonisolated struct OwnshipActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var status: SendStatus
        var deviceCount: Int
        var theme: ThemeID
        /// The language the app is in, as a language code.
        var language: String?
    }
}

extension OwnshipActivityAttributes.ContentState {
    var headline: String {
        let bundle = Bundle.strings(language)
        if let sentence = status.sentence(bundle) { return sentence }
        switch status {
        case .simulating: return String(localized: "SIMULATED position, not real", bundle: bundle)
        case .paused: return String(localized: "Paused, another device is sending position", bundle: bundle)
        case .sending: return String(localized: "Sending position", bundle: bundle)
        default: return String(localized: "No GNSS fix, not sending", bundle: bundle)
        }
    }
    var symbol: String {
        switch status {
        case .sending: "location.fill"
        case .simulating: "exclamationmark.triangle.fill"
        case .paused: "pause.circle.fill"
        case .checking, .searching: "magnifyingglass"
        case .connectionLost: "wifi.slash"
        default: "location.slash.fill"
        }
    }
    var badge: String {
        switch status {
        case .sending: "TX"
        case .simulating: "SIM"
        case .paused: String(localized: "PAUSED", bundle: .strings(language))
        case .checking, .searching: "…"
        case .noFix, .staleFix: String(localized: "NO FIX", bundle: .strings(language))
        default: String(localized: "OFF", bundle: .strings(language))
        }
    }
    var detail: String {
        if status.isHeld, status != .paused {
            return String(localized: "Open Ownship to fix this", bundle: .strings(language))
        }
        if status == .connectionLost {
            return String(localized: "Check your hotspot or Wi-Fi", bundle: .strings(language))
        }
        return deviceCount == 0
            ? String(localized: "Looking for devices…", bundle: .strings(language))
            : String(localized: "\(deviceCount) devices", bundle: .strings(language))
    }
}
