// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import OwnshipCore
import SwiftUI

/// One entry for the formats that encode latitude and longitude together (UTM, MGRS, Plus
/// Code). Short Plus Codes are resolved against the bound latitude and longitude.
struct CombinedPositionField: View {
    let format: CoordinateFormat
    @Binding var latitude: Double
    @Binding var longitude: Double
    @State private var text = ""
    @Environment(\.theme) private var theme

    private var parsed: (latitude: Double, longitude: Double)? {
        Position.parse(text, as: format, reference: (latitude, longitude))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            TextField(format.combinedExample, text: $text)
                .keyboardType(.asciiCapable)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.characters)
                .font(.system(.body, design: .monospaced))
                .accessibilityLabel(format.label)
            if let parsed {
                Text(
                    verbatim:
                        "= \(abs(parsed.latitude).formatted(decimalDegreesStyle))° \(parsed.latitude < 0 ? "S" : "N"), \(abs(parsed.longitude).formatted(decimalDegreesStyle))° \(parsed.longitude < 0 ? "W" : "E")"
                )
                .font(.footnote).foregroundStyle(.secondary)
            } else {
                Text("Not a valid \(format.label) position. Example: \(format.combinedExample)")
                    .font(.footnote).foregroundStyle(theme.danger)
            }
            if format == .plusCode {
                Text("Short codes such as VVGR+86 are placed nearest the current simulated location.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .onAppear { text = Position.format(latitude: latitude, longitude: longitude, as: format) }
        .onChange(of: text) { _, newText in
            guard newText != Position.format(latitude: latitude, longitude: longitude, as: format) else { return }
            if let p = Position.parse(newText, as: format, reference: (latitude, longitude)) {
                latitude = p.latitude
                longitude = p.longitude
            }
        }
    }
}
