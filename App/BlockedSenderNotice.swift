// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import OwnshipCore
import SwiftUI

/// Another device is already sending position, so this one holds back until told otherwise.
struct BlockedSenderNotice: View {
    let other: ForeignSource
    @Environment(OwnshipModel.self) private var model
    @Environment(\.theme) private var theme

    var body: some View {
        VStack(spacing: 0) {
            Text(
                "\(other.displayName) (\(other.address)) is already sending position on this network, such as an ADS-B receiver with its own GPS. Two senders can make your position jump. Tap Send Anyway only if you want your EFB app to use this \(UIDevice.current.model) instead."
            )
            .font(theme.label(.footnote)).foregroundStyle(theme.text).multilineTextAlignment(.center)
            Button("Send Anyway", action: model.sendAnyway)
                .buttonStyle(.notice)
                .font(theme.label(.callout, weight: .bold)).foregroundStyle(theme.danger)
        }
        .noticeCard(theme)
    }
}
