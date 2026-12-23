// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// A Settings row that opens a page, with what is chosen there.
struct SettingsRow: View {
    let title: LocalizedStringKey
    let symbol: String
    var summary: String?
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.theme) private var theme

    var body: some View {
        // At the accessibility text sizes the value goes under the title, and the icon gives
        // its width to the words, so neither is cut short or broken mid-word.
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                if let summary { Text(summary).foregroundStyle(theme.secondaryText) }
            }
            .accessibilityElement(children: .combine)
        } else {
            LabeledContent {
                if let summary { Text(summary).lineLimit(1) }
            } label: {
                Label(title, systemImage: symbol)
            }
        }
    }
}
