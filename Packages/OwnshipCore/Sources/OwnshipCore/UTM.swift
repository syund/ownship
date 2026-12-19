// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

/// WGS84 UTM using Karney's series for the transverse Mercator projection, which is
/// accurate to well under a millimetre within a zone.
public enum UTM {
    private static let a = 6_378_137.0
    private static let f = 1 / 298.257_223_563
    private static let k0 = 0.9996
    private static let n = f / (2 - f)
    private static let e = (f * (2 - f)).squareRoot()
    private static let rectifyingRadius = a / (1 + n) * (1 + n * n / 4 + pow(n, 4) / 64 + pow(n, 6) / 256)

    private static let alpha: [Double] = [
        n / 2 - 2 * pow(n, 2) / 3 + 5 * pow(n, 3) / 16 + 41 * pow(n, 4) / 180 - 127 * pow(n, 5) / 288 + 7891 * pow(n, 6)
            / 37800,
        13 * pow(n, 2) / 48 - 3 * pow(n, 3) / 5 + 557 * pow(n, 4) / 1440 + 281 * pow(n, 5) / 630 - 1_983_433 * pow(n, 6)
            / 1_935_360,
        61 * pow(n, 3) / 240 - 103 * pow(n, 4) / 140 + 15061 * pow(n, 5) / 26880 + 167_603 * pow(n, 6) / 181_440,
        49561 * pow(n, 4) / 161_280 - 179 * pow(n, 5) / 168 + 6_601_661 * pow(n, 6) / 7_257_600,
        34729 * pow(n, 5) / 80640 - 3_418_889 * pow(n, 6) / 1_995_840,
        212_378_941 * pow(n, 6) / 319_334_400,
    ]
    private static let beta: [Double] = [
        n / 2 - 2 * pow(n, 2) / 3 + 37 * pow(n, 3) / 96 - pow(n, 4) / 360 - 81 * pow(n, 5) / 512 + 96199 * pow(n, 6)
            / 604_800,
        pow(n, 2) / 48 + pow(n, 3) / 15 - 437 * pow(n, 4) / 1440 + 46 * pow(n, 5) / 105 - 1_118_711 * pow(n, 6)
            / 3_870_720,
        17 * pow(n, 3) / 480 - 37 * pow(n, 4) / 840 - 209 * pow(n, 5) / 4480 + 5569 * pow(n, 6) / 90720,
        4397 * pow(n, 4) / 161_280 - 11 * pow(n, 5) / 504 - 830_251 * pow(n, 6) / 7_257_600,
        4583 * pow(n, 5) / 161_280 - 108_847 * pow(n, 6) / 3_991_680,
        20_648_693 * pow(n, 6) / 638_668_800,
    ]

    public static let latitudeRange = -80.0...84.0

    public static func centralMeridian(zone: Int) -> Double {
        Double((zone - 1) * 6 - 180 + 3)
    }

    /// The zone containing the point, including the Norway and Svalbard exceptions.
    public static func zone(latitude: Double, longitude: Double) -> Int {
        let lon = normalized(longitude)
        if latitude >= 56, latitude < 64, lon >= 3, lon < 12 { return 32 }
        if latitude >= 72, latitude < 84 {
            if lon >= 0, lon < 9 { return 31 }
            if lon >= 9, lon < 21 { return 33 }
            if lon >= 21, lon < 33 { return 35 }
            if lon >= 33, lon < 42 { return 37 }
        }
        return min(Int(floor((lon + 180) / 6)) + 1, 60)
    }

    /// Nil outside 80°S to 84°N, where UTM is not defined (polar regions use UPS).
    public static func forward(latitude: Double, longitude: Double, zone: Int? = nil) -> UTMCoordinate? {
        guard latitudeRange.contains(latitude), longitude.isFinite else { return nil }
        let zone = zone ?? Self.zone(latitude: latitude, longitude: longitude)
        let lambda = (normalized(longitude - centralMeridian(zone: zone))) * .pi / 180
        let phi = latitude * .pi / 180

        let tau = tan(phi)
        let sigma = sinh(e * atanh(e * tau / (1 + tau * tau).squareRoot()))
        let tauPrime = tau * (1 + sigma * sigma).squareRoot() - sigma * (1 + tau * tau).squareRoot()
        let xiPrime = atan2(tauPrime, cos(lambda))
        let etaPrime = asinh(sin(lambda) / (tauPrime * tauPrime + cos(lambda) * cos(lambda)).squareRoot())

        var xi = xiPrime
        var eta = etaPrime
        for (index, coefficient) in alpha.enumerated() {
            let j = Double(2 * (index + 1))
            xi += coefficient * sin(j * xiPrime) * cosh(j * etaPrime)
            eta += coefficient * cos(j * xiPrime) * sinh(j * etaPrime)
        }

        let isNorth = latitude >= 0
        return UTMCoordinate(
            zone: zone, isNorth: isNorth,
            easting: k0 * rectifyingRadius * eta + 500_000,
            northing: k0 * rectifyingRadius * xi + (isNorth ? 0 : 10_000_000))
    }

    public static func inverse(_ utm: UTMCoordinate) -> (latitude: Double, longitude: Double) {
        let x = utm.easting - 500_000
        let y = utm.northing - (utm.isNorth ? 0 : 10_000_000)
        let xi = y / (k0 * rectifyingRadius)
        let eta = x / (k0 * rectifyingRadius)

        var xiPrime = xi
        var etaPrime = eta
        for (index, coefficient) in beta.enumerated() {
            let j = Double(2 * (index + 1))
            xiPrime -= coefficient * sin(j * xi) * cosh(j * eta)
            etaPrime -= coefficient * cos(j * xi) * sinh(j * eta)
        }

        let chi = asin(sin(xiPrime) / cosh(etaPrime))
        let tauPrime = tan(chi)
        var tau = tauPrime
        for _ in 0..<5 {
            let sigma = sinh(e * atanh(e * tau / (1 + tau * tau).squareRoot()))
            let tauIterated = tau * (1 + sigma * sigma).squareRoot() - sigma * (1 + tau * tau).squareRoot()
            let delta =
                (tauPrime - tauIterated) / (1 + tauIterated * tauIterated).squareRoot()
                * (1 + (1 - e * e) * tau * tau) / ((1 - e * e) * (1 + tau * tau).squareRoot())
            tau += delta
        }

        let latitude = atan(tau) * 180 / .pi
        let lambda = atan2(sinh(etaPrime), cos(xiPrime))
        return (latitude, normalized(centralMeridian(zone: utm.zone) + lambda * 180 / .pi))
    }

    private static func normalized(_ longitude: Double) -> Double {
        var lon = longitude.truncatingRemainder(dividingBy: 360)
        if lon >= 180 { lon -= 360 }
        if lon < -180 { lon += 360 }
        return lon
    }

    // MARK: Text

    public static func format(_ utm: UTMCoordinate, latitude: Double) -> String {
        String(
            format: "%d%@ %.0fE %.0fN", utm.zone, String(MGRS.latitudeBand(for: latitude)),
            utm.easting.rounded(.down), utm.northing.rounded(.down))
    }

    /// Accepts `18S 287168 4313485`, with optional `E`/`N` suffixes or a comma. The letter is
    /// the MGRS latitude band, so `N` and later mean the northern hemisphere.
    public static func parse(_ text: String) -> (latitude: Double, longitude: Double)? {
        let pattern = #"^(\d{1,2})\s*([C-HJ-NP-X])\s+(\d+(?:\.\d+)?)\s*E?\s*[,\s]\s*(\d+(?:\.\d+)?)\s*N?$"#
        guard let m = match(pattern, in: text.uppercased().trimmingCharacters(in: .whitespacesAndNewlines)),
            let zone = Int(m[0]), (1...60).contains(zone), let band = m[1].first,
            let easting = Double(m[2]), let northing = Double(m[3])
        else { return nil }
        let utm = UTMCoordinate(zone: zone, isNorth: band >= "N", easting: easting, northing: northing)
        let position = inverse(utm)
        guard latitudeRange.contains(position.latitude) else { return nil }
        return position
    }
}

func match(_ pattern: String, in text: String) -> [String]? {
    guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
    let ns = text as NSString
    guard let m = regex.firstMatch(in: text, range: NSRange(location: 0, length: ns.length)) else { return nil }
    return (1..<m.numberOfRanges).map {
        m.range(at: $0).location == NSNotFound ? "" : ns.substring(with: m.range(at: $0))
    }
}
