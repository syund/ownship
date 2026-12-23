// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// How Ownship and an ADS-B receiver share the job, and the steps for when the receiver fails.
struct ADSBReceiverHelp: View {
    var body: some View {
        let device = UIDevice.current.model
        Form {
            Section {
                Text(
                    "While an ADS‑B receiver with GPS works, your EFB app gets its position from the ADS‑B receiver and you do not need Ownship."
                )
                Text(
                    "Use the ADS‑B receiver or Ownship, not both. Your EFB device can join only one Wi-Fi network at a time."
                )
            }
            Section("If the ADS-B Receiver Fails") {
                NumberedSteps(steps: [
                    "If this \(device) is on the ADS‑B receiver's Wi-Fi, leave that network. It cannot run its hotspot until it does.",
                    "Turn on Personal Hotspot on this \(device).",
                    "Join your EFB device to its Wi-Fi.",
                    "Tap START in Ownship.",
                ])
            }
        }
        .themedForm()
        .navigationTitle("Using an ADS-B Receiver")
        .navigationBarTitleDisplayMode(.inline)
    }
}
