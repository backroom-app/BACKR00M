import CryptoKit
import Foundation
import Security

/// The platform secret store for user-typed credentials (Last.fm session
/// key + API secret, Spotify client secret). UserDefaults travels in device
/// backups and has no per-item access control; anything here is a
/// long-lived credential that can act as the user, so it lives in Keychain
/// under the app's service with one account per secret.
///
/// Non-credential flags (enabled toggles, public IDs, usernames) live in
/// settings.json; secrets live in the encrypted Credentials.json (see below).
enum KeychainStore {
    private static var service: String {
        Bundle.main.bundleIdentifier ?? "backroom"
    }

    private static func query(account: String) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: service,
         kSecAttrAccount as String: account]
    }

    static func rawRead(account: String) -> String? {
        var query = query(account: account)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        let value = String(data: data, encoding: .utf8)
        return (value?.isEmpty ?? true) ? nil : value
    }

    static func rawSave(_ value: String, account: String) {
        guard !value.isEmpty else { rawDelete(account: account); return }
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

    static func rawDelete(account: String) {
        SecItemDelete(query(account: account) as CFDictionary)
    }

    // MARK: - Encrypted credentials file
    //
    // Every secret lives in `Credentials.json` in the Files folder, AES-GCM
    // encrypted, so deleting the app's files really deletes them. The key is
    // the one thing kept in the real Keychain (this device only), so the file
    // is useless on its own: shared, backed up or read in Files it is noise.
    // shortcut: protects the file, not the running app; upgrade: Secure Enclave key.

    private static let masterAccount = "credentials.masterkey"
    private static let cache = Locked<[String: String]?>(nil)

    private static let file = SavedFile<[String: String]>(
        CredentialsFile.name, format: CredentialsFile.format(key: { masterKey }))

    private static var masterKey: SymmetricKey {
        if let b64 = rawRead(account: masterAccount), let d = Data(base64Encoded: b64), d.count == 32 {
            return SymmetricKey(data: d)
        }
        let key = SymmetricKey(size: .bits256)
        rawSave(key.withUnsafeBytes { Data($0) }.base64EncodedString(), account: masterAccount)
        return key
    }

    private static func load(_ cache: inout [String: String]?) -> [String: String] {
        if let cache { return cache }
        let out = file.value ?? [:]
        cache = out
        return out
    }

    private static func store(_ dict: [String: String], _ cache: inout [String: String]?) {
        cache = dict
        _ = masterKey
        file.save(dict)
    }

    static func read(account: String) -> String? {
        cache.withLock { cache in
            var dict = load(&cache)
            if let v = dict[account], !v.isEmpty { return v }
            // Older builds kept it as a Keychain item: move it into the file once.
            guard let old = rawRead(account: account), !old.isEmpty else { return nil }
            dict[account] = old
            store(dict, &cache)
            rawDelete(account: account)
            return old
        }
    }

    static func save(_ value: String, account: String) {
        cache.withLock { cache in
            var dict = load(&cache)
            if value.isEmpty { dict.removeValue(forKey: account) } else { dict[account] = value }
            store(dict, &cache)
            rawDelete(account: account)
        }
    }

    static func delete(account: String) {
        cache.withLock { cache in
            var dict = load(&cache)
            dict.removeValue(forKey: account)
            store(dict, &cache)
            rawDelete(account: account)
        }
    }

    static func moveFileValueToKeychain(account: String) {
        cache.withLock { cache in
            var dict = load(&cache)
            guard let value = dict.removeValue(forKey: account), !value.isEmpty else { return }
            if rawRead(account: account) == nil { rawSave(value, account: account) }
            store(dict, &cache)
        }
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
