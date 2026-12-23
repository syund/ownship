// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import XCTest

/// What is chosen in Settings reaches the app: the address it sends to, the units and position
/// format on the main screen, the theme and the language. The formats themselves are tested in
/// Packages/OwnshipCore.
@MainActor
final class SettingsUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    func testSettingsChangeTheMainScreen() {
        // The destination, units, format, theme and language are left to their defaults: a
        // setting passed at launch would override the change made here.
        let app = XCUIApplication.ownship(
            XCUIApplication.onboarded + ["-simulating", "YES", "-simulatedLocationID", "KATL"])
        let start = app.buttons["startStop"]
        let settings = app.buttons["settings"]
        XCTAssertTrue(app.waitUntilOnScreen(start))

        // Connection, set before START so nothing is sent to the network the simulator is on.
        settings.tap()
        app.buttons["settings.connection"].tap()
        app.buttons["connection.mode.manual"].tap()
        app.goBack()
        app.tapBarButton("settings.done")
        start.tap()
        XCTAssertTrue(
            poll(within: 5) { app.staticTexts["status"].label == "INVALID ADDRESS · NOT SENDING" },
            "without an address, the status says why nothing is sent: \(app.staticTexts["status"].label)")
        start.tap()
        settings.tap()
        app.buttons["settings.connection"].tap()
        let addresses = app.textFields["connection.addresses"]
        XCTAssertTrue(addresses.appears(within: 3), "Manual IP shows the address field")
        addresses.tap()
        addresses.typeText("::1")
        app.goBack()
        XCTAssertTrue(app.buttons["settings.connection"].label.hasSuffix("Manual IP"))
        app.tapBarButton("settings.done")
        settings.tap()
        app.buttons["settings.connection"].tap()
        XCTAssertTrue(app.buttons["connection.mode.manual"].appears(within: 3))
        XCTAssertTrue(app.buttons["connection.mode.manual"].isSelected, "Manual IP is kept")
        XCTAssertEqual(app.textFields["connection.addresses"].value as? String, "::1", "the address is kept")
        app.goBack()
        app.tapBarButton("settings.done")

        start.tap()
        XCTAssertTrue(
            poll(within: 10) { app.staticTexts["destination"].label == "to ::1" },
            "START sends to the address entered in Settings")

        // Units and position format. The menu items are named by units and format names, which are
        // the same in every language.
        XCTAssertTrue(app.staticTexts["fix.latitude"].exists, "decimal degrees by default")
        settings.tap()
        app.buttons["settings.display"].tap()
        choose("MGRS / USNG", in: app.buttons["display.position"], app)
        choose("km/h", in: app.buttons["display.speed"], app)
        choose("m", in: app.buttons["display.length"], app)
        app.goBack()
        XCTAssertTrue(app.buttons["settings.display"].label.hasSuffix("km/h · m"))
        app.tapBarButton("settings.done")
        let position = app.staticTexts["fix.position"]
        XCTAssertTrue(position.appears(within: 3), "MGRS shows one position row")
        XCTAssertFalse(app.staticTexts["fix.latitude"].exists, "MGRS replaces latitude and longitude")
        XCTAssertNotNil(
            app.fixValue("position").range(of: #"^\d{1,2}[C-X] [A-Z]{2} \d+ \d+$"#, options: .regularExpression),
            "the position is shown in MGRS: \(app.fixValue("position"))")
        XCTAssertEqual(app.fixValue("groundspeed"), "0 km/h")
        XCTAssertTrue(app.fixValue("altitude").hasSuffix(" m"), app.fixValue("altitude"))

        // Theme.
        settings.tap()
        app.buttons["settings.appearance"].tap()
        app.buttons["appearance.theme"].tap()
        let blackbird = app.buttons["theme.blackbird"]
        XCTAssertTrue(blackbird.appears(within: 3))
        XCTAssertTrue(app.buttons["theme.goldenHour"].isSelected, "Golden Hour is the default theme")
        blackbird.tap()
        XCTAssertTrue(blackbird.isSelected)
        XCTAssertFalse(app.buttons["theme.goldenHour"].isSelected)
        app.goBack()
        XCTAssertTrue(app.buttons["appearance.theme"].label.hasSuffix("Blackbird"))
        app.goBack()
        XCTAssertTrue(app.buttons["settings.appearance"].label.hasSuffix("Blackbird"))

        // Language. It is chosen in iOS Settings, which comes last because the app is left behind.
        let change = app.buttons["settings.changeLanguage"]
        app.scroll(to: change)
        change.tap()
        let iOSSettings = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        XCTAssertTrue(
            poll(within: 10) { iOSSettings.state == .runningForeground }, "the button opens iOS Settings")
        iOSSettings.terminate()
    }

    /// Opens a menu picker and chooses an item.
    private func choose(_ item: String, in picker: XCUIElement, _ app: XCUIApplication) {
        picker.tap()
        let button = app.buttons[item]
        XCTAssertTrue(button.appears(within: 3), "the menu offers \(item)")
        button.tap()
        XCTAssertTrue(picker.label.hasSuffix(item), "\(picker.label) shows \(item)")
    }
}
