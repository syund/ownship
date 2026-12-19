// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import ActivityKit
import Foundation
import UIKit

/// Mirrors the sending state to a Live Activity so the Dynamic Island and Lock Screen show
/// that position is being sent.
///
/// iOS keeps an activity alive after its app is killed, and this object forgets it, so
/// activities are ended by querying `Activity.activities` rather than by remembering them.
/// Every update also moves `staleDate` forward; if the app dies, the activity turns stale
/// within `staleAfter` seconds and the widget shows "not sending". iOS ends Live Activities
/// after 8 hours regardless.
@MainActor
final class LiveActivityController {
    private static let staleAfter: TimeInterval = 30
    private static let heartbeat: TimeInterval = 10

    /// `Activity` is not Sendable, so only its ID is kept on the main actor.
    private var activityID: String?
    private var lastState: OwnshipActivityAttributes.ContentState?
    private var lastUpdate = Date.distantPast
    /// Bumped by `end()` so updates queued before it cannot recreate the activity.
    private var generation = 0
    /// The last queued request to iOS. Each request waits for the one before, so an update
    /// never lands after a later one and an end never removes an activity started after it.
    private var queue: Task<Void, Never>

    init() {
        // Anything alive at launch was left behind by a previous run.
        queue = Task {
            let leftovers = Activity<OwnshipActivityAttributes>.activities.count
            await Self.endAll()
            NSLog("Ownship ended %d leftover live activities", leftovers)
        }
        NotificationCenter.default.addObserver(
            forName: UIApplication.willTerminateNotification, object: nil, queue: nil
        ) { _ in Self.endAllBlocking() }
    }

    func update(_ state: OwnshipActivityAttributes.ContentState) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            if lastState == nil { NSLog("Ownship live activities are disabled in iOS Settings") }
            lastState = state
            return
        }
        guard state != lastState || Date.now.timeIntervalSince(lastUpdate) >= Self.heartbeat else { return }
        lastState = state
        lastUpdate = .now

        let token = generation
        enqueue { [self] in
            guard token == generation else { return }
            let content = ActivityContent(state: state, staleDate: .now.addingTimeInterval(Self.staleAfter))
            if let activityID {
                await Self.update(activityID, to: content)
            } else {
                do {
                    activityID = try Activity.request(attributes: OwnshipActivityAttributes(), content: content).id
                    NSLog(
                        "Ownship started live activity, %d alive", Activity<OwnshipActivityAttributes>.activities.count)
                } catch {
                    NSLog("Ownship live activity failed: %@", error.localizedDescription)
                }
            }
        }
    }

    func end() {
        guard activityID != nil || lastState != nil else { return }
        generation += 1
        activityID = nil
        lastState = nil
        lastUpdate = .distantPast
        enqueue { await Self.endAll() }
    }

    private func enqueue(_ request: @escaping @MainActor () async -> Void) {
        let previous = queue
        queue = Task {
            await previous.value
            await request()
        }
    }

    private nonisolated static func update(
        _ id: String,
        to content: ActivityContent<OwnshipActivityAttributes.ContentState>
    ) async {
        await Activity<OwnshipActivityAttributes>.activities.first { $0.id == id }?.update(content)
    }

    private nonisolated static func endAll() async {
        for activity in Activity<OwnshipActivityAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }

    /// The process is about to exit, so wait briefly for the end requests to be delivered.
    private nonisolated static func endAllBlocking() {
        let done = DispatchSemaphore(value: 0)
        Task.detached {
            await endAll()
            done.signal()
        }
        _ = done.wait(timeout: .now() + 1)
    }
}
