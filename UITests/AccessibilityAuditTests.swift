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
    /// Sending a simulated position to this Mac's loopback, so every value is filled in.
    private let sending =
        XCUIApplication.onboarded + [
            "--autostart", "-simulating", "YES", "-simulatedLocationID", "KATL", "-destinationMode", "manual",
            "-unicastIP", "::1",
        ]
    /// The same, to an address that isn't one, so the main screen shows a notice and its button.
    private var invalidAddress: [String] {
        sending.dropLast(2) + ["-unicastIP", "ipad.local"]
    }
    private let largest = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]

    func testSafetyNotice() throws { try audit([]) }
    func testSafetyNoticeLargestText() throws { try audit(largest) }
    func testMainScreen() throws { try audit(sending) }
    func testMainScreenLargestText() throws { try audit(sending + largest) }
    func testNotice() throws { try audit(invalidAddress, showing: "Open Connection Settings") }
    func testNoticeLargestText() throws { try audit(invalidAddress + largest, showing: "Open Connection Settings") }
    func testSettings() throws { try audit(sending + ["--open-settings"]) }
    func testSettingsLargestText() throws { try audit(sending + largest + ["--open-settings"]) }
    func testConnection() throws {
        try audit(sending + ["--open-settings", "-screenshotSettingsPage", "connection"])
    }
    func testConnectionLargestText() throws {
        try audit(sending + largest + ["--open-settings", "-screenshotSettingsPage", "connection"])
    }
    func testLanguage() throws {
        try audit(sending + ["--open-settings", "-screenshotSettingsPage", "language"])
    }
    func testLanguageLargestText() throws {
        try audit(sending + largest + ["--open-settings", "-screenshotSettingsPage", "language"])
    }
    func testThemeChoice() throws { try audit(sending + ["--open-theme-choice"]) }
    func testThemeChoiceLargestText() throws { try audit(sending + largest + ["--open-theme-choice"]) }

    /// Audits the screen the arguments open, once the button named `button`, if any, is on it.
    private func audit(_ arguments: [String], showing button: String? = nil) throws {
        let app = XCUIApplication.ownship(arguments)
        XCTAssertTrue(app.windows.firstMatch.waitForExistence(timeout: 10))
        if let button {
            XCTAssertTrue(app.buttons[button].waitForExistence(timeout: 10), "the screen shows \(button)")
        }
        sleep(3)
        let iOS18 = ProcessInfo.processInfo.operatingSystemVersion.majorVersion == 18
        try app.performAccessibilityAudit(for: .all.subtracting([.contrast, .dynamicType])) { issue in
            guard let element = issue.element else { return iOS18 && issue.auditType == .textClipped }
            let coordinate = element.identifier.hasPrefix("fix.") && issue.auditType == .sufficientElementDescription
            let field = element.elementType == .textField && issue.auditType == .textClipped
            return coordinate || field
        }
    }
}
