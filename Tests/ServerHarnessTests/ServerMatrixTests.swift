// SPDX-FileCopyrightText: 2026 Iva Horn
// SPDX-License-Identifier: MIT

@testable import ServerHarness
import Testing

///
/// Tests for ``ServerMatrix``.
///
/// What `--with-push` means depends on whether the run named its releases, and the two meanings are opposite: asked for a matrix, push adds a second deployment of each release so the two can be compared; asked for particular releases, push replaces the plain deployment rather than doubling it. Getting that backwards either halves a comparison or doubles an overnight run, and neither announces itself.
///
@Suite("Server matrix")
struct ServerMatrixTests {
    @Test
    func `Without explicit tags, push adds a second variant of each release.`() {
        #expect(ServerMatrix.pushVariants(tags: [], includesPush: false) == [false])
        #expect(ServerMatrix.pushVariants(tags: [], includesPush: true) == [false, true])
    }

    @Test(arguments: [["latest"], ["35", "34"]])
    func `With explicit tags, push replaces the plain variant rather than adding to it.`(_ tags: [String]) {
        #expect(ServerMatrix.pushVariants(tags: tags, includesPush: false) == [false])
        #expect(ServerMatrix.pushVariants(tags: tags, includesPush: true) == [true])
    }
}
