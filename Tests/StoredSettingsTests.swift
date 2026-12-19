// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation
import OwnshipCore
import Testing

@testable import Ownship

/// Settings are kept under the keys earlier versions used, so an update keeps what was chosen.
@MainActor
struct StoredSettingsTests {
    private let scratch = ScratchDefaults()

    @Test func aFreshInstallStartsFromTheDefaults() {
        let model = OwnshipModel(defaults: scratch.defaults)
        #expect(model.mode == .auto)
        #expect(model.unicastIP == "")
        #expect(model.multicast == false)
        #expect(model.deviceName == PacketBuilder.defaultDeviceName)
        #expect(model.speedUnit == .knots)
        #expect(model.lengthUnit == .feet)
        #expect(model.simulating == false)
        #expect(model.simulatedLocationID == "KATL")
        #expect(model.coordinateFormat == .decimalDegrees)
        #expect(model.language == .system)
        #expect(model.appearanceMode == .single)
        #expect(model.themeID == .goldenHour)
        #expect(model.dayThemeID == .aluminum)
        #expect(model.nightThemeID == .blackbird)
        #expect(model.liveActivityEnabled == true)
    }

    @Test func savedSettingsAreReadBack() {
        let saved: [String: Any] = [
            "destinationMode": "manual", "unicastIP": "::1", "multicast": true, "deviceName": "Left seat",
            "speedUnit": "kph", "lengthUnit": "meters", "simulating": true, "simulatedLocationID": "custom",
            "coordinateFormat": "mgrs", "customLat": 12.5, "customLon": -45.25, "customAltMeters": 300.0,
            "appLanguage": "de", "appearanceMode": "system", "theme": "sectional", "dayTheme": "goldenHour",
            "nightTheme": "flightCenter", "liveActivityEnabled": false,
        ]
        scratch.defaults.setValuesForKeys(saved)
        let model = OwnshipModel(defaults: scratch.defaults)
        #expect(model.mode == .manual)
        #expect(model.unicastIP == "::1")
        #expect(model.multicast == true)
        #expect(model.deviceName == "Left seat")
        #expect(model.speedUnit == .kph)
        #expect(model.lengthUnit == .meters)
        #expect(model.simulating == true)
        #expect(model.simulatedLocationID == "custom")
        #expect(model.coordinateFormat == .mgrs)
        #expect(model.customLatitude == 12.5)
        #expect(model.customLongitude == -45.25)
        #expect(model.customAltitudeMeters == 300)
        #expect(model.language == .german)
        #expect(model.appearanceMode == .system)
        #expect(model.themeID == .sectional)
        #expect(model.dayThemeID == .goldenHour)
        #expect(model.nightThemeID == .flightCenter)
        #expect(model.liveActivityEnabled == false)
    }

    /// Launch arguments such as `-simulating YES` arrive as text.
    @Test func settingsGivenAsTextAreUnderstood() {
        scratch.defaults.setValuesForKeys(["simulating": "YES", "customLat": "33.6367"])
        let model = OwnshipModel(defaults: scratch.defaults)
        #expect(model.simulating == true)
        #expect(model.customLatitude == 33.6367)
    }

    @Test func aChangedSettingIsSaved() {
        let model = OwnshipModel(defaults: scratch.defaults)
        model.mode = .manual
        model.multicast = true
        model.lengthUnit = .meters
        model.customLatitude = 1.5
        model.themeID = .blackbird
        model.language = .french
        #expect(scratch.stored("destinationMode") as? String == "manual")
        #expect(scratch.stored("multicast") as? Bool == true)
        #expect(scratch.stored("lengthUnit") as? String == "meters")
        #expect(scratch.stored("customLat") as? Double == 1.5)
        #expect(scratch.stored("theme") as? String == "blackbird")
        #expect(scratch.stored("appLanguage") as? String == "fr")
        #expect(scratch.stored("AppleLanguages") as? [String] == ["fr"], "iOS shows its prompts in the same language")
    }

    @Test func choosingCustomStartsFromTheSelectedAirport() throws {
        let model = OwnshipModel(defaults: scratch.defaults)
        let atlanta = try #require(Airport.find("KATL"))
        model.simulatedLocationSelection = OwnshipModel.customLocationID
        #expect(model.simulatedLocationID == OwnshipModel.customLocationID)
        #expect(model.customLatitude == atlanta.latitude)
        #expect(model.customLongitude == atlanta.longitude)
        #expect(model.customAltitudeMeters == atlanta.elevationMeters)
    }

    @Test func theCustomElevationIsEnteredInTheDisplayUnit() {
        let model = OwnshipModel(defaults: scratch.defaults)
        model.lengthUnit = .feet
        model.customAltitudeInLengthUnit = 1000
        expect(model.customAltitudeMeters, isCloseTo: 304.8, within: 0.001)
        expect(model.customAltitudeInLengthUnit, isCloseTo: 1000, within: 0.001)
    }
}
