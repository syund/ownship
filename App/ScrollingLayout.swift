// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// The main screen for the largest text sizes, and for a message that does not fit under the
/// numbers on a small iPhone. The picture goes and the middle scrolls; the state, the
/// simulation warning and STOP stay where they are.
struct ScrollingLayout: View {
    @Binding var showSettings: Bool
    @Binding var showLocationPage: Bool
    @Binding var showThemeChoice: Bool
    let openConnectionSettings: () -> Void
    @Environment(OwnshipModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let largeText = typeSize.isAccessibilitySize
        VStack(spacing: 0) {
            VStack(spacing: largeText ? 8 : 16) {
                StatusBanner()
                if model.simulating { SimulationBanner() }
            }
            .padding(.horizontal).padding(.top, largeText ? 8 : 16).padding(.bottom, 8)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)

            ScrollView {
                VStack(spacing: 8) {
                    // The numbers stay put when a message appears, unless they fill the screen
                    // and would hide it.
                    if largeText {
                        Notices(openConnectionSettings: openConnectionSettings, showThemeChoice: $showThemeChoice)
                    }
                    FixGrid().padding(.horizontal).padding(.top, 8)
                    if !largeText {
                        Notices(openConnectionSettings: openConnectionSettings, showThemeChoice: $showThemeChoice)
                    }
                }
                .padding(.bottom)
            }
            .scrollBounceBehavior(.basedOnSize)

            Dock(showSettings: $showSettings, showLocationPage: $showLocationPage)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
    }
}
