// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

struct ThemeList: View {
    let title: LocalizedStringKey
    @Binding var selection: ThemeID
    @Environment(\.theme) private var current

    var body: some View {
        Form {
            ForEach(ThemeID.allCases) { id in
                let t = id.theme
                Button {
                    selection = id
                } label: {
                    HStack(spacing: 12) {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(LinearGradient(colors: t.backdrop, startPoint: .top, endPoint: .bottom))
                            .stroke(.secondary.opacity(0.4), lineWidth: 1)
                            .overlay(alignment: .bottomTrailing) {
                                Circle().fill(t.buttonFill).frame(width: 14, height: 14).padding(5)
                            }
                            .frame(width: 52, height: 40)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(t.name).font(current.label(.body, weight: .bold)).foregroundStyle(current.text)
                            Text(t.tagline).font(current.label(.footnote)).foregroundStyle(current.secondaryText)
                        }
                        Spacer()
                        if id == selection { Image(systemName: "checkmark").foregroundStyle(current.accent) }
                    }
                }
                .accessibilityAddTraits(id == selection ? .isSelected : [])
                .accessibilityIdentifier("theme.\(id.rawValue)")
            }
        }
        .themedForm()
        .navigationTitle(title)
    }
}
