// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI
import WidgetKit

/// The Live Activity outside the Dynamic Island: small on Apple Watch, or the Lock Screen's.
struct ActivityContentView: View {
    let context: ActivityContext
    @Environment(\.activityFamily) private var family

    var body: some View {
        switch family {
        case .small: SmallActivityView(context: context)
        default: LockScreenView(context: context)
        }
    }
}
