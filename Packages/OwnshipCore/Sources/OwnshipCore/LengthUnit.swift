// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

/// Used for altitude and accuracy.
public enum LengthUnit: String, CaseIterable, Identifiable, Sendable {
    case feet, meters

    public var id: String { rawValue }
    public var label: String { self == .feet ? "ft" : "m" }

    public func convert(meters v: Double) -> Double {
        self == .feet ? v * 3.280_84 : v
    }

    public func format(meters v: Double) -> String {
        let number = String(format: "%.0f", convert(meters: v))
        // Just below sea level rounds to "-0".
        return "\(number == "-0" ? "0" : number) \(label)"
    }
}
