// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import OwnshipCore
import SwiftUI

struct ConnectionSettings: View {
    @Environment(OwnshipModel.self) private var model
    @Environment(\.theme) private var theme
    /// An address an iPhone's Personal Hotspot gives out.
    private static let exampleAddress = "172.20.10.2"

    var body: some View {
        @Bindable var model = model
        Form {
            Section("Destination") {
                Picker("Mode", selection: $model.mode) {
                    ForEach(DestinationMode.allCases) {
                        Text($0.label).tag($0).accessibilityIdentifier("connection.mode.\($0.rawValue)")
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("connection.mode")
                if model.mode == .auto {
                    Text(
                        "Finds iPads and iPhones on your hotspot or Wi-Fi by itself, and sends your position to each one."
                    ).font(.footnote)
                    Toggle("Send to All Devices", isOn: $model.multicast)
                    Text(
                        "Turn this on if your EFB app does not list Ownship, or if your EFB device is not an iPad or iPhone. Ownship then also sends to every device on your hotspot or Wi-Fi, found or not."
                    )
                    .font(.footnote)
                }
                if model.mode == .manual {
                    TextField(Self.exampleAddress, text: $model.unicastIP)
                        .keyboardType(.numbersAndPunctuation)
                        .autocorrectionDisabled()
                        .accessibilityLabel("IP Address")
                        .accessibilityIdentifier("connection.addresses")
                    if !model.unicastIP.isEmpty, Destinations.typedHosts(in: model.unicastIP) == nil {
                        Text("Not a valid IP address. Example: \(Self.exampleAddress)")
                            .font(.footnote).foregroundStyle(theme.danger)
                    }
                    Text(
                        "Sends only to the address you enter, or to several separated by commas. Use this when Auto cannot reach your EFB device. The address is shown in that device's Wi-Fi settings, under the network it has joined."
                    ).font(.footnote)
                }
            }
            Section {
                TextField("Name", text: $model.deviceName).autocorrectionDisabled()
            } header: {
                Text("Device Name Shown in Your EFB App")
            } footer: {
                Text(
                    "In ForeFlight, it is listed under More → Devices. The first time, tap it and switch it to enabled; ForeFlight does not use it until you do. \"SIM\" is added in front while a simulated position is on."
                )
            }
            Section {
                NavigationLink("How Ownship Works", value: SettingsPage.guide)
            } footer: {
                Text(
                    "Tested with ForeFlight Mobile. Other EFB apps that accept X-Plane (XGPS) position data on UDP port 49002 may work but are untested."
                )
            }
        }
        .themedForm()
        .navigationTitle("Connection")
    }
}
