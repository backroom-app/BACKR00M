import XCTest
@testable import Backroom

final class ArtworkKeyTests: XCTestCase {
    private func item(albumArtist: String) -> MediaItem {
        MediaItem(id: "artwork-key", title: "t", artistName: albumArtist, albumTitle: "Album", albumArtistName: albumArtist,
                  duration: 1, artworkURL: nil, source: .localFile(fileURL: URL(fileURLWithPath: "/tmp/a.mp3")))
    }

    func testNamesContainingFtOrFeatAreNotCut() {
        XCTAssertEqual(ArtworkStore.normalizedKeyArtist(for: item(albumArtist: "Daft Punk")), "daft punk")
        XCTAssertEqual(ArtworkStore.normalizedKeyArtist(for: item(albumArtist: "Soft Cell")), "soft cell")
        XCTAssertEqual(ArtworkStore.normalizedKeyArtist(for: item(albumArtist: "Left Boy")), "left boy")
    }

    func testFeaturedArtistsAreStillStripped() {
        XCTAssertEqual(ArtworkStore.normalizedKeyArtist(for: item(albumArtist: "Drake (feat. Rihanna)")), "drake")
        XCTAssertEqual(ArtworkStore.normalizedKeyArtist(for: item(albumArtist: "Drake ft. Rihanna")), "drake")
    }
}
