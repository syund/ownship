// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// Auto mode has looked long enough that the EFB device is probably not on this network.
struct SearchHint: View {
    let openConnectionSettings: () -> Void
    @Environment(OwnshipModel.self) private var model
    @Environment(\.theme) private var theme

    var body: some View {
        VStack(spacing: 0) {
            Text(
                model.multicast
                    ? "No iPad or iPhone found yet, but Ownship is sending to every device on this network. If your EFB app does not list Ownship, check that the device has joined this \(UIDevice.current.model)'s Personal Hotspot."
                    : "No EFB device found yet. Join it to this \(UIDevice.current.model)'s Personal Hotspot. Still not found, or is your EFB device not an iPad or iPhone? Turn on Send to All Devices in Settings → Connection."
            )
            .font(theme.label(.footnote)).foregroundStyle(theme.text).multilineTextAlignment(.center)
            Text("If this \(UIDevice.current.model) is on your ADS‑B receiver's Wi-Fi, leave that network first.")
                .font(theme.label(.footnote)).foregroundStyle(theme.text).multilineTextAlignment(.center)
                .padding(.top, 6)
            Button("Open Connection Settings", action: openConnectionSettings)
                .buttonStyle(.notice)
                .font(theme.label(.callout, weight: .bold)).foregroundStyle(theme.accent)
        }
        .noticeCard(theme)
    }
}
