// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// What to try, in order, when the EFB app does not list Ownship. Opens from Settings and from
/// the main screen's `EnableInForeFlightCard`.
struct NotInForeFlightHelp: View {
    var body: some View {
        Form {
            Section {
                NumberedSteps(steps: [
                    "Check that your EFB device has joined this \(UIDevice.current.model)'s Personal Hotspot.",
                    "Turn on Send to All Devices in Settings → Connection.",
                    "If that does not help, choose Manual IP there and enter the EFB device's IP address.",
                ])
            } header: {
                // The title is too long for the navigation bar, which would cut it short.
                Text("Can't Find Ownship in ForeFlight?").accessibilityIdentifier("notInForeFlight")
            } footer: {
                Text("Ownship finds iPads and iPhones by itself. Any other EFB device needs step 2 or 3.")
            }
            Section {
                NavigationLink("Open Connection Settings", value: SettingsPage.connection)
                    .accessibilityIdentifier("notInForeFlight.connection")
            }
        }
        .themedForm()
        .navigationTitle("Help")
    }
}
