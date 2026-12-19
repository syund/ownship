// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

struct LocalNetworkPermissionPage: View {
    let onContinue: () -> Void

    var body: some View {
        InfoPage(
            id: "localNetworkPage", symbol: "network", title: "Local Network",
            points: [
                (
                    "magnifyingglass",
                    "Ownship looks for your EFB device on your Personal Hotspot or Wi-Fi network and sends your position to it. Your position stays on that network."
                ),
                (
                    "lock.shield",
                    "Nothing it finds is stored or sent anywhere else. Ownship makes no internet requests."
                ),
                (
                    "hand.tap",
                    "When you tap Continue, iOS asks whether Ownship may find and connect to devices on your local network. Choose \"Allow\". Without it, Ownship cannot reach your EFB device."
                ),
            ],
            action: ("Continue", onContinue))
    }
}
