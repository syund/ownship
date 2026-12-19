// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// Two pairs of trailing lines behind the Blackbird, mirrored above and below the level plane
/// and clear of its wingtips, in the space between the plane and the edges of the scenery.
struct SpeedLines: View {
    let width: CGFloat
    let height: CGFloat
    let planeWidth: CGFloat
    let color: Color

    var body: some View {
        let halfSpan = planeWidth * 0.27
        let spare = max(height / 2 - halfSpan, 8)
        let lanes: [(offset: CGFloat, length: CGFloat)] = [
            (halfSpan + spare * 0.3, 0.38), (halfSpan + spare * 0.6, 0.24),
        ]
        ZStack(alignment: .leading) {
            ForEach(0..<4, id: \.self) { i in
                let lane = lanes[i % 2]
                let side: CGFloat = i < 2 ? -1 : 1
                Capsule().fill(color).frame(width: width * lane.length, height: 2)
                    .offset(y: side * lane.offset)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}
