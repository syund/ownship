// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import UIKit

/// One alternate icon per theme. Golden Hour is the primary icon, so it has no alternate name.
extension ThemeID {
    var alternateIconName: String? {
        switch self {
        case .goldenHour: nil
        case .blackbird: "AppIcon-Blackbird"
        case .flightCenter: "AppIcon-FlightCenter"
        case .aluminum: "AppIcon-Aluminum"
        case .sectional: "AppIcon-Sectional"
        }
    }

    var iconPreviewAsset: String { "IconPreview-\(rawValue)" }

    /// The theme whose icon is on the Home Screen.
    static var currentIcon: ThemeID {
        allCases.first { $0.alternateIconName == UIApplication.shared.alternateIconName } ?? .goldenHour
    }
}
