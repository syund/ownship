// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// How the two devices connect, and why iOS asks for Local Network access next.
struct ConnectPage: View {
    let onContinue: () -> Void
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        InfoPage(id: "connectPage", title: "Connect Your EFB Device", action: ("Continue", onContinue)) {
            // At the accessibility text sizes the words need its room, and they say the same.
            if !typeSize.isAccessibilitySize { HotspotDiagram() }
            NumberedSteps(steps: [
                "Turn on Personal Hotspot on this \(UIDevice.current.model).",
                "Join your EFB device to its Wi-Fi.",
                "Test it outdoors before you fly.",
            ])
            PageNote(title: "Have a Sentry, Stratux or other ADS‑B receiver?") {
                Text(
                    "Use the ADS‑B receiver or Ownship, not both. Your EFB device can join only one Wi-Fi network at a time."
                )
                Text("If the ADS‑B receiver fails, Ownship is your backup.")
            }
            .accessibilityElement(children: .combine)
            Text("Next, iOS asks for Local Network access. Ownship uses it to reach your EFB device.")
                .font(theme.label(.body)).foregroundStyle(theme.text)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
