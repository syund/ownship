// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import OwnshipCore
import SwiftUI

/// Six decimals, with a point in every language, as positions are written everywhere else.
let decimalDegreesStyle = FloatingPointFormatStyle<Double>(locale: Locale(identifier: "en_US_POSIX"))
    .precision(.fractionLength(6)).grouping(.never)

/// A latitude or longitude entry that accepts the chosen format (and any other the parser
/// knows), and shows how the text was understood so a wrong hemisphere or unit is visible.
struct CoordinateField: View {
    let label: LocalizedStringKey
    let axis: CoordinateAxis
    let format: CoordinateFormat
    @Binding var value: Double
    @State private var text = ""
    @Environment(\.theme) private var theme

    private var parsed: Double? { Coordinate.parse(text, axis: axis) }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            LabeledContent(label) {
                TextField(format.example(for: axis), text: $text)
                    .keyboardType(.numbersAndPunctuation)
                    .multilineTextAlignment(.trailing)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.characters)
                    .frame(maxWidth: 200)
                    .accessibilityLabel(label)
            }
            if let parsed {
                Text("= \(abs(parsed).formatted(decimalDegreesStyle))° \(hemisphere(of: parsed))")
                    .font(.footnote).foregroundStyle(.secondary)
            } else {
                Text(
                    axis == .latitude
                        ? "Not a valid latitude. Example: \(format.example(for: axis))"
                        : "Not a valid longitude. Example: \(format.example(for: axis))"
                )
                .font(.footnote).foregroundStyle(theme.danger)
            }
        }
        .onAppear { text = Coordinate.format(value, axis: axis, as: format) }
        .onChange(of: text) { _, newText in
            // Text that only mirrors the stored value must not round it to display precision.
            guard newText != Coordinate.format(value, axis: axis, as: format) else { return }
            if let v = Coordinate.parse(newText, axis: axis) { value = v }
        }
    }

    private func hemisphere(of v: Double) -> String {
        switch axis {
        case .latitude: v < 0 ? "S" : "N"
        case .longitude: v < 0 ? "W" : "E"
        }
    }
}
