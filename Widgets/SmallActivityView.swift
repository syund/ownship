// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI
import WidgetKit

/// The Live Activity on Apple Watch: the state in words, since the EFB app is on another screen.
struct SmallActivityView: View {
    let context: ActivityContext

    var body: some View {
        let theme = context.theme.scheme == .dark ? context.theme : ThemeID.blackbird.theme
        HStack(spacing: 8) {
            Image(systemName: context.symbol).foregroundStyle(context.islandTint)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(context.headline).font(.headline).foregroundStyle(theme.text)
                    .lineLimit(2).minimumScaleFactor(0.7)
                Text("Not for navigation").font(.caption2).foregroundStyle(theme.secondaryText)
                    .lineLimit(1).minimumScaleFactor(0.8)
            }
            Spacer(minLength: 0)
        }
        .padding(8)
        .environment(\.locale, .app(context.state.language))
        .activityBackgroundTint(theme.backdrop[0])
    }
}
