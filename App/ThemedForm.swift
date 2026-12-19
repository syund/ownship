// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

struct ThemedForm: ViewModifier {
    @Environment(\.theme) private var theme

    func body(content: Content) -> some View {
        // The theme's own colors, so headers and footers on the backdrop stay readable: iOS's
        // secondary gray, and a faded copy of the text color, fall under 4.5:1 there.
        content.scrollContentBackground(.hidden).background { ThemeBackdrop(theme: theme) }
            .foregroundStyle(theme.text, theme.secondaryText)
    }
}

extension View {
    /// Lets the theme's backdrop show through a Form or List.
    func themedForm() -> some View { modifier(ThemedForm()) }
}
