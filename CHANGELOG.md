# Changelog

All notable changes to Ownship are listed here, newest first. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the version numbers follow
[Semantic Versioning](https://semver.org/). Write each section for the people who install the
app.

## [1.0.2] - 2026-12-23

### Added

- When your position stops going out for 10 seconds, the Live Activity opens over the app you are
  using, says why and plays a sound. A paired Apple Watch shows it too. Turn it off in Settings →
  Alerts and Lock Screen.
- When the connection to your EFB device is lost, Ownship says so and how to get it back. It used to
  say it was looking for a device, as it does before the first one is found.
- The Live Activity has its own layout on Apple Watch.

### Changed

- The first launch has three short pages instead of four long ones. They say what to do then, and
  that you use an ADS-B receiver or Ownship, not both, and to test on the ground before you fly.
- When Ownship first sends your position to your EFB device, the main screen shows how to enable
  it in ForeFlight, with help if you can't find it there. The themes are offered after that.
- Settings → How Ownship Works has the steps to connect, what to try when ForeFlight doesn't list
  Ownship, and what to do when an ADS-B receiver fails.
- The safety notice says what makes your EFB app lose your position, and the Location page says
  which answer to choose when iOS asks.
- When no EFB device is found, the message also says to leave an ADS-B receiver's Wi-Fi.
- Ownship no longer asks to use your location at all times. "Allow While Using App" is enough to
  keep sending while you use other apps or lock the screen, and Preflight shows it as ready.
- The numbers dim when the position is too old to send, and VoiceOver says they are stale.
- The main screen says how long ago the last position was sent. It used to count packets.
- The language is now the one iOS keeps for each app, so the permission prompts always match.
  Change it from Ownship's Settings; a language you chose before is kept.
- The safety notice and How Your Data Is Used open as pages in Settings, with a Back button.
- Settings → Appearance shows all the app icons at once.
- When your EFB device stops accepting positions, a message names the device and says what to
  check. It used to be a network error in English, shown even when nothing was wrong.
- Settings → Connection says right under the address when it isn't valid. It also refuses one
  that is missing a number, such as 172.20.102, which used to go to a different address.
- Preflight says "While Using" for that Location setting, as iOS Settings does, and "Not Asked
  Yet" before iOS has asked.
- VoiceOver reads each name on the main screen together with its value, skips the picture, and
  names the fields for a custom position.
- The screen is dark blue instead of white for the moment Ownship takes to open.

### Fixed

- With the hotspot and Wi-Fi both off, Ownship no longer tries to send your position over cellular.
- The Live Activity comes back when you open Ownship after a flight longer than 8 hours, when iOS
  ends it.
- Ownship finds your EFB device again after its address changes, or after iOS ends the search,
  without STOP and START.
- With the largest text on a small screen, such as the folded iPhone Duo's, the numbers and
  messages can be scrolled into view while a simulated position is on. They had no room at all.
- An altitude that iOS marks as invalid is no longer shown or sent.
- A position from before the iPhone's clock was set back is no longer sent, and setting the
  clock back right after START no longer holds up sending.
- An altitude just below sea level reads "0 ft" instead of "-0 ft".
- An incomplete Plus Code is refused instead of read as a place far away.
- After a tip fails, Ownship no longer says you were not charged, which it can't know.

## [1.0.1] - 2026-12-21

### Fixed

- The tip jar shows every price in full, four in a row. At text sizes too large for that, the
  buttons take two rows or a column.

## [1.0.0] - 2026-12-19

### Added

- Ownship works on iPhone Duo. Folded, the whole main screen fits the cover screen. Unfolded, the
  position and flight data are on one side of the fold and the picture and messages on the
  other.

### Changed

- The position, altitude, track and speed are up to twice as large on the main screen.
- At the largest iOS text sizes, the main screen has its own layout. The status, the warning
  for a simulated position and STOP always stay on screen.
- The status at the top is green only while your real position is being sent. It now says
  SENDING, SIMULATING or LOOKING FOR EFB DEVICE, or why nothing is sent. The Live Activity
  says the same.
- With **Send to All Devices** on, Ownship says it is sending to all devices instead of
  looking for one.
- The theme is no longer chosen during first launch. Ownship offers it once, on the main screen,
  after it first sends your position. Settings → Appearance still has it.
- With Increase Contrast on in iOS, every theme uses stronger text and status colors. With
  Reduce Transparency on, the cards behind the numbers are solid.
- Amber warnings are darker in Polished Aluminum and Sectional, in the app and on the Lock
  Screen, so they stand out on the light backgrounds.
- START and STOP give a tap you can feel.
- Buttons, settings and their options use title case, such as "Send Anyway" and "Units and
  Position".
- Problems on the main screen show a message and a button named for where it goes: "Open iOS
  Settings" for Location and Local Network access, and "Open Connection Settings", which opens
  Settings at Connection, for a missing EFB device or a bad manual address.
- Polished Aluminum's highlights are navy, so red means only a problem. The red livery stripe
  stays.
- Settings explanations are easier to read on every theme, and Golden Hour's sky is a little
  deeper at the bottom so white text stays readable there.

### Fixed

- Turning off the simulated position while sending, without GNSS reception, could send that
  position for up to 3 seconds without "SIM" in the device name.
- While simulating with GNSS reception, the main screen could show your real position under
  the simulation warning.
- With Location access off, the main screen blamed Precise Location and showed an iOS error
  code.
- "Always", "Allowed" and the other answers in Settings → Preflight were almost invisible.

## [0.1.1] - 2026-11-20

### Added

- An optional tip jar in Settings → About. Tips are handled by Apple, unlock nothing, and
  help cover the yearly cost of keeping Ownship on the App Store.
- Spanish, German and French. Ownship follows the iPhone's language, and other languages
  can be added.
- Settings → Language chooses the app's language, or "System language" to follow the
  iPhone. The change applies at once, including to the Live Activity.
- A theme choice on first launch, right after the safety notice. It shows each theme as its
  app icon, sets the matching app icon, and says where to change both later.
- Auto mode also sends to the network's IPv4 broadcast address, which reaches an EFB device
  on an IPv4 network that is not found automatically.
- Settings → Connection → **Send to all devices** also sends to every device on the hotspot
  by IPv6 multicast. It is off by default.
- Another device that sends ownship position on the network, such as a Sentry, a Stratux
  or a flight simulator, is now detected, and Ownship pauses instead of competing with it.
- A "How Ownship Works" page after the safety notice. It explains that Ownship uses Wi-Fi,
  not Bluetooth, that nothing is installed on the EFB device, that the Personal Hotspot is
  the network to use, that ForeFlight shows the device as "Not Enabled" under
  More → Devices until you tap it and enable it, and that devices on the hotspot can use
  cellular data.
- A page before each of the Location and Local Network prompts that explains what the
  permission is for and that the position never leaves the local network. The prompts now
  come one at a time, and the request for Always location waits for the first START.
- Settings → About opens the safety notice, "How Ownship Works" and "How your data is used".
- A hint on the main screen when no EFB device has been found after 10 seconds.

### Changed

- New illustrations for two themes. Blackbird shows the SR-71 from above, parked nose-up and
  turning to fly when sending starts. Polished Aluminum is now a golden-age travel poster: a
  bare-metal propliner climbing out past an Art Deco control tower.
- On first launch, the button on the safety notice and each explainer page stays disabled
  until you scroll to the end of the page. Opened from Settings, the pages close at any time.
- Settings → Connection, "How Ownship Works" and the hint shown when no EFB device is found
  explain when to turn on **Send to all devices**, when to enter an address under Manual,
  and how to use Ownship as a backup when a Sentry, Stratux or other ADS-B receiver fails.
- For safety, no live position is sent while Precise Location is off: iOS then reports a
  position that can be kilometres off. The main screen shows "PRECISE OFF · NOT SENDING".
- Ownship asks for Always location again only after Location is changed in iOS Settings
  from Always or Never to While Using, and then only once.
- Text no longer assumes the EFB device is an iPad, or that Ownship runs on an iPhone.
  Settings → Preflight shows "Devices found", and explains that Auto mode finds Apple
  devices only; an Android EFB device needs its address entered under Manual.
- Main screen labels are written out: Latitude, Altitude (MSL), Track (true), Groundspeed,
  Position accuracy.
- The status line says what is holding sending back, such as Location or Local Network
  access being off, and says "Waiting for GNSS" instead of "Sending to" until there is a fix.
- The theme animation runs while Ownship is trying to send, and stops while sending is held
  back.
- Location and Local Network changes made in iOS Settings are picked up on return to the
  app, in both directions.
- The sent count groups its digits, such as 1,234,567.

## [0.1.0] - 2026-11-17

Initial release.

### Added

- Sends the iPhone's GNSS position to ForeFlight Mobile, or any EFB app that accepts `XGPS`
  data on UDP port 49002, once per second over the local network. The Personal Hotspot is
  enough; no internet or cell coverage is needed.
- Finds the iPad automatically through Bonjour, or sends to IPv4 and IPv6 addresses you enter.
- Keeps sending in the background and with the screen locked, and shows the status in a Live
  Activity on the Lock Screen and in the Dynamic Island.
- Pauses when another device on the network is already sending ownship position, and offers
  "Send anyway".
- Main screen with fix state, position, altitude, track, groundspeed and accuracy.
- Speed in kt, mph, km/h or m/s, altitude in ft or m, and position as decimal degrees, degrees
  and minutes, degrees/minutes/seconds, UTM, MGRS/USNG or Plus Code.
- A stationary simulated position at six airports for checking the link on the ground. It is
  marked in the app and in ForeFlight.
- Five themes with matching app icons, and separate day and night themes.
- A safety notice, shown on first launch: supplemental use only, not for navigation.
