// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// The main screen when everything fits: the numbers at full size, the picture in what is
/// left, and messages floating over the picture.
struct StandardLayout: View {
    @Binding var showSettings: Bool
    @Binding var showLocationPage: Bool
    @Binding var showThemeChoice: Bool
    let openConnectionSettings: () -> Void
    @Environment(OwnshipModel.self) private var model
    @Environment(\.theme) private var theme

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 16) {
                StatusBanner()
                if model.simulating { SimulationBanner() }
                FixGrid()
            }
            .padding([.horizontal, .top])
            // The numbers get their full size first; the picture takes what is left.
            .layoutPriority(1)

            // Fills the empty middle and rests directly on the dock, never behind a control.
            ZStack(alignment: .top) {
                // Equatable, so updates elsewhere on the screen do not redraw the illustration.
                ThemeScenery(theme: theme, sending: model.running && !model.status.isHeld).equatable()
                    // Meets the dock edge to edge, under the iPhone Duo's side bar too.
                    .ignoresSafeArea(edges: .horizontal)
                Notices(openConnectionSettings: openConnectionSettings, showThemeChoice: $showThemeChoice).fixedSize(
                    horizontal: false, vertical: true)
            }
            .padding(.top, 12)

            Dock(showSettings: $showSettings, showLocationPage: $showLocationPage)
        }
    }
}
