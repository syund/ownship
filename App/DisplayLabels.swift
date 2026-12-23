// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import OwnshipCore

// Display text for OwnshipCore types. It lives in the app so that every translated string is
// in the app's string catalog; the package holds no user-facing text.

extension CoordinateFormat {
    var label: String {
        switch self {
        case .decimalDegrees: String(localized: "Decimal Degrees", bundle: .appStrings)
        case .degreesDecimalMinutes: String(localized: "Degrees, Decimal Minutes", bundle: .appStrings)
        case .degreesMinutesSeconds: String(localized: "Degrees, Minutes, Seconds", bundle: .appStrings)
        case .utm: "UTM"
        case .mgrs: "MGRS / USNG"
        case .plusCode: String(localized: "Plus Code (Google Maps)", bundle: .appStrings)
        }
    }

    /// Row label on the main screen for the combined formats.
    var shortLabel: String {
        switch self {
        case .utm: "UTM"
        case .mgrs: "MGRS"
        case .plusCode: String(localized: "Plus Code", bundle: .appStrings)
        default: String(localized: "Position", bundle: .appStrings)
        }
    }
}

extension ForeignSource {
    var displayName: String { name ?? String(localized: "Unknown source", bundle: .appStrings) }
}

extension DestinationMode {
    var label: String {
        self == .auto
            ? String(localized: "Auto", bundle: .appStrings) : String(localized: "Manual IP", bundle: .appStrings)
    }
}

extension OwnshipModel {
    /// The Location access iOS gives the app, in the words iOS Settings uses.
    var locationAccess: String {
        if locationDenied { return String(localized: "Off", bundle: .appStrings) }
        if authorization == .notDetermined { return String(localized: "Not Asked Yet", bundle: .appStrings) }
        if preciseLocationOff { return String(localized: "Precise Off", bundle: .appStrings) }
        return authorization == .authorizedAlways
            ? String(localized: "Always", bundle: .appStrings)
            : String(localized: "While Using", bundle: .appStrings)
    }
}
