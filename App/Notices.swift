// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import OwnshipCore
import SwiftUI

/// Rare messages float over the picture so they never push the numbers around. Each problem
/// is a message and a short button named for where it goes.
struct Notices: View {
    let openConnectionSettings: () -> Void
    @Binding var showThemeChoice: Bool
    @Environment(OwnshipModel.self) private var model
    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL
    @AppStorage(ThemeOffer.key) private var themeOffer = ThemeOffer.closed

    var body: some View {
        VStack(spacing: 8) {
            if model.locationDenied {
                ProblemNotice(message: "Location access is off.", fix: "Open iOS Settings", action: openSystemSettings)
            } else if model.preciseLocationOff {
                ProblemNotice(
                    message:
                        "Precise Location is off. For safety, Ownship never sends a location with Precise Location disabled.",
                    fix: "Open iOS Settings", action: openSystemSettings)
            }
            if let other = model.otherSender { BlockedSenderNotice(other: other) }
            if model.searchStalled { SearchHint(openConnectionSettings: openConnectionSettings) }
            if model.localNetworkDenied {
                ProblemNotice(
                    message: "Local Network access is off.", fix: "Open iOS Settings", action: openSystemSettings)
            }
            if model.status == .invalidAddress {
                ProblemNotice(
                    message: "Manual IP has no valid IPv4 or IPv6 address.", fix: "Open Connection Settings",
                    action: openConnectionSettings)
            }
            if let error = model.errorMessage {
                Text(verbatim: error).font(theme.label(.footnote)).foregroundStyle(theme.text)
                    .multilineTextAlignment(.center)
                    .noticeCard(theme)
            }
            if themeOffer == .showing { ThemeOfferCard(offer: $themeOffer, choosing: $showThemeChoice) }
        }
        .padding(.horizontal).padding(.top, 8)
    }

    private func openSystemSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }
}

extension View {
    /// A notice floats over the illustration, so its card is solid: the dock color under the
    /// theme's surface, which may be see-through.
    func noticeCard(_ theme: Theme) -> some View {
        padding(10).background {
            let shape = RoundedRectangle(cornerRadius: 10)
            shape.fill(theme.dock).overlay { shape.fill(theme.surface) }
        }
    }
}
