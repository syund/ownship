// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

/// Listens for other devices already sending ownship to ForeFlight on this network.
@MainActor
public final class OwnshipSourceMonitor {
    /// A source that goes quiet for this long no longer counts.
    public static let maxAge: TimeInterval = 5

    private struct Entry {
        var name: String?
        var ownshipAt: Date?
    }

    private var entries: [String: Entry] = [:]
    private var sources: [DispatchSourceRead] = []
    private var ownAddresses: Set<String> = []

    public init() {}

    /// The ports being listened on, by what arrives there. A port that could not be opened is
    /// missing.
    public private(set) var listening: [WireFormat: UInt16] = [:]

    /// Port 0 asks the system for a free port; `listening` then says which one it chose.
    public func start(
        gdl90Port: UInt16 = ForeignTrafficParser.gdl90Port,
        xgpsPort: UInt16 = UDPSender.foreFlightPort
    ) {
        guard sources.isEmpty else { return }
        refreshOwnAddresses()
        for (format, port) in [(WireFormat.gdl90, gdl90Port), (.xgps, xgpsPort)] {
            let listener = Self.listen(on: port) { [weak self] bytes, address in
                self?.handle(bytes, as: format, from: address, now: Date())
            }
            if let listener {
                sources.append(listener.source)
                listening[format] = listener.port
            }
        }
    }

    public func stop() {
        for source in sources { source.cancel() }
        sources = []
        listening = [:]
        entries = [:]
    }

    private func refreshOwnAddresses() {
        ownAddresses = Set(IPv4.activeInterfaces().map { IPv4.string($0.address) })
    }

    /// The most recently heard source still sending ownship.
    public func activeSource(at now: Date = Date()) -> ForeignSource? {
        entries
            .compactMap { address, entry -> (String, Entry, Date)? in
                guard let at = entry.ownshipAt, abs(now.timeIntervalSince(at)) <= Self.maxAge else { return nil }
                return (address, entry, at)
            }
            .max { $0.2 < $1.2 }
            .map { ForeignSource(address: $0.0, name: $0.1.name) }
    }

    public func handle(_ bytes: [UInt8], as format: WireFormat, from address: String, now: Date) {
        // An interface that came up after `start()`, such as the hotspot, is not in the set yet.
        if !ownAddresses.contains(address), entries[address] == nil { refreshOwnAddresses() }
        // This device's own broadcast comes back on the shared port.
        guard !ownAddresses.contains(address) else { return }
        let traffic =
            switch format {
            case .gdl90: ForeignTrafficParser.gdl90(bytes)
            case .xgps: ForeignTrafficParser.xgps(bytes).map { [.ownship, $0] } ?? []
            }
        for item in traffic {
            switch item {
            case .ownship: entries[address, default: Entry()].ownshipAt = now
            case .deviceName(let name): entries[address, default: Entry()].name = name.isEmpty ? nil : name
            }
        }
    }

    /// SO_REUSEPORT lets ForeFlight-style listeners and this socket share the port.
    private static func listen(
        on port: UInt16,
        handler: @escaping @MainActor ([UInt8], String) -> Void
    ) -> (source: DispatchSourceRead, port: UInt16)? {
        let fd = socket(AF_INET, SOCK_DGRAM, 0)
        guard fd >= 0 else { return nil }
        var on: Int32 = 1
        let size = socklen_t(MemoryLayout<Int32>.size)
        setsockopt(fd, SOL_SOCKET, SO_REUSEADDR, &on, size)
        setsockopt(fd, SOL_SOCKET, SO_REUSEPORT, &on, size)
        var addr = sockaddr_in()
        addr.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
        addr.sin_family = sa_family_t(AF_INET)
        addr.sin_port = port.bigEndian
        addr.sin_addr.s_addr = INADDR_ANY
        let bound = withUnsafePointer(to: &addr) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                Darwin.bind(fd, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        var boundLength = socklen_t(MemoryLayout<sockaddr_in>.size)
        let named = withUnsafeMutablePointer(to: &addr) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { getsockname(fd, $0, &boundLength) }
        }
        guard bound == 0, named == 0 else {
            close(fd)
            return nil
        }
        let source = DispatchSource.makeReadSource(fileDescriptor: fd, queue: .main)
        source.setEventHandler {
            var buffer = [UInt8](repeating: 0, count: 2048)
            var from = sockaddr_in()
            var length = socklen_t(MemoryLayout<sockaddr_in>.size)
            let n = withUnsafeMutablePointer(to: &from) {
                $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                    recvfrom(fd, &buffer, buffer.count, 0, $0, &length)
                }
            }
            guard n > 0 else { return }
            let bytes = Array(buffer.prefix(n))
            let address = IPv4.string(UInt32(bigEndian: from.sin_addr.s_addr))
            // The source delivers on the main queue.
            MainActor.assumeIsolated { handler(bytes, address) }
        }
        source.setCancelHandler { close(fd) }
        source.resume()
        return (source, UInt16(bigEndian: addr.sin_port))
    }
}
