// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

struct OwnshipApp: App {
    @State private var model: OwnshipModel
    @Environment(\.scenePhase) private var scenePhase

    init() {
        UITesting.prepare()
        _model = State(initialValue: OwnshipModel())
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(model)
                .themed(model.activeThemeID.theme)
                .environment(\.locale, .app(model.language.rawValue))
                .task(id: pollsAppearance) { await pollAppearance() }
                .task { await TipStore.finishInterrupted() }
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active { model.recheckLocalNetwork() }
                }
                .transaction { if UITesting.isActive { $0.disablesAnimations = true } }
        }
    }

    /// Only a theme that follows the iPhone needs to know its appearance, and only while
    /// the app is on screen.
    private var pollsAppearance: Bool {
        scenePhase == .active && model.appearanceMode == .system
    }

    private func pollAppearance() async {
        guard pollsAppearance,
            let scene = UIApplication.shared.connectedScenes.lazy.compactMap({ $0 as? UIWindowScene }).first
        else { return }
        while !Task.isCancelled {
            model.refreshSystemAppearance(from: scene.screen)
            try? await Task.sleep(for: .seconds(2))
        }
    }
}
