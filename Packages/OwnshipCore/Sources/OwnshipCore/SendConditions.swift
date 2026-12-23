// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

/// Everything that decides `SendStatus`.
public struct SendConditions: Sendable {
    public var isRunning = false
    public var otherSenderActive = false
    public var addressIsValid = true
    public var localNetworkOff = false
    public var locationOff = false
    public var preciseLocationOff = false
    public var isChecking = false
    public var isSimulating = false
    public var validity = FixValidity.noFix
    /// There is someone to send to: a device found, an address entered, or every device.
    public var hasReceiver = false
    public var lastSendFailed = false
    /// Packets went out before, but none has for a while.
    public var hasStoppedSending = false

    public init() {}

    /// What someone has to fix comes first, then what resolves by itself.
    public var status: SendStatus {
        guard isRunning else { return .stopped }
        if otherSenderActive { return .paused }
        if !addressIsValid { return .invalidAddress }
        if localNetworkOff { return .localNetworkOff }
        if !isSimulating {
            if locationOff { return .locationOff }
            if preciseLocationOff { return .preciseLocationOff }
        }
        if isChecking { return .checking }
        switch validity {
        case .noFix: return .noFix
        case .stale: return .staleFix
        case .valid: break
        }
        // Auto mode also broadcasts, which has no route until a device joins the hotspot.
        if lastSendFailed {
            if hasReceiver { return .sendFailed }
            return hasStoppedSending ? .connectionLost : .searching
        }
        if isSimulating { return .simulating }
        return hasReceiver ? .sending : .searching
    }
}
