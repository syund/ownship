// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// One preflight item. It is a button only when there is something to fix: iOS dims a
/// disabled one until its text is nearly invisible.
struct PreflightCheck: View {
    let title: LocalizedStringKey
    let ok: Bool
    let detail: String
    let fix: (() -> Void)?
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if let fix, !ok {
            Button(action: fix) { row }
        } else {
            row.accessibilityElement(children: .combine)
        }
    }

    private var row: some View {
        HStack {
            Image(systemName: ok ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .foregroundStyle(ok ? theme.ok : theme.warning)
                .accessibilityHidden(true)
            // At the accessibility text sizes the result goes under the check's name.
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).foregroundStyle(theme.text)
                    Text(detail).foregroundStyle(ok ? theme.secondaryText : theme.text)
                }
                Spacer(minLength: 0)
            } else {
                Text(title).foregroundStyle(theme.text)
                Spacer()
                Text(detail).foregroundStyle(ok ? theme.secondaryText : theme.text).lineLimit(1)
            }
            if fix != nil && !ok {
                Image(systemName: "chevron.right").font(.footnote).foregroundStyle(theme.secondaryText)
                    .accessibilityHidden(true)
            }
        }
    }
}
