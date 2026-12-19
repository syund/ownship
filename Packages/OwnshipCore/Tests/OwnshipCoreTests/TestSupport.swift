// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation
import Testing

extension Tag {
    /// Opens real sockets on this machine. Nothing leaves it: every packet goes to loopback.
    @Tag static var networking: Self
}

/// Expects `actual` to be within `tolerance` of `expected`, reported at the caller.
func expect(
    _ actual: Double, isCloseTo expected: Double, within tolerance: Double,
    _ comment: Comment? = nil, sourceLocation: SourceLocation = #_sourceLocation
) {
    #expect(abs(actual - expected) <= tolerance, comment, sourceLocation: sourceLocation)
}

/// A fixed moment, so no test depends on the clock.
let t0 = Date(timeIntervalSince1970: 1_000_000)

/// `seconds` after `t0`.
func at(_ seconds: TimeInterval) -> Date { t0.addingTimeInterval(seconds) }
