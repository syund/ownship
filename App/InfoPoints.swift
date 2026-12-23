// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// The points of an `InfoPage`, each beside its symbol.
struct InfoPoints: View {
    /// SF Symbol name and text.
    let points: [(String, LocalizedStringKey)]
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // The largest text needs the whole width, or long words break.
        let largeText = typeSize.isAccessibilitySize
        let layout =
            largeText
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 14))
        ForEach(points.indices, id: \.self) { index in
            let (symbol, text) = points[index]
            layout {
                Image(systemName: symbol).font(.title3).foregroundStyle(theme.accent).frame(width: largeText ? nil : 28)
                    .accessibilityHidden(true)
                Text(text).font(theme.label(.body)).foregroundStyle(theme.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
