// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// A ragged ridgeline, the same for the same `seed`.
nonisolated struct Ridge: Shape {
    let seed: Int
    let amplitude: CGFloat
    func path(in rect: CGRect) -> Path {
        var p = Path()
        var state = UInt64(seed) &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        var y = rect.minY + amplitude * 3
        p.move(to: CGPoint(x: 0, y: rect.maxY))
        p.addLine(to: CGPoint(x: 0, y: y))
        let steps = 28
        for i in 1...steps {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            let r = CGFloat(state >> 33) / CGFloat(UInt64(1) << 31) - 0.5
            y = min(max(y + r * amplitude * 2, rect.minY), rect.minY + amplitude * 6)
            p.addLine(to: CGPoint(x: rect.width * CGFloat(i) / CGFloat(steps), y: y))
        }
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}
