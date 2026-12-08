import XCTest
@testable import Backroom

final class OfflineFallbackTests: XCTestCase {
    private func file(_ title: String) -> MediaItem {
        let url = URL(fileURLWithPath: "/Music/Artist/Album/\(title).m4a")
        return MediaItem(id: "local.\(url.path)", title: title, artistName: "Artist", albumTitle: "Album", albumArtistName: nil,
                         duration: 200, artworkURL: nil, source: .localFile(fileURL: url))
    }

    private func stream(_ title: String) -> MediaItem {
        MediaItem(id: "tracker.sheet.\(title)", title: title, artistName: "Artist", albumTitle: "Album", albumArtistName: nil,
                  duration: 200, artworkURL: nil,
                  source: .catalogTrack(provider: "tracker", trackID: title, streamURL: URL(string: "https://example.com/a")!))
    }

    private func albums(_ titles: [String]) -> [LocalAlbum] {
        [LocalAlbum(id: "album.a", title: "Album", artistName: "Artist", artworkURL: nil, tracks: titles.map(file))]
    }

    func testAnotherVersionOnThePhoneIsNotPlayedInstead() {
        XCTAssertNil(OfflineDownloadManager.localMatch(for: stream("Song [V2]"), in: albums(["Song [V1]"])))
    }

    func testTheSameVersionOrAnUnnumberedCopyStillMatches() {
        XCTAssertEqual(OfflineDownloadManager.localMatch(for: stream("Song [V2]"), in: albums(["Song [V1]", "Song [V2]"]))?.lastPathComponent,
                       "Song [V2].m4a")
        XCTAssertEqual(OfflineDownloadManager.localMatch(for: stream("Song [V2]"), in: albums(["Song"]))?.lastPathComponent, "Song.m4a")
        XCTAssertEqual(OfflineDownloadManager.localMatch(for: stream("Song"), in: albums(["Song [V1]"]))?.lastPathComponent, "Song [V1].m4a")
    }
}
