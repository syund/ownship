// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import OwnshipCore
import SwiftUI

/// Glanceable by design: state first, then the numbers, then one big control at the bottom
/// where a thumb reaches it in turbulence. Everything else lives in Settings.
struct ContentView: View {
    @Environment(OwnshipModel.self) private var model
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.horizontalSizeClass) private var widthClass
    #if DEBUG
        /// `--open-settings` opens Settings at launch, for screenshots.
        @State private var showSettings = ProcessInfo.processInfo.arguments.contains("--open-settings")
    #else
        @State private var showSettings = false
    #endif
    /// Location was reset to "not asked" in iOS Settings after onboarding.
    @State private var showLocationPage = false
    #if DEBUG
        /// `--open-theme-choice` opens the theme choice at launch, for screenshots.
        @State private var showThemeChoice = ProcessInfo.processInfo.arguments.contains("--open-theme-choice")
    #else
        @State private var showThemeChoice = false
    #endif
    /// Where Settings opens; a notice can open it at the page that fixes the problem.
    #if DEBUG
        @State private var settingsPath = ScreenshotOverride.settingsPath
    #else
        @State private var settingsPath: [SettingsPage] = []
    #endif
    @AppStorage(SafetyNotice.acknowledgedKey) private var acknowledgedSafety = false
    @AppStorage(ThemeOffer.key) private var themeOffer = ThemeOffer.closed
    @AppStorage(ConnectionGuide.seenKey) private var seenGuide = false
    @AppStorage(OnboardingStep.askedLocalNetworkKey) private var askedLocalNetwork = false
    @AppStorage(OnboardingStep.askedLocationKey) private var askedLocation = false

    /// Location is asked for here only once: an "Allow Once" that expires later is asked for
    /// again on START, not with a page over the main screen.
    private var onboardingStep: OnboardingStep? {
        if !acknowledgedSafety { return .safety }
        if !seenGuide { return .guide }
        if !askedLocalNetwork { return .localNetwork }
        if askedLocation || model.authorization != .notDetermined { return nil }
        return .location
    }

    /// Read-only: the cover closes when the last page records its answer, never by a swipe.
    private var needsOnboarding: Binding<Bool> {
        Binding(get: { onboardingStep != nil }, set: { _ in })
    }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                scrollingLayout
            } else if widthClass == .regular {
                // A wide window, such as the unfolded iPhone Duo.
                ViewThatFits(in: .vertical) {
                    WideLayout(
                        showSettings: $showSettings, showLocationPage: $showLocationPage,
                        showThemeChoice: $showThemeChoice, openConnectionSettings: openConnectionSettings)
                    scrollingLayout
                }
            } else {
                ViewThatFits(in: .vertical) {
                    StandardLayout(
                        showSettings: $showSettings, showLocationPage: $showLocationPage,
                        showThemeChoice: $showThemeChoice, openConnectionSettings: openConnectionSettings)
                    scrollingLayout
                }
            }
        }
        .background { ThemeBackdrop(theme: theme) }
        .sheet(isPresented: $showSettings, onDismiss: { settingsPath = [] }) {
            SettingsView(path: $settingsPath).themed(theme)
        }
        .sheet(isPresented: $showThemeChoice) {
            ThemeChoicePage { themeOffer = .closed }.themed(theme)
        }
        .sheet(isPresented: $showLocationPage) {
            LocationPermissionPage(onContinue: allowLocationAndStart).themed(theme)
        }
        .onChange(of: model.authorization) { _, status in
            // "Ask Next Time" chosen in iOS Settings while sending: explain before iOS asks again.
            if status == .notDetermined && model.running { showLocationPage = true }
        }
        .onChange(of: model.hasSent) { _, sent in
            if sent && themeOffer == .waitingForFirstSend { themeOffer = .showing }
        }
        .fullScreenCover(isPresented: needsOnboarding) {
            Onboarding(step: onboardingStep).themed(theme)
        }
    }

    private var scrollingLayout: ScrollingLayout {
        ScrollingLayout(
            showSettings: $showSettings, showLocationPage: $showLocationPage,
            showThemeChoice: $showThemeChoice, openConnectionSettings: openConnectionSettings)
    }

    private func openConnectionSettings() {
        settingsPath = [.connection]
        showSettings = true
    }

    private func allowLocationAndStart() {
        showLocationPage = false
        model.requestLocation()
        model.start()
    }
}
