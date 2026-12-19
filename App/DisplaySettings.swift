// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import OwnshipCore
import SwiftUI

struct DisplaySettings: View {
    @Environment(OwnshipModel.self) private var model

    var body: some View {
        @Bindable var model = model
        Form {
            Section {
                Picker("Speed", selection: $model.speedUnit) {
                    ForEach(SpeedUnit.allCases) { Text($0.label).tag($0) }
                }
                .accessibilityIdentifier("display.speed")
                Picker("Altitude and Accuracy", selection: $model.lengthUnit) {
                    ForEach(LengthUnit.allCases) { Text($0.label).tag($0) }
                }
                .accessibilityIdentifier("display.length")
                Picker("Position", selection: $model.coordinateFormat) {
                    ForEach(CoordinateFormat.allCases) { Text($0.label).tag($0) }
                }
                .accessibilityIdentifier("display.position")
            } footer: {
                Text("Position format is used on the main screen and when entering a custom simulated position.")
            }
        }
        .themedForm()
        .navigationTitle("Units and Position")
    }
}
