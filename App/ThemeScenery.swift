// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// The theme's illustration. It fills whatever space it is given and sits on top of the dock.
/// `sending` drives a short transition when sending starts or stops, and stays off while the
/// app is holding packets back.
struct ThemeScenery: View, Equatable {
    let theme: Theme
    var sending = false

    private let move = Animation.easeInOut(duration: 1.4)
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Equal values draw the same picture, so the environment is left out.
    static func == (a: Self, b: Self) -> Bool { a.theme == b.theme && a.sending == b.sending }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack(alignment: .bottom) {
                switch theme.id {
                case .blackbird:
                    // Seen from above: parked nose-up, and on START it swings level to fly right.
                    ZStack {
                        RadialGradient(
                            colors: [theme.accent.opacity(0.22), .clear], center: .bottom,
                            startRadius: 0, endRadius: h * 0.9)
                        SpeedLines(
                            width: w, height: h, planeWidth: planeWidth(w, h),
                            color: Color(red: 0.55, green: 0.62, blue: 0.72).opacity(0.3)
                        )
                        .opacity(sending ? 1 : 0)
                        Image(Self.isAprilFirst ? "SceneryU2" : "SceneryBlackbird").resizable().scaledToFit()
                            .frame(width: planeWidth(w, h), height: planeWidth(w, h) * 0.62)
                            .rotationEffect(.degrees(sending ? 0 : -90)).scaleEffect(sending ? 1 : 0.62)
                    }
                case .flightCenter:
                    let roofWidth = max(w * 1.1, min(w * 1.6, h / 0.375))
                    // The gull-wing roof in a 400 x 150 box, muted until sending. It is wider
                    // than the screen so the lobes fill it; the wingtips run off the edges.
                    let cream = Color(red: 0.95, green: 0.93, blue: 0.89)
                    ZStack(alignment: .bottom) {
                        GullWing(peak: 0.133, dip: 0.467).fill(sending ? cream : cream.opacity(0.30))
                        GullWing(peak: 0.40, dip: 0.667).fill(
                            sending
                                ? Color(red: 0.82, green: 0.08, blue: 0.22) : Color(red: 0.34, green: 0.10, blue: 0.14))
                        GullWing(peak: 0.40, dip: 0.667).stroke(
                            sending ? theme.accent : theme.accent.opacity(0.3), lineWidth: 2.5)
                        GullWing(peak: 0.64, dip: 0.84).fill(
                            sending
                                ? Color(red: 0.55, green: 0.04, blue: 0.15) : Color(red: 0.22, green: 0.07, blue: 0.10))
                    }
                    .frame(width: roofWidth, height: min(roofWidth * 0.375, h))
                case .goldenHour:
                    ZStack(alignment: .bottom) {
                        Circle().fill(
                            RadialGradient(
                                colors: [Color(red: 1, green: 0.82, blue: 0.54).opacity(0.55), .clear],
                                center: .center, startRadius: 0, endRadius: h * 0.7)
                        )
                        .frame(width: h * 1.4, height: h * 1.4).offset(y: sending ? h * 0.45 : h * 0.62)
                        Circle().fill(Color(red: 1, green: 0.91, blue: 0.72))
                            .frame(width: h * 0.62, height: h * 0.62).offset(y: sending ? -h * 0.02 : h * 0.30)
                        Ridge(seed: 3, amplitude: h * 0.05).fill(Color(red: 0.29, green: 0.17, blue: 0.27)).frame(
                            height: h * 0.55)
                        Ridge(seed: 8, amplitude: h * 0.045).fill(Color(red: 0.17, green: 0.10, blue: 0.18)).frame(
                            height: h * 0.38)
                        Ridge(seed: 12, amplitude: h * 0.03).fill(theme.dock).frame(height: h * 0.2)
                    }
                case .aluminum:
                    TravelPoster(climb: sending ? 1 : 0)
                case .sectional:
                    SectionalChart(theme: theme)
                }
            }
            .frame(width: w, height: h, alignment: .bottom)
            .clipped()
            // With Reduce Motion, the two poses cross-fade instead of the picture moving.
            .id(reduceMotion ? sending : false)
            .transition(.opacity)
            .animation(reduceMotion ? .easeInOut(duration: 0.4) : move, value: sending)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// On April 1 the Blackbird theme flies a U-2 instead. Debug builds also take
    /// `-aprilFirst YES`, to see it on any other day.
    private static var isAprilFirst: Bool {
        #if DEBUG
            if UserDefaults.standard.bool(forKey: "aprilFirst") { return true }
        #endif
        let today = Calendar.current.dateComponents([.month, .day], from: .now)
        return today.month == 4 && today.day == 1
    }

    /// Wide enough to fill the screen when level, small enough that the parked, nose-up
    /// plane still fits the height.
    private func planeWidth(_ w: CGFloat, _ h: CGFloat) -> CGFloat {
        min(w * 0.92, (h - 20) / 0.62)
    }
}
