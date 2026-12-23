// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

/// Where one second's packet goes, worked out from the settings and what is on the network.
public struct Destinations: Equatable, Sendable {
    /// Every address the packet goes to: none in Auto mode while no hotspot or Wi-Fi is up. Nil
    /// when a typed-in address is not a numeric one.
    public var hosts: [String]?
    /// The devices found on the link, by name.
    public var names: [String]
    /// The particular devices the packet goes to, by address: the name of a device found, or
    /// the address itself for one typed in. A broadcast is for whoever is there, so it is not
    /// listed.
    public var receivers: [String: String]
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
            guard link != nil else { return false }
            guard let scope = host.split(separator: "%").dropFirst().first else { return true }
            return String(scope) == link?.name
        }
        let onLinkHosts = onLink.values.sorted()
        names = onLink.keys.sorted()
        let namesByHost = Dictionary(discovered.map { ($1, $0) }, uniquingKeysWith: min)
        switch mode {
        case .auto:
            // A hotspot can be IPv6-only to clients, so broadcast alone may reach nobody.
            let broadcast = link.map { IPv4.string(IPv4.broadcast(address: $0.address, netmask: $0.netmask)) }
            let allNodes = multicast ? link.map { UDPSender.allNodes(on: $0.name) } : nil
            hosts = [broadcast, allNodes].compactMap(\.self) + onLinkHosts
            receivers = namesByHost.filter { host, _ in onLinkHosts.contains(host) }
            hasReceiver = !names.isEmpty || (multicast && link != nil)
            deviceCount = onLinkHosts.count
        case .manual:
            hosts = Self.typedHosts(in: unicastIP)
            receivers = Dictionary(
                (hosts ?? []).map { ($0, namesByHost[$0] ?? $0) }, uniquingKeysWith: { first, _ in first })
            hasReceiver = true
            deviceCount = hosts?.count ?? 0
        }
    }

    /// The addresses in typed-in text, or nil unless there is at least one and all are whole
    /// numeric addresses.
    public static func typedHosts(in text: String) -> [String]? {
        let hosts = text.split { $0 == "," || $0 == " " }.map(String.init)
        return !hosts.isEmpty && hosts.allSatisfy(UDPSender.isNumericHost) ? hosts : nil
    }

    /// The devices among the addresses that refused a packet. Auto's broadcast is refused until
    /// a device joins the hotspot, which is not a fault to report.
    public func receivers(among refused: [String]) -> [String] {
        refused.compactMap { receivers[$0] }
    }
}
