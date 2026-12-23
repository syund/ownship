// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

struct BackgroundSettings: View {
    @Environment(OwnshipModel.self) private var model

    var body: some View {
        @Bindable var model = model
        Form {
            Section {
                Toggle("Live Activity (Dynamic Island, Lock Screen)", isOn: $model.liveActivityEnabled)
                Toggle("Alert When Sending Stops", isOn: $model.stoppedAlertEnabled)
                    .disabled(!model.liveActivityEnabled)
                    .accessibilityIdentifier("background.stoppedAlert")
            } footer: {
                VStack(alignment: .leading, spacing: 8) {
                    if !model.liveActivityEnabled { Text("The alert needs the Live Activity.") }
                    Text(
                        "Ownship keeps sending while you use other apps or lock this \(UIDevice.current.model). If iOS closes Ownship, open it and tap START again."
                    )
                }
            }
        }
        .themedForm()
        .navigationTitle("Alerts and Lock Screen")
    }
}
