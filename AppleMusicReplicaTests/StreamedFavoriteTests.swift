import XCTest
@testable import Backroom

@MainActor
final class StreamedFavoriteTests: XCTestCase {
    func testStreamedAlbumRowResolvesItsItemForFavoriting() {
        let id = "catalog.streamed-\(UUID().uuidString)"
        let track = MediaItem(
            id: id,
            title: "Streamed Song",
            artistName: "Artist",
            albumTitle: "Album",
            albumArtistName: "Artist",
            duration: 180,
            artworkURL: nil,
            source: .catalogTrack(provider: "apple", trackID: id, streamURL: URL(string: "https://example.com/a.m4a")!),
            trackNumber: 1
        )
        FavoritesStore.shared.remember([track])
        XCTAssertEqual(FavoritesStore.shared.item(forSourceID: id)?.id, id)
    }
}
