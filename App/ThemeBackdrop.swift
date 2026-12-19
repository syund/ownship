// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// Just the theme's gradient. The scenery is separate (`ThemeScenery`) so it can live in the
/// empty space between the data and the controls instead of behind them.
struct ThemeBackdrop: View {
    let theme: Theme

    var body: some View {
        LinearGradient(colors: theme.backdrop, startPoint: .top, endPoint: .bottom).ignoresSafeArea()
    }
}
