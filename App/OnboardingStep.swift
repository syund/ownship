// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

/// First-launch pages, in order. Each permission gets its own page that explains it just
/// before iOS asks, because iOS shows a second prompt on top of the first if both are
/// requested together. Location comes last, so its page sits next to START, where iOS asks
/// for Always. The theme is offered later (`ThemeOffer`).
enum OnboardingStep: Equatable {
    case safety, guide, localNetwork, location

    static let askedLocalNetworkKey = "askedLocalNetwork.v1"
    static let askedLocationKey = "askedLocation.v1"
}
