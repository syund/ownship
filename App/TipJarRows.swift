// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import StoreKit
import SwiftUI

struct TipJarRows: View {
    let store: TipStore
    @Environment(\.theme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Tip Jar", systemImage: "heart")
                .font(.callout.bold()).foregroundStyle(theme.text)
            Text(
                "Ownship is free. A tip is optional and helps cover the yearly cost of keeping it on the App Store. Tips unlock nothing."
            )
            .font(.footnote).foregroundStyle(.secondary)
            HStack(spacing: 8) {
                ForEach(store.products) { product in
                    Button {
                        tip(product)
                    } label: {
                        Text(product.displayPrice).frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }
            }
            .controlSize(.large)
            .disabled(store.outcome == .purchasing)
            switch store.outcome {
            case .thanked:
                Text("Thank you.").font(.footnote.bold()).foregroundStyle(theme.ok)
            case .awaitingApproval:
                Text("Waiting for approval. The tip goes through once it is approved.").font(.footnote).foregroundStyle(
                    .secondary)
            case .failed:
                Text("The tip didn't go through. You were not charged.").font(.footnote).foregroundStyle(.secondary)
            case .none, .purchasing:
                EmptyView()
            }
        }
        .padding(.vertical, 4)
    }

    private func tip(_ product: Product) {
        Task { await store.tip(product) }
    }
}
