import Foundation
import Security

/// The platform secret store for user-typed credentials (Last.fm session
/// key + API secret, Spotify client secret). UserDefaults travels in device
/// backups and has no per-item access control; anything here is a
/// long-lived credential that can act as the user, so it lives in Keychain
/// under the app's service with one account per secret.
///
/// Non-credential flags (enabled toggles, public IDs, usernames) stay in
/// UserDefaults — only secrets move here.
enum KeychainStore {
    private static var service: String {
        Bundle.main.bundleIdentifier ?? "music.replica"
    }

    private static func query(account: String) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: service,
         kSecAttrAccount as String: account]
    }

    static func read(account: String) -> String? {
        var query = query(account: account)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        let value = String(data: data, encoding: .utf8)
        return (value?.isEmpty ?? true) ? nil : value
    }

    static func save(_ value: String, account: String) {
        guard !value.isEmpty else { delete(account: account); return }
        guard let data = value.data(using: .utf8) else { return }
        var query = query(account: account)
        let status = SecItemCopyMatching(query as CFDictionary, nil)
        if status == errSecSuccess {
            SecItemUpdate(query as CFDictionary, [kSecValueData as String: data] as CFDictionary)
        } else {
            query[kSecValueData as String] = data
            query[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
            SecItemAdd(query as CFDictionary, nil)
        }
    }

    static func delete(account: String) {
        SecItemDelete(query(account: account) as CFDictionary)
    }

    /// One-time move of a secret out of UserDefaults (builds ≤ 23 stored
    /// them there). Returns the migrated value or "" when there was none.
    static func migrateFromDefaults(key: String, account: String) -> String {
        if let current = read(account: account), !current.isEmpty { return current }
        let legacy = UserDefaults.standard.string(forKey: key) ?? ""
        if !legacy.isEmpty {
            save(legacy, account: account)
            UserDefaults.standard.removeObject(forKey: key)
        }
        return legacy
    }
}
