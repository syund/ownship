// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

/// What the main screen shows someone new once their position first reaches an EFB device: how to
/// enable Ownship there, then the themes. A theme is easier to choose once the app has shown what
/// it does. Only someone who went through onboarding gets either.
enum FirstSendStep: String {
    case waitingForFirstSend, enableInForeFlight
    case offerTheme = "showing"
    case closed

    static let key = "themeOffer.v1"

    /// Whether `EnableInForeFlightCard` is on screen. Not while another device's position holds this
    /// one back, since that message comes first.
    func showsEnableCard(_ model: OwnshipModel) -> Bool {
        self == .enableInForeFlight && model.running && model.hasSent && model.otherSender == nil
    }
}
