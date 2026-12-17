// SPDX-FileCopyrightText: 2026 Iva Horn
// SPDX-License-Identifier: MIT

import Foundation

///
/// What the desktop client currently has on this machine.
///
/// This is what ``ClientReset`` is about to remove, and what it prints and asks about before it does. The tests are meant to be written and run on an ordinary developer machine, so the guard against wiping a configuration somebody cares about is an informed confirmation rather than a refusal to run.
///
public struct ClientInventory: Sendable, CustomStringConvertible {
    ///
    /// The accounts found in the client's configuration file, described as `user@host`.
    ///
    public let accounts: [String]

    ///
    /// The File Provider domain directories found under ``ClientPaths/cloudStorage`` which belong to the client.
    ///
    public let domainDirectories: [URL]

    ///
    /// The Keychain credentials this harness left behind, by account name.
    ///
    /// Named rather than counted, and counted rather than reduced to a flag, because this is the one part of the inventory which was wrong for as long as it existed: it asked for entries of a service the client never sets, so it always said there were none. A list is what makes the next wrong answer visible.
    ///
    public let keychainCredentials: [String]

    ///
    /// Whether the client or its File Provider extension is running.
    ///
    public let isRunning: Bool

    ///
    /// Whether the client is currently blocked from synchronising.
    ///
    /// Reported because a machine left blocked is otherwise indistinguishable from a machine on which everything times out for no visible reason.
    ///
    public let isSynchronisationBlocked: Bool

    ///
    /// The state directories which exist and would be removed.
    ///
    public let stateDirectories: [URL]

    ///
    /// Whether there is anything at all to remove.
    ///
    public var isEmpty: Bool {
        accounts.isEmpty && domainDirectories.isEmpty && stateDirectories.isEmpty && keychainCredentials.isEmpty && !isSynchronisationBlocked
    }

    public var description: String {
        guard !isEmpty else {
            return "No desktop client state found on this machine."
        }

        var lines = ["The following desktop client state was found and would be removed:"]

        if !accounts.isEmpty {
            lines.append("  Accounts: \(accounts.joined(separator: ", "))")
        }

        for directory in domainDirectories {
            lines.append("  Domain: \(directory.path(percentEncoded: false))")
        }

        for directory in stateDirectories {
            lines.append("  State: \(directory.path(percentEncoded: false))")
        }

        if !keychainCredentials.isEmpty {
            lines.append("  Keychain: \(keychainCredentials.count) credential\(keychainCredentials.count == 1 ? "" : "s") of earlier test accounts, \(keychainCredentials.prefix(3).joined(separator: ", "))\(keychainCredentials.count > 3 ? " and so on" : "")")
        }

        if isSynchronisationBlocked {
            lines.append("  Synchronisation is blocked by \"\(ClientSynchronisation.key)\" and would be unblocked.")
        }

        if isRunning {
            lines.append("  The client is currently running and would be quit.")
        }

        return lines.joined(separator: "\n")
    }

    ///
    /// Create an inventory.
    ///
    /// - Parameters:
    ///     - accounts: The accounts found in the client's configuration file.
    ///     - domainDirectories: The File Provider domain directories belonging to the client.
    ///     - stateDirectories: The state directories which exist.
    ///     - keychainCredentials: The Keychain credentials this harness left behind, by account name.
    ///     - isRunning: Whether the client or its extension is running.
    ///     - isSynchronisationBlocked: Whether the client is blocked from synchronising.
    ///
    public init(accounts: [String], domainDirectories: [URL], stateDirectories: [URL], keychainCredentials: [String], isRunning: Bool, isSynchronisationBlocked: Bool = false) {
        self.accounts = accounts
        self.domainDirectories = domainDirectories
        self.keychainCredentials = keychainCredentials
        self.isRunning = isRunning
        self.isSynchronisationBlocked = isSynchronisationBlocked
        self.stateDirectories = stateDirectories
    }
}
