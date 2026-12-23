// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation
import Network

/// Finds devices on the hotspot through Bonjour. IPv6 multicast is unavailable to apps
/// without Apple's multicast entitlement, and an IPv6-only hotspot has no IPv4 broadcast
/// that reaches clients, but browsing Bonjour needs only the Local Network permission.
/// Every iPad and iPhone advertises `_companion-link._tcp`, so it doubles as a client list.
final class HotspotDiscovery {
    private static let serviceType = "_companion-link._tcp"

    /// Numeric host (scoped when link-local) per Bonjour service name.
    private(set) var hosts: [String: String] = [:]
    /// Called when the Local Network permission is found denied or granted.
    var onAccessDenied: ((Bool) -> Void)?
    private var browser: NWBrowser?
    private var probe: NWBrowser?
    private var endpoints: [String: NWEndpoint] = [:]
    private var resolvers: [String: NWConnection] = [:]

    func start() {
        guard browser == nil else { return }
        let browser = makeBrowser(
            onAccess: { [weak self] denied in self?.onAccessDenied?(denied) },
            // The devices already found stay listed; `refresh` starts a new browser.
            onFailure: { [weak self] failed in
                if self?.browser === failed { self?.browser = nil }
            })
        browser.browseResultsChangedHandler = { [weak self, weak browser] results, _ in
            MainActor.assumeIsolated {
                // Results already on their way when the browser was stopped come too late.
                guard let self, let browser, self.browser === browser else { return }
                self.update(results)
            }
        }
        browser.start(queue: .main)
        self.browser = browser
    }

    /// A running browser is not told when Local Network access changes in iOS Settings. A
    /// short-lived second browser reads the current answer without disturbing the first.
    func checkAccess() {
        probe?.cancel()
        let probe = makeBrowser(
            onAccess: { [weak self] denied in
                self?.probe?.cancel()
                self?.probe = nil
                self?.onAccessDenied?(denied)
            },
            onFailure: { [weak self] failed in
                if self?.probe === failed { self?.probe = nil }
            })
        probe.start(queue: .main)
        self.probe = probe
    }

    /// Starts again with a fresh browser, if one was running.
    func restart() {
        guard browser != nil else { return }
        stop()
        start()
    }

    /// Every handler is started on the main queue, so each one runs on the main actor.
    /// `onFailure` is called once iOS has ended the browser, which never recovers by itself.
    private func makeBrowser(
        onAccess: @escaping @MainActor (_ denied: Bool) -> Void,
        onFailure: @escaping @MainActor (NWBrowser) -> Void
    ) -> NWBrowser {
        let browser = NWBrowser(for: .bonjour(type: Self.serviceType, domain: nil), using: NWParameters())
        browser.stateUpdateHandler = { [weak browser] state in
            MainActor.assumeIsolated {
                switch state {
                case .waiting(let error):
                    // kDNSServiceErr_PolicyDenied: the user declined Local Network access.
                    if case .dns(let code) = error, code == -65570 { onAccess(true) }
                case .ready:
                    onAccess(false)
                case .failed:
                    guard let browser else { return }
                    browser.cancel()
                    onFailure(browser)
                default:
                    break
                }
            }
        }
        return browser
    }

    func stop() {
        browser?.cancel()
        browser = nil
        for resolver in resolvers.values { resolver.cancel() }
        resolvers = [:]
        endpoints = [:]
        hosts = [:]
    }

    /// Call periodically while sending: browsing can fail, resolution can fail while the link is
    /// still coming up, and a device can change its address. A device whose address is in
    /// `refused` is looked up again, and keeps that address until a new one is known.
    func refresh(refused: [String]) {
        start()
        for (name, endpoint) in endpoints {
            if let resolver = resolvers[name] {
                // A waiting connection tries again by itself only when the network changes.
                if case .waiting = resolver.state { resolver.restart() }
            } else if hosts[name].map(refused.contains) ?? true {
                resolve(name, endpoint)
            }
        }
    }

    private func update(_ results: Set<NWBrowser.Result>) {
        var found: [String: NWEndpoint] = [:]
        for result in results {
            if case .service(let name, _, _, _) = result.endpoint { found[name] = result.endpoint }
        }
        endpoints = found
        hosts = hosts.filter { found[$0.key] != nil }
        for name in resolvers.keys where found[name] == nil {
            resolvers[name]?.cancel()
            resolvers[name] = nil
        }
        refresh(refused: [])
    }

    // Opening the connection is what yields an address; nothing is sent over it.
    private func resolve(_ name: String, _ endpoint: NWEndpoint) {
        let connection = NWConnection(to: endpoint, using: .tcp)
        connection.stateUpdateHandler = { [weak self, weak connection] state in
            MainActor.assumeIsolated {
                // A resolver that was dropped or replaced has nothing more to say.
                guard let self, let connection, self.resolvers[name] === connection else { return }
                switch state {
                case .ready:
                    if case .hostPort(let host, _) = connection.currentPath?.remoteEndpoint {
                        self.hosts[name] = "\(host)"
                        #if DEBUG
                            NSLog("Ownship discovered %@ at %@", name, "\(host)")
                        #endif
                    }
                    connection.cancel()
                    // Without an address the name is resolved again on the next retry.
                    self.resolvers[name] = nil
                case .failed:
                    connection.cancel()
                    self.resolvers[name] = nil
                default:
                    break
                }
            }
        }
        resolvers[name] = connection
        connection.start(queue: .main)
    }
}
