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

    func testLibraryGridPutsVolumeTwoBeforeVolumeTen() {
        let tracks = ["Volume 10", "Volume 2"].map { title in
            MediaItem(id: UUID().uuidString, title: "Song", artistName: "Order Artist", albumTitle: title,
                      albumArtistName: "Order Artist", duration: 180, artworkURL: nil,
                      source: .localFile(fileURL: DatabaseStore.folder.appendingPathComponent("\(UUID().uuidString).m4a")))
        }
        XCTAssertEqual(MediaLibrary.group(intoAlbums: tracks).map(\.title), ["Volume 2", "Volume 10"])
    }
}
