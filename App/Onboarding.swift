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
    /// Continue was tapped on the Connect page, and iOS may be showing its Local Network prompt.
    @State private var askingLocalNetwork = false
    @State private var promptAppeared = false
    @Environment(OwnshipModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(SafetyNotice.acknowledgedKey) private var acknowledgedSafety = false
    @AppStorage(FirstSendStep.key) private var firstSendStep = FirstSendStep.closed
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
                    firstSendStep = .waitingForFirstSend
                }
            case .connect:
                ConnectPage(onContinue: askLocalNetwork)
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
        .onChange(of: scenePhase) { _, phase in
            guard askingLocalNetwork else { return }
            if phase == .active { finishLocalNetwork() } else { promptAppeared = true }
        }
    }

    /// iOS reports no answer to this prompt, but the app is inactive while the prompt is up, so
    /// the page stays until it is active again. iOS shows no prompt when it already has an answer;
    /// the page then moves on after a moment.
    private func askLocalNetwork() {
        guard !askingLocalNetwork else { return }
        askingLocalNetwork = true
        model.requestLocalNetwork()
        Task {
            try? await Task.sleep(for: .seconds(1))
            if !promptAppeared { finishLocalNetwork() }
        }
    }

    private func finishLocalNetwork() {
        askingLocalNetwork = false
        askedLocalNetwork = true
    }
}
