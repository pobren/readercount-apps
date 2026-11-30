// The sign in lives in the Keychain, only on this device. On iPhone and iPad it's kept in the App Group's access
// group, so the widget can use it too; where that isn't allowed (unsigned test builds) it stays with the app.
// On the Mac it goes in the modern (data protection) keychain, which doesn't lock with the screen or lose track of
// the app after an update, as the older file keychain could; a sign in saved there by an earlier version moves over.

import Foundation
import Security

enum Keychain {
    private static let service = "com.readercount.app"

    /// The Keychain couldn't be read just now (locked, busy): not the same as "there's no sign in".
    struct Unavailable: Error { let status: OSStatus }

    private static func query(_ account: String, shared: Bool, legacy: Bool = false) -> [String: Any] {
        var q: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service, kSecAttrAccount as String: account]
        #if os(iOS)
        if shared { q[kSecAttrAccessGroup as String] = Shared.group }
        #else
        if !legacy { q[kSecUseDataProtectionKeychain as String] = true }
        #endif
        return q
    }

    /// The places to try, best first.
    private static var places: [(shared: Bool, legacy: Bool)] {
        #if os(iOS)
        [(true, false), (false, false)]
        #else
        [(false, false), (false, true)]
        #endif
    }

    static func save(_ account: String, _ value: String) {
        // Change it in place where it's already there, so the widget never catches a moment with no sign in.
        #if os(iOS)
        for p in places {
            let change: [String: Any] = [kSecValueData as String: Data(value.utf8)]
            if SecItemUpdate(query(account, shared: p.shared) as CFDictionary, change as CFDictionary) == errSecSuccess { return }
        }
        #else
        let change: [String: Any] = [kSecValueData as String: Data(value.utf8)]
        if SecItemUpdate(query(account, shared: false) as CFDictionary, change as CFDictionary) == errSecSuccess {
            SecItemDelete(query(account, shared: false, legacy: true) as CFDictionary)
            return
        }
        #endif
        delete(account)
        for p in places {
            var q = query(account, shared: p.shared, legacy: p.legacy)
            q[kSecValueData as String] = Data(value.utf8)
            q[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
            if SecItemAdd(q as CFDictionary, nil) == errSecSuccess { return }
        }
    }

    /// The saved value, nil when there's none, or Unavailable when the Keychain couldn't be read.
    static func read(_ account: String) throws -> String? {
        var failed: OSStatus?
        for p in places {
            var q = query(account, shared: p.shared, legacy: p.legacy)
            q[kSecReturnData as String] = true
            q[kSecMatchLimit as String] = kSecMatchLimitOne
            var out: AnyObject?
            let status = SecItemCopyMatching(q as CFDictionary, &out)
            if status == errSecSuccess, let data = out as? Data, let s = String(data: data, encoding: .utf8) {
                #if os(macOS)
                // Found in the older keychain: move it to the modern one.
                if p.legacy { save(account, s) }
                #endif
                return s
            }
            // Not found, or a place this build isn't allowed to use: try the next one.
            if status != errSecItemNotFound && status != errSecMissingEntitlement && status != errSecNoSuchAttr { failed = status }
        }
        if let failed { throw Unavailable(status: failed) }
        return nil
    }

    static func delete(_ account: String) {
        for p in places { SecItemDelete(query(account, shared: p.shared, legacy: p.legacy) as CFDictionary) }
    }
}
