// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// One label and value of the flight data. `id` names the value for the UI tests.
struct FixRow: View {
    let id: String
    let label: String
    let value: String
    /// The value is from a position too old to send.
    var isStale = false
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // A label above its value leaves the value the whole width.
        let layout =
            typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout())
        layout {
            Text(label).font(theme.label(.callout)).foregroundStyle(theme.secondaryText)
                .lineLimit(typeSize.isAccessibilitySize ? nil : 1).minimumScaleFactor(0.6)
            if !typeSize.isAccessibilitySize { Spacer() }
            Text(value).font(theme.number(.title)).foregroundStyle(isStale ? theme.staleText : theme.text)
                .lineLimit(1).minimumScaleFactor(0.5)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // One stop for VoiceOver: "Groundspeed, 97 kt".
        .accessibilityElement(children: .combine)
        .accessibilityLabel(label)
        .accessibilityValue(isStale && value != "—" ? String(localized: "\(value), stale", bundle: .appStrings) : value)
        .accessibilityIdentifier(id)
    }
}
