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

    private let file = #"[{"createdAt":100,"id":"00000000-0000-0000-0000-0000000000A1","items":[{"artistName":"A","duration":1,"id":"a","isExplicit":false,"source":{"localFile":{"fileURL":"file:\/\/\/a.mp3"}},"title":"a"}],"name":"Road","updatedAt":200}]"#

    @Test func savesTheBytesPlaylistsJsonHasToday() throws {
        let saved = UserPlaylist(id: UUID(uuidString: "00000000-0000-0000-0000-0000000000A1")!, name: "Road",
                                 items: [song("a")], createdAt: Date(timeIntervalSinceReferenceDate: 100),
                                 updatedAt: Date(timeIntervalSinceReferenceDate: 200))
        #expect(String(decoding: try StableJSON.encoder().encode([saved]), as: UTF8.self) == file,
                "a playlist is saved in the shape Playlists.json has today, so saved playlists stay readable")
    }

    @Test func readsTodaysFileAndARepeatedSongIsKeptOnceOnLoad() throws {
        let read = try StableJSON.decoder().decode([UserPlaylist].self, from: Data(file.utf8))
        #expect(read.map(\.id) == [UUID(uuidString: "00000000-0000-0000-0000-0000000000A1")!])
        #expect(read.first?.name == "Road" && read.first?.items.map(\.id) == ["a"])
        #expect(read.first?.createdAt == Date(timeIntervalSinceReferenceDate: 100) && read.first?.updatedAt == Date(timeIntervalSinceReferenceDate: 200))
        let twice = file.replacingOccurrences(of: #""items":[{"#, with: #""items":[{"artistName":"A","duration":1,"id":"a","isExplicit":false,"source":{"localFile":{"fileURL":"file:\/\/\/a.mp3"}},"title":"a"},{"#)
        var repeated = try StableJSON.decoder().decode([UserPlaylist].self, from: Data(twice.utf8))[0]
        #expect(repeated.items.map(\.id) == ["a", "a"], "decoding keeps a song a saved file repeats (the decoder does not go through init)")
        repeated.setItems(repeated.items)
        #expect(repeated.items.map(\.id) == ["a"], "PlaylistStore's load passes the items through setItems, which keeps each song once")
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
