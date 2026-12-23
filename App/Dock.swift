// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// The one big control, with Settings beside it.
struct Dock: View {
    @Binding var showSettings: Bool
    @Binding var showLocationPage: Bool
    @Environment(OwnshipModel.self) private var model
    @Environment(\.theme) private var theme

    var body: some View {
        HStack(spacing: 12) {
            Button(action: startOrStop) {
                Text(model.running ? "STOP" : "START")
                    .font(theme.label(.title, weight: .bold)).frame(maxWidth: .infinity).padding(.vertical, 18)
                    .foregroundStyle(model.running ? theme.danger : theme.buttonText)
                    .background(model.running ? theme.dock : theme.buttonFill, in: .rect(cornerRadius: 14))
                    .overlay {
                        RoundedRectangle(cornerRadius: 14).stroke(theme.danger, lineWidth: model.running ? 3 : 0)
                    }
            }
            .buttonStyle(.plain)
            // Confirms the tap without a look at the screen.
            .sensoryFeedback(trigger: model.running) { _, running in running ? .start : .stop }
            .accessibilityIdentifier("startStop")

            Button("Settings", systemImage: "gearshape", action: openSettings)
                .labelStyle(.iconOnly)
                .font(.title2).foregroundStyle(theme.text)
                .frame(width: 48, height: 44)
                .contentShape(.rect)
                .accessibilityIdentifier("settings")
        }
        .padding([.horizontal, .top]).padding(.bottom, 8)
        // Decoration, so it runs under the iPhone Duo's side bar to the edge of the screen.
        .background { theme.dock.ignoresSafeArea(edges: [.horizontal, .bottom]) }
        .overlay(alignment: .top) { DockEdge(theme: theme).ignoresSafeArea(edges: .horizontal) }
    }

    private func openSettings() { showSettings = true }

    /// The first START explains Location before iOS asks for it.
    private func startOrStop() {
        if model.running {
            model.stop()
        } else if model.authorization == .notDetermined {
            showLocationPage = true
        } else {
            model.start()
        }
    }
}
