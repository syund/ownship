// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation
import Testing

@testable import OwnshipCore

@MainActor
struct OwnshipSourceMonitorTests {
    private let monitor = OwnshipSourceMonitor()

    @Test func anActiveSourceCarriesItsNameAndExpires() {
        monitor.handle(Frames.ownship, as: .gdl90, from: "192.168.1.1", now: t0)
        #expect(monitor.activeSource(at: t0) == ForeignSource(address: "192.168.1.1", name: nil))
        monitor.handle(Frames.id(long: "Sentry Mini"), as: .gdl90, from: "192.168.1.1", now: t0)
        #expect(monitor.activeSource(at: t0)?.name == "Sentry Mini")
        #expect(monitor.activeSource(at: at(OwnshipSourceMonitor.maxAge + 1)) == nil)
    }

    @Test func aSourceHeardBeforeTheClockWasSetBackExpires() {
        monitor.handle(Frames.ownship, as: .gdl90, from: "192.168.1.1", now: at(600))
        #expect(monitor.activeSource(at: t0) == nil)
        monitor.handle(Frames.ownship, as: .gdl90, from: "192.168.1.1", now: at(1))
        #expect(monitor.activeSource(at: at(1)) != nil, "its next packet counts again")
    }

    @Test func aNameWithoutOwnshipIsNotAConflict() {
        monitor.handle(Frames.id(long: "Sentry"), as: .gdl90, from: "192.168.1.1", now: t0)
        #expect(monitor.activeSource(at: t0) == nil)
    }

    @Test func anotherXGPSSenderIsAConflict() {
        monitor.handle(Array("XGPSMy Sim,1,2,3,4,5".utf8), as: .xgps, from: "192.168.1.7", now: t0)
        #expect(monitor.activeSource(at: t0) == ForeignSource(address: "192.168.1.7", name: "My Sim"))
    }

    /// Ports the system picks, so another app on this machine listening on 4000 or 49002, such
    /// as Ownship in a simulator, can't take the packets.
    @Test(.tags(.networking), .timeLimit(.minutes(1)), arguments: [WireFormat.gdl90, .xgps])
    func hearsASenderOnTheNetwork(_ format: WireFormat) async throws {
        monitor.start(gdl90Port: 0, xgpsPort: 0)
        defer { monitor.stop() }
        let port = try #require(monitor.listening[format], "couldn't open the \(format) port")
        let datagram = format == .gdl90 ? String(decoding: Frames.ownship, as: UTF8.self) : "XGPSMy Sim,1,2,3,4,5"
        let sender = try UDPSender()
        // Datagrams can be dropped, so it sends until one arrives, for up to 2 seconds.
        for _ in 0..<20 where monitor.activeSource() == nil {
            try sender.send(datagram, to: "127.0.0.1", port: port, over: [])
            try await Task.sleep(for: .milliseconds(100))
        }
        #expect(monitor.activeSource()?.address == "127.0.0.1")
    }
}
