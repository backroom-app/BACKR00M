import Combine
import Foundation

/// User-editable Spotify credentials, typed into Settings once and persisted
/// on-device. The Client SECRET lives in Keychain; the Client ID (public)
/// and the enabled flag stay in UserDefaults.
///
/// These are **not** a login. They are a free Spotify application's Client ID
/// and Client Secret, used only for the `client_credentials` flow so search can
/// ask Spotify which recording the user meant. There is no account, no scopes,
/// no playback, and nothing Spotify-user-facing anywhere in the app.
///
/// A secret in a shipped binary is normally wrong. It is acceptable here for
/// the same reason the Last.fm secret is: the value never leaves the device, it
/// belongs to the person who typed it, and the only thing it can do is read
/// search results. Anyone distributing this app should have users supply their
/// own.
@MainActor
final class SpotifySettings: ObservableObject {
    static let shared = SpotifySettings()

    @Published var clientID: String {
        didSet { UserDefaults.standard.set(clientID, forKey: Keys.clientID) }
    }
    @Published var clientSecret: String {
        didSet { KeychainStore.save(clientSecret, account: Keys.clientSecret) }
    }
    /// The user can turn the ranking off without deleting their credentials.
    @Published var isEnabled: Bool {
        didSet { UserDefaults.standard.set(isEnabled, forKey: Keys.isEnabled) }
    }

    var hasCredentials: Bool {
        !clientID.trimmingCharacters(in: .whitespaces).isEmpty
            && !clientSecret.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var isConfigured: Bool { isEnabled && hasCredentials }

    /// The `Basic` header value for the client-credentials call, or nil when
    /// either half is missing. Trimmed — pasted credentials carry whitespace,
    /// and a trailing newline is a very common way to get a 400.
    func credentials() -> String? {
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
        // On by default for anyone who has already pasted credentials.
        isEnabled = defaults.object(forKey: Keys.isEnabled) as? Bool ?? true
    }
}
