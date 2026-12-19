// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

enum AppearanceMode: String, CaseIterable, Identifiable {
    case system
    case single

    var id: String { rawValue }
    var label: String {
        self == .system
            ? String(localized: "Follow System", bundle: .appStrings)
            : String(localized: "One Theme", bundle: .appStrings)
    }
}
