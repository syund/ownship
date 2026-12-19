// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import ActivityKit
import SwiftUI
import WidgetKit

/// Reads Increase Contrast and Reduce Transparency, as the app's screens do.
struct LockScreenView: View {
    let context: ActivityContext
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        let theme = context.theme.adapted(
            increasedContrast: contrast == .increased, reduceTransparency: reduceTransparency)
        HStack(spacing: 12) {
            Image(systemName: context.symbol).foregroundStyle(context.tint(on: theme))
                .accessibilityHidden(true)
            VStack(alignment: .leading) {
                Text(context.headline).font(theme.label(.headline, weight: .bold))
                    .foregroundStyle(theme.text)
                Text("\(context.state.detail) · Not for navigation")
                    .font(theme.label(.caption)).foregroundStyle(theme.secondaryText)
            }
            Spacer()
        }
        .padding()
        .environment(\.locale, .app(context.state.language))
        .activityBackgroundTint(theme.backdrop[0])
        .activitySystemActionForegroundColor(theme.accent)
    }
}
