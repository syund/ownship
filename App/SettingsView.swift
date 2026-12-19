// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import OwnshipCore
import SwiftUI

/// Ordered by when a pilot needs it: first "is everything ready", then the things set once
/// on the ground, then testing tools last. Nothing here is needed in flight.
struct SettingsView: View {
    @Binding var path: [SettingsPage]
    @Environment(OwnshipModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    @State private var notice: AboutNotice?
    @State private var tips = TipStore()

    var body: some View {
        @Bindable var model = model
        NavigationStack(path: $path) {
            List {
                PreflightSection()
                Section {
                    NavigationLink(value: SettingsPage.connection) {
                        SettingsRow(
                            title: "Connection", symbol: "antenna.radiowaves.left.and.right", summary: model.mode.label)
                    }
                    .accessibilityIdentifier("settings.connection")
                    NavigationLink(value: SettingsPage.display) {
                        SettingsRow(
                            title: "Units and Position", symbol: "ruler",
                            summary: "\(model.speedUnit.label) · \(model.lengthUnit.label)")
                    }
                    .accessibilityIdentifier("settings.display")
                    NavigationLink(value: SettingsPage.appearance) {
                        SettingsRow(title: "Appearance", symbol: "paintpalette", summary: appearanceSummary)
                    }
                    .accessibilityIdentifier("settings.appearance")
                    NavigationLink(value: SettingsPage.language) {
                        SettingsRow(title: "Language", symbol: "globe", summary: model.language.label)
                    }
                    .accessibilityIdentifier("settings.language")
                    NavigationLink(value: SettingsPage.background) {
                        SettingsRow(
                            title: "Background and Status", symbol: "lock.iphone",
                            summary: model.locationIsAlways
                                ? String(localized: "Always", bundle: .appStrings)
                                : String(localized: "While Using", bundle: .appStrings))
                    }
                    .accessibilityIdentifier("settings.background")
                }
                Section {
                    NavigationLink(value: SettingsPage.simulation) {
                        SettingsRow(
                            title: "Simulated Position", symbol: "exclamationmark.triangle",
                            summary: model.simulating
                                ? String(localized: "ON · \(model.simulatedLocationName)", bundle: .appStrings)
                                : String(localized: "Off", bundle: .appStrings))
                    }
                    .accessibilityIdentifier("settings.simulation")
                } footer: {
                    Text("For checking the link to your EFB app on the ground. Never use during flight.")
                }
                Section {
                    Label("Supplemental use only. Not for navigation.", systemImage: "exclamationmark.triangle.fill")
                        .font(.callout.bold()).foregroundStyle(theme.text)
                    Button("Read the Safety Notice", action: showSafetyNotice)
                        .accessibilityIdentifier("settings.safetyNotice")
                    Button("How Ownship Works", action: showConnectionGuide)
                        .accessibilityIdentifier("settings.connectionGuide")
                    Button("How Your Data Is Used", action: showPrivacyNotice)
                        .accessibilityIdentifier("settings.privacyNotice")
                    if !tips.products.isEmpty { TipJarRows(store: tips) }
                } header: {
                    Text("About")
                }
            }
            .themedForm()
            .navigationDestination(for: SettingsPage.self) { page in
                switch page {
                case .connection: ConnectionSettings()
                case .display: DisplaySettings()
                case .appearance: AppearanceSettings()
                case .language: LanguageList(selection: $model.language)
                case .background: BackgroundSettings()
                case .simulation: SimulationSettings(displayFormat: model.coordinateFormat)
                case .theme: ThemeList(title: "Theme", selection: $model.themeID)
                case .dayTheme: ThemeList(title: "Day Theme", selection: $model.dayThemeID)
                case .nightTheme: ThemeList(title: "Night Theme", selection: $model.nightThemeID)
                }
            }
            .sheet(item: $notice) { notice in
                switch notice {
                case .safety: SafetyNotice(onAcknowledge: nil).themed(theme)
                case .guide: ConnectionGuide(onContinue: nil).themed(theme)
                case .privacy: PrivacyNotice().themed(theme)
                }
            }
            .task { await tips.load() }
            // A String, not a LocalizedStringKey: the key stays the same when the language changes
            // in Settings, so the navigation bar would keep the old language until Settings reopens.
            .navigationTitle(String(localized: "Settings", bundle: .appStrings))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", action: close).accessibilityIdentifier("settings.done")
                }
            }
        }
    }

    private var appearanceSummary: String {
        model.appearanceMode == .single
            ? model.themeID.theme.name
            : "\(model.dayThemeID.theme.name) / \(model.nightThemeID.theme.name)"
    }

    private func close() { dismiss() }
    private func showSafetyNotice() { notice = .safety }
    private func showConnectionGuide() { notice = .guide }
    private func showPrivacyNotice() { notice = .privacy }
}
