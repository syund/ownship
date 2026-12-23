// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import CoreLocation
import OwnshipCore
import SwiftUI

/// The app's state, and the settings it keeps in `UserDefaults` under the same keys
/// `@AppStorage` used.
@Observable
final class OwnshipModel: NSObject, CLLocationManagerDelegate {
    var mode: DestinationMode { didSet { defaults.set(mode.rawValue, forKey: "destinationMode") } }
    var unicastIP: String { didSet { defaults.set(unicastIP, forKey: "unicastIP") } }
    /// Auto mode also sends to every IPv6 device on the link, so a client that Bonjour misses
    /// still receives the position.
    var multicast: Bool { didSet { defaults.set(multicast, forKey: "multicast") } }
    var deviceName: String { didSet { defaults.set(deviceName, forKey: "deviceName") } }
    var speedUnit: SpeedUnit { didSet { defaults.set(speedUnit.rawValue, forKey: "speedUnit") } }
    var lengthUnit: LengthUnit { didSet { defaults.set(lengthUnit.rawValue, forKey: "lengthUnit") } }
    /// Sends a fixed fake position at 1 Hz so the ForeFlight link can be checked without a fix.
    var simulating: Bool {
        didSet {
            defaults.set(simulating, forKey: "simulating")
            // At once, so the screen never shows one source's position labelled as the other's.
            if running { updateFix(at: .now) }
        }
    }
    /// An airport code, or `customLocationID`.
    var simulatedLocationID: String { didSet { defaults.set(simulatedLocationID, forKey: "simulatedLocationID") } }
    var coordinateFormat: CoordinateFormat {
        didSet { defaults.set(coordinateFormat.rawValue, forKey: "coordinateFormat") }
    }
    var customLatitude: Double { didSet { defaults.set(customLatitude, forKey: "customLat") } }
    var customLongitude: Double { didSet { defaults.set(customLongitude, forKey: "customLon") } }
    var customAltitudeMeters: Double { didSet { defaults.set(customAltitudeMeters, forKey: "customAltMeters") } }
    var appearanceMode: AppearanceMode { didSet { defaults.set(appearanceMode.rawValue, forKey: "appearanceMode") } }
    /// Used when `appearanceMode` is `.single`.
    var themeID: ThemeID { didSet { defaults.set(themeID.rawValue, forKey: "theme") } }
    var dayThemeID: ThemeID { didSet { defaults.set(dayThemeID.rawValue, forKey: "dayTheme") } }
    var nightThemeID: ThemeID { didSet { defaults.set(nightThemeID.rawValue, forKey: "nightTheme") } }
    var liveActivityEnabled: Bool { didSet { defaults.set(liveActivityEnabled, forKey: "liveActivityEnabled") } }
    /// The Live Activity opens with a sound when a real position stops going out.
    var stoppedAlertEnabled: Bool { didSet { defaults.set(stoppedAlertEnabled, forKey: "stoppedAlertEnabled") } }

    private(set) var running = false
    /// The position shown and sent: the simulated one while simulating, otherwise `gnssFix`.
    private(set) var fix: Fix?
    private(set) var validity: FixValidity = .noFix
    private(set) var authorization: CLAuthorizationStatus = .notDetermined
    /// Where packets are going, as device names rather than addresses.
    private(set) var destinationSummary = ""
    /// Whole seconds since the last packet went out; nil until the first one.
    private(set) var secondsSinceLastSend: Int?
    private(set) var session = SendSession(startedAt: .distantPast)
    /// A position has gone to an EFB device since START; a broadcast nobody was found for does not
    /// count. Stored apart from `status`, which can come and go, so a view can react to the first
    /// send alone.
    private(set) var hasSent = false
    /// iOS gave the app no way to send, so START did nothing.
    private(set) var couldNotStart = false
    /// Devices whose address refused the last packet, by name, or by address for one typed in.
    private(set) var unreachable: [String] = []
    /// Another device sending position, while this app holds back for it.
    private(set) var otherSender: ForeignSource?
    /// Listening for another sender before the first packet.
    private(set) var checking = false
    private(set) var addressIsValid = true
    private(set) var hasReceiver = false
    private(set) var lastSendFailed = false
    private(set) var localNetworkDenied = false
    /// Without Precise Location, iOS reports positions that can be kilometres off.
    private(set) var preciseLocationOff = false
    /// Devices found on the hotspot link, by name.
    private(set) var discoveredNames: [String] = []
    private(set) var systemIsDark = UITraitCollection.current.userInterfaceStyle == .dark

    var activeThemeID: ThemeID {
        switch appearanceMode {
        case .single: themeID
        case .system: systemIsDark ? nightThemeID : dayThemeID
        }
    }

    /// The screen reports the iPhone's own setting even while a theme forces the scene's
    /// scheme, so this still sees the user switch between light and dark. iOS reports no
    /// change while the scheme is forced, so the app asks again while it is on screen.
    func refreshSystemAppearance(from screen: UIScreen) {
        let dark = screen.traitCollection.userInterfaceStyle == .dark
        if dark != systemIsDark { systemIsDark = dark }
    }

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let manager = CLLocationManager()
    /// The last position from iOS. Kept apart from the simulated one so neither can stand in
    /// for the other.
    @ObservationIgnored private var gnssFix: Fix?
    @ObservationIgnored private var ticker: Task<Void, Never>?
    @ObservationIgnored private var sender: UDPSender?
    @ObservationIgnored private var builder = PacketBuilder(deviceName: "")
    @ObservationIgnored private var tickCount = 0
    /// The addresses that refused the last packet.
    @ObservationIgnored private var refusedHosts: [String] = []
    @ObservationIgnored private let discovery = HotspotDiscovery()
    @ObservationIgnored private let sourceMonitor = OwnshipSourceMonitor()
    /// The user chose to send even though another source is.
    @ObservationIgnored private var overrideBlock = false
    @ObservationIgnored private let liveActivity = LiveActivityController()

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        mode = defaults.choice("destinationMode", default: .auto)
        unicastIP = defaults.string("unicastIP", default: "")
        multicast = defaults.bool("multicast", default: false)
        deviceName = defaults.string("deviceName", default: PacketBuilder.defaultDeviceName)
        speedUnit = defaults.choice("speedUnit", default: .knots)
        lengthUnit = defaults.choice("lengthUnit", default: .feet)
        simulating = defaults.bool("simulating", default: false)
        simulatedLocationID = defaults.string("simulatedLocationID", default: "KATL")
        coordinateFormat = defaults.choice("coordinateFormat", default: .decimalDegrees)
        customLatitude = defaults.double("customLat", default: 0)
        customLongitude = defaults.double("customLon", default: 0)
        customAltitudeMeters = defaults.double("customAltMeters", default: 0)
        appearanceMode = defaults.choice("appearanceMode", default: .single)
        themeID = defaults.choice("theme", default: .goldenHour)
        dayThemeID = defaults.choice("dayTheme", default: .aluminum)
        nightThemeID = defaults.choice("nightTheme", default: .blackbird)
        liveActivityEnabled = defaults.bool("liveActivityEnabled", default: true)
        stoppedAlertEnabled = defaults.bool("stoppedAlertEnabled", default: true)
        super.init()
        manager.delegate = self
        // The position feeds a moving map, so accuracy comes before battery life.
        manager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        manager.distanceFilter = kCLDistanceFilterNone
        manager.activityType = .airborne
        // Keeps the stream alive while ForeFlight or another app is in front.
        manager.allowsBackgroundLocationUpdates = true
        manager.pausesLocationUpdatesAutomatically = false
        manager.showsBackgroundLocationIndicator = true
        authorization = manager.authorizationStatus
        preciseLocationOff = manager.accuracyAuthorization == .reducedAccuracy
        // A saved airport that is no longer offered would silently fall back to the custom position.
        if simulatedLocationID != Self.customLocationID, Airport.find(simulatedLocationID) == nil {
            simulatedLocationID = "KATL"
        }
        discovery.onAccessDenied = { [weak self] denied in
            guard let self else { return }
            // The browser that waited on denied access never finds anything once it is allowed.
            if self.localNetworkDenied, !denied { self.discovery.restart() }
            self.localNetworkDenied = denied
        }
        // Lets a debugger launch the app already sending, without tapping START.
        if ProcessInfo.processInfo.arguments.contains("--autostart") { start() }
    }

    static let customLocationID = "custom"

    var simulatedLocationName: String {
        simulatedLocationID == Self.customLocationID
            ? String(localized: "custom location", bundle: .appStrings)
            : (Airport.find(simulatedLocationID).map { "\($0.code) \($0.name)" } ?? simulatedLocationID)
    }

    private var simulatedPosition: (latitude: Double, longitude: Double, altitude: Double) {
        if simulatedLocationID != Self.customLocationID, let a = Airport.find(simulatedLocationID) {
            return (a.latitude, a.longitude, a.elevationMeters)
        }
        return (customLatitude, customLongitude, customAltitudeMeters)
    }

    /// The name the EFB app lists.
    var sentDeviceName: String { PacketBuilder.sentName(deviceName, isSimulated: simulating) }

    /// While Using is enough: iOS counts the app as in use while it sends in the background, as
    /// long as sending began with the app open.
    var locationAllowed: Bool { authorization == .authorizedWhenInUse || authorization == .authorizedAlways }

    /// What the main screen and the Live Activity say the app is doing.
    var status: SendStatus {
        var c = SendConditions()
        c.isRunning = running
        c.otherSenderActive = otherSender != nil
        c.addressIsValid = addressIsValid
        c.localNetworkOff = localNetworkDenied
        c.locationOff = locationDenied
        c.preciseLocationOff = preciseLocationOff
        c.isChecking = checking
        c.isSimulating = simulating
        c.validity = validity
        c.hasReceiver = hasReceiver
        c.lastSendFailed = lastSendFailed
        c.hasStoppedSending = hasStoppedSending
        return c.status
    }

    /// Auto mode has looked long enough that the EFB device is probably not on this network.
    /// Stored rather than computed from `session`, which changes every second, so a view that
    /// shows it redraws only when it changes.
    private(set) var searchStalled = false
    private var hasStoppedSending = false

    /// The custom elevation in the unit altitude is shown in.
    var customAltitudeInLengthUnit: Double {
        get { lengthUnit.convert(meters: customAltitudeMeters) }
        set { customAltitudeMeters = newValue / lengthUnit.convert(meters: 1) }
    }

    /// Choosing Custom starts from the airport that was selected, so short Plus Codes and
    /// edits begin somewhere sensible instead of at 0°, 0°.
    var simulatedLocationSelection: String {
        get { simulatedLocationID }
        set {
            if newValue == Self.customLocationID, let airport = Airport.find(simulatedLocationID) {
                customLatitude = airport.latitude
                customLongitude = airport.longitude
                customAltitudeMeters = airport.elevationMeters
            }
            simulatedLocationID = newValue
        }
    }

    /// Called from onboarding, after a page has explained the prompt.
    func requestLocation() {
        if authorization == .notDetermined { manager.requestWhenInUseAuthorization() }
    }

    /// Browsing Bonjour is what asks for Local Network access; it keeps running until the
    /// next STOP.
    func requestLocalNetwork() { discovery.start() }

    /// Local Network access can be changed in iOS Settings while the app is away, and iOS
    /// does not tell a running browser. Checking browses, and browsing raises the prompt, so
    /// nothing is checked until onboarding has explained it.
    func recheckLocalNetwork() {
        guard defaults.bool(forKey: OnboardingStep.askedLocalNetworkKey) else { return }
        discovery.checkAccess()
    }

    var locationDenied: Bool { authorization == .denied || authorization == .restricted }

    func start() {
        guard !running else { return }
        do {
            sender = try UDPSender()
        } catch {
            log("couldn't open a socket: \(error.localizedDescription)")
            couldNotStart = true
            return
        }
        couldNotStart = false
        session = SendSession(startedAt: .now)
        hasSent = false
        builder = PacketBuilder(deviceName: deviceName)
        if authorization == .notDetermined { manager.requestWhenInUseAuthorization() }
        manager.startUpdatingLocation()
        discovery.start()
        // A real sender near the Mac would otherwise pause the app in the middle of a UI test.
        if !UITesting.isActive { sourceMonitor.start() }
        overrideBlock = false
        checking = true
        addressIsValid = true
        hasReceiver = false
        lastSendFailed = false
        running = true
        tick()
        // Sleeps to fixed deadlines rather than for a second at a time, so the time each tick
        // takes never stretches the 1 Hz cadence. `self` is held only between sleeps. Seconds
        // missed while the app was suspended are skipped, not sent in a burst.
        ticker = Task { [weak self] in
            var deadline = ContinuousClock.now
            while true {
                deadline = max(deadline + .seconds(1), .now)
                try? await Task.sleep(until: deadline, clock: .continuous)
                guard !Task.isCancelled, let self else { return }
                self.tick()
            }
        }
    }

    func stop() {
        ticker?.cancel()
        ticker = nil
        manager.stopUpdatingLocation()
        discovery.stop()
        sourceMonitor.stop()
        otherSender = nil
        checking = false
        liveActivity.end()
        sender = nil
        running = false
        destinationSummary = ""
        searchStalled = false
        hasStoppedSending = false
        gnssFix = nil
        fix = nil
        validity = .noFix
        secondsSinceLastSend = nil
        refusedHosts = []
        unreachable = []
    }

    func sendAnyway() { overrideBlock = true }

    /// `names` as a list in the app's language, such as "iPad and iPhone", which can differ
    /// from the iPhone's.
    func listed(_ names: [String], in locale: Locale = .appText) -> String {
        names.formatted(.list(type: .and).locale(locale))
    }

    private func summary(of destinations: Destinations) -> String {
        switch mode {
        case .auto:
            let names = destinations.names
            return names.isEmpty && destinations.hasReceiver
                ? String(localized: "all devices", bundle: .appStrings) : listed(names)
        case .manual:
            return listed(
                (destinations.hosts ?? []).map { host in
                    discovery.hosts.first { $0.value == host }?.key ?? host
                })
        }
    }

    /// Debug builds only. The log contains the position, and a release build should neither
    /// record it nor spend time formatting it every second.
    private func log(_ message: @autoclosure () -> String) {
        #if DEBUG
            // Passed as an argument: NSLog would read the "%" in scoped IPv6 addresses as a
            // format specifier.
            NSLog("Ownship %@", message())
        #endif
    }

    private func interfaceSummary() -> String {
        IPv4.activeInterfaces()
            .filter { $0.name.hasPrefix("bridge") || $0.name.hasPrefix("en") }
            .map { "\($0.name)=\(IPv4.string($0.address))/\(IPv4.string($0.netmask))" }
            .joined(separator: " ")
    }

    private func updateFix(at now: Date) {
        let p = simulatedPosition
        fix = Fix.current(
            simulating: simulating,
            simulated: .simulated(latitude: p.latitude, longitude: p.longitude, altitude: p.altitude, at: now),
            gnss: gnssFix)
        validity = PacketBuilder.validity(of: fix, at: now)
    }

    // Driven by a clock, not by location callbacks, so the cadence stays 1 Hz even when
    // the GNSS delivers irregularly.
    private func tick() {
        let now = Date.now
        updateFix(at: now)
        let other = overrideBlock ? nil : sourceMonitor.activeSource(at: now)
        if other != otherSender { otherSender = other }
        checking = session.isChecking(at: now)
        // Looked up once per tick: each lookup walks the interface list.
        let interfaces = IPv4.activeInterfaces()
        var destinations = Destinations(
            mode: mode, unicastIP: unicastIP, multicast: multicast,
            link: IPv4.preferredInterface(from: interfaces), discovered: discovery.hosts)
        #if DEBUG
            if let receiver = ScreenshotOverride.receiver {
                destinations.names = [receiver]
                destinations.hasReceiver = true
            }
        #endif
        addressIsValid = destinations.hosts != nil
        if destinations.names != discoveredNames { discoveredNames = destinations.names }
        if destinations.hasReceiver { session.recordFound(at: now) }
        searchStalled =
            mode == .auto && otherSender == nil && discoveredNames.isEmpty && session.hasSearchedLong(at: now)
        hasReceiver = destinations.hasReceiver
        destinationSummary = summary(of: destinations)
        builder.deviceName = deviceName
        // Before this second's send, so a steady 1 Hz reads as 1 second.
        secondsSinceLastSend = session.secondsSinceLastSend(at: now).map { max(1, Int($0.rounded())) }

        if tickCount % 10 == 0 { log("ipv6 \(IPv4.ipv6Addresses())") }
        tickCount += 1
        if tickCount % 5 == 0 { discovery.refresh(refused: refusedHosts) }
        refusedHosts = []
        lastSendFailed = false
        if let hosts = destinations.hosts, session.isClearToSend(otherSenderActive: otherSender != nil, at: now) {
            send(to: hosts, over: interfaces, at: now)
        }
        let refusing = destinations.receivers(among: refusedHosts)
        if refusing != unreachable { unreachable = refusing }

        if !hasSent, hasReceiver, status == .sending || status == .simulating { hasSent = true }

        let hasStopped = session.hasStoppedSending(at: now)
        if hasStopped != hasStoppedSending { hasStoppedSending = hasStopped }
        // Last, so it reports this second's result.
        let stoppedSending = session.shouldAlert(at: now)
        if liveActivityEnabled {
            liveActivity.update(
                .init(
                    status: status, deviceCount: destinations.deviceCount,
                    theme: activeThemeID, language: Bundle.appLanguage),
                alert: stoppedSending && stoppedAlertEnabled)
        } else {
            liveActivity.end()
        }
    }

    private func send(to hosts: [String], over interfaces: [InterfaceAddress], at now: Date) {
        guard let packet = builder.packet(for: fix, at: now), let sender else {
            log("tick: no packet validity=\(validity) dest=\(hosts) ifaces=\(interfaceSummary())")
            return
        }
        log(
            "send mode=\(mode.rawValue) unicast=\(unicastIP) simulating=\(simulating) dest=\(hosts) ifaces=\(interfaceSummary()) packet=\(packet)"
        )
        for host in hosts {
            do {
                try sender.send(packet, to: host, over: interfaces)
            } catch {
                log("send to \(host) failed: \(error.localizedDescription)")
                refusedHosts.append(host)
            }
        }
        lastSendFailed = session.recordAttempt(
            destinations: hosts.count, refused: refusedHosts.count, simulated: simulating, at: now)
    }

    // MARK: - CLLocationManagerDelegate
    // The manager was made on the main thread, so it calls these there.

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        // Safety: an approximate position can be kilometres off and would move the aircraft on
        // the EFB's map, so it is never shown or sent.
        guard let loc = locations.last, manager.accuracyAuthorization == .fullAccuracy else { return }
        var fix = Fix(
            latitude: loc.coordinate.latitude,
            longitude: loc.coordinate.longitude,
            altitude: loc.altitude,
            horizontalAccuracy: loc.horizontalAccuracy,
            verticalAccuracy: loc.verticalAccuracy,
            course: loc.course,
            speed: loc.speed,
            // Never later than now, so a fix found ahead of the clock means the clock was set back.
            timestamp: min(loc.timestamp, .now)
        )
        #if DEBUG
            if let altitude = ScreenshotOverride.altitude {
                fix.altitude = altitude
                fix.verticalAccuracy = 5
            }
            if let latitude = ScreenshotOverride.latitude, let longitude = ScreenshotOverride.longitude {
                fix.latitude = latitude
                fix.longitude = longitude
            }
        #endif
        let update = fix
        MainActor.assumeIsolated { gnssFix = update }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        let reduced = manager.accuracyAuthorization == .reducedAccuracy
        MainActor.assumeIsolated {
            authorization = status
            preciseLocationOff = reduced
            if preciseLocationOff || locationDenied { gnssFix = nil }
            if running, locationAllowed {
                self.manager.startUpdatingLocation()
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // locationUnknown is transient; the manager keeps trying. denied is reported as a status.
        if let code = (error as? CLError)?.code, code == .locationUnknown || code == .denied { return }
        // Without a fix the status already says so; the reason only helps with debugging.
        let message = error.localizedDescription
        MainActor.assumeIsolated { log("location failed: \(message)") }
    }
}
