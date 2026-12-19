// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Testing

@testable import Ownship

/// Device names are listed in the language chosen in the app, which can differ from the iPhone's.
@MainActor
struct DeviceListTests {
    private let scratch = ScratchDefaults()

    /// Spanish writes "e" for "and" before a word that starts with an "i" sound.
    @Test(arguments: [
        (AppLanguage.english, "iPad and iPhone"), (.german, "iPad und iPhone"), (.french, "iPad et iPhone"),
        (.spanish, "iPad e iPhone"),
    ])
    func namesAreListedInTheAppsLanguage(_ language: AppLanguage, _ expected: String) {
        let model = OwnshipModel(defaults: scratch.defaults)
        model.language = language
        #expect(model.listed(["iPad", "iPhone"]) == expected)
    }

    @Test func oneNameIsJustTheName() {
        #expect(OwnshipModel(defaults: scratch.defaults).listed(["iPad"]) == "iPad")
    }
}
