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
            id: "locationPage", symbol: "location.fill", title: "Your Position", action: ("Continue", onContinue)
        ) {
            InfoPoints(points: [
                (
                    "antenna.radiowaves.left.and.right",
                    "Ownship sends this \(device)'s GPS position to your EFB app once per second."
                ),
                (
                    "lock.shield",
                    "It goes only to devices on your local network, and Ownship keeps no record of it."
                ),
            ])
            PageNote(title: "When iOS asks for your location") {
                NumberedSteps(steps: [
                    "Choose Allow While Using App. With Allow Once, iOS asks again next time.",
                    "Keep Precise Location on for Ownship in iOS Settings. Ownship never sends an approximate location.",
                ])
            }
        }
    }
}
