// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

extension View {
    /// Applies a theme's environment, tint and light/dark preference, adapted to Increase
    /// Contrast and Reduce Transparency.
    func themed(_ theme: Theme) -> some View { modifier(Themed(theme: theme)) }
}

private struct Themed: ViewModifier {
    let theme: Theme
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    func body(content: Content) -> some View {
        let theme = theme.adapted(increasedContrast: contrast == .increased, reduceTransparency: reduceTransparency)
        content
            .environment(\.theme, theme)
            .tint(theme.accent)
            .preferredColorScheme(theme.scheme)
    }
}
