// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// Position was going out and then lost its way to the EFB device. The alert's settings are one
/// tap away here, for someone whose connection keeps dropping.
struct ConnectionLostNotice: View {
    let openAlertSettings: () -> Void
    @Environment(OwnshipModel.self) private var model
    @Environment(\.theme) private var theme

    var body: some View {
        VStack(spacing: 0) {
            Text(
                "Lost the connection to your EFB device. Join it to this \(UIDevice.current.model)'s Personal Hotspot again or put both on the same Wi-Fi to resume sending."
            )
            .font(theme.label(.footnote)).foregroundStyle(theme.text).multilineTextAlignment(.center)
            if model.liveActivityEnabled, model.stoppedAlertEnabled {
                Button("Alert Settings", action: openAlertSettings)
                    .buttonStyle(.notice)
                    .font(theme.label(.callout, weight: .bold)).foregroundStyle(theme.accent)
            }
        }
        .noticeCard(theme)
    }
}
