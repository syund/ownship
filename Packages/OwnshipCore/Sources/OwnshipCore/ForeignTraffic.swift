// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

/// What another position sender puts on the wire. A Stratux or Sentry sends GDL90 to port 4000;
/// a simulator or another phone app sends the same `XGPS` text this app sends, to port 49002.
public enum ForeignTraffic: Equatable {
    case ownship
    case deviceName(String)
}
