# Ownship

**GPS for your Wi-Fi-only iPad or tablet, from your iPhone.**

Ownship sends your iPhone's position to ForeFlight on your iPad, so the moving map shows where
you are. No external GPS receiver, no cables, no internet or cell signal.

**[Download on the App Store](https://apps.apple.com/app/id6835896540)**. Free, for iPhone with
iOS 18 or later.

<p align="center">
  <img src="docs/images/main.png" width="250" alt="Ownship on an iPhone sending its GPS position at 121 knots, in front of an iPad showing an illustrated moving map">
  <img src="docs/images/preflight.png" width="250" alt="Settings' preflight check: Location, Local Network and the iPad found, all green">
  <img src="docs/images/simulation.png" width="250" alt="A simulated position, labeled SIMULATED POSITION · NOT REAL, for checking the link on the ground">
</p>

## Get started

1. Turn on Personal Hotspot on your iPhone and join your iPad to it.
2. Open Ownship and tap **START**.
3. In ForeFlight, open More → Devices and enable Ownship. You only do this once.

Test it outdoors before you fly.

## Features

- **Works with your iPhone locked** or with another app in front.
- **Tells you when it stops.** An alert with sound appears if your position stops going out, also
  on Apple Watch.
- **Finds your iPad by itself.** Nothing to install on it.
- **Backup for your ADS-B receiver.** If a Sentry or Stratux fails, switch to Ownship.
- **Check the link on the ground** with a simulated position, clearly marked as not real.
- **Your units, your look.** Six position formats, five themes, and English, Spanish, German and
  French.
- **Private.** No ads, no account, no data collection.

## Before you fly

**Supplemental use only. Not for navigation.** A phone's GPS has no WAAS or integrity
monitoring.

Tested with ForeFlight Mobile. Other EFB apps that accept X-Plane (XGPS) data may work. Ownship
is an independent project, not affiliated with or endorsed by ForeFlight.

## Help

[Support](SUPPORT.md) · ownship@yund.io · [Privacy](PRIVACY.md) · [Security](SECURITY.md)

I built Ownship for my own flying, with heavy use of AI coding assistants. If it helps you, you
can [sponsor it](https://github.com/sponsors/syund) or leave a tip in the app.

## For developers

Ownship sends `XGPS<name>,<lon>,<lat>,<altitude m MSL>,<track °true>,<groundspeed m/s>` to UDP
port 49002, once a second.

Ownship is source-available under the [MPL 2.0 with the Commons Clause](LICENSE): use, change
and share it, but don't sell it ([details](NOTICE.md)). To build it or contribute, see
[CONTRIBUTING.md](CONTRIBUTING.md).

## Check a release

Each [release](https://github.com/syund/ownship/releases) includes the unsigned app that the App
Store build is signed from, and steps to rebuild it and compare.
