import XCTest
@testable import Backroom

final class AlbumOrderTests: XCTestCase {
    private func keys(_ id: String) -> AlbumSortKeys {
        AlbumSortKeys(id: id, title: id, artist: "Artist", year: nil)
    }

    func testRenamedAlbumKeepsItsCustomPlace() {
        let shown = ["x", "b2", "a"]
        let renamed = ["old-b": "b2"]
        let arranged = AlbumOrder.arrange(shown, sort: .custom, saved: ["a", "old-b", "x"],
                                          resolve: { renamed[$0] ?? $0 }, keys: keys)
        XCTAssertEqual(arranged, ["a", "b2", "x"])
    }
}
