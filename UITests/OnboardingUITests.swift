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
        app.continuePage("connectPage")

        let start = app.buttons["startStop"]
        XCTAssertTrue(
            poll(within: 10) { !app.staticTexts["connectPage"].exists },
            "onboarding ends after the Connect page, since Location is granted")
        XCTAssertFalse(app.staticTexts["locationPage"].exists, "Location is granted, so its page is skipped")
        XCTAssertTrue(app.waitUntilOnScreen(start), "the main screen shows START")
        XCTAssertEqual(start.label, "START")
        XCTAssertEqual(app.staticTexts["status"].label, "STOPPED")
        for row in ["latitude", "longitude", "altitude", "track", "groundspeed", "accuracy"] {
            XCTAssertEqual(app.fixValue(row), "—", "\(row) waits for a fix")
        }

        // Once the first packets go out, the main screen says how to enable Ownship in the EFB app,
        // and only then offers the theme.
        let enable = app.staticTexts["enableCard"]
        let choose = app.buttons["themeOffer.choose"]
        XCTAssertFalse(enable.exists, "nothing is shown before sending")
        start.tap()
        XCTAssertTrue(enable.appears(within: 10), "the first send shows how to enable Ownship")
        XCTAssertFalse(choose.exists, "the theme waits until that is done")
        let help = app.buttons["enableCard.help"]
        app.scrollMainScreen(to: help)
        help.tap()
        XCTAssertTrue(app.buttons["notInForeFlight.connection"].appears(within: 5), "the card opens its help")
        app.goBack()
        XCTAssertTrue(app.buttons["settings.connection"].appears(within: 5), "Back shows Settings")
        app.tapBarButton("settings.done")
        let done = app.buttons["enableCard.done"]
        XCTAssertTrue(done.appears(within: 5), "the card stays until Done")
        app.scrollMainScreen(to: done)
        done.tap()
        XCTAssertTrue(choose.appears(within: 5), "the theme is offered next")
        app.scrollMainScreen(to: choose)
        XCTAssertFalse(enable.exists, "Done closes the card")
        choose.tap()
        XCTAssertTrue(app.staticTexts["themeChoice"].appears(within: 5), "the offer opens the theme page")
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
        XCTAssertTrue(poll(within: 5) { !choose.exists }, "the offer is gone once the page closes")
        start.tap()
        XCTAssertEqual(start.label, "START")

        app.buttons["settings"].tap()
        for (page, title) in [("safetyNotice", "Supplemental Use Only"), ("privacyNotice", "How Your Data Is Used")] {
            let row = app.buttons["settings.\(page)"]
            app.scroll(to: row)
            row.tap()
            XCTAssertTrue(app.navigationBars[title].appears(within: 5), "\(page) opens from Settings")
            app.goBack()
            XCTAssertTrue(app.navigationBars["Settings"].appears(within: 5), "Back returns to Settings")
        }
        let guide = app.buttons["settings.connectionGuide"]
        app.scroll(to: guide)
        guide.tap()
        let receiver = app.buttons["guide.adsbReceiver"]
        XCTAssertTrue(receiver.appears(within: 5), "How Ownship Works opens from Settings")
        app.goBack()
        XCTAssertTrue(poll(within: 5) { !receiver.exists }, "Back returns to Settings")
        app.tapBarButton("settings.done")
        XCTAssertTrue(app.waitUntilOnScreen(start), "Done closes Settings")
    }
}
