// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

public enum IPv4 {
    public static func parse(_ text: String) -> UInt32? {
        var addr = in_addr()
        guard inet_pton(AF_INET, text, &addr) == 1 else { return nil }
        return UInt32(bigEndian: addr.s_addr)
    }

    public static func string(_ value: UInt32) -> String {
        (0..<4).map { String((value >> UInt32(24 - 8 * $0)) & 0xFF) }.joined(separator: ".")
    }

    public static func broadcast(address: UInt32, netmask: UInt32) -> UInt32 {
        address | ~netmask
    }

    /// The Personal Hotspot appears as `bridge*`; a cockpit Wi-Fi router would appear as `en*`.
    /// The hotspot wins because it is the link the iPad is expected to use.
    public static func preferredBroadcast(from interfaces: [InterfaceAddress]) -> String? {
        preferredInterface(from: interfaces).map { string(broadcast(address: $0.address, netmask: $0.netmask)) }
    }

    public static func preferredInterface(from interfaces: [InterfaceAddress]) -> InterfaceAddress? {
        localLinks(among: interfaces).first
    }

    /// The hotspot or Wi-Fi interface that reaches `address`: the one whose network it is on, or
    /// else the preferred one. Nil when neither is up.
    public static func interface(reaching address: UInt32, from interfaces: [InterfaceAddress]) -> InterfaceAddress? {
        let links = localLinks(among: interfaces)
        return links.first { $0.address & $0.netmask == address & $0.netmask } ?? links.first
    }

    /// The hotspot, Wi-Fi and wired interfaces, preferred ones first. Never cellular or a VPN.
    private static func localLinks(among interfaces: [InterfaceAddress]) -> [InterfaceAddress] {
        func rank(_ name: String) -> Int? {
            if name.hasPrefix("bridge") { return 0 }
            if name == "en0" { return 1 }
            if name.hasPrefix("en") { return 2 }
            return nil
        }
        let ranked = interfaces.compactMap { interface in
            rank(interface.name).map { (interface: interface, rank: $0) }
        }
        return ranked.filter { $0.interface.netmask != UInt32.max }.sorted { $0.rank < $1.rank }.map(\.interface)
    }

    public static func activeInterfaces() -> [InterfaceAddress] {
        var head: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&head) == 0, let first = head else { return [] }
        defer { freeifaddrs(head) }

        var result: [InterfaceAddress] = []
        for ptr in sequence(first: first, next: { $0.pointee.ifa_next }) {
            let entry = ptr.pointee
            let flags = Int32(entry.ifa_flags)
            guard flags & IFF_UP != 0, flags & IFF_RUNNING != 0, flags & IFF_LOOPBACK == 0,
                let addr = entry.ifa_addr, let mask = entry.ifa_netmask,
                addr.pointee.sa_family == sa_family_t(AF_INET)
            else { continue }
            let ip = addr.withMemoryRebound(to: sockaddr_in.self, capacity: 1) {
                UInt32(bigEndian: $0.pointee.sin_addr.s_addr)
            }
            let nm = mask.withMemoryRebound(to: sockaddr_in.self, capacity: 1) {
                UInt32(bigEndian: $0.pointee.sin_addr.s_addr)
            }
            result.append(InterfaceAddress(name: String(cString: entry.ifa_name), address: ip, netmask: nm))
        }
        return result
    }

    /// For diagnostics only: "name=address" for every up IPv6 interface address.
    public static func ipv6Addresses() -> [String] {
        var head: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&head) == 0, let first = head else { return [] }
        defer { freeifaddrs(head) }
        var result: [String] = []
        for ptr in sequence(first: first, next: { $0.pointee.ifa_next }) {
            let entry = ptr.pointee
            guard Int32(entry.ifa_flags) & IFF_UP != 0, let addr = entry.ifa_addr,
                addr.pointee.sa_family == sa_family_t(AF_INET6)
            else { continue }
            var buf = [CChar](repeating: 0, count: Int(INET6_ADDRSTRLEN))
            let text: String? = addr.withMemoryRebound(to: sockaddr_in6.self, capacity: 1) {
                var a = $0.pointee.sin6_addr
                return inet_ntop(AF_INET6, &a, &buf, socklen_t(buf.count)).map { String(cString: $0) }
            }
            if let text { result.append("\(String(cString: entry.ifa_name))=\(text)") }
        }
        return result
    }
}
