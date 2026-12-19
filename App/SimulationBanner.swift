// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// Amber in every theme, so a simulated position never passes for a real one.
struct SimulationBanner: View {
    @Environment(OwnshipModel.self) private var model
    @Environment(\.theme) private var theme

    var body: some View {
        VStack(spacing: 2) {
            Text("SIMULATED POSITION · NOT REAL").font(theme.label(.headline, weight: .bold))
            Text(
                !model.running
                    ? "START will send \(model.simulatedLocationName), not your real position"
                    : model.status == .simulating && model.hasReceiver
                        ? "Sending \(model.simulatedLocationName) to your EFB app"
                        : "Simulating \(model.simulatedLocationName), not your real position"
            )
            .font(theme.label(.footnote))
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity).padding(10)
        .background(Theme.simulationFill, in: .rect(cornerRadius: 12))
        .foregroundStyle(Theme.simulationText)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("simulationBanner")
    }
}
