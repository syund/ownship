// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import OwnshipCore
import SwiftUI

/// Always present, with dashes until there is a fix, so nothing below it moves.
struct FixGrid: View {
    @Environment(OwnshipModel.self) private var model
    @Environment(\.theme) private var theme

    /// Track as three digits, the way it is read on a heading indicator.
    private static let threeDigits = FloatingPointFormatStyle<Double>(locale: Locale(identifier: "en_US_POSIX"))
        .precision(.integerAndFractionLength(integer: 3, fraction: 0)).grouping(.never)

    var body: some View {
        let fix = model.validity == .noFix ? nil : model.fix
        let track = fix.map { $0.course >= 0 ? "\($0.course.formatted(Self.threeDigits))°" : "—" } ?? "—"
        let gs = fix.map { $0.speed >= 0 ? model.speedUnit.format(metersPerSecond: $0.speed) : "—" } ?? "—"
        let alt = fix.map { $0.hasAltitude ? model.lengthUnit.format(meters: $0.altitude) : "—" } ?? "—"
        let hacc =
            fix.map { $0.horizontalAccuracy >= 0 ? "±" + model.lengthUnit.format(meters: $0.horizontalAccuracy) : "—" }
            ?? "—"
        let stale = model.validity == .stale
        VStack(spacing: 14) {
            if model.coordinateFormat.isCombined {
                FixRow(
                    id: "fix.position", label: model.coordinateFormat.shortLabel,
                    value: fix.map {
                        Position.format(latitude: $0.latitude, longitude: $0.longitude, as: model.coordinateFormat)
                    } ?? "—", isStale: stale)
            } else {
                FixRow(
                    id: "fix.latitude", label: String(localized: "Latitude", bundle: .appStrings),
                    value: fix.map { Coordinate.format($0.latitude, axis: .latitude, as: model.coordinateFormat) }
                        ?? "—", isStale: stale)
                FixRow(
                    id: "fix.longitude", label: String(localized: "Longitude", bundle: .appStrings),
                    value: fix.map { Coordinate.format($0.longitude, axis: .longitude, as: model.coordinateFormat) }
                        ?? "—", isStale: stale)
            }
            FixRow(
                id: "fix.altitude", label: String(localized: "Altitude (MSL)", bundle: .appStrings), value: alt,
                isStale: stale)
            FixRow(
                id: "fix.track", label: String(localized: "Track (True)", bundle: .appStrings), value: track,
                isStale: stale)
            FixRow(
                id: "fix.groundspeed", label: String(localized: "Groundspeed", bundle: .appStrings), value: gs,
                isStale: stale)
            FixRow(
                id: "fix.accuracy", label: String(localized: "Position Accuracy", bundle: .appStrings), value: hacc,
                isStale: stale)
        }
        .padding(16)
        .background(theme.surface, in: .rect(cornerRadius: 16))
    }
}
