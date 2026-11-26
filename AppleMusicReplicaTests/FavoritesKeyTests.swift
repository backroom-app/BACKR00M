import XCTest
@testable import Backroom

final class FavoritesKeyTests: XCTestCase {
    func testSameSongInTwoContainersSharesOneKey() {
        let old = "local./var/mobile/Containers/Data/Application/AAAA-1111/Documents/Artist/Album/Song.mp3"
        let new = "local./var/mobile/Containers/Data/Application/BBBB-2222/Documents/Artist/Album/Song.mp3"
        XCTAssertEqual(FavoritesStore.stableKey(old), FavoritesStore.stableKey(new))
    }

    func testStreamedIDsPassThrough() {
        XCTAssertEqual(FavoritesStore.stableKey("catalog.123"), "catalog.123")
    }

    func testFavoriteFromOldContainerLoadsAsCurrentDocuments() {
        let loaded = FavoritesStore.restoredItems([localItem("/var/mobile/Containers/Data/Application/OLD-UUID/Documents/x.flac")])
        XCTAssertEqual(loaded.first?.localFileURL?.path,
                       DatabaseStore.canonicalLocalPath(DatabaseStore.folder.appendingPathComponent("x.flac").path))
    }

    func testSameFileFromTwoContainersLoadsAsOneFavorite() {
        let old = localItem("/var/mobile/Containers/Data/Application/OLD-UUID/Documents/x.flac")
        let new = localItem("/var/mobile/Containers/Data/Application/NEW-UUID/Documents/x.flac")
        XCTAssertEqual(FavoritesStore.restoredItems([old, new]).count, 1)
    }

    func testDuplicateStreamedFavoritesLoadAsOne() {
        let streamed = MediaItem(id: "catalog.123", title: "Song", artistName: "Artist", albumTitle: "Album",
                                 albumArtistName: "Artist", duration: 180, artworkURL: nil,
                                 source: .catalogTrack(provider: "apple", trackID: "123",
                                                       streamURL: URL(string: "https://example.com/a.m4a")!))
        XCTAssertEqual(FavoritesStore.restoredItems([streamed, streamed]).count, 1)
    }

    private func localItem(_ path: String) -> MediaItem {
        MediaItem(id: "local.\(path)", title: "Song", artistName: "Artist", albumTitle: "Album",
                  albumArtistName: nil, duration: 1, artworkURL: nil,
                  source: .localFile(fileURL: URL(fileURLWithPath: path)))
    }
}
