// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import StoreKit
import SwiftUI

/// The tip buttons, `perRow` to a row, each showing its whole price.
struct TipButtonRows: View {
    let store: TipStore
    let perRow: Int

    var body: some View {
        VStack(spacing: 8) {
            ForEach(Array(stride(from: 0, to: store.products.count, by: max(perRow, 1))), id: \.self) { start in
                HStack(spacing: 8) {
                    ForEach(store.products.dropFirst(start).prefix(perRow)) { product in
                        Button {
                            tip(product)
                        } label: {
                            Text(product.displayPrice).lineLimit(1).fixedSize()
                                .frame(maxWidth: .infinity, minHeight: 32)
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }
        }
    }

    private func tip(_ product: Product) {
        Task { await store.tip(product) }
    }
}
