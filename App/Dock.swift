// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import OwnshipCore
import SwiftUI

/// Where packets go, how many, Settings, and the one big control.
struct Dock: View {
    @Binding var showSettings: Bool
    @Binding var showLocationPage: Bool
    @Environment(OwnshipModel.self) private var model
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize

    private var destinationText: String {
        if let other = model.otherSender {
            return String(localized: "Paused · \(other.displayName) is sending", bundle: .appStrings)
        }
        if let sentence = model.status.sentence(.appStrings) { return sentence }
        if model.destinationSummary.isEmpty {
            return String(localized: "Looking for your EFB device…", bundle: .appStrings)
        }
        // Only a valid fix is sent; until then the device is found but receives nothing.
        if model.validity != .valid {
            return String(localized: "Waiting for GNSS · \(model.destinationSummary)", bundle: .appStrings)
        }
        return String(localized: "Sending to \(model.destinationSummary)", bundle: .appStrings)
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(destinationText)
                        .contentTransition(.opacity).animation(.default, value: destinationText)
                        .foregroundStyle(theme.text)
                        .accessibilityIdentifier("destination")
                    Text(
                        "\(model.packetsPerSecond.formatted(.number.precision(.fractionLength(1)))) packets/s · \(model.session.totalSent.formatted()) sent"
                    )
                    .foregroundStyle(theme.secondaryText)
                    .accessibilityIdentifier("packets")
                }
                .font(theme.number(.footnote, weight: .regular))
                .lineLimit(typeSize.isAccessibilitySize ? 2 : 1).minimumScaleFactor(0.8)
                Spacer(minLength: 0)
                Button("Settings", systemImage: "gearshape", action: openSettings)
                    .labelStyle(.iconOnly)
                    .font(.title2).foregroundStyle(theme.text)
                    .frame(width: 48, height: 44)
                    .contentShape(.rect)
                    .accessibilityIdentifier("settings")
            }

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
