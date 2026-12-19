// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// A golden-age travel poster: a bare-metal propliner climbing out past an Art Deco control
/// tower that rises out of the clouds, with a banded sky behind. `climb` (0 to 1) lifts and
/// pitches up the plane when sending starts. Drawn in a 440 x 340 box, scaled to the
/// width and resting on the bottom edge. Where less than that height shows, the plane comes down
/// to the clouds, and the plane and tower shrink if they still do not fit.
struct TravelPoster: View, Animatable {
    var climb: CGFloat
    var animatableData: CGFloat {
        get { climb }
        set { climb = newValue }
    }

    var body: some View {
        Canvas { c, size in
            let k = size.width / 440
            c.translateBy(x: 0, y: size.height - 340 * k)
            c.scaleBy(x: k, y: k)
            sky(&c)
            let top = 340 - size.height / k + 6
            let tower = max(0, min(1, (340 - top) / 200))
            c.draw(
                c.resolve(Image("SceneryTower")),
                in: CGRect(x: 92 - 28.5 * tower, y: 340 - 200 * tower, width: 57 * tower, height: 200 * tower))
            clouds(
                &c, base: 316,
                discs: [
                    (-6, 26), (30, 20), (62, 30), (92, 26), (122, 30), (162, 30), (204, 22), (246, 34),
                    (296, 26), (338, 40), (386, 28), (424, 34), (456, 24),
                ],
                color: Color(red: 0.79, green: 0.82, blue: 0.84))
            clouds(
                &c, base: 338,
                discs: [
                    (-14, 24), (22, 30), (58, 22), (80, 24), (106, 22), (136, 26), (176, 20),
                    (214, 28), (256, 22), (296, 30), (340, 24), (380, 32), (420, 24), (454, 28),
                ],
                color: Color(red: 0.97, green: 0.98, blue: 0.98))
            // The plane is 129 high and needs 38 above it to climb and pitch up, and its tail may dip into the clouds.
            let fit = max(0, min(1, (315 - top) / 167))
            var plane = c
            plane.translateBy(x: 124 + 150 * (1 - fit), y: max(52, top + 38 * fit))
            plane.scaleBy(x: fit, y: fit)
            plane.translateBy(x: 4 * climb, y: -22 * climb)
            plane.translateBy(x: 150, y: 64)
            plane.rotate(by: .degrees(-6 * climb))
            plane.translateBy(x: -150, y: -64)
            plane.draw(c.resolve(Image("SceneryPropliner")), in: CGRect(x: 0, y: 0, width: 300, height: 128.7))
        }
    }

    /// Flat horizontal bands that lighten toward the horizon, as on a screen-printed poster.
    private func sky(_ c: inout GraphicsContext) {
        for (top, opacity) in [(CGFloat(96), 0.3), (170, 0.55), (236, 0.8)] {
            c.fill(Path(CGRect(x: -10, y: top, width: 460, height: 360 - top)), with: .color(.white.opacity(opacity)))
        }
    }

    private func clouds(_ c: inout GraphicsContext, base: CGFloat, discs: [(CGFloat, CGFloat)], color: Color) {
        var p = Path(CGRect(x: -10, y: base - 4, width: 460, height: 360 - base))
        for (x, r) in discs {
            p.addEllipse(in: CGRect(x: x - r, y: base - r * 0.6 - r, width: r * 2, height: r * 2))
        }
        c.fill(p, with: .color(color))
    }
}
