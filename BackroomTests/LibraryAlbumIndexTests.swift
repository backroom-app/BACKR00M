import XCTest
@testable import Backroom

final class LibraryAlbumIndexTests: XCTestCase {
    private func album(_ title: String, by artist: String) -> LocalAlbum {
        LocalAlbum(id: "album.\(title).\(artist)", title: title, artistName: artist, artworkURL: nil, tracks: [])
    }

    private func titles(_ albums: [LocalAlbum]) -> Set<String> { Set(albums.map(\.title)) }

    func testOtherVersionsAreBySameArtistOnly() {
        let queen = album("Greatest Hits", by: "Queen")
        let index = LibraryAlbumIndex(albums: [queen, album("Greatest Hits", by: "ABBA")], version: 0)
        XCTAssertTrue(index.sameTitle(as: queen).isEmpty)
    }

    func testOtherVersionsIncludeDeluxeAndTaylorsVersion() {
        let rodeo = album("Rodeo", by: "Travis Scott")
        let red = album("Red", by: "Taylor Swift")
        let index = LibraryAlbumIndex(albums: [rodeo, album("Rodeo (Deluxe)", by: "Travis Scott"),
                                               red, album("Red (Taylor's Version)", by: "Taylor Swift"),
                                               album("Red - Deluxe Edition", by: "Taylor Swift")], version: 0)
        XCTAssertEqual(titles(index.sameTitle(as: rodeo)), ["Rodeo (Deluxe)"])
        XCTAssertEqual(titles(index.sameTitle(as: red)), ["Red (Taylor's Version)", "Red - Deluxe Edition"])
    }

    func testPartsAndMixedCutsAreNotOtherVersions() {
        let first = album("Heroes & Villains (Part 1)", by: "Metro Boomin")
        let index = LibraryAlbumIndex(albums: [first, album("Heroes & Villains (Part 2)", by: "Metro Boomin"),
                                               album("Heroes & Villains (Mixed)", by: "Metro Boomin")], version: 0)
        XCTAssertTrue(index.sameTitle(as: first).isEmpty)
    }

    func testMoreByIgnoresCapitalsAndAccents() {
        let lemonade = album("Lemonade", by: "Beyoncé")
        let index = LibraryAlbumIndex(albums: [lemonade, album("Renaissance", by: "beyonce")], version: 0)
        XCTAssertEqual(titles(index.sameArtist(as: lemonade)), ["Renaissance"])
    }

    func testMoreByLeavesOutVariousArtists() {
        let now = album("Now 100", by: "Various Artists")
        let index = LibraryAlbumIndex(albums: [now, album("Pure Hits", by: "Various Artists")], version: 0)
        XCTAssertTrue(index.sameArtist(as: now).isEmpty)
    }
}
