// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

/// The theme is offered once, on the main screen, after the first packets go out: setup comes
/// first, and a theme is easier to choose once the app has shown what it does. Only someone
/// who went through onboarding gets the offer.
enum ThemeOffer: String {
    case waitingForFirstSend, showing, closed

    static let key = "themeOffer.v1"
}
