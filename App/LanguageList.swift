// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// The app's languages, each by its own name. Choosing one goes back to Settings, which is then
/// in that language.
struct LanguageList: View {
    @Binding var selection: AppLanguage
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            Picker(String(localized: "Language", bundle: .appStrings), selection: $selection) {
                ForEach(AppLanguage.allCases) { language in
                    Text(language.label).tag(language)
                        .accessibilityIdentifier("language.\(language == .system ? "system" : language.rawValue)")
                }
            }
            .pickerStyle(.inline)
            .labelsHidden()
        }
        .themedForm()
        // A String, so the title follows a language change, as Settings' own title does.
        .navigationTitle(String(localized: "Language", bundle: .appStrings))
        .onChange(of: selection) { dismiss() }
    }
}
