// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

/// Where one second's packet goes, worked out from the settings and what is on the network.
public struct Destinations: Equatable, Sendable {
    /// Every address the packet goes to. Nil when a typed-in address is not a numeric one.
    public var hosts: [String]?
    /// The devices found on the link, by name.
    public var names: [String]
    /// There is someone to send to: a device found, an address typed in, or every device on
    /// the link.
    public var hasReceiver: Bool
    /// How many devices the packet is addressed to, as the Live Activity counts them.
    public var deviceCount: Int

    /// - Parameters:
    ///   - unicastIP: The typed-in addresses, separated by commas or spaces. Several are allowed
    ///     because an IPv6-only hotspot client has rotating addresses.
    ///   - multicast: Also send to every IPv6 device on the link, so a client that Bonjour
    ///     misses still receives the position.
    ///   - link: The hotspot or Wi-Fi interface, if one is up.
    ///   - discovered: Devices found through Bonjour, as name to address.
    public init(
        mode: DestinationMode, unicastIP: String, multicast: Bool,
        link: InterfaceAddress?, discovered: [String: String]
    ) {
        // Discovery also sees devices on other links, such as a Mac over USB. Only the link's
        // own clients receive packets or are counted.
        let onLink = discovered.filter { _, host in
            guard let scope = host.split(separator: "%").dropFirst().first else { return true }
            return String(scope) == link?.name
        }
        let onLinkHosts = onLink.values.sorted()
        names = onLink.keys.sorted()
        switch mode {
        case .auto:
            // A hotspot can be IPv6-only to clients, so broadcast alone may reach nobody.
            let broadcast =
                link.map { IPv4.string(IPv4.broadcast(address: $0.address, netmask: $0.netmask)) }
                ?? IPv4.hotspotDefaultBroadcast
            let allNodes = multicast ? link.map { [UDPSender.allNodes(on: $0.name)] } ?? [] : []
            hosts = [broadcast] + allNodes + onLinkHosts
            hasReceiver = !names.isEmpty || (multicast && link != nil)
            deviceCount = onLinkHosts.count
        case .manual:
            let targets = unicastIP.split { $0 == "," || $0 == " " }.map(String.init)
            hosts = !targets.isEmpty && targets.allSatisfy(UDPSender.isNumericHost) ? targets : nil
            hasReceiver = true
            deviceCount = hosts?.count ?? 0
        }
    }
}
