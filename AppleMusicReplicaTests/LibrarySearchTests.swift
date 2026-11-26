import Combine
import XCTest
@testable import Backroom

final class LibrarySearchTests: XCTestCase {
    private func song(_ title: String, artist: String, album: String) -> MediaItem {
        MediaItem(id: "search-\(title)", title: title, artistName: artist, albumTitle: album, albumArtistName: nil,
                  duration: 1, artworkURL: nil, source: .localFile(fileURL: URL(fileURLWithPath: "/\(title).mp3")))
    }

    private func album(_ title: String, artist: String, tracks: [MediaItem]) -> LocalAlbum {
        LocalAlbum(id: "album.\(title)", title: title, artistName: artist, artworkURL: nil, tracks: tracks)
    }

    func testEmptyQueryReturnsEverything() {
        let nights = song("Nights", artist: "Frank Ocean", album: "Blonde")
        let blonde = album("Blonde", artist: "Frank Ocean", tracks: [nights])
        let hits = LocalSearchIndex.hits("  ", songs: [nights], albums: [blonde])
        XCTAssertEqual(hits.songs.map(\.id), [nights.id])
        XCTAssertEqual(hits.albums.map(\.id), [blonde.id])
    }

    func testSongsMatchTitleArtistOrAlbumAndAlbumsMatchTitleOrArtist() {
        let nights = song("Nights", artist: "Frank Ocean", album: "Blonde")
        let blonde = album("Blonde", artist: "Frank Ocean", tracks: [nights])
        for query in ["nights", "frank", "blonde"] {
            XCTAssertEqual(LocalSearchIndex.hits(query, songs: [nights], albums: [blonde]).songs.map(\.id), [nights.id], query)
        }
        XCTAssertTrue(LocalSearchIndex.hits("nights", songs: [nights], albums: [blonde]).albums.isEmpty)
    }

    func testSearchIgnoresAccentsAndApostrophes() {
        let hold = song("Hold Up", artist: "Beyoncé", album: "Lemonade")
        let lemonade = album("Lemonade", artist: "Beyoncé", tracks: [hold])
        let dont = song("Don't Start Now", artist: "Dua Lipa", album: "Future Nostalgia")
        XCTAssertEqual(LocalSearchIndex.hits("beyonce", songs: [hold], albums: [lemonade]).albums.map(\.title), ["Lemonade"])
        XCTAssertEqual(LocalSearchIndex.hits("don\u{2019}t", songs: [dont], albums: []).songs.map(\.id), [dont.id])
        XCTAssertEqual(LocalSearchIndex.hits("dont start", songs: [dont], albums: []).songs.map(\.id), [dont.id])
    }

    @MainActor
    func testIndexFollowsTheLibraryWithoutBeingTold() {
        let nights = song("Nights", artist: "Frank Ocean", album: "Blonde")
        let library = CurrentValueSubject<[LocalAlbum], Never>([album("Blonde", artist: "Frank Ocean", tracks: [nights])])
        let index = LocalSearchIndex(following: library)
        XCTAssertEqual(index.search("nights").songs.map(\.id), [nights.id])
        let ivy = song("Ivy", artist: "Frank Ocean", album: "Blonde")
        library.send([album("Blonde", artist: "Frank Ocean", tracks: [nights, ivy])])
        XCTAssertEqual(index.search("ivy").songs.map(\.id), [ivy.id])
    }
}
