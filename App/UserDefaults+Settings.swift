// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import Foundation

/// Reads a setting the way `@AppStorage` does, so values passed as launch arguments, such as
/// `-simulating YES`, are understood too.
nonisolated extension UserDefaults {
    func bool(_ key: String, default value: Bool) -> Bool {
        object(forKey: key) == nil ? value : bool(forKey: key)
    }

    func double(_ key: String, default value: Double) -> Double {
        object(forKey: key) == nil ? value : double(forKey: key)
    }

    func string(_ key: String, default value: String) -> String {
        string(forKey: key) ?? value
    }

    func choice<T: RawRepresentable>(_ key: String, default value: T) -> T where T.RawValue == String {
        string(forKey: key).flatMap { T(rawValue: $0) } ?? value
    }
}
