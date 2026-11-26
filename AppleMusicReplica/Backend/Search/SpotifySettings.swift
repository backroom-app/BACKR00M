import Combine
import Foundation

@MainActor
final class SpotifySettings: ObservableObject {
    static let shared = SpotifySettings()

    @Published var clientID: String {
        didSet { defaults.set(clientID, forKey: Keys.clientID) }
    }
    @Published var clientSecret: String {
        didSet { KeychainStore.save(clientSecret, account: secretAccount) }
    }
    @Published var isEnabled: Bool {
        didSet { defaults.set(isEnabled, forKey: Keys.isEnabled) }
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
        isEnabled = defaults.object(forKey: Keys.isEnabled) as? Bool ?? true
    }
}
