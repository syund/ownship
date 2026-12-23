// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import StoreKit

/// Optional consumable tips (App Review Guideline 3.1.1). They unlock nothing, so there is
/// nothing to restore and no entitlement to track.
@Observable
final class TipStore {
    static let productIDs = [
        "io.yund.ownship.tip.1", "io.yund.ownship.tip.3",
        "io.yund.ownship.tip.5", "io.yund.ownship.tip.10",
    ]

    /// What became of the last tip.
    enum Outcome: Equatable {
        case none
        case purchasing
        case thanked
        /// Waiting for a parent's approval (Ask to Buy). iOS completes it later, outside the app.
        case awaitingApproval
        /// StoreKit reported an error. Whether anything was charged isn't known.
        case failed
    }

    private(set) var products: [Product] = []
    private(set) var outcome = Outcome.none

    func load() async {
        guard products.isEmpty,
            let found = try? await Product.products(for: Self.productIDs)
        else { return }
        products = found.sorted { $0.price < $1.price }
    }

    /// Finishes tips completed while the app was closed or waiting, such as an approved Ask to
    /// Buy. Runs for as long as the app does, from launch.
    static func finishInterrupted() async {
        for await update in Transaction.updates {
            await finish(update)
        }
    }

    func tip(_ product: Product) async {
        // A second tap can start its task before the first one's disables the buttons. Tasks
        // run on the main actor one at a time up to their first `await`, so the second one sees
        // this and stops.
        guard outcome != .purchasing else { return }
        outcome = .purchasing
        do {
            switch try await product.purchase() {
            case .success(let result):
                await Self.finish(result)
                outcome = .thanked
            case .pending:
                outcome = .awaitingApproval
            case .userCancelled:
                outcome = .none
            @unknown default:
                outcome = .none
            }
        } catch {
            outcome = .failed
        }
    }

    /// A tip grants nothing, so an unverified transaction is finished like a verified one;
    /// left unfinished, iOS would deliver it again at every launch.
    private static func finish(_ result: VerificationResult<Transaction>) async {
        await result.unsafePayloadValue.finish()
    }
}
