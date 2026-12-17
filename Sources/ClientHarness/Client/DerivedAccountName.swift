// SPDX-FileCopyrightText: 2026 Iva Horn
// SPDX-License-Identifier: MIT

import Foundation

///
/// Recognises an account name this harness derived for a test.
///
/// Every test runs as its own Nextcloud user, and that user's name is derived from the test rather than generated, so a leftover on a server or on this machine says which test left it behind. The shape is `<stem>-<eight hexadecimal digits>-<three digits>`: a sanitized test name, a hash of it which is stable across processes, and the ordinal separating the runs of a parameterized test.
///
/// It lives here, beside the code which removes the leftovers, rather than beside `TestUserName` which produces them, because the dependency only runs one way: `ServerHarness` is built on `ClientHarness` and not the other way round. `ServerHarnessTests` pins the two together by asserting that every name it derives is recognised here, so the shape cannot drift apart in the middle.
///
/// What it is for is the Keychain. The client stores an account's credential as a generic password whose service is empty and whose account is the user name, which is a shape nothing can be matched on — an empty service is shared with Safari's own keys, among others. The derived name is therefore the only safe discriminator there is, and it is deliberately narrow: three parts, fixed lengths, lower case.
///
public enum DerivedAccountName {
    ///
    /// The characters a sanitized test name can contain.
    ///
    /// The same set ``TestUserName`` reduces a test name to, which is what `occ user:add` accepts.
    ///
    static let stemCharacters = Set("abcdefghijklmnopqrstuvwxyz0123456789-_.@")

    ///
    /// Whether a name has the shape this harness derives.
    ///
    /// - Parameters:
    ///     - account: The name to judge.
    ///
    /// - Returns: `true` if it was derived for a test.
    ///
    public static func matches(_ account: String) -> Bool {
        let parts = account.split(separator: "-", omittingEmptySubsequences: false)

        guard parts.count >= 3 else {
            return false
        }

        let ordinal = parts[parts.count - 1]
        let hash = parts[parts.count - 2]
        let stem = parts[0 ..< (parts.count - 2)].joined(separator: "-")

        guard ordinal.count == 3 else {
            return false
        }

        guard ordinal.allSatisfy(\.isNumber) else {
            return false
        }

        guard hash.count == 8 else {
            return false
        }

        guard hash.allSatisfy({ $0.isHexDigit && !$0.isUppercase }) else {
            return false
        }

        guard !stem.isEmpty else {
            return false
        }

        return stem.allSatisfy { stemCharacters.contains($0) }
    }
}
