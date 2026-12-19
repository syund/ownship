// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// The top edge of the dock; the aluminum theme's livery stripe lives here.
struct DockEdge: View {
    let theme: Theme
    /// Livery, not a status color, so it stays red whatever the theme's accent is.
    private static let liveryRed = Color(red: 0.78, green: 0.06, blue: 0.18)

    var body: some View {
        if theme.id == .aluminum {
            VStack(spacing: 3) {
                Rectangle().fill(Self.liveryRed).frame(height: 6)
                Rectangle().fill(theme.text).frame(height: 2)
            }
        } else {
            Rectangle().fill(theme.secondaryText.opacity(0.25)).frame(height: 1)
        }
    }
}
