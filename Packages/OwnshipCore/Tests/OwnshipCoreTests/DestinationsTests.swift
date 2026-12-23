// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Testing

@testable import OwnshipCore

struct DestinationsTests {
    private let hotspot = InterfaceAddress(name: "bridge100", address: 0xAC14_0A01, netmask: 0xFFFF_FFF0)
    /// An iPad on the hotspot, and a Mac plugged in over USB, which is another link.
    private let found = ["iPad": "fe80::1%bridge100", "Mac": "fe80::2%en5"]

    private func auto(
        multicast: Bool = false, link: InterfaceAddress? = nil,
        discovered: [String: String] = [:]
    ) -> Destinations {
        Destinations(mode: .auto, unicastIP: "", multicast: multicast, link: link ?? hotspot, discovered: discovered)
    }

    private func manual(_ typed: String) -> Destinations {
        Destinations(mode: .manual, unicastIP: typed, multicast: false, link: hotspot, discovered: found)
    }

    @Test func autoBroadcastsOnTheHotspotAndAddsEachDeviceFoundOnIt() {
        let d = auto(discovered: found)
        #expect(d.hosts == ["172.20.10.15", "fe80::1%bridge100"])
        #expect(d.names == ["iPad"])
        #expect(d.hasReceiver)
        #expect(d.deviceCount == 1)
    }

    /// Bonjour can still list a device for a while after the hotspot or Wi-Fi is gone.
    @Test func autoSendsNowhereWithoutALink() {
        let d = Destinations(
            mode: .auto, unicastIP: "", multicast: true, link: nil,
            discovered: ["iPad": "172.20.10.2", "iPhone": "fe80::1%bridge100"])
        #expect(d.hosts == [])
        #expect(d.hasReceiver == false)
        #expect(d.deviceCount == 0)
    }

    @Test func aDeviceWithoutAScopeCountsAsOnTheLink() {
        #expect(auto(discovered: ["iPad": "172.20.10.2"]).hosts == ["172.20.10.15", "172.20.10.2"])
    }

    @Test func autoWithNothingFoundHasNoReceiver() {
        let d = auto()
        #expect(d.hasReceiver == false)
        #expect(d.names.isEmpty)
    }

    @Test func multicastReachesEveryDeviceOnTheLink() {
        let d = auto(multicast: true)
        #expect(d.hosts == ["172.20.10.15", "ff02::1%bridge100"])
        #expect(d.hasReceiver, "every device on the link counts as a receiver")
    }

    @Test(arguments: [
        ("172.20.10.2", ["172.20.10.2"]),
        ("172.20.10.2, fe80::1%lo0", ["172.20.10.2", "fe80::1%lo0"]),
        ("172.20.10.2 172.20.10.3", ["172.20.10.2", "172.20.10.3"]),
    ])
    func manualSendsToEveryTypedAddress(_ typed: String, _ expected: [String]) {
        let d = manual(typed)
        #expect(d.hosts == expected)
        #expect(d.hasReceiver)
        #expect(d.deviceCount == expected.count)
    }

    /// The broadcast has no route until a device joins, so only a device found is reported.
    @Test func aRefusedPacketIsReportedByDeviceNotByBroadcast() {
        let d = auto(multicast: true, discovered: found)
        #expect(d.receivers(among: ["172.20.10.15", "ff02::1%bridge100"]).isEmpty)
        #expect(d.receivers(among: ["172.20.10.15", "fe80::1%bridge100"]) == ["iPad"])
    }

    @Test func aRefusedTypedAddressIsReportedByNameWhenTheDeviceIsKnown() {
        let d = manual("172.20.10.2, fe80::2%en5")
        #expect(d.receivers(among: ["172.20.10.2", "fe80::2%en5"]) == ["172.20.10.2", "Mac"])
    }

    @Test(arguments: ["", "ipad.local", "172.20.10.2, ipad.local", "172.20.102"])
    func manualRefusesAnythingButNumericAddresses(_ typed: String) {
        let d = manual(typed)
        #expect(d.hosts == nil)
        #expect(d.deviceCount == 0)
    }
}
