import CryptoKit
import Foundation
import Security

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

    @discardableResult
    static func rawSave(_ value: String, account: String) -> OSStatus {
        guard !value.isEmpty else { rawDelete(account: account); return errSecSuccess }
        let item: [String: Any] = [kSecValueData as String: Data(value.utf8),
                                   kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly]
        var query = query(account: account)
        let status = SecItemUpdate(query as CFDictionary, item as CFDictionary)
        guard status == errSecItemNotFound else { return status }
        query.merge(item) { $1 }
        return SecItemAdd(query as CFDictionary, nil)
    }

    static func rawDelete(account: String) {
        SecItemDelete(query(account: account) as CFDictionary)
    }

    static var installMarker: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("KeychainInstall.marker")
    }

    static func forgetLeftovers(_ accounts: [String], unless marker: URL) {
        guard !FileManager.default.fileExists(atPath: marker.path) else { return }
        accounts.forEach { rawDelete(account: $0) }
        try? FileManager.default.createDirectory(at: marker.deletingLastPathComponent(),
                                                 withIntermediateDirectories: true)
        FileManager.default.createFile(atPath: marker.path, contents: Data())
    }

    private static let masterAccount = "credentials.masterkey"
    private static let lock = Locked(())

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

    private static func store(_ dict: [String: String]) {
        _ = masterKey
        file.save(dict)
    }

    static func read(account: String) -> String? {
        lock.withLock { _ in
            var dict = file.value ?? [:]
            if let v = dict[account], !v.isEmpty { return v }
            guard let old = rawRead(account: account) else { return nil }
            dict[account] = old
            store(dict)
            rawDelete(account: account)
            return old
        }
    }

    static func save(_ value: String, account: String) {
        lock.withLock { _ in
            var dict = file.value ?? [:]
            if value.isEmpty {
                rawDelete(account: account)
                guard dict.removeValue(forKey: account) != nil else { return }
            } else {
                guard dict[account] != value else { return }
                dict[account] = value
            }
            store(dict)
        }
    }

    static func delete(account: String) {
        save("", account: account)
    }

    static func moveFileValueToKeychain(account: String) {
        lock.withLock { _ in
            var dict = file.value ?? [:]
            guard let value = dict.removeValue(forKey: account), !value.isEmpty else { return }
            if rawRead(account: account) == nil, rawSave(value, account: account) != errSecSuccess { return }
            store(dict)
        }
    }

    static func migrateFromDefaults(key: String, account: String) -> String {
        if let current = read(account: account) { return current }
        let legacy = UserDefaults.standard.string(forKey: key) ?? ""
        if !legacy.isEmpty {
            save(legacy, account: account)
            UserDefaults.standard.removeObject(forKey: key)
        }
        return legacy
    }
}
