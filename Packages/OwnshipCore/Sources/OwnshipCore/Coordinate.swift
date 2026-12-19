// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

/// Parses and formats latitude/longitude in the formats pilots commonly use.
public enum Coordinate {
    /// Accepts decimal degrees, degrees + decimal minutes, or degrees, minutes, seconds, with
    /// the hemisphere as a leading or trailing letter or as a minus sign. Returns signed
    /// decimal degrees, or nil if the text is malformed or out of range.
    public static func parse(_ text: String, axis: CoordinateAxis) -> Double? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        var negative = trimmed.hasPrefix("-") || trimmed.hasPrefix("\u{2212}")
        var letters: [Character] = []
        for ch in trimmed.uppercased() where ch.isLetter { letters.append(ch) }
        guard letters.count <= 1 else { return nil }
        if let letter = letters.first {
            switch letter {
            case axis.positive: break
            case axis.negative: negative = true
            default: return nil
            }
        }

        guard let regex = try? NSRegularExpression(pattern: #"\d+(?:[.,]\d+)?|[.,]\d+"#) else { return nil }
        let ns = trimmed as NSString
        let numbers = regex.matches(in: trimmed, range: NSRange(location: 0, length: ns.length)).compactMap {
            Double(ns.substring(with: $0.range).replacingOccurrences(of: ",", with: "."))
        }
        guard (1...3).contains(numbers.count) else { return nil }

        // Only the last component may be fractional, and minutes/seconds stay below 60.
        for (i, n) in numbers.enumerated() where i < numbers.count - 1 && n != n.rounded() { return nil }
        if numbers.count >= 2, numbers[1] >= 60 { return nil }
        if numbers.count == 3, numbers[2] >= 60 { return nil }

        var value = numbers[0]
        if numbers.count >= 2 { value += numbers[1] / 60 }
        if numbers.count == 3 { value += numbers[2] / 3600 }
        guard value <= axis.limit else { return nil }
        return negative ? -value : value
    }

    public static func format(_ value: Double, axis: CoordinateAxis, as format: CoordinateFormat) -> String {
        let hemisphere = value < 0 ? axis.negative : axis.positive
        let magnitude = abs(value)
        switch format {
        case .decimalDegrees, .utm, .mgrs, .plusCode:
            // The combined formats have no per-axis form; see `Position`.
            return String(format: "%.6f", value)
        case .degreesDecimalMinutes:
            // Round in whole thousandths of a minute so 59.9996′ carries into the degree.
            let total = Int((magnitude * 60_000).rounded())
            return String(
                format: "%@ %d° %02d.%03d′", String(hemisphere), total / 60_000,
                (total % 60_000) / 1000, total % 1000)
        case .degreesMinutesSeconds:
            let total = Int((magnitude * 36_000).rounded())
            return String(
                format: "%@ %d° %02d′ %02d.%d″", String(hemisphere), total / 36_000,
                (total / 600) % 60, (total % 600) / 10, total % 10)
        }
    }
}
