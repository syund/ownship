// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

public enum UDPError: Error, Equatable, LocalizedError {
    case socket(Int32)
    case invalidAddress(String)
    case send(Int32)

    public var errorDescription: String? {
        switch self {
        case .socket(let e): return "Socket error: \(String(cString: strerror(e)))"
        case .invalidAddress(let a): return "Invalid IP address: \(a)"
        case .send(let e): return "Send failed: \(String(cString: strerror(e)))"
        }
    }
}
