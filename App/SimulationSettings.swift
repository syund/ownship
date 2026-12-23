// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import OwnshipCore
import SwiftUI

struct SimulationSettings: View {
    @Environment(OwnshipModel.self) private var model
    /// Starts as the display format but can be any format, so a position copied from a map,
    /// a SAR brief or Google Maps can be typed as it is.
    @State private var entryFormat: CoordinateFormat

    init(displayFormat: CoordinateFormat) {
        _entryFormat = State(initialValue: displayFormat)
    }

    var body: some View {
        @Bindable var model = model
        Form {
            Section {
                Toggle("Use Simulated Position", isOn: $model.simulating)
                if model.simulating {
                    Picker("Location", selection: $model.simulatedLocationSelection) {
                        ForEach(Airport.all) { Text(verbatim: "\($0.code) \($0.name)").tag($0.code) }
                        Text("Custom…").tag(OwnshipModel.customLocationID)
                    }
                    if model.simulatedLocationID == OwnshipModel.customLocationID {
                        Picker("Enter As", selection: $entryFormat) {
                            ForEach(CoordinateFormat.allCases) { Text($0.label).tag($0) }
                        }
                        if entryFormat.isCombined {
                            // A new field per format: it starts from the position written in that format.
                            CombinedPositionField(
                                format: entryFormat,
                                latitude: $model.customLatitude,
                                longitude: $model.customLongitude
                            )
                            .id(entryFormat)
                        } else {
                            CoordinateField(
                                label: "Latitude", axis: .latitude,
                                format: entryFormat, value: $model.customLatitude
                            )
                            .id(entryFormat)
                            CoordinateField(
                                label: "Longitude", axis: .longitude,
                                format: entryFormat, value: $model.customLongitude
                            )
                            .id(entryFormat)
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            LabeledContent("Elevation") {
                                HStack {
                                    TextField("0", value: $model.customAltitudeInLengthUnit, format: .number)
                                        .keyboardType(.numbersAndPunctuation).multilineTextAlignment(.trailing)
                                        .frame(maxWidth: 120)
                                        .accessibilityLabel("Elevation")
                                    Text(model.lengthUnit.label).foregroundStyle(.secondary)
                                }
                            }
                            Picker("Elevation Unit", selection: $model.lengthUnit) {
                                ForEach(LengthUnit.allCases) { Text($0.label).tag($0) }
                            }
                            .pickerStyle(.segmented)
                        }
                    }
                }
            } footer: {
                Text(
                    "Sends a fake, stationary position. Latitude is N/S and longitude is E/W; a minus sign also works. The elevation unit is the same one used to display altitude. Your EFB app shows the device name starting with \"SIM\", and the app and Live Activity show a warning."
                )
            }
        }
        .themedForm()
        .navigationTitle("Simulated Position")
    }
}
