// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

#if DEBUG
    import Foundation

    /// Stand-ins for App Store screenshots, read from launch arguments. They exist only in Debug
    /// builds, so a released app can never show an invented altitude or receiver.
    nonisolated enum ScreenshotOverride {
        /// `-screenshotAltitude <meters>`. The iOS simulator's location has no altitude.
        static let altitude = number("screenshotAltitude")
        /// `-screenshotLatitude <degrees>` and `-screenshotLongitude <degrees>`: a fixed position in
        /// place of the simulator's moving one, which keeps its track and speed. A negative value
        /// leads with a space, or it reads as another option.
        static let latitude = number("screenshotLatitude")
        static let longitude = number("screenshotLongitude")
        /// `-screenshotReceiver <name>`, shown in place of the devices found on the network.
        static let receiver = UserDefaults.standard.string(forKey: "screenshotReceiver")
        /// `-screenshotSettingsPage connection|display|appearance|language|background|simulation`: Settings
        /// opens at that page. Use with `--open-settings`.
        static let settingsPath: [SettingsPage] =
            switch UserDefaults.standard.string(forKey: "screenshotSettingsPage") {
            case "connection": [.connection]
            case "display": [.display]
            case "appearance": [.appearance]
            case "language": [.language]
            case "background": [.background]
            case "simulation": [.simulation]
            default: []
            }

        private static func number(_ key: String) -> Double? {
            UserDefaults.standard.object(forKey: key) == nil ? nil : UserDefaults.standard.double(forKey: key)
        }
    }
#endif
