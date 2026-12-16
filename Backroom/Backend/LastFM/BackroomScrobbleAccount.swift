import Foundation

enum BackroomScrobbleAccount {
    private static let account = "backroom.scrobble.session"

    static func stored() -> BackroomScrobbleSession? {
        guard let text = KeychainStore.read(account: account) else { return nil }
        return BackroomScrobbleSession.read(Data(text.utf8))
    }

    @MainActor
    static var isOn: Bool {
        CreateService.shared.isSignedIn && ModSettings.shared.scrobbleToBackroom
    }

    @MainActor
    static func renew() async throws -> BackroomScrobbleSession {
        let session = try await CreateService.shared.scrobbleSession()
        if let data = try? JSONEncoder().encode(session), let text = String(data: data, encoding: .utf8) {
            KeychainStore.save(text, account: account)
        }
        return session
    }

    static func forget() {
        KeychainStore.delete(account: account)
    }
}
