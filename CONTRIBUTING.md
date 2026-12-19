# Contributing to Ownship

Bug reports, fixes and small improvements are welcome. For anything larger, open an issue
first so the approach can be agreed before you write it.

Report security problems privately; see [SECURITY.md](SECURITY.md).

## Set up

You need a Mac with Xcode and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

    brew install xcodegen
    xcodegen generate
    open Ownship.xcodeproj

`project.yml` is the source of truth for the Xcode project. The `.xcodeproj` and both
`Info.plist` files are generated and git-ignored, so re-run `xcodegen generate` after
editing `project.yml` or adding files. To run on your own iPhone, copy `Config/Local.xcconfig.example`
to `Config/Local.xcconfig` (git ignores it) and set your `DEVELOPMENT_TEAM`, and change the
`io.yund.ownship` bundle identifiers in `project.yml` to your own. Do not include the
bundle identifier change in a pull request.

[.agents/workflows.md](.agents/workflows.md) has the full commands for installing on a
device, reading the send log, checking packets without an EFB app, regenerating generated
files and capturing App Store screenshots. [.agents/project-context.md](.agents/project-context.md)
explains the layout and the networking findings that are not obvious from the code.

## Test

    cd Packages/OwnshipCore && swift test
    Tools/ui_tests.sh

The package holds the logic that can be tested on a Mac: packet format and validity rules,
where packets go, the send rate, coordinate formats, address helpers and detection of other
senders. Add or update a test there for any change to that logic, and move logic there when
it needs no iPhone. `Tests/` tests the app's own logic, such as stored settings, on a
simulator, in an empty app rather than the real one. The UI tests (`UITests/`) run the app on an iPhone simulator on each iOS
version CI uses and check that the screens are wired up; update them when you change what a
screen does, and give a control they use an accessibility identifier.

Write unit tests with Swift Testing; UI tests use XCTest. Give each test its own state: a
fixed date rather than the clock, its own settings storage (`ScratchDefaults`) rather than
the standard one, and a port the system picks rather than a fixed one. Tag tests that open
sockets `.networking`.
Location accuracy, the hotspot and sending to an EFB app need a real iPhone; say in the pull
request what you tested on a device and what you did not.

## Rules that protect pilots

These are not style preferences. A change that breaks one will not be merged.

- **Accuracy before battery.** Do not lower location accuracy or loosen the fix validity
  rules to save power.
- **Never send a doubtful position.** A fix that is invalid, more than 3 seconds old, or
  approximate because Precise Location is off is not sent, and the screen says so.
- **A simulated position never moves.** It has no track and no speed, it is labelled on
  screen, and the device name sent to the EFB app starts with `SIM`.
- **Invented values exist only in Debug builds.** The screenshot stand-ins are inside
  `#if DEBUG` and must stay there.
- **First-run pages are read to the end.** The safety notice and every explainer page shown
  during onboarding keep their button disabled until the user has scrolled to the end, so
  no point is skipped because the page did not look scrollable. The same pages reopened
  from Settings close at any time. `InfoPage` does this; build new safety or explainer
  pages on it.
- **Nothing leaves the local network.** No analytics, no accounts, no internet requests.
- **No third-party dependencies.**

## Translations

Ownship is in English, Spanish, German and French. It follows the iPhone's language unless
the user picks one under Settings → Language, which takes effect at once. Every string a user
sees, including the permission prompts and the Live Activity, is in one of two string
catalogs:

- `App/Shared/Localizable.xcstrings`: the app and the Live Activity, which both compile
  `App/Shared`.
- `App/InfoPlist.xcstrings`: the text iOS shows when it asks for Location and Local Network
  access.

**To add a language,** open `Ownship.xcodeproj`, select either catalog, click **+** at the
bottom of the language list, choose the language, and translate every string in both
catalogs. Xcode shows how much of each catalog is done. Alternatively, run
`xcodebuild -exportLocalizations -project Ownship.xcodeproj -localizationPath out -exportLanguage fr`,
translate `out/fr.xcloc` in any XLIFF editor, and bring it back with
`xcodebuild -importLocalizations -project Ownship.xcodeproj -localizationPath out/fr.xcloc`.
Then run `Tools/check_translations.sh fr`, which lists any string still missing, and test
the app with the iPhone set to that language. Keep the safety wording as plain and as
strong as the English.

**When you write code that shows text:**

- Use a string literal where SwiftUI takes one (`Text("…")`, `Button("…")`,
  `.navigationTitle("…")`); SwiftUI looks it up in the catalog.
- A `String` that is built in code and shown later, such as a status line, is created with
  `String(localized: "…", bundle: .appStrings)`, or `bundle: .strings(language)` in code the
  Live Activity runs, which gets the language from its state. Without the bundle, the text
  ignores Settings → Language. A `String` variable passed to `Text` is shown as it is, never
  translated.
- A view that takes a label from its caller declares it `LocalizedStringKey`, not `String`.
- Interpolate values into the sentence (`"Sending to \(name)"`) instead of joining pieces, so
  a translator can reorder them. A count gets plural forms in the catalog (see
  `%lld devices`).
- Text that must never be translated, such as an airport code or a chart number, uses
  `Text(verbatim:)`.
- `OwnshipCore` holds no user-facing text. Labels for its types live in
  `App/DisplayLabels.swift`.

Building in Xcode adds new strings to the catalog. `xcodebuild` does not, so after changing
text from the command line, run `Tools/check_translations.sh`: it collects the strings from
the code the way Xcode does and fails while any language lacks one, or while a
`String(localized:)` has no bundle. A new language also needs a case in `AppLanguage`
(`App/AppLanguage.swift`) to appear under Settings → Language.

## Code style

- Run `Tools/format.sh` before committing. It formats every Swift file with swift-format
  (part of Xcode) by the rules in `.swift-format`; CI fails while `Tools/format.sh --check`
  reports anything. A rule that must not apply to one declaration is switched off with a
  `// swift-format-ignore: RuleName` comment above it, and a comment saying why.
- Match the code around your change: naming, structure and how much it comments.
- Comments explain why the code is the way it is. They should make sense to someone
  reading the file a year from now, so leave out how the change came about, what the code
  used to do, and anything about a particular device or debugging session.
- User-facing text says "EFB app" unless it is specifically about ForeFlight, the only app
  the project has been tested with.
- Keep `README.md` and `.agents/` in step with what you change.
- New or changed user-facing text needs every language in the string catalogs before it is
  merged; `Tools/check_translations.sh` must pass. See "Translations" above.

## Commits and pull requests

- One purpose per commit. The subject says what changes in the imperative ("Send to
  discovered IPv4 hosts…"); the body says why, if it is not obvious.
- Keep pull requests small enough to review in one sitting, and make sure
  `Tools/format.sh --check`, `swift test` and `Tools/ui_tests.sh` pass.

## Licensing of contributions

You keep the copyright in what you contribute. By submitting a contribution you:

1. license it under the same terms as the project: the Mozilla Public License 2.0 with the
   Commons Clause, including the clarification in [NOTICE.md](NOTICE.md);
2. grant the project's licensor, Samuel Yund, a perpetual, worldwide, royalty-free,
   irrevocable licence to use, modify, distribute and sublicense your contribution under
   these or any other terms, including through app stores; and
3. confirm that you wrote it or otherwise have the right to submit it on these terms.
