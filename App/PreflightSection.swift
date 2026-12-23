// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// "Is everything ready": the permissions sending needs, and in Auto mode the devices found.
struct PreflightSection: View {
    @Environment(OwnshipModel.self) private var model
    @Environment(\.openURL) private var openURL

    var body: some View {
        Section {
            PreflightCheck(
                title: "Location", ok: model.locationAllowed && !model.preciseLocationOff,
                detail: model.locationAccess,
                fix: locationFix)
            PreflightCheck(
                title: "Local Network", ok: !model.localNetworkDenied,
                detail: model.localNetworkDenied
                    ? String(localized: "Off", bundle: .appStrings) : String(localized: "Allowed", bundle: .appStrings),
                fix: openSystemSettings)
            if model.mode == .auto {
                PreflightCheck(
                    title: "Devices Found", ok: !model.discoveredNames.isEmpty,
                    detail: model.discoveredNames.isEmpty
                        ? String(localized: "Not Found Yet", bundle: .appStrings)
                        : model.listed(model.discoveredNames),
                    fix: nil)
            }
        } header: {
            Text("Preflight")
        } footer: {
            if model.mode == .auto && model.discoveredNames.isEmpty {
                Text(
                    "Join your EFB device to this \(UIDevice.current.model)'s Personal Hotspot, then tap START. It appears here once found."
                )
            }
        }
    }

    /// iOS Settings has no Location choice for the app until it has asked, and START asks.
    private var locationFix: (() -> Void)? {
        if model.authorization == .notDetermined { return nil }
        return openSystemSettings
    }

    private func openSystemSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }
}
