// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import ActivityKit
import SwiftUI
import WidgetKit

typealias ActivityContext = ActivityViewContext<OwnshipActivityAttributes>

/// A stale activity means the app stopped refreshing it, so it must not claim to be sending.
extension ActivityContext {
    var theme: Theme { state.theme.theme }
    /// The Dynamic Island is black in every theme, so it takes a dark theme's status colors.
    var islandTint: Color { tint(on: theme.scheme == .dark ? theme : ThemeID.blackbird.theme) }
    func tint(on theme: Theme) -> Color {
        isStale ? theme.secondaryText : theme.color(for: state.status)
    }
    var symbol: String { isStale ? "location.slash.fill" : state.symbol }
    var headline: String {
        isStale ? String(localized: "Not sending (app stopped)", bundle: .strings(state.language)) : state.headline
    }
    var badge: String { isStale ? String(localized: "OFF", bundle: .strings(state.language)) : state.badge }
}

struct OwnshipLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: OwnshipActivityAttributes.self) { context in
            ActivityContentView(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    // The headline beside it says the same.
                    Image(systemName: context.symbol).foregroundStyle(context.islandTint)
                        .accessibilityHidden(true)
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(context.headline).font(.headline)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("\(context.state.detail) · Not for navigation").font(.caption)
                        .environment(\.locale, .app(context.state.language))
                }
            } compactLeading: {
                Image(systemName: context.symbol).foregroundStyle(context.islandTint)
                    .accessibilityLabel(context.headline)
            } compactTrailing: {
                Text(context.badge).font(.caption2.bold()).foregroundStyle(context.islandTint)
            } minimal: {
                Image(systemName: context.symbol).foregroundStyle(context.islandTint)
                    .accessibilityLabel(context.headline)
            }
        }
        .supplementalActivityFamilies([.small])
    }
}
