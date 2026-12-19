// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import XCTest

/// START sends the simulated position and the main screen shows it; STOP stops. Packet contents
/// and the fix rules are tested in Packages/OwnshipCore.
@MainActor
final class SendingUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    /// The packets go to `::1`, this Mac's IPv6 loopback, so nothing leaves the machine. The app
    /// listens for other senders on IPv4 only; packets to 127.0.0.1 would come back to it as
    /// another device sending position, and it would pause.
    static let simulatedToLoopback =
        XCUIApplication.onboarded + [
            "-simulating", "YES", "-simulatedLocationID", "KATL", "-destinationMode", "manual", "-unicastIP", "::1",
        ]

    func testSendingASimulatedPosition() {
        let app = XCUIApplication.ownship(Self.simulatedToLoopback)
        let start = app.buttons["startStop"]
        let status = app.staticTexts["status"]
        let destination = app.staticTexts["destination"]
        let banner = app.staticTexts["simulationBanner"]
        let latitude = app.staticTexts["fix.latitude"]
        XCTAssertTrue(app.waitUntilOnScreen(start), "the main screen opens without onboarding")
        XCTAssertTrue(banner.label.hasPrefix("SIMULATED POSITION"), "the simulated position is labelled before START")
        XCTAssertEqual(latitude.label, "—")

        start.tap()
        XCTAssertTrue(
            app.waitUntil(timeout: 10) { destination.label == "Sending to ::1" },
            "sending starts once the check for other senders is done: \(destination.label)")
        XCTAssertEqual(start.label, "STOP")
        XCTAssertEqual(status.label, "SIMULATING", "a simulated position never looks like a real one")
        XCTAssertTrue(banner.label.contains("Sending KATL"), "the banner says what is being sent: \(banner.label)")
        XCTAssertNotNil(Double(latitude.label), "the grid shows the simulated latitude: \(latitude.label)")
        XCTAssertEqual(app.staticTexts["fix.groundspeed"].label, "0 kt", "a simulated position never moves")
        let packets = app.staticTexts["packets"]
        XCTAssertTrue(
            app.waitUntil(timeout: 5) { !packets.label.hasSuffix(" 0 sent") },
            "packets go out: \(packets.label)")

        start.tap()
        XCTAssertEqual(start.label, "START")
        XCTAssertEqual(status.label, "STOPPED")
        XCTAssertEqual(destination.label, "Not sending")
        XCTAssertEqual(latitude.label, "—", "STOP clears the fix")
    }
}
