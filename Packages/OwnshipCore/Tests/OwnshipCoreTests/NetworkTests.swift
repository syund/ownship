// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Testing

@testable import OwnshipCore

struct NetworkTests {
    private func interface(_ name: String, _ address: String, _ netmask: String) throws -> InterfaceAddress {
        InterfaceAddress(
            name: name, address: try #require(IPv4.parse(address)), netmask: try #require(IPv4.parse(netmask)))
    }

    @Test func parseAndFormatRoundTrip() {
        #expect(IPv4.parse("172.20.10.1") == 0xAC14_0A01)
        #expect(IPv4.string(0xAC14_0A01) == "172.20.10.1")
    }

    @Test(arguments: ["172.20.10", "abc", ""])
    func parseRejectsMalformed(_ text: String) {
        #expect(IPv4.parse(text) == nil)
    }

    @Test func hotspotBroadcastIsDerivedFromItsMask() throws {
        let hotspot = try interface("bridge100", "172.20.10.1", "255.255.255.240")
        #expect(IPv4.preferredBroadcast(from: [hotspot]) == "172.20.10.15")
    }

    @Test func hotspotIsPreferredOverWiFi() throws {
        let wifi = try interface("en0", "192.168.1.20", "255.255.255.0")
        let hotspot = try interface("bridge100", "172.20.10.1", "255.255.255.240")
        #expect(IPv4.preferredBroadcast(from: [wifi, hotspot]) == "172.20.10.15")
        #expect(IPv4.preferredBroadcast(from: [wifi]) == "192.168.1.255")
    }

    @Test func cellularAndPointToPointAreIgnored() throws {
        let cell = try interface("pdp_ip0", "10.1.2.3", "255.255.255.0")
        let tunnel = InterfaceAddress(name: "en5", address: try #require(IPv4.parse("10.0.0.2")), netmask: .max)
        #expect(IPv4.preferredBroadcast(from: [cell, tunnel]) == nil)
        #expect(IPv4.interface(reaching: cell.address + 1, from: [cell, tunnel]) == nil)
    }

    @Test func anAddressIsReachedOverItsOwnNetworkOrElseThePreferredOne() throws {
        let wifi = try interface("en0", "192.168.1.20", "255.255.255.0")
        let hotspot = try interface("bridge100", "172.20.10.1", "255.255.255.240")
        let onWiFi = try #require(IPv4.parse("192.168.1.30"))
        let elsewhere = try #require(IPv4.parse("10.0.0.5"))
        #expect(IPv4.interface(reaching: onWiFi, from: [wifi, hotspot]) == wifi)
        #expect(IPv4.interface(reaching: elsewhere, from: [wifi, hotspot]) == hotspot)
    }
}
