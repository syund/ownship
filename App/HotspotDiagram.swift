// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// This device, joined to an EFB device by its Personal Hotspot. VoiceOver reads its labels as one.
struct HotspotDiagram: View {
    @Environment(\.theme) private var theme
    @ScaledMetric(relativeTo: .largeTitle) private var symbolSize = 64.0

    var body: some View {
        let device = UIDevice.current.model
        HStack(spacing: 10) {
            end(symbol: device == "iPad" ? "ipad" : "iphone") { Text(verbatim: device) }
            VStack(spacing: 6) {
                Image(systemName: "personalhotspot").font(.title3).accessibilityHidden(true)
                Line().stroke(style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [6, 7])).frame(height: 3)
                Text("Personal Hotspot").font(theme.label(.footnote)).multilineTextAlignment(.center)
            }
            .foregroundStyle(theme.accent)
            .frame(maxWidth: .infinity)
            end(symbol: "ipad.landscape") { Text("EFB device") }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }

    private func end(symbol: String, @ViewBuilder label: () -> Text) -> some View {
        VStack(spacing: 6) {
            Image(systemName: symbol).font(.system(size: symbolSize, weight: .light)).frame(height: symbolSize * 1.25)
                .accessibilityHidden(true)
            label().font(theme.label(.footnote, weight: .bold)).multilineTextAlignment(.center)
        }
        // The same width at both ends, so that the link between them is in the middle of the page.
        .frame(width: symbolSize * 1.45)
        .foregroundStyle(theme.text)
    }

    private nonisolated struct Line: Shape {
        func path(in rect: CGRect) -> Path {
            Path {
                $0.move(to: CGPoint(x: rect.minX, y: rect.midY))
                $0.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            }
        }
    }
}
