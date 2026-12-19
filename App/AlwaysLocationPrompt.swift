// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import CoreLocation

/// When to ask for Always location access. Always keeps "Allow Once" from expiring mid-flight,
/// but iOS only offers it as an upgrade from While Using.
///
/// It is asked for once, when START is tapped with While Using already granted, so it never
/// follows straight on from another prompt. It is asked for again only after the user moves
/// Location to While Using from Always or Never in iOS Settings. Keeping While Using at the
/// prompt, or an "Allow Once" that expires, is not a change, so it never asks on every START.
/// The answers are stored, so a change made while the app was closed still counts.
struct AlwaysLocationPrompt {
    let defaults: UserDefaults

    private static let askedKey = "askedAlways"
    private static let lastAnswerKey = "lastLocationAnswer"

    func shouldAsk(given status: CLAuthorizationStatus) -> Bool {
        status == .authorizedWhenInUse && !defaults.bool(forKey: Self.askedKey)
    }

    func recordAsked() {
        defaults.set(true, forKey: Self.askedKey)
    }

    /// Called with every authorization iOS reports, including the one at launch.
    func noteAnswer(_ status: CLAuthorizationStatus) {
        guard status != .notDetermined else { return }
        let last = (defaults.object(forKey: Self.lastAnswerKey) as? Int32).flatMap(CLAuthorizationStatus.init)
        if status == .authorizedWhenInUse, last == .authorizedAlways || last == .denied {
            defaults.set(false, forKey: Self.askedKey)
        }
        defaults.set(status.rawValue, forKey: Self.lastAnswerKey)
    }
}
