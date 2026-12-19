// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

// UI tests check that the screens are wired up: what a person taps reaches the model, and the
// result comes back on screen. The rules behind them (packets, fix validity, coordinate formats,
// units) are tested much faster in Packages/OwnshipCore. Launching the app is the slowest step,
// so each test covers one journey with one launch.
//
// The tests never tap a system alert: their buttons differ by iOS version. Location is granted
// before the tests run (`xcrun simctl privacy ID grant location-always io.yund.ownship`), so
// onboarding skips its Location page and START asks nothing.

import XCTest

extension XCUIApplication {
    /// Onboarding finished, as for someone who has used the app before.
    static let onboarded = [
        "-acknowledgedSafetyNotice.v1", "YES", "-seenConnectionGuide.v1", "YES",
        "-askedLocalNetwork.v1", "YES", "-askedLocation.v1", "YES",
    ]

    /// Launches Ownship in UI-test mode, in English, as a fresh install. Settings passed as
    /// `-key value` arguments override what is stored, so never pass one the test then changes
    /// in Settings: the change would not show.
    ///
    /// An iPhone Duo is folded first, so the app starts on its cover screen, unless the tests run
    /// with UI_HINGE=open (TEST_RUNNER_UI_HINGE=open for xcodebuild), which unfolds it. Only a
    /// running UI test can move the hinge.
    static func ownship(_ arguments: [String] = []) -> XCUIApplication {
        setHinge()
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "YES", "-AppleLanguages", "(en)", "-AppleLocale", "en_US"] + arguments
        app.launch()
        return app
    }

    /// Folds or unfolds an iPhone Duo as UI_HINGE asks; does nothing on any other device. The
    /// hinge API arrived with Xcode 27.3 (Swift 6.4.4); older Xcodes build the tests without it.
    static func setHinge() {
        #if compiler(>=6.4.4)
            if let hinge = XCUIDevice.shared.hinge {
                hinge.angle = ProcessInfo.processInfo.environment["UI_HINGE"] == "open" ? .pi : 0
                sleep(3)
            }
        #endif
    }

    /// Scrolls the screen's list up until all of `element` is on screen. Each step drags the list
    /// by half its height and holds before lifting, so the list stops there; a swipe flings it on
    /// and can carry the element past.
    func scroll(to element: XCUIElement) {
        let list = collectionViews.firstMatch
        XCTAssertTrue(list.waitForExistence(timeout: 5), "the screen shows a list")
        _ = element.waitForExistence(timeout: 2)
        drag(list, until: { self.isOnScreen(element) })
        XCTAssertTrue(isOnScreen(element), "\(element) is on screen")
    }

    /// Scrolls an onboarding page to its end, which enables its button, and taps the button.
    /// The page keeps the button disabled until its last point has been on screen.
    func continuePage(_ id: String) {
        XCTAssertTrue(staticTexts[id].waitForExistence(timeout: 10), "the \(id) page is on screen")
        let button = buttons["\(id).button"]
        drag(scrollViews.firstMatch, until: { button.isEnabled })
        XCTAssertTrue(button.isEnabled, "scrolling to the end of \(id) enables its button")
        button.tap()
    }

    /// Opens one of the app's own pages from Settings and closes it again.
    func openAndClose(_ page: String) {
        let row = buttons["settings.\(page)"]
        scroll(to: row)
        row.tap()
        XCTAssertTrue(staticTexts[page].waitForExistence(timeout: 5), "\(page) opens from Settings")
        let close = buttons["\(page).button"]
        XCTAssertTrue(close.isEnabled, "\(page) closes at any time when opened from Settings")
        close.tap()
        XCTAssertTrue(waitUntil { !self.staticTexts[page].exists }, "\(page) closes")
    }

    /// Goes back from a page pushed in Settings. iOS 26 and later name the back button BackButton;
    /// on the iPhone Duo's cover screen it sits in the bar beside the page, outside the navigation
    /// bar. iOS 18 only labels it with the previous title, as the first button in the navigation bar.
    func goBack() {
        let named = buttons["BackButton"]
        let inBar = navigationBars.buttons.firstMatch
        if !waitUntil(timeout: 3, { named.exists || inBar.exists }) { revealBars(named) }
        (named.exists ? named : inBar).tap()
    }

    /// Taps a button in the navigation bar, such as Settings' Done.
    func tapBarButton(_ id: String) {
        let button = buttons[id]
        revealBars(button)
        button.tap()
    }

    /// On the iPhone Duo's short cover screen, iOS hides the navigation bar once a list scrolls.
    /// Scrolls the list back toward its top until `element` shows again, at most 10 times.
    /// Waits a moment first, since a page that is still moving shows its bar a little later.
    private func revealBars(_ element: XCUIElement) {
        var steps = 0
        while !element.waitForExistence(timeout: 2), steps < 10 {
            let list = collectionViews.firstMatch
            guard list.waitForExistence(timeout: 2) else { return }
            let start = list.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.25))
            let end = list.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.75))
            start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .default, thenHoldForDuration: 0.2)
            steps += 1
        }
    }

    /// Drags `view` up by half its height, at most 30 times, until `done` is true.
    private func drag(_ view: XCUIElement, until done: () -> Bool) {
        let start = view.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.75))
        let end = view.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.25))
        var steps = 0
        while !done(), steps < 30 {
            start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .default, thenHoldForDuration: 0.2)
            steps += 1
        }
    }

    /// Whether all of `element` is on screen. An element with a sliver on screen counts as
    /// hittable, but a tap there can land on the screen's edge and do nothing. `exists` answers at
    /// once; asking whether a missing element is hittable retries for about two seconds.
    func isOnScreen(_ element: XCUIElement) -> Bool {
        element.exists && element.isHittable && windows.firstMatch.frame.contains(element.frame)
    }

    /// Waits up to `timeout` seconds for all of `element` to be on screen.
    func waitUntilOnScreen(_ element: XCUIElement, timeout: TimeInterval = 3) -> Bool {
        waitUntil(timeout: timeout) { self.isOnScreen(element) }
    }

    /// Waits up to `timeout` seconds for `condition` to hold.
    func waitUntil(timeout: TimeInterval = 5, _ condition: () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() {
            if Date() > deadline { return false }
            RunLoop.current.run(until: Date().addingTimeInterval(0.2))
        }
        return true
    }
}
