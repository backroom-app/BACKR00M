import XCTest
@testable import Backroom

final class UserPlaylistTests: XCTestCase {
    private func song(_ id: String) -> MediaItem {
        MediaItem(id: id, title: id, artistName: "A", albumTitle: nil, albumArtistName: nil, duration: 1,
                  artworkURL: nil, source: .localFile(fileURL: URL(fileURLWithPath: "/\(id).mp3")))
    }

    private func playlist(_ ids: [String]) -> UserPlaylist {
        UserPlaylist(id: UUID(), name: "P", items: ids.map(song), createdAt: Date(), updatedAt: Date())
    }

    func testArrangeKeepsUnlistedSongsAtTheEnd() {
        var list = playlist(["a", "b", "c"])
        XCTAssertTrue(list.arrange(listedFirst: ["c", "a"]))
        XCTAssertEqual(list.items.map(\.id), ["c", "a", "b"])
    }

    func testArrangeIgnoresUnknownIds() {
        var list = playlist(["a", "b", "c"])
        XCTAssertTrue(list.arrange(listedFirst: ["z", "b"]))
        XCTAssertEqual(list.items.map(\.id), ["b", "a", "c"])
    }

    func testAppendingASongAlreadyThereChangesNothing() {
        var list = playlist(["a"])
        XCTAssertFalse(list.append([song("a")]))
        XCTAssertEqual(list.items.map(\.id), ["a"])
    }

    func testRemoveTakesOnlyThatSong() {
        var list = playlist(["a", "b"])
        _ = list.remove(itemID: "a")
        XCTAssertEqual(list.items.map(\.id), ["b"])
    }

    func testAppendingTheSameSongTwiceInOneGoKeepsOne() {
        var list = playlist([])
        _ = list.append([song("a"), song("a"), song("b")])
        XCTAssertEqual(list.items.map(\.id), ["a", "b"])
    }
}
