// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import CoreLocation
import Testing

@testable import Ownship

@MainActor
struct AlwaysLocationPromptTests {
    private let scratch = ScratchDefaults()
    private var prompt: AlwaysLocationPrompt { AlwaysLocationPrompt(defaults: scratch.defaults) }

    /// START with While Using granted: the answer iOS reports, then asking if the prompt says so.
    private func tapStart(with status: CLAuthorizationStatus) -> Bool {
        prompt.noteAnswer(status)
        guard prompt.shouldAsk(given: status) else { return false }
        prompt.recordAsked()
        return true
    }

    @Test func asksOnceWhileUsingIsGranted() {
        #expect(tapStart(with: .authorizedWhenInUse))
        #expect(tapStart(with: .authorizedWhenInUse) == false, "keeping While Using is not a change")
    }

    @Test(arguments: [CLAuthorizationStatus.notDetermined, .denied, .restricted, .authorizedAlways])
    func neverAsksWithoutWhileUsing(_ status: CLAuthorizationStatus) {
        #expect(tapStart(with: status) == false)
    }

    @Test(arguments: [CLAuthorizationStatus.authorizedAlways, .denied])
    func asksAgainAfterTheUserMovesBackToWhileUsing(from earlier: CLAuthorizationStatus) {
        #expect(tapStart(with: .authorizedWhenInUse))
        prompt.noteAnswer(earlier)
        #expect(tapStart(with: .authorizedWhenInUse))
    }

    @Test func anExpiredAllowOnceIsNotAChange() {
        #expect(tapStart(with: .authorizedWhenInUse))
        // "Allow Once" expiring reports Not Determined, then While Using once granted again.
        prompt.noteAnswer(.notDetermined)
        #expect(tapStart(with: .authorizedWhenInUse) == false)
    }

    @Test func aChangeMadeWhileTheAppWasClosedStillCounts() {
        #expect(tapStart(with: .authorizedWhenInUse))
        prompt.noteAnswer(.authorizedAlways)
        // A later launch reads the same storage with a new prompt.
        let relaunched = AlwaysLocationPrompt(defaults: scratch.defaults)
        relaunched.noteAnswer(.authorizedWhenInUse)
        #expect(relaunched.shouldAsk(given: .authorizedWhenInUse))
    }
}
