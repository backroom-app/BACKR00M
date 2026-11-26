import XCTest
@testable import Backroom

@MainActor
final class LatestVersionTests: XCTestCase {
    private func song(_ title: String, provider: String) -> MediaItem {
        let id = UUID().uuidString
        return MediaItem(id: "\(provider).\(id)", title: title, artistName: "Flume", albumTitle: "Skin", albumArtistName: nil,
                         duration: 200, artworkURL: nil,
                         source: .catalogTrack(provider: provider, trackID: id, streamURL: URL(string: "https://example.com/\(id)")!))
    }

    func testAlbumsAndPlaylistsKeepEverySong() {
        let songs = [song("Never Be Like You", provider: "apple"), song("Never Be Like You (Remix)", provider: "apple"),
                     song("Lose It", provider: "apple")]
        XCTAssertEqual(OfflineDownloadManager.latestTrackerVersions(songs).map(\.title), songs.map(\.title))
    }

    func testTrackerTakesStillKeepTheNewestVersionOnly() {
        let songs = [song("Bloom [v1]", provider: "tracker"), song("Bloom [v2]", provider: "tracker"),
                     song("Lose It", provider: "apple")]
        let kept = OfflineDownloadManager.latestTrackerVersions(songs).map(\.title)
        XCTAssertEqual(kept.filter { $0.hasPrefix("Bloom") }.count, 1)
        XCTAssertTrue(kept.contains("Lose It"))
    }
}
