// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import OwnshipCore
import Testing

@testable import Ownship

@MainActor
struct SendStatusDisplayTests {
    /// A pilot reads green as "the EFB has my real position". Simulating, holding back and
    /// searching are not that.
    @Test(arguments: ThemeID.allCases, SendStatus.allCases)
    func greenOnlyWhileARealPositionIsSent(_ theme: ThemeID, _ status: SendStatus) {
        let isGreen = theme.theme.color(for: status) == theme.theme.ok
        #expect(isGreen == (status == .sending))
    }
}
