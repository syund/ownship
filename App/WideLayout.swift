// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// The main screen in a wide window, such as the unfolded iPhone Duo: the state and the numbers
/// in one column at phone width, and the picture with its messages in the other, so neither
/// runs across the fold. The dock stays across the bottom.
struct WideLayout: View {
    @Binding var showSettings: Bool
    @Binding var showLocationPage: Bool
    @Binding var showThemeChoice: Bool
    let openConnectionSettings: () -> Void
    @Environment(OwnshipModel.self) private var model
    @Environment(\.theme) private var theme

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 0) {
                VStack(spacing: 16) {
                    StatusBanner()
                    if model.simulating { SimulationBanner() }
                    FixGrid()
                }
                .padding([.horizontal, .top])
                .frame(maxWidth: .infinity)

                ZStack(alignment: .top) {
                    // Equatable, so updates elsewhere on the screen do not redraw the illustration.
                    ThemeScenery(theme: theme, sending: model.running && !model.status.isHeld).equatable()
                        // Fades into the backdrop beside the numbers instead of ending in a cut.
                        .mask {
                            LinearGradient(
                                stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.2)],
                                startPoint: .leading, endPoint: .trailing)
                        }
                        .ignoresSafeArea(edges: .horizontal)
                    Notices(openConnectionSettings: openConnectionSettings, showThemeChoice: $showThemeChoice)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.top, 12)
            }

            Dock(showSettings: $showSettings, showLocationPage: $showLocationPage)
        }
    }
}
