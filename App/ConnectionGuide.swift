// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// How to connect, and what to do when it does not work. In Settings.
struct ConnectionGuide: View {
    @Environment(OwnshipModel.self) private var model

    var body: some View {
        let device = UIDevice.current.model
        Form {
            Section {
                NumberedSteps(steps: [
                    "Turn on Personal Hotspot on this \(device).",
                    "Join your EFB device to its Wi-Fi.",
                    "Tap START in Ownship.",
                    "The first time, open More → Devices in ForeFlight, tap \"\(model.sentDeviceName)\" and switch it to enabled.",
                ])
            } header: {
                Text("Connect Your EFB Device").accessibilityIdentifier("connectionGuide")
            } footer: {
                Text("Nothing needs to be installed on the EFB device.")
            }
            Section("Help") {
                NavigationLink("Can't Find Ownship in ForeFlight?", value: SettingsPage.notInForeFlight)
                    .accessibilityIdentifier("guide.notInForeFlight")
                NavigationLink("Test Indoors With a Simulated Position", value: SettingsPage.simulation)
                    .accessibilityIdentifier("guide.simulation")
                NavigationLink("Using an ADS-B Receiver", value: SettingsPage.adsbReceiver)
                    .accessibilityIdentifier("guide.adsbReceiver")
            }
            Section("Wi-Fi and Cellular Data") {
                Text(
                    "Ownship sends this \(device)'s position over Wi-Fi, not Bluetooth, so it will not appear in Bluetooth settings on your EFB device."
                )
                Text(
                    "Hotel, corporate and other shared Wi-Fi may block traffic between devices. Your hotspot avoids that."
                )
                Text(
                    "Ownship uses no cellular data, but devices on your hotspot can, such as for chart downloads. Data charges and plan limits are your responsibility."
                )
            }
        }
        .themedForm()
        .navigationTitle("How Ownship Works")
    }
}
