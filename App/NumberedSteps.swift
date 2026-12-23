// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// Things to do in order, each beside its number. VoiceOver reads a number with its step.
struct NumberedSteps: View {
    let steps: [LocalizedStringKey]
    var font: Font.TextStyle = .body
    @Environment(\.theme) private var theme

    var body: some View {
        ForEach(steps.indices, id: \.self) { index in
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text((index + 1).formatted())
                    .font(theme.number(font, weight: .bold)).foregroundStyle(theme.buttonText)
                    .padding(.horizontal, 9).padding(.vertical, 3)
                    .background(theme.buttonFill, in: .capsule)
                Text(steps[index]).font(theme.label(font)).foregroundStyle(theme.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
        }
    }
}
