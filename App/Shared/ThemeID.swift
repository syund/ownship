// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

/// Shared by the app and the Live Activity so both wear the same theme.
enum ThemeID: String, CaseIterable, Identifiable, Codable {
    case blackbird, flightCenter, goldenHour, aluminum, sectional

    var id: String { rawValue }

    var theme: Theme {
        switch self {
        case .blackbird: .blackbird
        case .flightCenter: .flightCenter
        case .goldenHour: .goldenHour
        case .aluminum: .aluminum
        case .sectional: .sectional
        }
    }
}
