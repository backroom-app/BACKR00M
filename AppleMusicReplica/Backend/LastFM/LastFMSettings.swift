import Combine
import Foundation

/// User-editable Last.fm credentials. API key + secret are typed into the
/// settings UI once and persisted in UserDefaults so they survive restarts
/// (no build-time plist placeholders). The Last.fm session key from
/// `auth.getMobileSession` is persisted by `LastFMClient`.
@MainActor
final class LastFMSettings: ObservableObject {
    static let shared = LastFMSettings()

    @Published var apiKey: String {
        didSet { UserDefaults.standard.set(apiKey, forKey: Keys.apiKey) }
    }
    @Published var apiSecret: String {
        didSet { UserDefaults.standard.set(apiSecret, forKey: Keys.apiSecret) }
    }

    var isConfigured: Bool {
        !apiKey.isEmpty && !apiSecret.isEmpty
    }

    private enum Keys {
        static let apiKey = "lastfm.apiKey"
        static let apiSecret = "lastfm.apiSecret"
    }

    private init() {
        let defaults = UserDefaults.standard
        apiKey = defaults.string(forKey: Keys.apiKey) ?? ""
        apiSecret = defaults.string(forKey: Keys.apiSecret) ?? ""
    }
}
