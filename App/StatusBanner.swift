// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import OwnshipCore
import SwiftUI

/// Neutral card with the state carried by a dot and a thin outline, so it sits comfortably
/// on every theme instead of a tinted box fighting the palette.
struct StatusBanner: View {
    @Environment(OwnshipModel.self) private var model
    @Environment(\.theme) private var theme

    var body: some View {
        let status = model.status
        let color = theme.color(for: status)
        HStack(spacing: 10) {
            Circle().fill(color).frame(width: 12, height: 12)
            Text(Self.title(of: status)).font(theme.label(.headline, weight: .bold)).foregroundStyle(theme.text)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
        .background(theme.surface, in: .rect(cornerRadius: 12))
        .overlay { RoundedRectangle(cornerRadius: 12).stroke(color.opacity(0.55), lineWidth: 1.5) }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("status")
    }

    private static func title(of status: SendStatus) -> LocalizedStringKey {
        switch status {
        case .stopped: "STOPPED"
        case .paused: "PAUSED · OTHER DEVICE SENDING"
        case .invalidAddress: "INVALID ADDRESS · NOT SENDING"
        case .localNetworkOff: "LOCAL NETWORK OFF · NOT SENDING"
        case .locationOff: "LOCATION OFF · NOT SENDING"
        case .preciseLocationOff: "PRECISE OFF · NOT SENDING"
        case .checking: "CHECKING NETWORK"
        case .noFix: "NO FIX · NOT SENDING"
        case .staleFix: "STALE · NOT SENDING"
        case .searching: "LOOKING FOR EFB DEVICE"
        case .sendFailed: "NETWORK ERROR · NOT SENDING"
        case .simulating: "SIMULATING"
        case .sending: "SENDING"
        }
    }
}
