// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import XCTest

/// Holds the iPhone Duo folded or unfolded with the app on screen, so its screens can be looked
/// at or captured: simctl can't move the hinge, and the hinge moves only while a UI test runs.
/// Skips itself unless asked, so no ordinary test run waits on it. Environment (xcodebuild passes
/// TEST_RUNNER_ variables on): UI_HINGE is "open" or "closed", DUO_HOLD_SECONDS is how long to
/// keep the app up, and DUO_LAUNCH_ARGUMENTS are the app's launch arguments, one per line, so an
/// argument can hold a space.
@MainActor
final class DuoHoldTests: XCTestCase {
    func testHoldTheHinge() throws {
        let environment = ProcessInfo.processInfo.environment
        let holdSeconds = try XCTUnwrap(
            environment["DUO_HOLD_SECONDS"].flatMap(UInt32.init), "only when DUO_HOLD_SECONDS is set")
        let arguments = (environment["DUO_LAUNCH_ARGUMENTS"] ?? "").split(separator: "\n").map(String.init)
        // Unfolds or folds before the launch, so the app starts in the layout being looked at.
        let app = XCUIApplication.ownship(arguments)
        XCTAssertTrue(app.windows.firstMatch.waitForExistence(timeout: 10))
        sleep(holdSeconds)
    }

    override func setUpWithError() throws {
        try XCTSkipUnless(ProcessInfo.processInfo.environment["DUO_HOLD_SECONDS"] != nil, "only when asked")
    }
}
