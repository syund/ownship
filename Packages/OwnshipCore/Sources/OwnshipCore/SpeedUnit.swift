// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

public enum SpeedUnit: String, CaseIterable, Identifiable, Sendable {
    case knots, mph, kph, mps

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .knots: return "kt"
        case .mph: return "mph"
        case .kph: return "km/h"
        case .mps: return "m/s"
        }
    }

    public func convert(metersPerSecond v: Double) -> Double {
        switch self {
        case .knots: return v * 1.943_844
        case .mph: return v * 2.236_936
        case .kph: return v * 3.6
        case .mps: return v
        }
    }

    public func format(metersPerSecond v: Double) -> String {
        String(format: self == .mps ? "%.1f %@" : "%.0f %@", convert(metersPerSecond: v), label)
    }
}
