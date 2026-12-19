// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

struct BackgroundSettings: View {
    @Environment(OwnshipModel.self) private var model
    @Environment(\.openURL) private var openURL

    var body: some View {
        @Bindable var model = model
        Form {
            Section("Background") {
                Text(
                    model.locationIsAlways
                        ? "Location is set to Always. Sending continues in the background."
                        : "Set Location to Always in iOS Settings so \"Allow Once\" cannot expire during a flight."
                )
                .font(.footnote)
                Button("Open iOS Settings", action: openSystemSettings)
            }
            Section("Status Display") {
                Toggle("Live Activity (Dynamic Island, Lock Screen)", isOn: $model.liveActivityEnabled)
            }
        }
        .themedForm()
        .navigationTitle("Background and Status")
    }

    private func openSystemSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }
}
