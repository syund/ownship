// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// Shown full screen until the user accepts it once; afterwards it is only reachable from
/// Settings, so the main screen stays uncluttered in flight.
struct SafetyNotice: View {
    static let acknowledgedKey = "acknowledgedSafetyNotice.v1"

    /// Nil when reading it again in Settings.
    let onAcknowledge: (() -> Void)?
    @Environment(\.theme) private var theme

    var body: some View {
        let device = UIDevice.current.model
        InfoPage(
            id: "safetyNotice", symbol: "exclamationmark.triangle.fill", symbolColor: theme.warning,
            title: "Supplemental Use Only",
            points: [
                ("location.slash", "Not certified for navigation. For situational awareness only."),
                (
                    "antenna.radiowaves.left.and.right",
                    "Position can be wrong without warning. \(device)s have no WAAS or integrity monitoring."
                ),
                (
                    "iphone.slash",
                    "If this \(device) loses its GNSS signal or hotspot, your EFB app may lose your position or show an old one."
                ),
                ("person.fill.checkmark", "You remain responsible for navigation using approved sources."),
            ],
            action: onAcknowledge.map { ("I Understand. Not for Navigation.", $0) })
    }
}
