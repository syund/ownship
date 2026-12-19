// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation
import Testing

@testable import OwnshipCore

/// EFB users and other developers read the packet layout in the README. These fail when the
/// README and the packets disagree.
struct ReadmeTests {
    private static let readmeURL = URL(filePath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent().deletingLastPathComponent()
        .appending(path: "README.md")

    private func readme() throws -> String {
        try String(contentsOf: Self.readmeURL, encoding: .utf8)
    }

    @Test func thePacketLayoutIsTheOneDocumented() throws {
        let layout = try #require(
            try readme().firstMatch(of: /`XGPS(<name>[^`]*)`/), "README has no XGPS<name>,… layout")
        let documented = layout.1.split(separator: ",").map(String.init)

        var builder = PacketBuilder(deviceName: "N")
        let fix = Fix(
            latitude: 34.55, longitude: -80.11, altitude: 1200.1, horizontalAccuracy: 5,
            verticalAccuracy: 8, course: 359.05, speed: 55.6, timestamp: t0)
        let built = builder.packet(for: fix, at: t0)
        let packet = try #require(built)
        let sent = packet.dropFirst("XGPS".count).split(separator: ",").map(String.init)

        // What each documented field holds in this packet.
        let meaning = [
            "<name>": "N", "<lon>": "-80.110000", "<lat>": "34.550000", "<altitude m MSL>": "1200.1",
            "<track °true>": "359.05", "<groundspeed m/s>": "55.6",
        ]
        #expect(documented.map { meaning[$0] ?? "unknown field \($0)" } == sent)
    }

    @Test func thePortIsTheOneDocumented() throws {
        #expect(UDPSender.foreFlightPort == 49002)
        #expect(try readme().contains("port \(UDPSender.foreFlightPort)"))
    }
}
