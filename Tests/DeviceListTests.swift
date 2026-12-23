// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation
import Testing

@testable import Ownship

/// Device names are listed in the app's language, which can differ from the iPhone's.
@MainActor
struct DeviceListTests {
    private let scratch = ScratchDefaults()

    /// Spanish writes "e" for "and" before a word that starts with an "i" sound.
    @Test(arguments: [
        ("en", "iPad and iPhone"), ("de", "iPad und iPhone"), ("fr", "iPad et iPhone"), ("es", "iPad e iPhone"),
    ])
    func namesAreListedInTheAppsLanguage(_ language: String, _ expected: String) {
        let model = OwnshipModel(defaults: scratch.defaults)
        #expect(model.listed(["iPad", "iPhone"], in: Locale(identifier: language)) == expected)
    }

    @Test func oneNameIsJustTheName() {
        #expect(OwnshipModel(defaults: scratch.defaults).listed(["iPad"]) == "iPad")
    }
}
