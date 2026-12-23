// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// A theme's app icon and name, outlined when selected. The theme page and Settings → Appearance
/// both lay these out in a grid.
struct ThemeIconLabel: View {
    let id: ThemeID
    let isSelected: Bool
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize

    /// As many to a row as fit, or one to a row at the accessibility text sizes.
    static func columns(for typeSize: DynamicTypeSize) -> [GridItem] {
        typeSize.isAccessibilitySize
            ? [GridItem(.flexible(), alignment: .leading)]
            : [GridItem(.adaptive(minimum: 92), spacing: 12, alignment: .top)]
    }

    var body: some View {
        // At the accessibility text sizes the name goes beside the icon, one theme per row, so it
        // is never broken mid-word.
        if typeSize.isAccessibilitySize {
            HStack(spacing: 16) {
                icon
                name.multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            VStack(spacing: 8) {
                icon
                name.multilineTextAlignment(.center)
            }
        }
    }

    private var icon: some View {
        Image(decorative: id.iconPreviewAsset).resizable().frame(width: 72, height: 72)
            .clipShape(.rect(cornerRadius: 16))
            .padding(4)
            .overlay {
                RoundedRectangle(cornerRadius: 19).stroke(theme.accent, lineWidth: isSelected ? 3 : 0)
            }
    }

    private var name: some View {
        Text(id.theme.name)
            .font(theme.label(.footnote, weight: isSelected ? .bold : .regular))
            .foregroundStyle(theme.text)
    }
}
