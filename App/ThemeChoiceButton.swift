// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// One theme on the theme page, shown as its app icon. Choosing it sets a single theme.
struct ThemeChoiceButton: View {
    let id: ThemeID
    @Environment(OwnshipModel.self) private var model
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize

    private var selected: Bool { model.appearanceMode == .single && model.themeID == id }

    var body: some View {
        Button(action: choose) {
            // At the accessibility text sizes the name goes beside the icon, one theme per row,
            // so it is never broken mid-word.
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
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityIdentifier("theme.\(id.rawValue)")
    }

    private var icon: some View {
        Image(decorative: id.iconPreviewAsset).resizable().frame(width: 72, height: 72)
            .clipShape(.rect(cornerRadius: 16))
            .padding(4)
            .overlay {
                RoundedRectangle(cornerRadius: 19).stroke(theme.accent, lineWidth: selected ? 3 : 0)
            }
    }

    private var name: some View {
        Text(id.theme.name)
            .font(theme.label(.footnote, weight: selected ? .bold : .regular))
            .foregroundStyle(theme.text)
    }

    private func choose() {
        model.appearanceMode = .single
        model.themeID = id
    }
}
