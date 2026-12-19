// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// Offers the themes as their app icons. Choosing one sets a single theme, and closing the
/// page sets the matching app icon; following the system's light and dark appearance is left
/// to Settings.
struct ThemeChoicePage: View {
    /// Runs when the page closes, by Done or by a swipe.
    let onClose: () -> Void
    @Environment(OwnshipModel.self) private var model
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Choose a Theme")
                        .font(theme.label(.largeTitle, weight: .bold)).foregroundStyle(theme.text)
                        .accessibilityIdentifier("themeChoice")
                    LazyVGrid(columns: columns, spacing: 20) {
                        ForEach(ThemeID.allCases) { id in
                            ThemeChoiceButton(id: id)
                        }
                    }
                    Text(model.themeID.theme.tagline)
                        .font(theme.label(.body)).foregroundStyle(theme.text)
                    Text(
                        "You can change the theme and the app icon later in Settings → Appearance, where the theme can also follow the system's light and dark appearance."
                    )
                    .font(theme.label(.footnote)).foregroundStyle(theme.secondaryText)
                }
                .padding(.horizontal, 24).padding(.top, 24)
            }
            Button("Done", action: close)
                .buttonStyle(PageButtonStyle())
                .padding(.horizontal, 24)
                .accessibilityIdentifier("themeChoice.button")
        }
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background { ThemeBackdrop(theme: theme) }
        .onDisappear(perform: setIconAndClose)
    }

    /// As many themes to a row as fit, or one to a row at the accessibility text sizes.
    private var columns: [GridItem] {
        typeSize.isAccessibilitySize
            ? [GridItem(.flexible(), alignment: .leading)]
            : [GridItem(.adaptive(minimum: 92), spacing: 12, alignment: .top)]
    }

    private func close() { dismiss() }

    /// The icon is set once, as the page closes, because iOS shows an alert every time it changes.
    /// The page is gone by then, so a refusal is logged; Settings → Appearance shows the icon
    /// that is actually set and can try again.
    private func setIconAndClose() {
        let choice = model.themeID
        if choice != .currentIcon, UIApplication.shared.supportsAlternateIcons {
            Task {
                do {
                    try await UIApplication.shared.setAlternateIconName(choice.alternateIconName)
                } catch {
                    NSLog("Ownship could not set the app icon: %@", error.localizedDescription)
                }
            }
        }
        onClose()
    }
}
