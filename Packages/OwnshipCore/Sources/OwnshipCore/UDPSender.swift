// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

/// BSD datagram sockets rather than NWConnection: broadcast needs SO_BROADCAST, which
/// NWConnection does not expose. One socket per address family, chosen per destination.
public final class UDPSender {
    public static let foreFlightPort: UInt16 = 49002

    private let fd4: Int32
    private let fd6: Int32

    public init() throws {
        fd4 = try Self.makeSocket(AF_INET)
        do {
            fd6 = try Self.makeSocket(AF_INET6)
        } catch {
            close(fd4)
            throw error
        }
    }

    deinit {
        close(fd4)
        close(fd6)
    }

    private static func makeSocket(_ family: Int32) throws -> Int32 {
        let fd = socket(family, SOCK_DGRAM, 0)
        guard fd >= 0 else { throw UDPError.socket(errno) }
        var on: Int32 = 1
        let size = socklen_t(MemoryLayout<Int32>.size)
        // Without NOSIGPIPE a send on a dead interface can kill the app with SIGPIPE.
        guard setsockopt(fd, SOL_SOCKET, SO_NOSIGPIPE, &on, size) == 0 else {
            let e = errno
            close(fd)
            throw UDPError.socket(e)
        }
        setsockopt(fd, SOL_SOCKET, SO_BROADCAST, &on, size)
        if family == AF_INET6 {
            // Keeps multicast on the sending link even if a wider-scoped group is ever used.
            var hops: Int32 = 1
            setsockopt(fd, IPPROTO_IPV6, IPV6_MULTICAST_HOPS, &hops, size)
        }
        return fd
    }

    /// Every IPv6 device on one link, the IPv6 counterpart of a subnet broadcast. Routers never
    /// forward this group. Sending to it needs Apple's multicast networking entitlement.
    public static func allNodes(on interface: String) -> String {
        "ff02::1%\(interface)"
    }

    /// True for whole IPv4 or IPv6 addresses, including scoped ones like `fe80::1%en0`.
    public static func isNumericHost(_ host: String) -> Bool {
        var res: UnsafeMutablePointer<addrinfo>?
        guard resolve(host, port: foreFlightPort, into: &res) else { return false }
        freeaddrinfo(res)
        return true
    }

    private static func resolve(
        _ host: String, port: UInt16,
        into res: inout UnsafeMutablePointer<addrinfo>?
    ) -> Bool {
        // getaddrinfo treats an empty host as the wildcard address, which is never a valid target.
        guard !host.isEmpty else { return false }
        // Only IPv6 addresses take an interface scope. A discovered IPv4 host can still carry
        // one ("10.0.0.5%en0"), which getaddrinfo rejects.
        var host = host
        if !host.contains(":") {
            host = String(host.prefix { $0 != "%" })
            // getaddrinfo fills in a partial address, so "172.20.102" would send to 172.20.0.102.
            guard IPv4.parse(host) != nil else { return false }
        }
        var hints = addrinfo()
        hints.ai_flags = AI_NUMERICHOST
        hints.ai_socktype = SOCK_DGRAM
        return getaddrinfo(host, String(port), &hints, &res) == 0 && res != nil
    }

    /// Sends over the hotspot or Wi-Fi only. Left to itself, the system sends a packet for an
    /// address on no local network over cellular, and reports success.
    ///
    /// - Parameter interfaces: The interfaces that are up. With no hotspot or Wi-Fi among them,
    ///   only this device itself can be reached.
    public func send(
        _ text: String, to host: String, port: UInt16 = UDPSender.foreFlightPort, over interfaces: [InterfaceAddress]
    ) throws {
        var res: UnsafeMutablePointer<addrinfo>?
        guard Self.resolve(host, port: port, into: &res), let info = res?.pointee else {
            throw UDPError.invalidAddress(host)
        }
        defer { freeaddrinfo(res) }

        let bytes = Array(text.utf8)
        let fd = info.ai_family == AF_INET6 ? fd6 : fd4
        try bind(fd, toInterfaceReaching: info, from: interfaces)
        let sent = sendto(fd, bytes, bytes.count, 0, info.ai_addr, info.ai_addrlen)
        guard sent == bytes.count else { throw UDPError.send(errno) }
    }

    /// Ties the socket to the interface the next packet must leave by, so no other one can carry it.
    private func bind(_ fd: Int32, toInterfaceReaching info: addrinfo, from interfaces: [InterfaceAddress]) throws {
        let link: InterfaceAddress?
        let isLoopback: Bool
        // The address already names its interface.
        var isScoped = false
        if info.ai_family == AF_INET6 {
            let address = info.ai_addr.withMemoryRebound(to: sockaddr_in6.self, capacity: 1) { $0.pointee }
            link = IPv4.preferredInterface(from: interfaces)
            isLoopback = withUnsafeBytes(of: address.sin6_addr) {
                $0.elementsEqual([UInt8](repeating: 0, count: 15) + [1])
            }
            isScoped = address.sin6_scope_id != 0
        } else {
            let address = info.ai_addr.withMemoryRebound(to: sockaddr_in.self, capacity: 1) {
                UInt32(bigEndian: $0.pointee.sin_addr.s_addr)
            }
            link = IPv4.interface(reaching: address, from: interfaces)
            isLoopback = address >> 24 == 127
        }
        // 0 leaves the choice to the system.
        var index: UInt32 = 0
        if !isLoopback, !isScoped {
            index = link.map { if_nametoindex($0.name) } ?? 0
            guard index != 0 else { throw UDPError.send(ENETUNREACH) }
        }
        let (level, option) = info.ai_family == AF_INET6 ? (IPPROTO_IPV6, IPV6_BOUND_IF) : (IPPROTO_IP, IP_BOUND_IF)
        guard setsockopt(fd, level, option, &index, socklen_t(MemoryLayout<UInt32>.size)) == 0 else {
            throw UDPError.send(errno)
        }
    }
}
