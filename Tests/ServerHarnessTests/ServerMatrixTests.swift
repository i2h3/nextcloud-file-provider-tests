// SPDX-FileCopyrightText: 2026 Nextcloud contributors
// SPDX-License-Identifier: MIT

@testable import ServerHarness
import Testing

///
/// Covers push selection for explicit and automatically derived server tags.
///
@Suite("Server matrix")
struct ServerMatrixTests {
    @Test
    func `automatic tags`() {
        #expect(ServerMatrix.pushVariants(tags: [], includesPush: false) == [false])
        #expect(ServerMatrix.pushVariants(tags: [], includesPush: true) == [false, true])
    }

    @Test(arguments: [["latest"], ["35", "34"]])
    func `explicit tags`(_ tags: [String]) {
        #expect(ServerMatrix.pushVariants(tags: tags, includesPush: false) == [false])
        #expect(ServerMatrix.pushVariants(tags: tags, includesPush: true) == [true])
    }
}
