// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// Starts the app, or in Debug builds run by the unit tests, `TestHost` instead, so nothing
/// the app starts at launch runs around the tests or reads the standard settings.
@main
enum OwnshipMain {
    static func main() {
        #if DEBUG
            if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil {
                TestHost.main()
                return
            }
        #endif
        OwnshipApp.main()
    }
}
