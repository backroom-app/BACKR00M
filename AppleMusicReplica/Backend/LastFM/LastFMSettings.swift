import Combine
import Foundation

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

    enum Keys {
        static let apiKey = "lastfm.apiKey"
        static let apiSecret = "lastfm.apiSecret"
    }

    private init() {
        let defaults = UserDefaults.standard
        apiKey = defaults.string(forKey: Keys.apiKey) ?? ""
        apiSecret = KeychainStore.migrateFromDefaults(key: Keys.apiSecret,
                                                      account: Keys.apiSecret)
    }
}
