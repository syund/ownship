// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import XCTest

/// A fresh install walks through onboarding to the main screen, and the pages it showed can be
/// read again from Settings. The Location page is skipped because Location is already granted.
@MainActor
final class OnboardingUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    func testOnboardingReachesTheMainScreen() {
        // A simulated position sent to this Mac's loopback, so START sends without a GNSS fix.
        let app = XCUIApplication.ownship([
            "-simulating", "YES", "-simulatedLocationID", "KATL", "-destinationMode", "manual", "-unicastIP", "::1",
        ])
        app.continuePage("safetyNotice")
        app.continuePage("connectionGuide")
        app.continuePage("localNetworkPage")

        let start = app.buttons["startStop"]
        XCTAssertTrue(
            app.waitUntil(timeout: 10) { !app.staticTexts["localNetworkPage"].exists },
            "onboarding ends after Local Network, since Location is granted")
        XCTAssertFalse(app.staticTexts["locationPage"].exists, "Location is granted, so its page is skipped")
        XCTAssertTrue(app.waitUntilOnScreen(start), "the main screen shows START")
        XCTAssertEqual(start.label, "START")
        XCTAssertEqual(app.staticTexts["status"].label, "STOPPED")
        for value in ["fix.latitude", "fix.longitude", "fix.altitude", "fix.track", "fix.groundspeed", "fix.accuracy"] {
            XCTAssertEqual(app.staticTexts[value].label, "—", "\(value) waits for a fix")
        }

        // The theme is offered once the first packets go out, not during onboarding.
        let choose = app.buttons["themeOffer.choose"]
        XCTAssertFalse(choose.exists, "nothing is offered before sending")
        start.tap()
        XCTAssertTrue(choose.waitForExistence(timeout: 10), "the theme is offered after the first send")
        choose.tap()
        XCTAssertTrue(app.staticTexts["themeChoice"].waitForExistence(timeout: 5), "the offer opens the theme page")
        let goldenHour = app.buttons["theme.goldenHour"]
        let blackbird = app.buttons["theme.blackbird"]
        XCTAssertTrue(goldenHour.isSelected, "Golden Hour is the default theme")
        blackbird.tap()
        XCTAssertTrue(blackbird.isSelected, "tapping a theme selects it")
        XCTAssertFalse(goldenHour.isSelected)
        // Closing the page sets the chosen theme's app icon, and iOS confirms a new icon with an
        // alert the test must not meet. Golden Hour is the primary icon, so choosing it changes nothing.
        goldenHour.tap()
        app.buttons["themeChoice.button"].tap()
        XCTAssertTrue(app.waitUntil(timeout: 5) { !choose.exists }, "the offer is gone once the page closes")
        start.tap()
        XCTAssertEqual(start.label, "START")

        app.buttons["settings"].tap()
        for page in ["safetyNotice", "connectionGuide", "privacyNotice"] {
            app.openAndClose(page)
        }
        app.tapBarButton("settings.done")
        XCTAssertTrue(app.waitUntilOnScreen(start), "Done closes Settings")
    }
}
