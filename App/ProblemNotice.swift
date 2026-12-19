// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// A problem on the main screen, with a short button named for where it is fixed.
struct ProblemNotice: View {
    let message: LocalizedStringKey
    let fix: LocalizedStringKey
    let action: () -> Void
    @Environment(\.theme) private var theme

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(theme.danger)
                    .accessibilityHidden(true)
                Text(message).foregroundStyle(theme.text)
            }
            .font(theme.label(.footnote))
            .multilineTextAlignment(.center)
            Button(fix, action: action)
                .buttonStyle(.notice)
                .font(theme.label(.callout, weight: .bold)).foregroundStyle(theme.accent)
        }
        .noticeCard(theme)
    }
}
