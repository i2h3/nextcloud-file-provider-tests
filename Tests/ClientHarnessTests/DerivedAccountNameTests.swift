// SPDX-FileCopyrightText: 2026 Iva Horn
// SPDX-License-Identifier: MIT

@testable import ClientHarness
import Testing

///
/// Tests for ``DerivedAccountName``.
///
/// What is being protected here is a bulk deletion from somebody's login Keychain. The client stores an account's credential with no service at all, which is a shape it shares with other applications' keys, so the account name is the only thing separating this harness's leftovers from a credential somebody needs. A matcher which is too generous does not leave clutter behind — it deletes something nobody can get back.
///
/// The rejections are therefore the point of this suite, and they are written as whole names rather than as a description of the rule, so that a reader can see what would and would not be destroyed.
///
@Suite("Derived account name")
struct DerivedAccountNameTests {
    @Test(arguments: [
        "remotedelete.file.dataless-9005bf8f-001",
        "naming.fromserver.precomposed-1a2b3c4d-255",
        "clienttoserver.atomicsave-4f8a6d26-002",
        "a-00000000-000",
        "local-move-with-hyphens-deadbeef-042",
        "has_underscore.and.dots@host-0f0f0f0f-999",
    ])
    func `A name this harness derived is recognised.`(_ account: String) {
        #expect(DerivedAccountName.matches(account))
    }

    @Test(arguments: [
        "",
        "admin",
        "user2",
        "com.apple.WebKit.WebCrypto.master+com.apple.Safari",
        "A0F3026B-A68D-4B3A-9E4C-4451410A3BBE",
        "gh:github.com",
        "nextcloud-test-decoy-2B4D7E24-59F6-451A-BB59-9678B4FBB95B",
        "remotedelete.file.dataless-9005bf8f-01",
        "remotedelete.file.dataless-9005bf8f-0012",
        "remotedelete.file.dataless-9005bf8-001",
        "remotedelete.file.dataless-9005bf8ff-001",
        "remotedelete.file.dataless-9005BF8F-001",
        "remotedelete.file.dataless-9005bg8f-001",
        "remotedelete.file.dataless-9005bf8f-00a",
        "-9005bf8f-001",
        "UPPERCASE.stem-9005bf8f-001",
        "has space-9005bf8f-001",
        "9005bf8f-001",
    ])
    func `A name this harness did not derive is left alone.`(_ account: String) {
        #expect(!DerivedAccountName.matches(account), "\"\(account)\" would be deleted from the login Keychain, and it is not ours to delete.")
    }

    ///
    /// Every real account name taken off the machine this was written on, including the ones which are not ours.
    ///
    /// The six at the end are the credentials which were sharing the Keychain with one thousand eight hundred and eighty-one of ours, and none of them may be matched.
    ///
    @Test
    func `A real Keychain separates into ours and everybody else's.`() {
        let ours = [
            "remotedelete.file.dataless-9005bf8f-001",
            "localmove.bundle.materialized-mater-6eb1d6f8-231",
            "remotecontentupdate.bundle.material-db447412-272",
        ]

        let theirs = [
            "com.apple.assistant",
            "com.apple.NetworkServiceProxy.ProxyToken",
            "TelephonyUtilities",
            "Codex Safe Storage",
            "fork:https://github.com.i2h3.accesstoken",
            "asc-desktop-crypto-key",
        ]

        for account in ours {
            #expect(DerivedAccountName.matches(account))
        }

        for account in theirs {
            #expect(!DerivedAccountName.matches(account), "\"\(account)\" is somebody else's credential and would be deleted.")
        }
    }
}
