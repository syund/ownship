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

    private var selected: Bool { model.appearanceMode == .single && model.themeID == id }

    var body: some View {
        Button(action: choose) {
            ThemeIconLabel(id: id, isSelected: selected)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityIdentifier("theme.\(id.rawValue)")
    }

    private func choose() {
        model.appearanceMode = .single
        model.themeID = id
    }
}
