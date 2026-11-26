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
}
