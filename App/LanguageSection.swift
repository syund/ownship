// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// The app's language, which iOS keeps: iOS Settings has a language for each app, used for the
/// permission prompts too. `UIPrefersShowingLanguageSettings` in Info.plist makes iOS list it
/// even on an iPhone set up with one language.
struct LanguageSection: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        Section {
            LabeledContent {
                Text(verbatim: languageName)
            } label: {
                Label("Language", systemImage: "globe")
            }
            .accessibilityIdentifier("settings.language")
            Button("Change in iOS Settings", action: openSystemSettings)
                .accessibilityIdentifier("settings.changeLanguage")
        } footer: {
            Text("iOS restarts Ownship when you change the language, which stops sending.")
        }
    }

    /// In its own language, as iOS lists them.
    private var languageName: String {
        let locale = Locale.appText
        return locale.localizedString(forLanguageCode: Bundle.appLanguage)?.capitalized(with: locale)
            ?? Bundle.appLanguage
    }

    private func openSystemSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }
}
