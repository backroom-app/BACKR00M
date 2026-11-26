import XCTest
@testable import Backroom

final class ArtistPageFixtureTests: XCTestCase {
    private func page() throws -> String {
        let url = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "apple-artist-page", withExtension: "html"))
        return try String(contentsOf: url, encoding: .utf8)
    }

    func testEachAlbumCardKeepsItsOwnExplicitBadge() throws {
        let albums = AppleArtistPageFetch.parseShelves(try page()).first { $0.heading == "Albums" }
        XCTAssertEqual(albums?.cards.map(\.isExplicit), [true, false, true, true, false, false, true])
    }

    func testTopSongsComeOnlyFromTheTopSongsShelf() throws {
        let html = #"<h2>Featured</h2><a href="https://music.apple.com/us/album/x/1?i=2">Other</a>"#
            + #"<h2>Top Songs</h2><a href="https://music.apple.com/us/album/y/3?i=4">Mine</a><h2>Albums</h2>"#
        XCTAssertEqual(AppleArtistPageFetch.parseTopSongs(html), ["Mine"])
        XCTAssertEqual(AppleArtistPageFetch.parseTopSongs(try page()).first, "Patient Zero")
    }
}
