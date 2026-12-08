import Combine
import Foundation

@MainActor
final class SpotifySettings: ObservableObject {
    static let shared = SpotifySettings()

    @Published var clientID: String {
        didSet {
            guard clientID != oldValue else { return }
            defaults.set(clientID, forKey: Keys.clientID)
            isEnabled = false
        }
    }
    @Published var clientSecret: String {
        didSet {
            guard clientSecret != oldValue else { return }
            KeychainStore.save(clientSecret, account: secretAccount)
            isEnabled = false
        }
    }
    @Published var isEnabled: Bool {
        didSet { defaults.set(isEnabled, forKey: Keys.isEnabled) }
    }

    private var hasCredentials: Bool { basicAuthorization() != nil }

    var isConfigured: Bool { isEnabled && hasCredentials }

    func basicAuthorization() -> String? {
        let id = clientID.trimmingCharacters(in: .whitespacesAndNewlines)
        let secret = clientSecret.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !id.isEmpty, !secret.isEmpty else { return nil }
        return Data("\(id):\(secret)".utf8).base64EncodedString()
    }

    enum Keys {
        static let clientID = "spotify.clientID"
        static let clientSecret = "spotify.clientSecret"
        static let isEnabled = "spotify.isEnabled"
    }

    private let defaults: FileDefaults
    private let secretAccount: String

    init(defaults: FileDefaults = .shared, secretAccount: String = Keys.clientSecret) {
        self.defaults = defaults
        self.secretAccount = secretAccount
        clientID = defaults.string(forKey: Keys.clientID) ?? ""
        clientSecret = KeychainStore.migrateFromDefaults(key: secretAccount,
                                                         account: secretAccount)
        isEnabled = defaults.bool(forKey: Keys.isEnabled)
    }
}
