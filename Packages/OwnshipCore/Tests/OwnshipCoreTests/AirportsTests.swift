// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation
import Testing

@testable import OwnshipCore

struct AirportsTests {
    @Test func codesAreUnique() {
        #expect(Set(Airport.all.map(\.code)).count == Airport.all.count)
    }

    @Test(arguments: Airport.all)
    func coordinatesAreInRange(_ airport: Airport) {
        #expect(abs(airport.latitude) <= 90)
        #expect(abs(airport.longitude) <= 180)
        #expect(airport.code != "custom", "the code means the user's own position")
    }

    @Test func hemispheresHaveTheRightSigns() throws {
        #expect(try #require(Airport.find("KATL")).longitude < 0)
        #expect(try #require(Airport.find("EGLL")).longitude < 0)
        #expect(try #require(Airport.find("YSSY")).latitude < 0)
        #expect(try #require(Airport.find("RJTT")).longitude > 0)
    }

    /// OpenStreetMap runway centerlines (ODbL), kept in Resources/runways.json and used only here.
    private struct RunwayData: Decodable {
        var runways: [String: [[[Double]]]]
    }

    private static let runwayCenterlines: [String: [[[Double]]]] = {
        guard let url = Bundle.module.url(forResource: "runways", withExtension: "json", subdirectory: "Resources"),
            let data = try? Data(contentsOf: url),
            let decoded = try? JSONDecoder().decode(RunwayData.self, from: data)
        else { return [:] }
        return decoded.runways
    }()

    /// A simulated aircraft must never appear to be on a runway.
    @Test(arguments: Airport.all)
    func positionIsAtLeast300MetersFromAnyRunway(_ airport: Airport) throws {
        let runways = try #require(Self.runwayCenterlines[airport.code], "no runway data for \(airport.code)")
        let metersPerLon = 111_320 * cos(airport.latitude * .pi / 180)
        func xy(_ p: [Double]) -> (x: Double, y: Double) {
            ((p[1] - airport.longitude) * metersPerLon, (p[0] - airport.latitude) * 110_574)
        }
        var nearest = Double.infinity
        for line in runways {
            try #require(line.count >= 2, "a runway centerline needs two points")
            for (a, b) in zip(line.map(xy), line.map(xy).dropFirst()) {
                let (dx, dy) = (b.x - a.x, b.y - a.y)
                let length2 = dx * dx + dy * dy
                let t = length2 == 0 ? 0 : max(0, min(1, (-a.x * dx - a.y * dy) / length2))
                let (px, py) = (a.x + t * dx, a.y + t * dy)
                nearest = min(nearest, (px * px + py * py).squareRoot())
            }
        }
        #expect(nearest >= 300, "\(Int(nearest)) m from a runway")
    }
}

extension Airport: CustomTestStringConvertible {
    public var testDescription: String { code }
}
