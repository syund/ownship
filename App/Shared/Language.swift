// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

/// The language chosen in Settings → Language, as a language code. Empty follows the system.
enum LanguageSetting {
    static let key = "appLanguage"
}

extension Bundle {
    /// Where `String(localized:)` looks up text for a language code: that language's table, or
    /// the main bundle, which follows the system. SwiftUI text follows `\.locale` instead, so
    /// both are set from the same choice and the language changes without a relaunch.
    static func strings(_ code: String?) -> Bundle {
        guard let code, !code.isEmpty,
            let path = main.path(forResource: code, ofType: "lproj"),
            let bundle = Bundle(path: path)
        else { return main }
        return bundle
    }

    /// The language chosen in the app. The widget extension has its own defaults, where this is
    /// never set, so it reads the language from the Live Activity state instead.
    static var appStrings: Bundle { strings(UserDefaults.standard.string(forKey: LanguageSetting.key)) }
}

extension Locale {
    /// The locale SwiftUI uses for a language code; empty follows the system.
    static func app(_ code: String?) -> Locale {
        guard let code, !code.isEmpty else { return .autoupdatingCurrent }
        return Locale(identifier: code)
    }
}
