// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

/// The pages Settings opens, as its navigation path holds them. A notice on the main screen
/// can open one directly.
enum SettingsPage: Hashable {
    case connection, display, appearance, background, simulation
    /// How Ownship Works, and the help pages it links to.
    case guide, notInForeFlight, adsbReceiver
    case safety, privacy
    /// The theme lists under Appearance: the single theme, or the day and night themes.
    case theme, dayTheme, nightTheme
}
