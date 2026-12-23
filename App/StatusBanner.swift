// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import OwnshipCore
import SwiftUI

/// Neutral card with the state carried by a mark and a thin outline, so it sits comfortably
/// on every theme instead of a tinted box fighting the palette. While positions go out, the
/// mark is a set of waves that ripples once for each one, so a stall holds it still. A second
/// line appears only when it says more than the title, such as which device.
struct StatusBanner: View {
    @Environment(OwnshipModel.self) private var model
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The room for the mark, so the title stays put when the dot becomes waves.
    @ScaledMetric(relativeTo: .headline) private var markWidth = 24

    var body: some View {
        let status = model.status
        let color = theme.color(for: status)
        HStack(spacing: 10) {
            Group {
                if status == .sending || status == .simulating {
                    Image(systemName: "dot.radiowaves.left.and.right")
                        .font(.headline).foregroundStyle(color)
                        .symbolEffect(
                            .variableColor.iterative, options: .nonRepeating.speed(2),
                            value: reduceMotion ? nil : model.session.lastSentAt)
                } else {
                    Circle().fill(color).frame(width: 12, height: 12)
                }
            }
            .frame(width: markWidth)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(Self.title(of: status)).font(theme.label(.headline, weight: .bold)).foregroundStyle(theme.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("status")
                // In the place of the device's name, so the card keeps its height.
                if let lastSentText {
                    detail(lastSentText).accessibilityIdentifier("lastSent")
                } else if let deviceText {
                    detail(deviceText).accessibilityIdentifier("destination")
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
        .background(theme.surface, in: .rect(cornerRadius: 12))
        .overlay { RoundedRectangle(cornerRadius: 12).stroke(color.opacity(0.55), lineWidth: 1.5) }
    }

    private func detail(_ text: String) -> some View {
        Text(text).font(theme.number(.footnote, weight: .regular)).foregroundStyle(theme.secondaryText)
            .fixedSize(horizontal: false, vertical: true)
            .contentTransition(.opacity).animation(.default, value: text)
    }

    private var deviceText: String? {
        switch model.status {
        case .paused:
            return model.otherSender.map {
                String(localized: "\($0.displayName) is sending", bundle: .appStrings)
            }
        case .sending, .simulating:
            guard !model.destinationSummary.isEmpty else { return nil }
            return String(localized: "to \(model.destinationSummary)", bundle: .appStrings)
        case .noFix, .staleFix:
            // Only a valid fix is sent; until then the device is found but receives nothing.
            guard model.mode == .auto, !model.discoveredNames.isEmpty else { return nil }
            return String(localized: "\(model.listed(model.discoveredNames)) found", bundle: .appStrings)
        case .stopped, .invalidAddress, .localNetworkOff, .locationOff, .preciseLocationOff, .checking, .searching,
            .connectionLost, .sendFailed:
            return nil
        }
    }

    /// Counts up when sending stops, so a glance tells how old the EFB device's position is.
    /// Hidden while positions go out each second; the mark shows that.
    private var lastSentText: String? {
        guard let seconds = model.secondsSinceLastSend, seconds >= 3 else { return nil }
        let age = Duration.seconds(seconds).formatted(
            .units(
                allowed: [.hours, .minutes, .seconds], width: .abbreviated, maximumUnitCount: 1,
                fractionalPart: .hide(rounded: .down)
            ).locale(.appText))
        return String(localized: "Last sent \(age) ago", bundle: .appStrings)
    }

    private static func title(of status: SendStatus) -> LocalizedStringKey {
        switch status {
        case .stopped: "STOPPED"
        case .paused: "PAUSED"
        case .invalidAddress: "INVALID ADDRESS · NOT SENDING"
        case .localNetworkOff: "LOCAL NETWORK OFF · NOT SENDING"
        case .locationOff: "LOCATION OFF · NOT SENDING"
        case .preciseLocationOff: "PRECISE OFF · NOT SENDING"
        case .checking: "CHECKING NETWORK"
        case .noFix: "NO FIX · NOT SENDING"
        case .staleFix: "STALE · NOT SENDING"
        case .searching: "LOOKING FOR EFB DEVICE"
        case .connectionLost: "CONNECTION LOST · NOT SENDING"
        case .sendFailed: "NETWORK ERROR · NOT SENDING"
        case .simulating: "SIMULATING"
        case .sending: "SENDING"
        }
    }
}
