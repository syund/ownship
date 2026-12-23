// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

struct Theme: Equatable {
    enum Face { case system, futura, avenir }

    let id: ThemeID
    let scheme: ColorScheme
    /// Top to bottom.
    let backdrop: [Color]
    private(set) var surface: Color
    private(set) var text: Color
    /// At least 4.5:1 on every part of the backdrop and on the surface, since section headers
    /// and footers sit on the backdrop's lightest end.
    private(set) var secondaryText: Color
    /// How far a value fades once it is out of date: plainly different from a live one, and still
    /// at least 3:1 on the surface, the floor for text as large as the values.
    private(set) var staleOpacity = 0.6
    private(set) var accent: Color
    /// The primary button: filled with a color from the theme's own palette, never a stock green.
    let buttonFill: Color
    let buttonText: Color
    /// The solid panel behind the button. Scenery ends where it begins.
    let dock: Color
    private(set) var ok: Color
    private(set) var danger: Color
    /// States that hold sending back. Amber on the dark themes; a darker amber on the light
    /// ones, where bright amber is under 2:1.
    private(set) var warning: Color
    /// Fixed-width digits keep the position from jittering as it changes.
    let monospacedNumbers: Bool
    let face: Face

    /// Amber and black in every theme: a simulated position must never look like a themed
    /// flourish, and it must stay readable on any background.
    static let simulationFill = Color(red: 1, green: 0.69, blue: 0.13)
    static let simulationText = Color.black
    private static let amber = Color(red: 1, green: 0.69, blue: 0.13)
    private static let darkAmber = hex(0x8A5A00)

    private static func hex(_ value: UInt32, opacity: Double = 1) -> Color {
        Color(
            .sRGB, red: Double((value >> 16) & 0xFF) / 255, green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255, opacity: opacity)
    }

    /// For a value that is out of date.
    var staleText: Color { text.opacity(staleOpacity) }

    var name: String {
        switch id {
        case .blackbird: String(localized: "Blackbird", bundle: .appStrings)
        case .flightCenter: String(localized: "Flight Center", bundle: .appStrings)
        case .goldenHour: String(localized: "Golden Hour", bundle: .appStrings)
        case .aluminum: String(localized: "Polished Aluminum", bundle: .appStrings)
        case .sectional: String(localized: "Sectional", bundle: .appStrings)
        }
    }

    var tagline: String {
        switch id {
        case .blackbird: String(localized: "Matte black instrument panel. Easy on night vision.", bundle: .appStrings)
        case .flightCenter:
            String(localized: "Jet-age red, cream and brass. Departure-board digits.", bundle: .appStrings)
        case .goldenHour: String(localized: "A dusk sky over the ridgeline.", bundle: .appStrings)
        case .aluminum: String(localized: "A golden-age travel poster in polished metal and navy.", bundle: .appStrings)
        case .sectional: String(localized: "Chart paper, airspace blue and magenta.", bundle: .appStrings)
        }
    }

    static let blackbird = Theme(
        id: .blackbird,
        scheme: .dark, backdrop: [hex(0x05070A), hex(0x10151C)], surface: hex(0x151B24),
        text: hex(0xE8EDF3), secondaryText: hex(0x8A96A6), accent: hex(0xFF7A1A),
        buttonFill: hex(0xFF7A1A), buttonText: .black, dock: hex(0x0A0E14),
        ok: hex(0x5BD68A), danger: hex(0xFF5252), warning: amber, monospacedNumbers: true, face: .system)

    static let flightCenter = Theme(
        id: .flightCenter,
        scheme: .dark, backdrop: [hex(0x1D1114), hex(0x2B1519)], surface: hex(0x3A2025),
        text: hex(0xF3ECE2), secondaryText: hex(0xC9B8A6), accent: hex(0xD9B26F),
        buttonFill: hex(0xD9B26F), buttonText: hex(0x1D1114), dock: hex(0x170B0E),
        ok: hex(0x8FD19E), danger: hex(0xFF4560), warning: amber, monospacedNumbers: true, face: .futura)

    static let goldenHour = Theme(
        id: .goldenHour,
        scheme: .dark, backdrop: [hex(0x1B2A5C), hex(0x4A3A7A), hex(0xA85848)],
        surface: hex(0x0E0A1C, opacity: 0.55), text: .white, secondaryText: Color.white.opacity(0.93),
        accent: hex(0xFFD28A), buttonFill: hex(0xFFD28A), buttonText: hex(0x150D18), dock: hex(0x150D18),
        ok: hex(0x8CF0A8), danger: hex(0xFF7B7B), warning: amber,
        monospacedNumbers: false, face: .system)

    static let aluminum = Theme(
        id: .aluminum,
        scheme: .light, backdrop: [hex(0xF1F4F6), hex(0xC3CAD0)], surface: Color.white.opacity(0.85),
        text: hex(0x1F3A5F), secondaryText: hex(0x3F4E63), accent: hex(0x1F3A5F),
        buttonFill: hex(0x1F3A5F), buttonText: .white, dock: hex(0xF8FAFB),
        ok: hex(0x1E8E4E), danger: hex(0xC8102E), warning: darkAmber, monospacedNumbers: false, face: .avenir)

    static let sectional = Theme(
        id: .sectional,
        scheme: .light, backdrop: [hex(0xE7E1CF), hex(0xDCD5BE)], surface: hex(0xF4EFE0),
        text: hex(0x1F3D70), secondaryText: hex(0x4A566A), accent: hex(0x9A2F6B),
        buttonFill: hex(0x1F3D70), buttonText: hex(0xF4EFE0), dock: hex(0xF4EFE0),
        ok: hex(0x2F7D4F), danger: hex(0xB3261E), warning: darkAmber, monospacedNumbers: true, face: .system)

    /// The theme as the accessibility settings ask for it. Increase Contrast raises every text
    /// and status color to at least 7:1 and 4.5:1 on its surface, and a stale value to 4.5:1; Reduce Transparency makes the
    /// see-through surfaces solid. Applying it twice changes nothing.
    func adapted(increasedContrast: Bool, reduceTransparency: Bool) -> Theme {
        var t = self
        if increasedContrast || reduceTransparency {
            switch id {
            case .goldenHour: t.surface = Self.hex(0x292046)
            case .aluminum: t.surface = .white
            case .blackbird, .flightCenter, .sectional: break
            }
        }
        guard increasedContrast else { return t }
        t.staleOpacity = 0.75
        switch id {
        case .blackbird:
            t.text = .white
            t.secondaryText = Self.hex(0xBAC4D0)
            t.danger = Self.hex(0xFF7A7A)
            t.accent = Self.hex(0xFF9A4D)
        case .flightCenter:
            t.text = .white
            t.secondaryText = Self.hex(0xE3D8CC)
            t.danger = Self.hex(0xFF8C99)
            t.accent = Self.hex(0xE8C88E)
            t.ok = Self.hex(0xA8E0B4)
        case .goldenHour:
            t.surface = Self.hex(0x120D22)
            t.secondaryText = .white
            t.danger = Self.hex(0xFFA3A3)
        case .aluminum:
            t.text = Self.hex(0x10233D)
            t.secondaryText = Self.hex(0x3A4757)
            t.accent = Self.hex(0x10233D)
            t.danger = Self.hex(0x9E0B22)
            t.ok = Self.hex(0x13663A)
            t.warning = Self.hex(0x6B4500)
        case .sectional:
            t.surface = Self.hex(0xFFFCF3)
            t.text = Self.hex(0x14294D)
            t.secondaryText = Self.hex(0x3B4759)
            t.accent = Self.hex(0x77184F)
            t.danger = Self.hex(0x8C1A14)
            t.ok = Self.hex(0x1C5733)
            t.warning = Self.hex(0x6B4500)
        }
        return t
    }

    private static func points(_ style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle: 34
        case .title: 28
        case .title2: 22
        case .title3: 20
        case .headline, .body: 17
        case .callout: 16
        case .subheadline: 15
        case .footnote: 13
        default: 12
        }
    }

    /// Words: labels, banners, buttons.
    func label(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        switch face {
        case .system: return .system(style, design: .default).weight(weight)
        case .futura:
            return .custom(
                weight == .regular ? "Futura-Medium" : "Futura-Bold", size: Self.points(style), relativeTo: style)
        case .avenir:
            return .custom(
                weight == .regular ? "AvenirNext-Medium" : "AvenirNext-DemiBold", size: Self.points(style),
                relativeTo: style)
        }
    }

    /// Values: coordinates, speeds, altitudes.
    func number(_ style: Font.TextStyle, weight: Font.Weight = .semibold) -> Font {
        monospacedNumbers
            ? .system(style, design: .monospaced).weight(weight)
            : Font.system(style, design: .default).weight(weight).monospacedDigit()
    }
}

// MARK: - Environment

extension EnvironmentValues {
    @Entry var theme: Theme = .goldenHour
}
