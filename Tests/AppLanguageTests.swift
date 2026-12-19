// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation
import Testing

@testable import Ownship

/// iOS reads `AppleLanguages` at launch for the text it shows on the app's behalf.
@MainActor
struct AppLanguageTests {
    private let scratch = ScratchDefaults()

    @Test(arguments: AppLanguage.allCases.filter { $0 != .system })
    func aChosenLanguageIsWhatIOSReads(_ language: AppLanguage) {
        language.applyToSystem(in: scratch.defaults)
        #expect(scratch.stored("AppleLanguages") as? [String] == [language.rawValue])
    }

    @Test func theSystemLanguageClearsTheChoice() {
        AppLanguage.german.applyToSystem(in: scratch.defaults)
        AppLanguage.system.applyToSystem(in: scratch.defaults)
        #expect(scratch.stored("AppleLanguages") == nil)
    }
}
