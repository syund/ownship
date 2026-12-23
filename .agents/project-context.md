# Project context

Ownship streams an iPhone's GNSS position to ForeFlight on a Wi-Fi-only iPad, using
ForeFlight's `XGPS` UDP protocol (port 49002, 1 Hz). Supplemental use only, not for
navigation; the app says so on screen.

## Layout

- `Packages/OwnshipCore`: pure logic, no CoreLocation. Packet formatting and fix rules
  (`PacketBuilder`), what the app says it is doing (`SendStatus`), where each packet goes
  (`Destinations`), the send rate and the check for other senders (`SendSession`), coordinate
  systems (`Coordinate`, `UTM`, `MGRS`, `PlusCode`, `Position`), units, airports, the UDP
  socket, address helpers. Tested with `swift test` on the Mac.
- `App/`: SwiftUI app. `OwnshipModel` owns location, the 1 Hz send timer, discovery, and the
  Live Activity, and leaves the decisions to `OwnshipCore`. `HotspotDiscovery` finds
  the iPad. `LiveActivityController` manages the Dynamic Island / Lock Screen activity. The app
  asks only for While Using location access: iOS relaunches an app with Always access only for
  significant-change, visit and region monitoring, which it does not use.
- `Widgets/`: the Live Activity extension. `App/Shared` is compiled into both targets, and
  both link `OwnshipCore`.
- `Tools/`: scripts that regenerate test data and icons, and the reproducible release build
  (see workflows.md).
- `docs/`: README images.
- `PrivacyInfo.xcprivacy`, `PRIVACY.md`, `SECURITY.md`, `LICENSE` and `NOTICE.md`: the privacy
  manifest and policy, security contact and license. The app version and build number are
  set once in `project.yml`.
- `project.yml`: the source of truth for the Xcode project (XcodeGen). The `.xcodeproj` and
  both `Info.plist` files are generated and git-ignored.

## Findings that are not obvious from the code

- **The iPhone hotspot can be IPv6-only to clients.** A client then holds a placeholder
  IPv4 address (`192.0.0.2/32`, router `192.0.0.1`) and real IPv6 addresses on the hotspot's
  `/64`. IPv4 broadcast and `172.20.10.x` unicast reach nothing. Unicast to the client's
  IPv6 address works, and ForeFlight accepts it.
- **iOS gates broadcast and multicast behind an entitlement.** Per Apple's TN3179, sending
  or receiving any UDP broadcast or multicast needs `com.apple.developer.networking.multicast`;
  unicast does not. Apple grants it on request to paid teams; Ownship's team has it, and
  `project.yml` declares it. Auto mode's IPv4 broadcast and the "Send to All Devices" option
  (`ff02::1`) depend on it, and so does hearing another sender's broadcasts on ports 4000 and
  49002. In a build without it (`OWNSHIP_ENTITLEMENTS =` in `Config/Local.xcconfig`), the
  broadcast and multicast sends fail ("No route to host") and only Bonjour unicast reaches
  the iPad.
- **Discovery is Bonjour.** Browsing `_companion-link._tcp` finds the iPad on the hotspot
  interface (`bridge100`) without the entitlement. The address comes from opening a short
  TCP connection to the service and reading its remote endpoint. While sending, a browser that
  iOS ended is replaced, and a device whose address refuses a packet is looked up again, since
  its IPv6 addresses change. Only devices scoped to the hotspot interface are used; a Mac
  connected over USB appears on another interface and is ignored.
- **The IPv6 neighbor cache is not a source of clients.** It holds only the phone's own
  addresses.
- **iOS accepts a packet for a hotspot address when there is no hotspot** and routes it over
  cellular, so a send that succeeds proves nothing by itself. `UDPSender` binds each packet to the
  hotspot or Wi-Fi interface and refuses it when neither is up; the lost-sending alert relies on it.
- **Local Network permission** is required for Bonjour. Starting discovery triggers the
  prompt; a denied state is detected (`kDNSServiceErr_PolicyDenied`, -65570) and shown.
- **Live Activities are orphaned when the app is killed**, because the app forgets them.
  `LiveActivityController` ends everything found in `Activity.activities` at launch and on
  stop, and heartbeats a `staleDate` so a dead app shows as "not sending". Live Activities
  also appear on a paired Mac and Apple Watch automatically; there is no developer opt-out.
- **iOS ends a Live Activity after 8 hours, and an app can start one only while it is on
  screen.** `LiveActivityController` notices the end and starts a new one when Ownship is opened.
- **The alert for lost sending is a Live Activity update.** `SendSession.shouldAlert` decides
  when: 10 s after the last accepted packet, again only after 15 s of sending, and never for a
  simulated position. The status turns to `connectionLost` in the same second, so the sound and
  its reason arrive together. iOS opens the
  Dynamic Island or a Lock Screen banner; only Apple Watch shows the alert's own text.
- **`XGPS` has no accuracy field.** ForeFlight's displayed accuracy is its own assumption.
- **Indoor GNSS delivers fixes slowly**, so the 3 s stale rule stops sending in bursts and
  ForeFlight drops the source after about 5 s. Test with a simulated position indoors.
- **The main screen has two layouts.** `ViewThatFits` uses the illustrated one when everything
  fits at full size, and otherwise the scrolling one, where the status, the simulation warning
  and STOP stay fixed. Check changes on an iPhone SE or mini, while simulating, in German, and
  at the largest text size.
- **Simulated positions** sit on parking ramps, never on runways. A test checks every
  airport against OpenStreetMap runway data kept only in the test resources (ODbL; the app
  itself contains none). The device name gets a leading `SIM`.
- **MGRS and UTM** are undefined above 84°N and below 80°S; the UI falls back to decimal
  degrees. The reference `mgrs` library is a few millimetres off the exact projection, so
  MGRS tests allow the 1 m digit to differ by one.
- **Plus Code short codes** (for example `VVGR+86`) need a reference location. Four dropped
  digits leave a 1° ambiguity, so the nearest match may not be the place the user means.

## Conventions

- No third-party dependencies. No analytics or network calls beyond local UDP and Bonjour.
- Comments explain why, not history.
- All user-facing text is localized (English, Spanish, German, French). iOS keeps
  the language per app (iOS Settings → Apps → Ownship); `UIPrefersShowingLanguageSettings`
  makes it show there on every iPhone. `String(localized:)` passes `bundle: .appStrings`, or
  `.strings(language)` in Live Activity code, whose state carries the app's language. Strings live in
  `App/Shared/Localizable.xcstrings` (app and widget) and `App/InfoPlist.xcstrings`
  (permission prompts). Literals in SwiftUI views are looked up automatically; a `String`
  shown later is made with `String(localized:bundle:)`; label parameters are `LocalizedStringKey`;
  `Text(verbatim:)` marks text that must not be translated. `OwnshipCore` has no
  user-facing text; its labels are in `App/DisplayLabels.swift`. `xcodebuild` never adds new
  strings to a catalog, so add their translations to the catalog JSON (or export and import
  an `.xcloc`) and run `Tools/check_translations.sh`, which fails on any missing one. Rules
  and steps are under "Translations" in `CONTRIBUTING.md`.
- Safety and explainer pages are `InfoPage`s. In onboarding (an `action` is passed) the
  button stays disabled until the end of the page has been on screen; from Settings
  (`action` is nil) it shows Close and never waits. See "Rules that protect pilots" in
  `CONTRIBUTING.md`.
- Deployment target is iOS 18.0, the oldest iOS that Apple still updates.
