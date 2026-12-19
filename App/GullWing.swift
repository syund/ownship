// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// The TWA Flight Center roof: two quadratic curves meeting
/// in a shallow dip. `peak` is the control height and `dip` the middle point, both as
/// fractions of the height from the top.
nonisolated struct GullWing: Shape {
    let peak: CGFloat
    let dip: CGFloat
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let h = rect.height
        let w = rect.width
        p.move(to: CGPoint(x: 0, y: rect.maxY))
        p.addQuadCurve(
            to: CGPoint(x: w * 0.5, y: rect.minY + h * dip), control: CGPoint(x: w * 0.3, y: rect.minY + h * peak))
        p.addQuadCurve(to: CGPoint(x: w, y: rect.maxY), control: CGPoint(x: w * 0.7, y: rect.minY + h * peak))
        p.closeSubpath()
        return p
    }
}
