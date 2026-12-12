import CryptoKit
import Foundation
import Security

enum KeychainStore {
    struct KeyUnavailable: Error {
        let status: OSStatus
    }

    private static var service: String {
        Bundle.main.bundleIdentifier ?? "backroom"
    }

    private static func query(account: String) -> [String: Any] {
        [Security.kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: service,
         kSecAttrAccount as String: account]
    }

    private static func copy(account: String) -> (status: OSStatus, data: Data?) {
        var query = query(account: account)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        let status = Security.SecItemCopyMatching(query as CFDictionary, &result)
        return (status, result as? Data)
    }

    static func rawRead(account: String) -> String? {
        let found = copy(account: account)
        guard found.status == errSecSuccess, let data = found.data else { return nil }
        let value = String(data: data, encoding: .utf8)
        return (value?.isEmpty ?? true) ? nil : value
    }

    @discardableResult
    static func rawSave(_ value: String, account: String) -> OSStatus {
        guard !value.isEmpty else { rawDelete(account: account); return errSecSuccess }
        let item: [String: Any] = [kSecValueData as String: Data(value.utf8),
                                   kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly]
        var query = query(account: account)
        let status = Security.SecItemUpdate(query as CFDictionary, item as CFDictionary)
        guard status == errSecItemNotFound else { return status }
        query.merge(item) { $1 }
        return Security.SecItemAdd(query as CFDictionary, nil)
    }

    static func rawDelete(account: String) {
        Security.SecItemDelete(query(account: account) as CFDictionary)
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
    private static let loadedKey = Locked<CryptoKit.SymmetricKey?>(nil)

    private static let file = sealedFile()

    private static func sealedFile() -> SavedFile<[String: String]> {
        let place = SealedPlace.live.adopt(CredentialsFile.name,
                                           movingFrom: DatabaseStore.folder.appendingPathComponent(CredentialsFile.name),
                                           backup: AppDataRegistry.backupURL(CredentialsFile.name))
        return SavedFile(url: place.url, backupURL: place.backupURL, format: CredentialsFile.format(key: { try masterKey() }))
    }

    private static func masterKey() throws -> CryptoKit.SymmetricKey {
        try loadedKey.withLock { loaded in
            if let loaded { return loaded }
            let key = try storedMasterKey() ?? newMasterKey()
            loaded = key
            return key
        }
    }

    private static func storedMasterKey() throws -> CryptoKit.SymmetricKey? {
        let found = copy(account: masterAccount)
        guard found.status != errSecItemNotFound else { return nil }
        guard found.status == errSecSuccess else { throw KeyUnavailable(status: found.status) }
        guard let text = found.data.flatMap({ String(data: $0, encoding: .utf8) }),
              let bytes = Data(base64Encoded: text), bytes.count == 32 else { return nil }
        return CryptoKit.SymmetricKey(data: bytes)
    }

    private static func newMasterKey() throws -> CryptoKit.SymmetricKey {
        let key = CryptoKit.SymmetricKey(size: .bits256)
        let status = rawSave(key.withUnsafeBytes { Data($0) }.base64EncodedString(), account: masterAccount)
        guard status == errSecSuccess else { throw KeyUnavailable(status: status) }
        return key
    }

    private static func secrets() -> [String: String]? {
        do {
            _ = try masterKey()
        } catch {
            SavedFiles.report("saved skipped \(CredentialsFile.name)",
                              "\(CredentialsFile.name) was left as it is: its Keychain key could not be read (\(error))")
            return nil
        }
        return file.value ?? [:]
    }

    static func read(account: String) -> String? {
        lock.withLock { _ in
            guard var dict = secrets() else { return nil }
            if let v = dict[account], !v.isEmpty { return v }
            guard let old = rawRead(account: account) else { return nil }
            dict[account] = old
            file.save(dict)
            rawDelete(account: account)
            return old
        }
    }

    @discardableResult
    static func save(_ value: String, account: String) -> Bool {
        lock.withLock { _ in
            if value.isEmpty { rawDelete(account: account) }
            guard var dict = secrets() else { return false }
            if value.isEmpty {
                guard dict.removeValue(forKey: account) != nil else { return true }
            } else {
                guard dict[account] != value else { return true }
                dict[account] = value
            }
            file.save(dict)
            return true
        }
    }

    static func delete(account: String) {
        save("", account: account)
    }

    static func fileValue(account: String) -> String? {
        lock.withLock { _ in secrets()?[account] }
    }

    @discardableResult
    static func updateFileValues(prefix: String, _ change: (inout [String: String]) -> Void) -> Bool {
        lock.withLock { _ in
            guard let dict = secrets() else { return false }
            let mine = dict.filter { $0.key.hasPrefix(prefix) }
            var changed = mine
            change(&changed)
            changed = changed.filter { $0.key.hasPrefix(prefix) }
            guard changed != mine else { return true }
            file.save(dict.filter { !$0.key.hasPrefix(prefix) }.merging(changed) { $1 })
            return true
        }
    }

    static func moveFileValueToKeychain(account: String) {
        lock.withLock { _ in
            guard var dict = secrets(), let value = dict.removeValue(forKey: account), !value.isEmpty else { return }
            if rawRead(account: account) == nil, rawSave(value, account: account) != errSecSuccess { return }
            file.save(dict)
        }
    }

    static func migrateFromDefaults(key: String, account: String) -> String {
        if let current = read(account: account) { return current }
        let legacy = UserDefaults.standard.string(forKey: key) ?? ""
        if !legacy.isEmpty, save(legacy, account: account) {
            UserDefaults.standard.removeObject(forKey: key)
        }
        return legacy
    }
}
