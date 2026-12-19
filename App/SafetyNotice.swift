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

    /// Nil when reviewing from Settings: the notice then just closes.
    let onAcknowledge: (() -> Void)?
    @Environment(\.theme) private var theme

    var body: some View {
        InfoPage(
            id: "safetyNotice", symbol: "exclamationmark.triangle.fill", symbolColor: theme.warning,
            title: "Supplemental Use Only",
            points: [
                ("location.slash", "Not certified for navigation. Use it only as a backup for situational awareness."),
                (
                    "antenna.radiowaves.left.and.right",
                    "Position comes from this device's GNSS receiver, with no WAAS and no integrity monitoring. It can be wrong without warning."
                ),
                (
                    "iphone.slash",
                    "iOS can pause the app, the hotspot can drop, and the device's view of the sky varies with where it sits. Your EFB app may lose or hold a stale position."
                ),
                ("person.fill.checkmark", "You remain responsible for navigation using approved sources."),
            ],
            action: onAcknowledge.map { ("I Understand. Not for Navigation.", $0) })
    }
}
