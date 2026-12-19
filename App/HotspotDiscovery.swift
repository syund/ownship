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
        let browser = makeBrowser { [weak self] denied in self?.onAccessDenied?(denied) }
        browser.browseResultsChangedHandler = { [weak self] results, _ in
            MainActor.assumeIsolated { self?.update(results) }
        }
        browser.start(queue: .main)
        self.browser = browser
    }

    /// A running browser is not told when Local Network access changes in iOS Settings. A
    /// short-lived second browser reads the current answer without disturbing the first.
    func checkAccess() {
        probe?.cancel()
        let probe = makeBrowser { [weak self] denied in
            self?.probe?.cancel()
            self?.probe = nil
            self?.onAccessDenied?(denied)
        }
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
    private func makeBrowser(onAccess: @escaping @MainActor (_ denied: Bool) -> Void) -> NWBrowser {
        let browser = NWBrowser(for: .bonjour(type: Self.serviceType, domain: nil), using: NWParameters())
        browser.stateUpdateHandler = { state in
            MainActor.assumeIsolated {
                switch state {
                case .waiting(let error):
                    // kDNSServiceErr_PolicyDenied: the user declined Local Network access.
                    if case .dns(let code) = error, code == -65570 { onAccess(true) }
                case .ready:
                    onAccess(false)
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

    /// Resolution can fail while the link is still coming up; call periodically to retry.
    func retryUnresolved() {
        for (name, endpoint) in endpoints where hosts[name] == nil && resolvers[name] == nil {
            resolve(name, endpoint)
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
        retryUnresolved()
    }

    // Opening the connection is what yields an address; nothing is sent over it.
    private func resolve(_ name: String, _ endpoint: NWEndpoint) {
        let connection = NWConnection(to: endpoint, using: .tcp)
        connection.stateUpdateHandler = { [weak self, weak connection] state in
            MainActor.assumeIsolated {
                guard let self, let connection else { return }
                switch state {
                case .ready:
                    if case .hostPort(let host, _) = connection.currentPath?.remoteEndpoint {
                        self.hosts[name] = "\(host)"
                        NSLog("Ownship discovered %@ at %@", name, "\(host)")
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
