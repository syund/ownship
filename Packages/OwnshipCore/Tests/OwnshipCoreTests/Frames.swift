// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

/// GDL90 frames as a Stratux or Sentry sends them.
enum Frames {
    /// A ForeFlight ID message carrying the device's long name.
    static func id(long: String) -> [UInt8] {
        var body: [UInt8] = [0x65, 0x00, 0x01] + [UInt8](repeating: 0, count: 8)
        body += Array("SENTRY".utf8) + [0, 0]
        body += Array(long.utf8) + [UInt8](repeating: 0, count: 16 - long.utf8.count)
        body += [0, 0, 0, 0, 0, 0]
        return [0x7E] + body + [0x7E]
    }

    static let ownship: [UInt8] = [0x7E, 0x0A] + [UInt8](repeating: 0x11, count: 26) + [0x7E]

    /// A frame as a Sentry sent it, captured from the wire: message ID 0x26, 7D-escaped, valid CRC.
    static let sentry: [UInt8] = [
        0x7E, 0x26, 0x00, 0xB1, 0x86, 0xD7, 0xF4, 0x3D, 0x9D, 0x69, 0xBA,
        0xEB, 0x2D, 0xB9, 0xE1, 0x01, 0x23, 0xD8, 0x1E, 0x63, 0x2F, 0xE2,
        0x7D, 0x5D, 0x7E,
    ]
}
