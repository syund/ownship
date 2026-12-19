// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// Shows the first-launch page for `step`, in the order `OnboardingStep` gives.
struct Onboarding: View {
    /// Nil once onboarding is done; the last page then stays on screen while the cover
    /// slides away.
    let step: OnboardingStep?
    @State private var shown: OnboardingStep
    @Environment(OwnshipModel.self) private var model
    @AppStorage(SafetyNotice.acknowledgedKey) private var acknowledgedSafety = false
    @AppStorage(ThemeOffer.key) private var themeOffer = ThemeOffer.closed
    @AppStorage(ConnectionGuide.seenKey) private var seenGuide = false
    @AppStorage(OnboardingStep.askedLocalNetworkKey) private var askedLocalNetwork = false
    @AppStorage(OnboardingStep.askedLocationKey) private var askedLocation = false

    init(step: OnboardingStep?) {
        self.step = step
        _shown = State(initialValue: step ?? .safety)
    }

    var body: some View {
        Group {
            switch step ?? shown {
            case .safety:
                SafetyNotice {
                    acknowledgedSafety = true
                    themeOffer = .waitingForFirstSend
                }
            case .guide:
                ConnectionGuide { seenGuide = true }
            case .localNetwork:
                // iOS reports no answer to this prompt, so onboarding moves on and the prompt
                // appears over the Location page.
                LocalNetworkPermissionPage {
                    model.requestLocalNetwork()
                    askedLocalNetwork = true
                }
            case .location:
                // Onboarding ends here and the prompt appears over the main screen.
                LocationPermissionPage {
                    model.requestLocation()
                    askedLocation = true
                }
            }
        }
        .onChange(of: step) { _, next in
            if let next { shown = next }
        }
    }
}
