// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

public enum ForeignTrafficParser {
    public static let gdl90Port: UInt16 = 4000

    private static let ownshipReportID: UInt8 = 0x0A
    private static let foreFlightID: UInt8 = 0x65

    /// Message IDs from the GDL90 spec and the ForeFlight and Stratux extensions that say
    /// nothing about whether the sender has a position: heartbeats, uplinks, traffic, AHRS,
    /// status, and the like.
    private static let readableIDs: Set<UInt8> = [
        0x00, 0x02, 0x07, 0x09, 0x0B, 0x14, 0x1E, 0x1F,
        0x4C, 0x53, 0x65, 0xCC,
    ]

    /// GDL90 frames are 0x7E-delimited with 0x7D escaping. A Sentry sends only message IDs
    /// outside the public spec (its stream is unreadable without ForeFlight), so a checksummed
    /// frame with an unknown ID counts as ownship: a device is plainly feeding the EFB, and
    /// "Send anyway" covers the case where it has no GPS. The CRC is checked only for those
    /// frames, so stray datagrams on the port can't pause sending.
    public static func gdl90(_ datagram: [UInt8]) -> [ForeignTraffic] {
        var result: [ForeignTraffic] = []
        for var frame in datagram.split(separator: 0x7E, omittingEmptySubsequences: true).map(Array.init) {
            frame = unescape(frame)
            guard frame.count >= 3 else { continue }
            switch frame[0] {
            case ownshipReportID:
                result.append(.ownship)
            case foreFlightID where frame.count >= 35 && frame[1] == 0:
                // ID 0x65, sub-ID, version, 8-byte serial, 8-byte short name, 16-byte long name.
                let long = text(frame[19..<35])
                let short = text(frame[11..<19])
                if let name = long.isEmpty ? (short.isEmpty ? nil : short) : long { result.append(.deviceName(name)) }
            case let id where !readableIDs.contains(id) && hasValidCRC(frame):
                result.append(.ownship)
            default:
                break
            }
        }
        return result
    }

    /// The GDL90 spec's table-driven CRC-16-CCITT, sent least significant byte first.
    private static let crcTable: [UInt16] = (0..<256).map { i in
        var crc = UInt16(i) << 8
        for _ in 0..<8 { crc = crc & 0x8000 != 0 ? (crc << 1) ^ 0x1021 : crc << 1 }
        return crc
    }

    private static func hasValidCRC(_ frame: [UInt8]) -> Bool {
        var crc: UInt16 = 0
        for byte in frame.dropLast(2) { crc = crcTable[Int(crc >> 8)] ^ (crc << 8) ^ UInt16(byte) }
        return frame[frame.count - 2] == UInt8(crc & 0xFF) && frame[frame.count - 1] == UInt8(crc >> 8)
    }

    /// `XGPS<name>,lon,lat,alt,track,speed`.
    public static func xgps(_ datagram: [UInt8]) -> ForeignTraffic? {
        let message = String(decoding: datagram, as: UTF8.self)
        guard message.hasPrefix("XGPS") else { return nil }
        return .deviceName(String(message.dropFirst(4).prefix { $0 != "," }))
    }

    private static func unescape(_ frame: [UInt8]) -> [UInt8] {
        var out: [UInt8] = []
        var escaped = false
        for byte in frame {
            if escaped {
                out.append(byte ^ 0x20)
                escaped = false
            } else if byte == 0x7D {
                escaped = true
            } else {
                out.append(byte)
            }
        }
        return out
    }

    private static func text(_ bytes: ArraySlice<UInt8>) -> String {
        String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self).trimmingCharacters(in: .whitespaces)
    }
}
