// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// The full-screen layout shared by onboarding and the notices reopened from Settings: a
/// title, the page's content, and one button at the bottom.
/// During onboarding the button stays disabled until the end of the content has been on screen,
/// because nothing else shows that a long page scrolls. From Settings it never waits.
struct InfoPage<Content: View>: View {
    /// Names the page's title and button for the UI tests.
    let id: String
    var symbol: String?
    var symbolColor: Color?
    let title: LocalizedStringKey
    /// The button that moves onboarding on. Nil in Settings, where the page is one of the
    /// others: its title is in the navigation bar, beside Back.
    var action: (title: LocalizedStringKey, run: () -> Void)?
    @ViewBuilder let content: Content
    @Environment(\.theme) private var theme
    @State private var readToEnd = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .largeTitle) private var symbolSize = 44.0

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    content
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 24)
                // Inside the scroll view, so its indicator sits at the screen edge, clear of the text.
                .padding(.horizontal, 24)
            }
            // Before the first layout the content has no height and nothing has been seen yet.
            .onScrollGeometryChange(for: Bool.self) { geometry in
                geometry.contentSize.height > 0 && geometry.visibleRect.maxY >= geometry.contentSize.height - 1
            } action: { _, atEnd in
                if atEnd { readToEnd = true }
            }
            if let action {
                Button(action: action.run) {
                    HStack {
                        if !readToEnd { Image(systemName: "arrow.down") }
                        Text(readToEnd ? action.title : "Scroll to the End to Continue")
                    }
                }
                .buttonStyle(PageButtonStyle())
                .disabled(!readToEnd)
                .accessibilityIdentifier("\(id).button")
                .padding(.horizontal, 24)
            }
        }
        .padding(.bottom, action == nil ? 0 : 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background { ThemeBackdrop(theme: theme) }
        .interactiveDismissDisabled(action != nil)
        .navigationTitle(title)
    }

    /// Centered, except at the accessibility text sizes, where a title runs to several lines.
    private var header: some View {
        let largeText = typeSize.isAccessibilitySize
        return VStack(alignment: largeText ? .leading : .center, spacing: 16) {
            if let symbol {
                Image(systemName: symbol)
                    .font(.system(size: symbolSize)).foregroundStyle(symbolColor ?? theme.accent)
                    .accessibilityHidden(true)
            }
            if action != nil {
                Text(title)
                    .font(theme.label(.largeTitle, weight: .bold)).foregroundStyle(theme.text)
                    .multilineTextAlignment(largeText ? .leading : .center)
                    .accessibilityIdentifier(id)
            }
        }
        .frame(maxWidth: .infinity, alignment: largeText ? .leading : .center)
    }
}

extension InfoPage where Content == InfoPoints {
    /// A page that is only a list of points.
    init(
        id: String, symbol: String? = nil, symbolColor: Color? = nil, title: LocalizedStringKey,
        points: [(String, LocalizedStringKey)], action: (title: LocalizedStringKey, run: () -> Void)? = nil
    ) {
        self.init(id: id, symbol: symbol, symbolColor: symbolColor, title: title, action: action) {
            InfoPoints(points: points)
        }
    }
}
