// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI
import Testing

@testable import Ownship

/// Every theme stays readable on its cards wherever the backdrop behind them is lightest or
/// darkest: text at 4.5:1 and status colors at 3:1, and with Increase Contrast, text at 7:1 and
/// status colors at 4.5:1 (WCAG). A stale value, drawn large, has the status colors' floor.
@MainActor
struct ThemeContrastTests {
    enum Variant: CaseIterable { case standard, reduceTransparency, increasedContrast }

    @Test(arguments: ThemeID.allCases, Variant.allCases)
    func cardsMeetTheContrastFloor(_ id: ThemeID, _ variant: Variant) {
        let theme = id.theme.adapted(
            increasedContrast: variant == .increasedContrast,
            reduceTransparency: variant == .reduceTransparency)
        let (textFloor, statusFloor) = variant == .increasedContrast ? (7.0, 4.5) : (4.5, 3.0)
        for backdrop in theme.backdrop {
            let card = Self.rgb(theme.surface, over: Self.rgb(backdrop))
            for (name, color, floor) in [
                ("text", theme.text, textFloor), ("secondary text", theme.secondaryText, textFloor),
                ("accent", theme.accent, statusFloor), ("ok", theme.ok, statusFloor),
                ("danger", theme.danger, statusFloor), ("warning", theme.warning, statusFloor),
                ("stale value", theme.staleText, statusFloor),
            ] {
                let ratio = Self.contrast(Self.rgb(color, over: card), card)
                #expect(ratio >= floor, "\(name) is \(ratio):1 on the card")
            }
        }
    }

    /// Section headers and footers sit on the bare backdrop, outside any card.
    @Test(arguments: ThemeID.allCases)
    func textOnTheBackdropMeetsTheContrastFloor(_ id: ThemeID) {
        let theme = id.theme
        for backdrop in theme.backdrop {
            for (name, color) in [("text", theme.text), ("secondary text", theme.secondaryText)] {
                let ratio = Self.contrast(Self.rgb(color, over: Self.rgb(backdrop)), Self.rgb(backdrop))
                #expect(ratio >= 4.5, "\(name) is \(ratio):1 on the backdrop")
            }
        }
    }

    @Test(arguments: ThemeID.allCases)
    func adaptingTwiceChangesNothing(_ id: ThemeID) {
        let once = id.theme.adapted(increasedContrast: true, reduceTransparency: true)
        #expect(once.adapted(increasedContrast: true, reduceTransparency: true) == once)
    }

    /// The warning amber is also the Lock Screen tint, over the theme's first backdrop color.
    @Test(arguments: ThemeID.allCases)
    func warningShowsOnTheLockScreen(_ id: ThemeID) {
        let theme = id.theme
        let ratio = Self.contrast(Self.rgb(theme.warning), Self.rgb(theme.backdrop[0]))
        #expect(ratio >= 3, "warning is \(ratio):1 on the Lock Screen")
    }

    // MARK: - WCAG

    private typealias RGB = (r: Double, g: Double, b: Double)

    /// Gamma-encoded sRGB, with `color`'s opacity laid over `base`.
    private static func rgb(_ color: Color, over base: RGB = (1, 1, 1)) -> RGB {
        let c = color.resolve(in: EnvironmentValues())
        let a = Double(c.opacity)
        func encode(_ linear: Float) -> Double {
            let v = Double(linear)
            return v <= 0.0031308 ? v * 12.92 : 1.055 * pow(v, 1 / 2.4) - 0.055
        }
        return (
            encode(c.linearRed) * a + base.r * (1 - a),
            encode(c.linearGreen) * a + base.g * (1 - a),
            encode(c.linearBlue) * a + base.b * (1 - a)
        )
    }

    private static func luminance(_ c: RGB) -> Double {
        func linear(_ v: Double) -> Double { v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4) }
        return 0.2126 * linear(c.r) + 0.7152 * linear(c.g) + 0.0722 * linear(c.b)
    }

    private static func contrast(_ a: RGB, _ b: RGB) -> Double {
        let (l1, l2) = (luminance(a), luminance(b))
        return (max(l1, l2) + 0.05) / (min(l1, l2) + 0.05)
    }
}
