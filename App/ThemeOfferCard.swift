// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// Offers the themes once, after `EnableInForeFlightCard`. Choosing or declining closes the
/// offer for good; Settings → Appearance keeps the same choice.
struct ThemeOfferCard: View {
    @Binding var step: FirstSendStep
    @Binding var choosing: Bool
    @Environment(\.theme) private var theme

    var body: some View {
        VStack(spacing: 0) {
            Text("Choose a look for Ownship and a matching app icon.")
                .font(theme.label(.footnote)).foregroundStyle(theme.text).multilineTextAlignment(.center)
            HStack(spacing: 24) {
                Button("Not Now", action: decline)
                    .font(theme.label(.callout)).foregroundStyle(theme.secondaryText)
                    .accessibilityIdentifier("themeOffer.notNow")
                Button("Choose a Theme", action: choose)
                    .font(theme.label(.callout, weight: .bold)).foregroundStyle(theme.accent)
                    .accessibilityIdentifier("themeOffer.choose")
            }
            .buttonStyle(.notice)
        }
        .noticeCard(theme)
    }

    private func choose() { choosing = true }
    private func decline() { step = .closed }
}
