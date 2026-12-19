// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

struct AppearanceSettings: View {
    @Environment(OwnshipModel.self) private var model

    var body: some View {
        @Bindable var model = model
        Form {
            Section {
                Picker("Theme", selection: $model.appearanceMode) {
                    ForEach(AppearanceMode.allCases) { Text($0.label).tag($0) }
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("appearance.mode")
                switch model.appearanceMode {
                case .single:
                    NavigationLink(value: SettingsPage.theme) {
                        LabeledContent("Theme", value: model.themeID.theme.name)
                    }
                    .accessibilityIdentifier("appearance.theme")
                case .system:
                    NavigationLink(value: SettingsPage.dayTheme) {
                        LabeledContent("Day", value: model.dayThemeID.theme.name)
                    }
                    NavigationLink(value: SettingsPage.nightTheme) {
                        LabeledContent("Night", value: model.nightThemeID.theme.name)
                    }
                }
            } footer: {
                Text(
                    model.appearanceMode == .system
                        ? "Switches with the system's Light and Dark appearance, including Auto at sunset."
                        : "Stays the same whether the system is in Light or Dark.")
            }
            AppIconPickerSection()
        }
        .themedForm()
        .navigationTitle("Appearance")
    }
}
