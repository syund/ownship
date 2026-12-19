// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// `-uiTesting YES`, passed by the UI tests. Release builds ignore it, so a shipped app never
/// forgets its settings at launch.
enum UITesting {
    static let isActive: Bool = {
        #if DEBUG
            UserDefaults.standard.bool(forKey: "uiTesting")
        #else
            false
        #endif
    }()

    /// Makes each launch a fresh install, so no test depends on what an earlier one left
    /// behind. Animations are off, which makes the tests faster and steadier, and so is the
    /// Live Activity, whose Dynamic Island would cover the top of the screen. Runs before
    /// anything reads a setting.
    static func prepare() {
        guard isActive else { return }
        if let id = Bundle.main.bundleIdentifier { UserDefaults.standard.removePersistentDomain(forName: id) }
        UserDefaults.standard.set(false, forKey: "liveActivityEnabled")
        UIView.setAnimationsEnabled(false)
    }
}
