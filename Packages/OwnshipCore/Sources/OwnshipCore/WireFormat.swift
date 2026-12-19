// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

/// How a listened-to port's datagrams are read.
public enum WireFormat: Hashable, Sendable {
    /// Binary GDL90 frames, from a Stratux, Sentry or similar receiver.
    case gdl90
    /// `XGPS` text, from a simulator or another phone app.
    case xgps
}
