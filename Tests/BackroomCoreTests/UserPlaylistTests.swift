import Foundation
import Testing
@testable import BackroomCore

struct UserPlaylistTests {
    private func song(_ id: String) -> MediaItem {
        MediaItem(id: id, title: id, artistName: "A", albumTitle: nil, albumArtistName: nil, duration: 1,
                  artworkURL: nil, source: .localFile(fileURL: URL(fileURLWithPath: "/\(id).mp3")))
    }

    private func playlist(_ ids: [String]) -> UserPlaylist {
        UserPlaylist(id: UUID(), name: "P", items: ids.map(song), createdAt: Date(), updatedAt: Date())
    }

    @Test func arrangeKeepsUnlistedSongsAtTheEnd() {
        var list = playlist(["a", "b", "c"])
        let changed1 = list.arrange(listedFirst: ["c", "a"])
        #expect(changed1)
        #expect(list.items.map(\.id) == ["c", "a", "b"])
    }

    @Test func arrangeIgnoresUnknownIds() {
        var list = playlist(["a", "b", "c"])
        let changed2 = list.arrange(listedFirst: ["z", "b"])
        #expect(changed2)
        #expect(list.items.map(\.id) == ["b", "a", "c"])
    }

    @Test func arrangeInTheSameOrderChangesNothing() {
        var list = playlist(["a", "b"])
        let changed3 = list.arrange(listedFirst: ["a", "b"])
        #expect(!changed3)
        #expect(list.items.map(\.id) == ["a", "b"])
    }

    @Test func appendingASongAlreadyThereChangesNothing() {
        var list = playlist(["a"])
        let changed4 = list.append([song("a")])
        #expect(!changed4)
        #expect(list.items.map(\.id) == ["a"])
    }

    @Test func appendingANewSongPutsItLast() {
        var list = playlist(["a"])
        let changed5 = list.append([song("b")])
        #expect(changed5)
        #expect(list.items.map(\.id) == ["a", "b"])
    }

    @Test func removeTakesOnlyThatSong() {
        var list = playlist(["a", "b"])
        let changed6 = list.remove(itemID: "a")
        #expect(changed6)
        #expect(list.items.map(\.id) == ["b"])
        let changed7 = list.remove(itemID: "z")
        #expect(!changed7, "removing a song that is not there changes nothing")
    }

    @Test func appendingTheSameSongTwiceInOneGoKeepsOne() {
        var list = playlist([])
        _ = list.append([song("a"), song("a"), song("b")])
        #expect(list.items.map(\.id) == ["a", "b"])
    }

    @Test func aNewPlaylistKeepsEachSongOnce() {
        #expect(playlist(["a", "b", "a"]).items.map(\.id) == ["a", "b"])
    }
}
