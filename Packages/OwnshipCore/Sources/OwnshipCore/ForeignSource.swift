// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

public struct ForeignSource: Equatable, Sendable {
    public var address: String
    /// What the source calls itself, if it said.
    public var name: String?

    public init(address: String, name: String?) {
        self.address = address
        self.name = name
    }
}
