// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation
import Testing

@testable import OwnshipCore

/// Checked against pyproj, mgrs and openlocationcode via `referenceVectors`.
struct GridSystemTests {
    private func metersApart(_ a: (latitude: Double, longitude: Double), _ v: ReferenceVector) -> Double {
        let dLat = (a.latitude - v.lat) * 111_320
        let dLon = (a.longitude - v.lon) * 111_320 * cos(v.lat * .pi / 180)
        return (dLat * dLat + dLon * dLon).squareRoot()
    }

    @Test(arguments: referenceVectors)
    func utmForwardMatchesPyproj(_ v: ReferenceVector) throws {
        let utm = try #require(UTM.forward(latitude: v.lat, longitude: v.lon, zone: v.zone))
        expect(utm.easting, isCloseTo: v.easting, within: 0.01)
        expect(utm.northing, isCloseTo: v.northing, within: 0.01)
    }

    /// Including the exceptions for Norway and Svalbard.
    @Test(arguments: referenceVectors)
    func utmZoneMatchesTheMGRSZone(_ v: ReferenceVector) {
        #expect(UTM.zone(latitude: v.lat, longitude: v.lon) == v.zone)
    }

    @Test(arguments: referenceVectors)
    func utmInverseRoundTrips(_ v: ReferenceVector) throws {
        let utm = try #require(UTM.forward(latitude: v.lat, longitude: v.lon))
        #expect(metersApart(UTM.inverse(utm), v) < 0.001)
    }

    @Test func utmIsUndefinedInPolarRegions() {
        #expect(UTM.forward(latitude: 85, longitude: 0) == nil)
        #expect(UTM.forward(latitude: -81, longitude: 0) == nil)
    }

    /// The reference library is a few millimetres off the exact projection, which flips the
    /// 1 m digit when a coordinate falls within that distance of a whole metre. UTM itself is
    /// checked to 0.01 m above, so the digits are allowed to differ by one.
    @Test(arguments: referenceVectors)
    func mgrsForwardMatchesTheReferenceToTheMeter(_ v: ReferenceVector) throws {
        let text = try #require(MGRS.format(latitude: v.lat, longitude: v.lon))
        let mine = Array(text.filter { $0 != " " })
        let theirs = Array(v.mgrs)
        try #require(mine.count == theirs.count, "\(text) vs \(v.mgrs)")
        let head = mine.count - 10
        #expect(String(mine[..<head]) == String(theirs[..<head]))
        for range in [head..<head + 5, head + 5..<head + 10] {
            let a = try #require(Int(String(mine[range])))
            let b = try #require(Int(String(theirs[range])))
            #expect(abs(a - b) <= 1, "\(text) vs \(v.mgrs)")
        }
    }

    @Test(arguments: referenceVectors)
    func mgrsParseRecoversThePointToWithinOneMeter(_ v: ReferenceVector) throws {
        #expect(metersApart(try #require(MGRS.parse(v.mgrs)), v) < 1)
    }

    @Test func mgrsParseAcceptsSpacesAndLowerPrecision() throws {
        let dulles = referenceVectors[0]
        #expect(metersApart(try #require(MGRS.parse("18S TJ 87168 13485")), dulles) < 1)
        #expect(metersApart(try #require(MGRS.parse("18STJ8713")), dulles) < 1500)
        #expect(MGRS.parse("18STJ") != nil)
    }

    @Test(arguments: ["", "18S", "18STJ123", "99STJ1234", "18IJK1234", "18STJ12345678901", "hello"])
    func mgrsParseRejectsMalformed(_ text: String) {
        #expect(MGRS.parse(text) == nil)
    }

    @Test(arguments: referenceVectors)
    func plusCodeEncodeMatchesTheReference(_ v: ReferenceVector) {
        #expect(PlusCode.encode(latitude: v.lat, longitude: v.lon, length: 10) == v.plus10)
        #expect(PlusCode.encode(latitude: v.lat, longitude: v.lon, length: 11) == v.plus11)
    }

    @Test(arguments: referenceVectors)
    func plusCodeDecodeMatchesTheReference(_ v: ReferenceVector) throws {
        let area = try #require(PlusCode.decode(v.plus10))
        expect(area.latitude, isCloseTo: v.plus10CenterLat, within: 1e-9)
        expect(area.longitude, isCloseTo: v.plus10CenterLon, within: 1e-9)
    }

    @Test func plusCodeDecodesGooglesExample() throws {
        let plex = try #require(PlusCode.decode("849VCWC8+R9"))
        expect(plex.latitude, isCloseTo: 37.4220625, within: 1e-9)
        expect(plex.longitude, isCloseTo: -122.0840625, within: 1e-9)
    }

    @Test func shortPlusCodeIsPlacedNearTheReference() throws {
        // The reference library expands VVGR+86 near Mountain View to 849VVVGR+86.
        let full = try #require(PlusCode.decode("849VVVGR+86"))
        let nearMountainView = try #require(
            PlusCode.recoverNearest("VVGR+86", referenceLatitude: 37.42, referenceLongitude: -122.08))
        expect(nearMountainView.latitude, isCloseTo: full.latitude, within: 1e-9)
        expect(nearMountainView.longitude, isCloseTo: full.longitude, within: 1e-9)

        // The same short code near Tokyo is a different place.
        let nearTokyo = try #require(
            PlusCode.recoverNearest("VVGR+86", referenceLatitude: 35.6, referenceLongitude: 139.7))
        #expect(nearTokyo.longitude > 100)
    }

    @Test func plusCodeParseHandlesFullShortAndPlaceNames() throws {
        let reference = (latitude: 37.42, longitude: -122.08)
        let full = try #require(PlusCode.parse("849VCWC8+R9", reference: reference))
        expect(full.latitude, isCloseTo: 37.4220625, within: 1e-9)
        let short = try #require(PlusCode.parse("vvgr+86 Mountain View, CA", reference: reference))
        // Four stripped digits leave a one-degree ambiguity, so this resolves to 849VVVGR+86.
        expect(short.latitude, isCloseTo: 37.8758125, within: 1e-6)
    }

    @Test(arguments: ["not a code", "", "849VCWC8+R", "849V", "849VCWC8", "+", "849VCWC8+R9+"])
    func plusCodeParseRejectsMalformed(_ text: String) {
        // Without its plus sign a code is incomplete. 849VCWC8+R: an odd digit count after the separator is invalid below 10 digits.
        #expect(PlusCode.parse(text, reference: (37.42, -122.08)) == nil)
    }
}
