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
    let openSettings: (SettingsPage) -> Void
    @Environment(OwnshipModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(FirstSendStep.key) private var firstSendStep = FirstSendStep.closed

    var body: some View {
        let largeText = typeSize.isAccessibilitySize
        let messagesFirst = largeText || firstSendStep.showsEnableCard(model)
        VStack(spacing: 0) {
            // On a short screen, such as the folded iPhone Duo's, the largest text up here would
            // leave no room to scroll the numbers, so it takes the largest size that does.
            ViewThatFits(in: .vertical) {
                header.dynamicTypeSize(...DynamicTypeSize.accessibility3)
                header.dynamicTypeSize(...DynamicTypeSize.accessibility2)
                header.dynamicTypeSize(...DynamicTypeSize.accessibility1)
                header.dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }
            .layoutPriority(1)

            ScrollView {
                VStack(spacing: 8) {
                    // The numbers stay put when a message appears, unless they fill the screen
                    // and would hide it, or it is the one-time setup step with its button at the end.
                    if messagesFirst {
                        Notices(openSettings: openSettings, showThemeChoice: $showThemeChoice)
                    }
                    FixGrid().padding(.horizontal).padding(.top, 8)
                    if !messagesFirst {
                        Notices(openSettings: openSettings, showThemeChoice: $showThemeChoice)
                    }
                }
                .padding(.bottom)
            }
            .scrollBounceBehavior(.basedOnSize)
            .frame(minHeight: largeText ? 200 : nil)

            Dock(showSettings: $showSettings, showLocationPage: $showLocationPage)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .layoutPriority(2)
        }
    }

    private var header: some View {
        let largeText = typeSize.isAccessibilitySize
        return VStack(spacing: largeText ? 8 : 16) {
            StatusBanner()
            if model.simulating { SimulationBanner() }
        }
        .padding(.horizontal).padding(.top, largeText ? 8 : 16).padding(.bottom, 8)
    }
}
