// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import OwnshipCore
import SwiftUI

/// Shown while sending, from the first position an EFB device is sent until Done: ForeFlight lists
/// Ownship only once packets arrive, and does not use it until it is enabled there. Ownship cannot
/// see whether that has happened.
struct EnableInForeFlightCard: View {
    @Binding var step: FirstSendStep
    let openHelp: () -> Void
    @Environment(OwnshipModel.self) private var model
    @Environment(\.theme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Enable Ownship in ForeFlight")
                .font(theme.label(.headline, weight: .bold)).foregroundStyle(theme.text)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("enableCard")
            NumberedSteps(
                steps: [
                    "On your EFB device, open More → Devices.",
                    "Tap \"\(model.sentDeviceName)\".",
                    "Switch it to enabled.",
                    "Check your position on the map.",
                ], font: .subheadline)
            VStack(spacing: 0) {
                Button("Done", action: finish)
                    .font(theme.label(.callout, weight: .bold))
                    .accessibilityIdentifier("enableCard.done")
                Button("Can't Find Ownship in ForeFlight?", action: openHelp)
                    .font(theme.label(.callout))
                    .accessibilityIdentifier("enableCard.help")
            }
            .buttonStyle(.notice)
            .foregroundStyle(theme.accent)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
        }
        .noticeCard(theme)
    }

    private func finish() { step = .offerTheme }
}
