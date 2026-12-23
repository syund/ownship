// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation
import Testing

@testable import OwnshipCore

@Suite(.tags(.networking))
struct UDPSenderTests {
    /// A loopback socket on a port the system picks, closed when the test ends.
    private final class Receiver {
        let fd: Int32
        let port: UInt16

        init() throws {
            let fd = socket(AF_INET, SOCK_DGRAM, 0)
            try #require(fd >= 0, "couldn't open a socket: errno \(errno)")
            var addr = sockaddr_in()
            addr.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
            addr.sin_family = sa_family_t(AF_INET)
            addr.sin_addr.s_addr = UInt32(0x7F00_0001).bigEndian
            var length = socklen_t(MemoryLayout<sockaddr_in>.size)
            let bound = withUnsafeMutablePointer(to: &addr) {
                $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                    Darwin.bind(fd, $0, length) == 0 && getsockname(fd, $0, &length) == 0
                }
            }
            if !bound { close(fd) }
            try #require(bound, "couldn't bind to loopback: errno \(errno)")
            self.fd = fd
            port = UInt16(bigEndian: addr.sin_port)
            var timeout = timeval(tv_sec: 2, tv_usec: 0)
            setsockopt(fd, SOL_SOCKET, SO_RCVTIMEO, &timeout, socklen_t(MemoryLayout<timeval>.size))
        }

        deinit { close(fd) }

        /// The next datagram, or nil after 2 seconds.
        func receive() -> String? {
            var buffer = [UInt8](repeating: 0, count: 128)
            let n = recv(fd, &buffer, buffer.count, 0)
            return n < 0 ? nil : String(decoding: buffer.prefix(n), as: UTF8.self)
        }
    }

    @Test func aDatagramArrivesOnLoopback() throws {
        let receiver = try Receiver()
        try UDPSender().send("XGPSTest,1,2,3,4,5", to: "127.0.0.1", port: receiver.port, over: [])
        #expect(receiver.receive() == "XGPSTest,1,2,3,4,5")
    }

    /// With only cellular up, the system would accept these and send them over it.
    @Test(arguments: ["172.20.10.15", "192.0.2.1", "2001:db8::1"])
    func nothingIsSentWithoutAHotspotOrWiFi(_ host: String) {
        let cellular = InterfaceAddress(name: "pdp_ip0", address: 0x0A01_0203, netmask: 0xFFFF_FF00)
        #expect(throws: UDPError.send(ENETUNREACH)) { try UDPSender().send("x", to: host, port: 9, over: [cellular]) }
    }

    /// Another interface may still have a route to the address; the packet must not take it.
    @Test func nothingIsSentOnceTheInterfaceIsGone() {
        let gone = InterfaceAddress(name: "bridge9999", address: 0xAC14_0A01, netmask: 0xFFFF_FFF0)
        #expect(throws: UDPError.send(ENETUNREACH)) {
            try UDPSender().send("x", to: "172.20.10.15", port: 9, over: [gone])
        }
    }

    @Test func aHostNameIsRefused() throws {
        #expect(throws: UDPError.invalidAddress("not-an-ip")) { try UDPSender().send("x", to: "not-an-ip", over: []) }
    }

    @Test(arguments: ["172.20.10.2", "::1", "ff02::1%lo0", "127.0.0.1%lo0"])
    func numericHostsAreAccepted(_ host: String) {
        #expect(UDPSender.isNumericHost(host))
    }

    /// A partial address would otherwise be filled in and sent to some other device.
    @Test(arguments: ["example.com", "", "172.20.102", "1", "0x7f.1", "172.20.10.2.5", "172.20.10.%en0"])
    func namesAndIncompleteAddressesAreNotNumericHosts(_ host: String) {
        #expect(UDPSender.isNumericHost(host) == false)
    }

    // Port 9 is the discard port: nothing on this machine is meant to receive these.
    @Test func anIPv6SendSucceeds() {
        #expect(throws: Never.self) { try UDPSender().send("XGPSTest,1,2,3,4,5", to: "::1", port: 9, over: []) }
    }

    /// Whether this host can send to the all-nodes group on loopback, tried with a socket of the
    /// test's own. Some CI virtual machines have no route for it, and every send there fails with
    /// "no route to host" whatever the sender does.
    static let loopbackRoutesAllNodes: Bool = {
        let fd = socket(AF_INET6, SOCK_DGRAM, 0)
        guard fd >= 0 else { return false }
        defer { close(fd) }
        var address = sockaddr_in6()
        address.sin6_len = UInt8(MemoryLayout<sockaddr_in6>.size)
        address.sin6_family = sa_family_t(AF_INET6)
        address.sin6_port = in_port_t(9).bigEndian
        address.sin6_scope_id = if_nametoindex("lo0")
        guard inet_pton(AF_INET6, "ff02::1", &address.sin6_addr) == 1 else { return false }
        // A send, not a connect: connect succeeds on those machines, and only the send fails.
        let byte: UInt8 = 0
        return withUnsafePointer(to: &address) { pointer in
            pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { destination in
                withUnsafeBytes(of: byte) { payload in
                    sendto(fd, payload.baseAddress, 1, 0, destination, socklen_t(MemoryLayout<sockaddr_in6>.size)) == 1
                }
            }
        }
    }()

    /// macOS needs no entitlement for multicast, so this checks the address and socket setup.
    @Test(.enabled(if: loopbackRoutesAllNodes, "this host has no IPv6 multicast route on loopback"))
    func anAllNodesMulticastSendSucceeds() {
        #expect(UDPSender.allNodes(on: "lo0") == "ff02::1%lo0")
        #expect(throws: Never.self) {
            try UDPSender().send("XGPSTest,1,2,3,4,5", to: UDPSender.allNodes(on: "lo0"), port: 9, over: [])
        }
    }
}
