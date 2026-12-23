// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// The wide button at the bottom of a full-screen page.
struct PageButtonStyle: ButtonStyle {
    @Environment(\.theme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(theme.label(.headline, weight: .bold)).multilineTextAlignment(.center)
            .padding(.horizontal, 10).padding(.vertical, 16).frame(maxWidth: .infinity)
            .foregroundStyle(theme.buttonText)
            .background(theme.buttonFill, in: RoundedRectangle(cornerRadius: 14))
            .opacity(isEnabled ? 1 : 0.5)
    }
}
