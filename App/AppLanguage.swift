// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

/// The languages the app is translated into. `system` follows the iPhone's language.
enum AppLanguage: String, CaseIterable, Identifiable {
    case system = ""
    case english = "en"
    case spanish = "es"
    case german = "de"
    case french = "fr"

    var id: String { rawValue }
    /// Each language by its own name, as iOS lists them.
    var label: String {
        if self == .system { return String(localized: "System Language", bundle: .appStrings) }
        let locale = Locale(identifier: rawValue)
        return locale.localizedString(forLanguageCode: rawValue)?.capitalized(with: locale) ?? rawValue
    }

    /// iOS reads `AppleLanguages` at launch for what it shows on the app's behalf, such as the
    /// permission prompts. It is the same setting as iOS Settings → Ownship → Language.
    func applyToSystem(in defaults: UserDefaults) {
        if self == .system {
            defaults.removeObject(forKey: "AppleLanguages")
        } else {
            defaults.set([rawValue], forKey: "AppleLanguages")
        }
    }
}
