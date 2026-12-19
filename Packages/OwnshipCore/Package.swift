// swift-tools-version: 6.0
// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import PackageDescription

let package = Package(
    name: "OwnshipCore",
    platforms: [.iOS(.v18), .macOS(.v13)],
    products: [.library(name: "OwnshipCore", targets: ["OwnshipCore"])],
    targets: [
        .target(name: "OwnshipCore"),
        .testTarget(
            name: "OwnshipCoreTests",
            dependencies: ["OwnshipCore"],
            resources: [.copy("Resources")]
        ),
    ]
)
