import XCTest
@testable import Backroom

@MainActor
final class SpotifySettingsTests: XCTestCase {
    private let secretAccount = "test.spotify.clientSecret"
    private var folder: URL!

    override func setUp() {
        super.setUp()
        folder = FileManager.default.temporaryDirectory.appendingPathComponent("SpotifySettingsTests-\(UUID().uuidString)")
    }

    override func tearDown() {
        KeychainStore.delete(account: secretAccount)
        try? FileManager.default.removeItem(at: folder)
        super.tearDown()
    }

    private func settings() -> SpotifySettings {
        let defaults = FileDefaults(url: folder.appendingPathComponent("settings.json"),
                                    backupURL: folder.appendingPathComponent("backup/settings.json"))
        return SpotifySettings(defaults: defaults, secretAccount: secretAccount)
    }

    func testFreshSettingsAreNotConnected() {
        let spotify = settings()
        spotify.clientID = "id"
        spotify.clientSecret = "secret"
        XCTAssertFalse(spotify.isConfigured)
    }

    func testEditingAKeyDisconnects() {
        let spotify = settings()
        spotify.clientID = "id"
        spotify.clientSecret = "secret"
        spotify.isEnabled = true
        spotify.clientSecret = "other"
        XCTAssertFalse(spotify.isConfigured)
    }

    func testNewlineOnlyIDIsNotACredential() {
        let spotify = settings()
        spotify.clientID = "\n"
        spotify.clientSecret = "secret"
        spotify.isEnabled = true
        XCTAssertFalse(spotify.isConfigured)
    }

    func testSearchAsksSpotifyForAtMostTen() {
        XCTAssertEqual(SpotifyClient.searchLimit(25), 10)
        XCTAssertEqual(SpotifyClient.searchLimit(3), 3)
        XCTAssertEqual(SpotifyClient.searchLimit(0), 1)
    }

    func testRateLimitPausesForRetryAfterSeconds() {
        let now = Date(timeIntervalSince1970: 1000)
        XCTAssertEqual(SpotifyClient.pausedUntil(retryAfter: "30", now: now), Date(timeIntervalSince1970: 1030))
        XCTAssertNil(SpotifyClient.pausedUntil(retryAfter: nil, now: now))
        XCTAssertNil(SpotifyClient.pausedUntil(retryAfter: "soon", now: now))
    }
}
