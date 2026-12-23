// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import XCTest

/// Runs Xcode's accessibility audit (labels, hit areas, traits, clipped text) on each screen a
/// pilot uses, at the default text size and at the largest accessibility size.
///
/// Some of its checks misjudge this app, so they are left to other tests:
/// - Contrast: the audit flags white text on the dark sky, measured on screen at 9:1 or more.
///   `ThemeContrastTests` checks every theme color against its backdrop and cards instead.
/// - Dynamic Type support: it flags section footers and the toolbar's Done button, which do
///   scale (the toolbar through iOS's large content viewer).
/// - Coordinates read as "not human-readable", though a number is what VoiceOver should say.
/// - Text fields "may clip": they scroll sideways as iOS text fields do.
/// - On iOS 18, clipped text that the audit ties to no element: it reports one on the Language
///   page, whose rows are whole on screen at every size. iOS 26 and later audit the same screens
///   and name every element they flag, and a flagged element still fails on iOS 18.
@MainActor
final class AccessibilityAuditTests: XCTestCase {
    /// A simulated position for this Mac's loopback, so every value is filled in once it is sent.
    private let simulating = [
        "-simulating", "YES", "-simulatedLocationID", "KATL", "-destinationMode", "manual", "-unicastIP", "::1",
    ]
    private var sending: [String] { XCUIApplication.onboarded + ["--autostart"] + simulating }
    /// The same, to an address that isn't one, so the main screen shows a notice and its button.
    private var invalidAddress: [String] {
        sending.dropLast(2) + ["-unicastIP", "ipad.local"]
    }
    private let largest = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]

    func testFirstRun() throws { try auditFirstRun([]) }
    func testFirstRunLargestText() throws { try auditFirstRun(largest) }
    func testThemeChoiceAndMainScreen() throws { try auditThemeChoiceAndMainScreen([]) }
    func testThemeChoiceAndMainScreenLargestText() throws { try auditThemeChoiceAndMainScreen(largest) }
    func testNoticeAndSettings() throws { try auditNoticeAndSettings([]) }
    func testNoticeAndSettingsLargestText() throws { try auditNoticeAndSettings(largest) }

    // Each journey audits every screen it passes: launching the app takes longer than an audit. A
    // screen that fails doesn't stop the ones after it.

    private func auditFirstRun(_ size: [String]) throws {
        let app = XCUIApplication.ownship(simulating + size)
        XCTAssertTrue(app.staticTexts["safetyNotice"].appears(within: 10))
        try audit(app, "the safety notice")
        app.continuePage("safetyNotice")
        XCTAssertTrue(app.staticTexts["connectPage"].appears(within: 5))
        try audit(app, "the Connect page")
        app.continuePage("connectPage")
        let start = app.buttons["startStop"]
        XCTAssertTrue(app.waitUntilOnScreen(start, timeout: 10), "the main screen shows START")
        start.tap()
        XCTAssertTrue(app.staticTexts["enableCard"].appears(within: 10))
        try audit(app, "how to enable Ownship in ForeFlight")
    }

    private func auditThemeChoiceAndMainScreen(_ size: [String]) throws {
        let app = XCUIApplication.ownship(sending + size + ["--open-theme-choice"])
        XCTAssertTrue(app.staticTexts["themeChoice"].appears(within: 10))
        try audit(app, "the theme choice")
        // Nothing was chosen, so the app icon stays and iOS shows no alert.
        app.buttons["themeChoice.button"].tap()
        XCTAssertTrue(
            poll(within: 10) { app.staticTexts["destination"].label == "to ::1" }, "a position is being sent")
        try audit(app, "the main screen")
    }

    private func auditNoticeAndSettings(_ size: [String]) throws {
        let app = XCUIApplication.ownship(invalidAddress + size)
        let openConnection = app.buttons["Open Connection Settings"]
        XCTAssertTrue(openConnection.appears(within: 10), "the main screen shows the notice and its button")
        // On a short screen, such as the folded iPhone Duo's, the notice scrolls under the dock, and
        // the audit counts its cut-off text as clipped. The largest-text journey checks the notice.
        try audit(app, "the notice", findsClippedText: !app.scrollViews.firstMatch.exists)
        app.scrollMainScreen(to: openConnection)
        openConnection.tap()
        XCTAssertTrue(app.buttons["connection.mode.manual"].appears(within: 5), "the button opens Connection")
        try audit(app, "Connection")
        app.goBack()
        XCTAssertTrue(app.buttons["settings.connection"].appears(within: 5), "Back shows Settings")
        try audit(app, "Settings")
        app.scroll(to: app.buttons["settings.changeLanguage"])
        try audit(app, "the end of Settings")
    }

    /// Clipped text comes last: to find it, the audit enlarges the text, which moves a list, and hit
    /// areas would then be measured wherever it stops.
    private func audit(_ app: XCUIApplication, _ screen: String, findsClippedText: Bool = true) throws {
        let iOS18 = ProcessInfo.processInfo.operatingSystemVersion.majorVersion == 18
        try XCTContext.runActivity(named: "Audit \(screen)") { _ in
            let layout = XCUIAccessibilityAuditType.all.subtracting([.contrast, .dynamicType, .textClipped])
            for checks in findsClippedText ? [layout, .textClipped] : [layout] {
                try app.performAccessibilityAudit(for: checks) { issue in
                    guard let element = issue.element else { return iOS18 && issue.auditType == .textClipped }
                    let coordinate =
                        element.identifier.hasPrefix("fix.") && issue.auditType == .sufficientElementDescription
                    let field = element.elementType == .textField && issue.auditType == .textClipped
                    if coordinate || field { return true }
                    // The failure alone doesn't say which element it is about.
                    print("Audit of \(screen): \(issue.detailedDescription) \(element.debugDescription)")
                    return false
                }
            }
        }
    }
}
