// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

#if DEBUG
    import SwiftUI

    /// The app the unit tests run in: one empty window.
    struct TestHost: App {
        var body: some Scene { WindowGroup { EmptyView() } }
    }
#endif
