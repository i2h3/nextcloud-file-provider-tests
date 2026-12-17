// SPDX-FileCopyrightText: 2026 Iva Horn
// SPDX-License-Identifier: MIT

///
/// Which server under test a room ran against, as much of it as tells two of them apart.
///
/// A release and the same release with the High Performance Backend for Files are two entries of the matrix and two different subjects, and they carry the same tag. So a page which names the server by its tag alone says `latest` about both of them, which is no answer at all on the one run that deploys both in order to compare them.
///
/// It is the tag and the push flag together, and nothing else. The address and the container identifier would also tell two servers apart, and both would tell them apart on a rerun of the same matrix as well, which would put a container identifier on every row of every single-server run.
///
struct ServerIdentity: Hashable, CustomStringConvertible {
    ///
    /// The release, as the matrix asked for it.
    ///
    let tag: String

    ///
    /// Whether that release was deployed with the High Performance Backend for Files.
    ///
    let isPushEnabled: Bool

    ///
    /// What a row calls this server.
    ///
    var description: String {
        isPushEnabled ? "\(tag) with push" : tag
    }

    ///
    /// Take the identity of a server a room recorded.
    ///
    /// - Parameters:
    ///     - server: The server, as ``RoomManifest`` kept it.
    ///
    init(of server: RunManifestServer) {
        isPushEnabled = server.isPushEnabled
        tag = server.tag
    }
}
