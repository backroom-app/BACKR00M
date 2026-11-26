import Combine
import Foundation

@MainActor
final class SpotifySettings: ObservableObject {
    static let shared = SpotifySettings()

    @Published var clientID: String {
        didSet { UserDefaults.standard.set(clientID, forKey: Keys.clientID) }
    }
    @Published var clientSecret: String {
        didSet { KeychainStore.save(clientSecret, account: Keys.clientSecret) }
    }
    @Published var isEnabled: Bool {
        didSet { UserDefaults.standard.set(isEnabled, forKey: Keys.isEnabled) }
    }

    var hasCredentials: Bool {
        !clientID.trimmingCharacters(in: .whitespaces).isEmpty
            && !clientSecret.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var isConfigured: Bool { isEnabled && hasCredentials }

    func basicAuthorization() -> String? {
        let id = clientID.trimmingCharacters(in: .whitespacesAndNewlines)
        let secret = clientSecret.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !id.isEmpty, !secret.isEmpty else { return nil }
        return Data("\(id):\(secret)".utf8).base64EncodedString()
    }

    private enum Keys {
        static let clientID = "spotify.clientID"
        static let clientSecret = "spotify.clientSecret"
        static let isEnabled = "spotify.isEnabled"
    }

    private init() {
        let defaults = UserDefaults.standard
        clientID = defaults.string(forKey: Keys.clientID) ?? ""
        clientSecret = KeychainStore.migrateFromDefaults(key: Keys.clientSecret,
                                                         account: Keys.clientSecret)
        isEnabled = defaults.object(forKey: Keys.isEnabled) as? Bool ?? true
    }
}
