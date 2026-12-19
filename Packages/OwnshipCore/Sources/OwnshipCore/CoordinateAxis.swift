// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

public enum CoordinateAxis: Sendable {
    case latitude, longitude

    var limit: Double { self == .latitude ? 90 : 180 }
    var positive: Character { self == .latitude ? "N" : "E" }
    var negative: Character { self == .latitude ? "S" : "W" }
}
