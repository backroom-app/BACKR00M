import Combine
import Foundation

/// User-editable Last.fm credentials. The API key is typed into the
/// settings UI once and persisted in UserDefaults (it is public). The API
/// SECRET lives in Keychain — it signs every request and travels in
/// backups when left in preferences. The session key from
/// `auth.getMobileSession` is persisted by `LastFMClient`, also Keychain.
@MainActor
final class LastFMSettings: ObservableObject {
    static let shared = LastFMSettings()

    @Published var apiKey: String {
        didSet { UserDefaults.standard.set(apiKey, forKey: Keys.apiKey) }
    }
    @Published var apiSecret: String {
        didSet { KeychainStore.save(apiSecret, account: Keys.apiSecret) }
    }

    var isConfigured: Bool {
        !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !apiSecret.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Single definition of the Last.fm preference keys (the client reads
    /// the same secret — one rename can no longer silently disconnect it).
    enum Keys {
        static let apiKey = "lastfm.apiKey"
        static let apiSecret = "lastfm.apiSecret"
    }

    private init() {
        let defaults = UserDefaults.standard
        apiKey = defaults.string(forKey: Keys.apiKey) ?? ""
        // One-time migration out of UserDefaults (build ≤ 23).
        apiSecret = KeychainStore.migrateFromDefaults(key: Keys.apiSecret,
                                                      account: Keys.apiSecret)
    }
}
