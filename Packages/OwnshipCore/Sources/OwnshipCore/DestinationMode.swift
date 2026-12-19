// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

/// How the user picks where the position goes.
public enum DestinationMode: String, CaseIterable, Identifiable, Sendable {
    /// The IPv4 broadcast on the hotspot, plus every device found through Bonjour.
    case auto
    /// The addresses the user typed in.
    case manual

    public var id: String { rawValue }
}
