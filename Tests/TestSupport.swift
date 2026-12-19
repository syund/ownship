// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import CoreLocation
import Foundation
import Testing

/// Settings storage of a test's own, deleted when the test's suite instance goes away. Tests
/// never use the standard storage, which belongs to the app they run in.
final class ScratchDefaults {
    let defaults: UserDefaults
    private let name = "test-\(UUID().uuidString)"

    /// What this storage itself holds for `key`. Reading through `defaults` also finds the
    /// system-wide values, such as the Mac's or simulator's own languages.
    func stored(_ key: String) -> Any? {
        defaults.persistentDomain(forName: name)?[key]
    }

    init() {
        guard let defaults = UserDefaults(suiteName: name) else {
            preconditionFailure("UserDefaults refused the suite name \(name)")
        }
        self.defaults = defaults
    }

    deinit { defaults.removePersistentDomain(forName: name) }
}

/// Expects `actual` to be within `tolerance` of `expected`, reported at the caller.
func expect(
    _ actual: Double, isCloseTo expected: Double, within tolerance: Double,
    _ comment: Comment? = nil, sourceLocation: SourceLocation = #_sourceLocation
) {
    #expect(abs(actual - expected) <= tolerance, comment, sourceLocation: sourceLocation)
}

// Names each status in test results. Only the tests use this conformance, and iOS declares none.
// swift-format-ignore: AvoidRetroactiveConformances
extension CLAuthorizationStatus: @retroactive CustomTestStringConvertible {
    public var testDescription: String {
        switch self {
        case .notDetermined: "Not Determined"
        case .restricted: "Restricted"
        case .denied: "Never"
        case .authorizedAlways: "Always"
        case .authorizedWhenInUse: "While Using"
        @unknown default: "status \(rawValue)"
        }
    }
}
