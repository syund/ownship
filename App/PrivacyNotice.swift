// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// Reachable from Settings only; the permission pages say the same at the moment it matters.
struct PrivacyNotice: View {
    var body: some View {
        InfoPage(
            id: "privacyNotice", symbol: "lock.shield", title: "How Your Data Is Used",
            points: [
                (
                    "person.crop.circle.badge.xmark",
                    "Ownship collects no data. It has no accounts, analytics, advertising or tracking, and its developer receives nothing from the app."
                ),
                (
                    "location",
                    "Your position goes only to devices on your local network, so that your EFB app can use it. It is never sent over the internet, and Ownship keeps no record of it."
                ),
                (
                    "network",
                    "Ownship looks for devices on the local network to send them your position, and listens for other devices already sending position. It does not store or send what it finds."
                ),
                ("gearshape", "Your settings, such as units and theme, stay on this \(UIDevice.current.model)."),
                (
                    "heart",
                    "Tips are optional in-app purchases handled by Apple. The developer receives no payment details and nothing that identifies you."
                ),
            ])
    }
}
