// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// Shown once during onboarding, and from Settings.
struct ConnectionGuide: View {
    static let seenKey = "seenConnectionGuide.v1"

    /// Nil when reviewing from Settings: the guide then just closes.
    let onContinue: (() -> Void)?

    var body: some View {
        // The app also runs on a cellular iPad, which has GNSS and a Personal Hotspot.
        let device = UIDevice.current.model
        InfoPage(
            id: "connectionGuide", title: "How Ownship Works",
            points: [
                (
                    "wifi",
                    "Ownship sends this \(device)'s position over Wi-Fi, not Bluetooth, so it will not appear in Bluetooth settings on your EFB device."
                ),
                (
                    "personalhotspot",
                    "Turn on Personal Hotspot on this \(device) and join your EFB device to it. Hotel, corporate and other shared Wi-Fi may block traffic between devices; your hotspot avoids that."
                ),
                ("checkmark.circle", "Nothing needs to be installed on the EFB device."),
                (
                    "location.circle",
                    "ForeFlight does not use this \(device) until you enable it. After you tap START, open More → Devices in ForeFlight. The name you set in Ownship under Settings → Connection shows \"Not Enabled\" with an X the first time. Tap it and switch it to enabled."
                ),
                (
                    "ipad.landscape",
                    "Ownship finds iPads and iPhones by itself. If your EFB app does not list Ownship, or your EFB device is not an iPad or iPhone, turn on Send to All Devices in Settings → Connection. If that does not help, enter the device's IP address there under Manual."
                ),
                (
                    "antenna.radiowaves.left.and.right",
                    "Have a Sentry, Stratux or other ADS-B receiver with GPS? While it works, your EFB app gets its position from the receiver and you do not need Ownship. Ownship is your backup: if the receiver fails, its Wi-Fi goes with it, so turn on Personal Hotspot on this \(device), join your EFB device to it, and tap START. If this \(device) is on the receiver's Wi-Fi, it cannot run its hotspot until it leaves that network."
                ),
                (
                    "dollarsign.circle",
                    "Ownship uses no cellular data, but devices on your hotspot can, such as for chart downloads. Data charges and plan limits are your responsibility."
                ),
            ],
            action: onContinue.map { ("Continue", $0) })
    }
}
