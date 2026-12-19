// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

struct LocationPermissionPage: View {
    let onContinue: () -> Void

    var body: some View {
        let device = UIDevice.current.model
        InfoPage(
            id: "locationPage", symbol: "location.fill", title: "Location",
            points: [
                (
                    "antenna.radiowaves.left.and.right",
                    "Ownship reads this \(device)'s GNSS position to send it to your EFB app once per second."
                ),
                (
                    "lock.shield",
                    "Your position goes only to devices on your local network. It is never sent over the internet, and Ownship keeps no record of it."
                ),
                (
                    "hand.tap",
                    "When you tap Continue, iOS asks whether Ownship may use your location. Choose \"Allow While Using App\"."
                ),
                (
                    "scope",
                    "On that same prompt, leave \"Precise\" on, above the map. With it off, iOS gives only an approximate location that can be miles from where you are. For safety, Ownship never sends a location with Precise Location disabled."
                ),
                (
                    "lock",
                    "The first time you tap START, iOS asks whether Ownship may also use your location when you are not using the app. Choose \"Change to Always Allow\", so sending continues while the screen is locked."
                ),
            ],
            action: ("Continue", onContinue))
    }
}
