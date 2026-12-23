// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

extension Bundle {
    /// The app's text, in the language iOS runs the app in: the one chosen for it in iOS Settings,
    /// or the iPhone's.
    static var appStrings: Bundle { main }

    /// The language the app is shown in, as a language code. It is one the app is translated
    /// into, even when the iPhone's language isn't.
    static var appLanguage: String { main.preferredLocalizations.first ?? "en" }

    /// Where `String(localized:)` looks up text for a language code. The Live Activity runs in
    /// the widget extension, so it takes the app's language from its state.
    static func strings(_ code: String?) -> Bundle {
        guard let code, let path = main.path(forResource: code, ofType: "lproj"), let bundle = Bundle(path: path)
        else { return main }
        return bundle
    }
}

extension Locale {
    /// The locale for a language code; nil follows the system.
    static func app(_ code: String?) -> Locale { code.map(Locale.init(identifier:)) ?? .autoupdatingCurrent }

    /// The app's language, to put a list or a duration into the app's sentences. `current` is no
    /// use there: on an iPhone in a language the app lacks, it isn't the language of the sentence.
    static var appText: Locale { Locale(identifier: Bundle.appLanguage) }
}
