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
    let openSettings: (SettingsPage) -> Void
    @Binding var showThemeChoice: Bool
    @Environment(OwnshipModel.self) private var model
    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL
    @AppStorage(FirstSendStep.key) private var firstSendStep = FirstSendStep.closed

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
            if model.status == .connectionLost {
                ConnectionLostNotice(openAlertSettings: openAlertSettings)
            } else if model.searchStalled {
                SearchHint(openConnectionSettings: openConnection)
            }
            if model.localNetworkDenied {
                ProblemNotice(
                    message: "Local Network access is off.", fix: "Open iOS Settings", action: openSystemSettings)
            }
            if model.status == .invalidAddress {
                ProblemNotice(
                    message: "Manual IP has no valid IPv4 or IPv6 address.", fix: "Open Connection Settings",
                    action: openConnection)
            }
            if model.couldNotStart {
                message("Ownship couldn't start sending. Tap START to try again.")
            }
            if !model.unreachable.isEmpty {
                message(
                    "The last position couldn't be sent to \(model.listed(model.unreachable)). Check the connection to your hotspot or Wi-Fi."
                )
            }
            if firstSendStep.showsEnableCard(model) {
                EnableInForeFlightCard(step: $firstSendStep, openHelp: openForeFlightHelp)
            } else if firstSendStep == .offerTheme {
                ThemeOfferCard(step: $firstSendStep, choosing: $showThemeChoice)
            }
        }
        .padding(.horizontal).padding(.top, 8)
    }

    private func message(_ text: LocalizedStringKey) -> some View {
        Text(text).font(theme.label(.footnote)).foregroundStyle(theme.text)
            .multilineTextAlignment(.center)
            .noticeCard(theme)
    }

    private func openConnection() { openSettings(.connection) }
    private func openAlertSettings() { openSettings(.background) }
    private func openForeFlightHelp() { openSettings(.notInForeFlight) }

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
