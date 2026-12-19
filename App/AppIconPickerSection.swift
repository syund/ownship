// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

struct AppIconPickerSection: View {
    @State private var selected = ThemeID.currentIcon
    @State private var failure: String?
    /// iOS shows an alert for each change, so a second tap waits for the first to finish.
    @State private var changing = false
    @Environment(\.theme) private var theme

    var body: some View {
        Section {
            ScrollView(.horizontal) {
                HStack(alignment: .top, spacing: 14) {
                    ForEach(ThemeID.allCases) { choice in
                        Button {
                            pick(choice)
                        } label: {
                            VStack(spacing: 6) {
                                Image(decorative: choice.iconPreviewAsset).resizable().frame(width: 64, height: 64)
                                    .clipShape(.rect(cornerRadius: 14))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(.tint, lineWidth: choice == selected ? 3 : 0)
                                    }
                                Text(choice.theme.name).font(.footnote).lineLimit(2).multilineTextAlignment(.center)
                            }
                            .frame(width: 76, alignment: .top)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(choice == selected ? .isSelected : [])
                    }
                }
                .padding(.vertical, 4)
                .disabled(changing)
            }
            .scrollIndicators(.hidden)
            if let failure { Text(failure).font(.footnote).foregroundStyle(theme.danger) }
        } header: {
            Text("App Icon")
        } footer: {
            Text("iOS shows a confirmation each time the icon changes, so it is chosen separately from the theme.")
        }
    }

    private func pick(_ choice: ThemeID) {
        guard choice != selected else { return }
        Task { await choose(choice) }
    }

    private func choose(_ choice: ThemeID) async {
        // A second tap can start its task before the first one's disables the icons. Tasks run
        // on the main actor one at a time up to their first `await`, so the second one sees this.
        guard !changing, choice != selected else { return }
        changing = true
        defer { changing = false }
        guard UIApplication.shared.supportsAlternateIcons else {
            failure = String(localized: "This device does not support alternate icons.", bundle: .appStrings)
            return
        }
        do {
            try await UIApplication.shared.setAlternateIconName(choice.alternateIconName)
            failure = nil
            selected = choice
        } catch {
            failure = error.localizedDescription
        }
    }
}
