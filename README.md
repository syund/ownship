# Ownship

Ownship is a free iPhone app that gives a Wi-Fi-only iPad GPS. It sends the iPhone's GPS
(GNSS) position once per second to an electronic flight bag (EFB) app, such as ForeFlight
Mobile, on the iPad, which has no GPS receiver of its own. The EFB app lists the iPhone as an
external GPS source and shows your position, altitude, track and groundspeed on its moving map.

It works with no internet or cell signal: the iPhone's Personal Hotspot is the network, and the
traffic stays between the two devices. It keeps sending with the iPhone locked. It uses the
flight-simulator UDP protocol that ForeFlight accepts (`XGPS`, port 49002).

<p align="center">
  <img src="docs/images/main.png" width="250" alt="Ownship on an iPhone sending its GPS position at 121 knots, in front of an iPad showing an illustrated moving map">
  <img src="docs/images/preflight.png" width="250" alt="Settings' preflight check: Location, Local Network and the iPad found, all green">
  <img src="docs/images/simulation.png" width="250" alt="A simulated position, labeled SIMULATED POSITION · NOT REAL, for checking the link on the ground">
</p>

It has been tested with ForeFlight Mobile only. Other EFB apps that accept X-Plane (`XGPS`)
position data on UDP port 49002 may also work, possibly after turning on a flight-simulator
input in the app, but none has been tested.

Ownship is an independent project. It is not affiliated with, endorsed by or sponsored by
ForeFlight. ForeFlight is a trademark of its owner and is used here only to describe
compatibility.

**Supplemental use only. Not for navigation.** The position comes from a phone GNSS
receiver with no WAAS and no integrity monitoring. The app shows a safety notice on first
launch that must be acknowledged.

## Requirements

- An iPhone with iOS 18.0 or later.
- An iPad with ForeFlight Mobile (tested) or another EFB app that accepts `XGPS` data.
- To build from source: a Mac with Xcode and [XcodeGen](https://github.com/yonaskolb/XcodeGen).
  Location only works on a real iPhone, not the simulator.

## Use

1. On the iPhone, turn on Settings → Personal Hotspot. On the iPad, join that Wi-Fi network.
   Airplane mode on the iPad is fine as long as Wi-Fi is on.
2. Open Ownship. Accept the safety notice, then allow Local Network and Location access.
   Nothing needs to be installed on the iPad.
3. Tap START. In ForeFlight, More → Devices lists the device name ("Ownship iPhone GNSS" by
   default). The first time, it shows "Not Enabled": tap it and switch it to enabled.
   ForeFlight does not use its position until you do, and Ownship shows these steps the first
   time it sends. ForeFlight falls back to its own position about 5 seconds after packets stop.
4. Try all of this on the ground, outside, before flying with it. Indoors, Settings → Simulated
   Position sends a made-up one.

When iOS asks for your location, choose **Allow While Using App**; "Allow Once" makes iOS ask
again next time. Ownship keeps sending when it is in the background or the screen is locked. If
iOS closes it, open it and tap START again.
Settings → Preflight shows whether Location, Local Network and the receiving device are all ready.

Both devices on the same ordinary Wi-Fi network also works, as does a cockpit router. Some
networks, such as hotel or corporate Wi-Fi, block traffic between devices; the Personal
Hotspot avoids that. Ownship itself uses no cellular data, but devices joined to the hotspot
can, and any data charges are the user's.

Auto mode finds iPads and iPhones by itself. If ForeFlight does not list Ownship, or the EFB
app runs on an Android device, turn on **Send to All Devices** under Settings → Connection.
If that does not help, choose Manual there and enter the device's IP address, which its Wi-Fi
settings show.

With a Sentry, Stratux or other ADS-B receiver that has GPS, ForeFlight gets its position
from the receiver, and Ownship is not needed while the receiver works. Ownship is the backup:
if the receiver fails, its Wi-Fi network goes with it. Turn on the iPhone's Personal Hotspot,
join the iPad to it, and tap START. An iPhone joined to the receiver's Wi-Fi cannot run its
Personal Hotspot until it leaves that network. These steps are also in the app, under
Settings → How Ownship Works. If Ownship hears the receiver still sending a
position on the same network, it pauses and says so; **Send Anyway** makes it send too.

## Features

- **Finds the iPad automatically.** Auto mode sends to the hotspot's IPv4 broadcast address
  and to every Apple device that Bonjour finds on the hotspot or Wi-Fi network, by IPv6 if
  needed. The main screen shows the device names, not IP addresses. **Send to All Devices**
  adds IPv6 multicast to every device on the hotspot (`ff02::1`), which reaches devices that
  Bonjour misses. Manual mode takes a list of IPv4 or IPv6 addresses.
- **Won't compete with another sender.** For 1.5 seconds after START, and then continuously,
  Ownship listens on UDP ports 4000 and 49002 for another device already sending ownship
  position, such as a Sentry or Stratux (GDL90) or a flight simulator. If it hears one, it
  pauses, shows the other device's name (or "Unknown source") and address, and offers
  **Send Anyway**. Two senders can make the position jump in ForeFlight. It hears senders that
  broadcast and senders that send to the iPhone itself; a device that sends only to another
  device's address cannot be heard.
- **Status at a glance.** One main screen shows fix state, position, altitude, track,
  groundspeed and accuracy, with a single START/STOP control. A Live Activity shows sending
  status in the Dynamic Island and on the Lock Screen.
- **Units and position formats.** Speed in kt, mph, km/h or m/s, and altitude in ft or m.
  Position as decimal degrees, degrees and decimal minutes, degrees/minutes/seconds, UTM,
  MGRS/USNG, or Plus Code.
- **Simulated position.** Checks the ForeFlight link on the ground without a GNSS fix. You can
  choose one of six airport ramps (Atlanta, Dallas/Fort Worth, Denver, Sydney, London
  Heathrow, Tokyo Haneda) or enter a position in any supported format. While simulating,
  ForeFlight shows the device name with a "SIM" prefix, and the app and the Live Activity
  show a warning.
- **English, Spanish, German and French.** The app follows the iPhone's language, or the one
  chosen for it in iOS Settings → Apps → Ownship. Translations into other languages are welcome; see
  "Translations" in [CONTRIBUTING.md](CONTRIBUTING.md).
- **Themes.** Golden Hour (default), Blackbird, Flight Center, Polished Aluminum and
  Sectional. Each theme has a matching app icon. The theme can follow the iPhone's light and
  dark appearance, with separate day and night themes.

  <img src="docs/icons.png" width="560" alt="App icons for the Golden Hour, Blackbird, Flight Center, Polished Aluminum and Sectional themes">

## Contact

- Questions and problems with the app: ownship@yund.io, or open an issue on this repository.
  See [SUPPORT.md](SUPPORT.md).
- Privacy questions: privacy@yund.io.
- Security reports: security@yund.io (see [SECURITY.md](SECURITY.md)).
- Licensing: legal@yund.io.

Ownship collects no data; see the [privacy policy](PRIVACY.md).

## Build

    brew install xcodegen
    xcodegen generate
    open Ownship.xcodeproj

`project.yml` is the source of truth for the Xcode project, which is generated and not
committed. Before building your own copy, copy `Config/Local.xcconfig.example` to
`Config/Local.xcconfig` (git ignores it) and set your `DEVELOPMENT_TEAM`, and change the
`io.yund.ownship` bundle identifiers in `project.yml` to your own. Then run the
`Ownship` scheme on a connected iPhone.

The core logic is a Swift package that tests on the Mac without a simulator:

    cd Packages/OwnshipCore && swift test

The app's own tests run on an iPhone simulator for each iOS version CI uses (Xcode >
Settings > Components adds a missing one): unit tests of the app's logic, and UI tests that
check the screens are wired up.

    Tools/ui_tests.sh

## Repository layout

| Path | Contents |
|---|---|
| `Packages/OwnshipCore` | Packet building and validity rules, UDP sender, detection of other senders, interface helpers, units, coordinate formats (UTM, MGRS, Plus Code), airport positions, with tests. |
| `App/` | The SwiftUI app: model, discovery, screens, themes, Live Activity control. |
| `App/Shared/` | Code shared with the widget extension (activity attributes, themes), and the string catalog both use. |
| `Widgets/` | The Live Activity extension. |
| `Tests/` | Unit tests of the app's own logic: saved settings, device lists, status colors. |
| `UITests/` | UI tests: onboarding, sending a simulated position, Settings. |
| `Ownship.xctestplan` | The app's test plan: both test targets, in random order, with code coverage. |
| `Tools/` | Scripts that regenerate the generated files (see below), the UI test runner, and the reproducible release build. |
| `docs/` | Images used in this README. |
| `.agents/` | Notes for coding agents; start at [.agents/README.md](.agents/README.md). |
| `CONTRIBUTING.md` | How to set up, test and contribute, for people and agents alike. |

Generated files, and the scripts that recreate them:

- `Tools/generate_icons.py` (Pillow and NumPy, run in Docker) draws every app icon, as a layered
  Icon Composer file in `App/`, and the Settings previews in `App/Assets.xcassets`.
- `Tools/check_translations.sh` lists any user-facing string that a language in the string
  catalogs has no translation for.
- `Tools/generate_reference_vectors.py` writes the UTM, MGRS and Plus Code test vectors,
  using pyproj, mgrs and openlocationcode as references.
- `Tools/airports_fetch_osm.sh` and `Tools/generate_runway_fixtures.py` download OpenStreetMap
  runway data (ODbL) and write the test data file
  `Packages/OwnshipCore/Tests/OwnshipCoreTests/Resources/runways.json`. A test keeps every
  simulated position at least 300 m from any runway centerline.

## How sending works

- One packet per second, driven by a timer rather than by location updates:
  `XGPS<name>,<lon>,<lat>,<altitude m MSL>,<track °true>,<groundspeed m/s>`.
- A fix is sent only if its horizontal accuracy is valid and it is no more than 3 seconds
  old. Otherwise nothing is sent, and the app shows NO FIX or STALE.
- If course or altitude is invalid, the last valid value is held. Track is also held below
  1 m/s. Held values are cleared when the fix is lost, and when a
  simulated position is switched on or off.
- Latitude and longitude are sent with 6 decimals. ForeFlight's documentation only shows
  examples with 2.

## Networking notes

The iPhone Personal Hotspot hands clients a placeholder IPv4 address (`192.0.0.x/32`), so
clients are effectively reachable only over IPv6. IPv4 broadcast reaches nobody on such a
hotspot. Ownship therefore also finds clients by browsing Bonjour (`_companion-link._tcp`,
which iPads and iPhones advertise) and sends unicast to each one. It ignores devices on other
links, such as a Mac connected over USB. Browsing needs the Local Network permission. If that
permission is denied, the app says so on the main screen. **Send to All Devices**, off by
default, sends to `ff02::1` on the hotspot interface with a hop limit of 1, so the packets
stay on the hotspot's own Wi-Fi.

Every packet is tied to the hotspot or Wi-Fi interface (`IP_BOUND_IF`), because iOS would send one
for an address on no local network over cellular and report success. With neither interface up,
nothing is sent.

iOS lets an app send or receive UDP broadcast or multicast only with Apple's multicast
networking entitlement (`com.apple.developer.networking.multicast`), which Ownship has. A
build signed by a team without it, such as a free personal team, must leave it out (see
`Config/Local.xcconfig.example`). Such a build reaches devices only by Bonjour unicast, and
its check for another sender hears only packets sent to the iPhone itself, not broadcasts.

For debugging, launch a Debug build with
`--autostart -simulating YES -destinationMode manual -unicastIP <addresses>` using
`xcrun devicectl device process launch --console`, and watch the send log.

## About this project

I built Ownship as a tool for my own flying, and wrote it with heavy use of AI coding
assistants. It is shared in case it helps other pilots.

If you find it useful:

- **Help cover the cost.** Keeping an app on the App Store has a yearly fee. Sponsor the project
  on [GitHub Sponsors](https://github.com/sponsors/syund), or use the optional tip jar in the
  app. Neither unlocks anything.
- **Improve it.** Bug reports, fixes and ideas are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Check a release

The App Store build is the app CI builds for the release commit, signed by Apple's tools. CI
publishes that app with `manifest.txt`, a list of every file in the app with its SHA-256, and
`source.txt`, the commit and the Xcode and macOS builds it was built with; the signature is the
only difference. To check it, build the same commit with the same Xcode and macOS builds,
either by running the workflow in a fork or on a Mac that has them:

    Tools/reproduce.sh /tmp/ownship-check
    Tools/app_manifest.py --compare /tmp/ownship-check/Ownship.app Ownship.app   # CI's app

Every file must match exactly, except that the app icons, which Xcode renders from Icon Composer
files on the Mac that builds, may differ by up to 2 levels of 255 in some pixels.
`Tools/app_manifest.py` describes the few things a manifest leaves out.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for setup, tests, the rules that protect pilots, and
the terms that apply to contributions.

## License

Ownship is licensed under the [Mozilla Public License 2.0 with the Commons Clause](LICENSE);
see [NOTICE.md](NOTICE.md) for a summary. You may use it for any purpose, including
commercially, and you may copy, change and share it. If you distribute it or part of it, the
source of the files you used or changed must be available under the same terms. You may not
sell it or a product built from it. Accepting optional tips to cover costs is allowed.
Because of the no-selling condition, this is a source-available license and not an
OSI-approved open source license.

One exception: the runway data used by the unit tests, in
`Packages/OwnshipCore/Tests/OwnshipCoreTests/Resources/`, is OpenStreetMap data under the
[ODbL](https://opendatacommons.org/licenses/odbl/1-0/), (c) OpenStreetMap contributors. It is
not part of the app.
