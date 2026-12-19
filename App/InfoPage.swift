// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// The full-screen layout shared by onboarding and the notices reopened from Settings: a
/// title, a list of points, and one button at the bottom.
/// During onboarding the button stays disabled until the last point has been on screen,
/// because nothing else shows that a long page scrolls. From Settings it never waits.
struct InfoPage: View {
    /// Names the page's title and button for the UI tests.
    let id: String
    var symbol: String?
    var symbolColor: Color?
    let title: LocalizedStringKey
    /// SF Symbol name and text.
    let points: [(String, LocalizedStringKey)]
    /// The button that moves onboarding on. Nil when reviewing from Settings: the page then
    /// shows Close and cannot be swiped away by accident during onboarding.
    var action: (title: LocalizedStringKey, run: () -> Void)?
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @State private var readToEnd = false
    @ScaledMetric(relativeTo: .largeTitle) private var symbolSize = 44.0

    private var waitingForScroll: Bool { action != nil && !readToEnd }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let symbol {
                        Image(systemName: symbol)
                            .font(.system(size: symbolSize)).foregroundStyle(symbolColor ?? theme.accent)
                            .accessibilityHidden(true)
                    }
                    Text(title)
                        .font(theme.label(.largeTitle, weight: .bold)).foregroundStyle(theme.text)
                        .accessibilityIdentifier(id)
                    ForEach(points.indices, id: \.self) { index in
                        let (symbol, text) = points[index]
                        HStack(alignment: .top, spacing: 14) {
                            Image(systemName: symbol).font(.title3).foregroundStyle(theme.accent).frame(width: 28)
                                .accessibilityHidden(true)
                            Text(text).font(theme.label(.body)).foregroundStyle(theme.text)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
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
            Button(action: runAction) {
                HStack {
                    if waitingForScroll { Image(systemName: "arrow.down") }
                    Text(waitingForScroll ? "Scroll to the End to Continue" : action?.title ?? "Close")
                }
            }
            .buttonStyle(PageButtonStyle())
            .disabled(waitingForScroll)
            .accessibilityIdentifier("\(id).button")
            .padding(.horizontal, 24)
        }
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background { ThemeBackdrop(theme: theme) }
        .interactiveDismissDisabled(action != nil)
    }

    private func runAction() {
        if let action { action.run() } else { dismiss() }
    }
}
