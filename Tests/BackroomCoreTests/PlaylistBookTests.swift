import Foundation
import Testing
@testable import BackroomCore

struct PlaylistBookTests {
    private let then = Date(timeIntervalSince1970: 1_000)
    private let now = Date(timeIntervalSince1970: 2_000)

    private func song(_ id: String, art: URL? = nil) -> MediaItem {
        MediaItem(id: id, title: id, artistName: "A", albumTitle: nil, albumArtistName: nil, duration: 1,
                  artworkURL: art, source: .localFile(fileURL: URL(fileURLWithPath: "/\(id).mp3")))
    }

    private func list(_ name: String, _ ids: [String], id: UUID = UUID()) -> UserPlaylist {
        UserPlaylist(id: id, name: name, items: ids.map { song($0) }, createdAt: then, updatedAt: then)
    }

    @Test func createUsesTheGivenIdAndTrimmedName() {
        var book = PlaylistBook([])
        let id = UUID()
        let edit = book.create(id: id, name: "  Road  ", at: now)
        #expect(book.playlists.count == 1)
        #expect(book.playlists.first?.id == id, "the new playlist keeps the id the caller made")
        #expect(book.playlists.first?.name == "Road")
        #expect(book.playlists.first?.createdAt == now && book.playlists.first?.updatedAt == now)
        #expect(edit == PlaylistEdit(id: id, before: nil, after: book.playlists.first))
    }

    @Test func createWithABlankNameIsNewPlaylist() {
        var book = PlaylistBook([])
        _ = book.create(id: UUID(), name: " \n", at: now)
        #expect(book.playlists.first?.name == "New Playlist")
    }

    @Test func renameTrimsAndSkipsBlankOrSameNames() {
        let road = list("Road", ["a"])
        var book = PlaylistBook([road])
        let r1 = book.rename(id: road.id, name: "   ", at: now)
        #expect(r1 == nil, "a blank name changes nothing")
        let r2 = book.rename(id: road.id, name: " Road ", at: now)
        #expect(r2 == nil, "the same name changes nothing")
        let r3 = book.rename(id: UUID(), name: "Other", at: now)
        #expect(r3 == nil, "an unknown playlist changes nothing")
        #expect(book.playlists == [road])
        let edit = book.rename(id: road.id, name: " Night ", at: now)
        #expect(book.playlists.first?.name == "Night")
        #expect(book.playlists.first?.updatedAt == now)
        #expect(edit?.before == road && edit?.after == book.playlists.first)
    }

    @Test func deleteRemovesOnlyThatPlaylist() {
        let road = list("Road", ["a"]), night = list("Night", ["b"])
        var book = PlaylistBook([road, night])
        let r4 = book.delete(id: UUID())
        #expect(r4 == nil)
        let edit = book.delete(id: road.id)
        #expect(book.playlists == [night])
        #expect(edit == PlaylistEdit(id: road.id, before: road, after: nil))
    }

    @Test func missingListsOnlySongsNotThereAndNilForAnUnknownPlaylist() {
        let road = list("Road", ["a"])
        let book = PlaylistBook([road])
        #expect(book.missing([song("a"), song("b")], from: road.id)?.map(\.id) == ["b"])
        #expect(book.missing([song("b")], from: UUID()) == nil)
    }

    @Test func addAppendsNewSongsAndReportsNothingWhenNoneAreNew() {
        let road = list("Road", ["a"])
        var book = PlaylistBook([road])
        let r5 = book.add([song("a")], to: road.id, at: now)
        #expect(r5 == nil)
        let r6 = book.add([song("b")], to: UUID(), at: now)
        #expect(r6 == nil)
        let edit = book.add([song("b"), song("c")], to: road.id, at: now)
        #expect(book.playlists.first?.items.map(\.id) == ["a", "b", "c"])
        #expect(edit?.before == road && edit?.after?.updatedAt == now)
    }

    @Test func removeAndReorderEditOnlyTheirPlaylist() {
        let road = list("Road", ["a", "b", "c"]), night = list("Night", ["a"])
        var book = PlaylistBook([road, night])
        let r7 = book.remove(itemID: "z", from: road.id, at: now)
        #expect(r7 == nil)
        _ = book.remove(itemID: "a", from: road.id, at: now)
        #expect(book.playlists.map { $0.items.map(\.id) } == [["b", "c"], ["a"]])
        let r8 = book.reorder(id: road.id, orderedItemIDs: ["b", "c"], at: now)
        #expect(r8 == nil, "the same order changes nothing")
        let edit = book.reorder(id: road.id, orderedItemIDs: ["c"], at: now)
        #expect(edit?.id == road.id)
        #expect(edit?.before?.items.map(\.id) == ["b", "c"] && edit?.after?.items.map(\.id) == ["c", "b"])
        #expect(edit?.after?.updatedAt == now && edit?.after == book.playlist(road.id))
        #expect(book.playlist(night.id)?.items.map(\.id) == ["a"], "reorder leaves the other playlist alone")
    }

    @Test func moveTakesSongsFromOneAndAddsOnlyNewOnesToTheOther() {
        let road = list("Road", ["a", "b", "c"]), night = list("Night", ["b"]), day = list("Day", [])
        var book = PlaylistBook([road, night, day])
        let edits = book.move(itemIDs: ["a", "b"], from: road.id, to: night.id, at: now)
        #expect(book.playlists.map { $0.items.map(\.id) } == [["c"], ["b", "a"], []])
        #expect(edits.map(\.id) == [road.id, night.id])
        #expect(edits.map(\.before) == [road, night])
        #expect(edits.map { $0.after?.updatedAt } == [now, now])
        let r9 = book.move(itemIDs: ["c"], from: road.id, to: road.id, at: now)
        #expect(r9.isEmpty, "moving onto the same playlist does nothing")
        let r10 = book.move(itemIDs: ["z"], from: road.id, to: day.id, at: now)
        #expect(r10.isEmpty, "moving songs that are not there does nothing")
        let r11 = book.move(itemIDs: ["c"], from: road.id, to: UUID(), at: now)
        #expect(r11.isEmpty)
    }

    @Test func replaceArtworkTouchesOnlyMatchingSongsWithOtherArt() {
        let cover = URL(fileURLWithPath: "/cover.jpg")
        let road = UserPlaylist(id: UUID(), name: "Road", items: [song("a"), song("b"), song("c", art: cover)],
                                createdAt: then, updatedAt: then)
        var book = PlaylistBook([road])
        let r12 = book.replaceArtwork(file: cover, where: { $0.id != "b" })
        #expect(r12)
        #expect(book.playlists.first?.items.map(\.artworkURL) == [cover, nil, cover])
        let r13 = book.replaceArtwork(file: cover, where: { $0.id != "b" })
        #expect(!r13, "art already in place is no change")
    }

    @Test func restoreRebuildsNamedStatesAndRemovesNilOnes() {
        let road = list("Road", ["a", "b"]), night = list("Night", ["c"])
        var book = PlaylistBook([road, night])
        let fresh = UUID()
        let known = PlaylistBook([road, night]).knownItems
        let edits = book.restore([(road.id, PlaylistState(name: "Road 2", items: ["b", "c"])),
                                  (night.id, nil),
                                  (fresh, PlaylistState(name: "Back", items: ["a"]))],
                                 known: known, at: now)
        #expect(edits?.map(\.id) == [road.id, night.id, fresh])
        #expect(book.playlists.map(\.id) == [road.id, fresh])
        #expect(book.playlists.map(\.name) == ["Road 2", "Back"])
        #expect(book.playlists.map { $0.items.map(\.id) } == [["b", "c"], ["a"]])
        #expect(edits?[1] == PlaylistEdit(id: night.id, before: night, after: nil), "a nil state removes the playlist, it never leaves an empty one")
        #expect(edits?[2].before == nil && edits?[2].after?.createdAt == now)
        #expect(book.playlists.first?.createdAt == then, "a restored playlist keeps when it was made")
    }

    @Test func restoreKeepsAPlaylistInItsPlace() {
        let road = list("Road", ["a"]), middle = list("Middle", ["b"]), night = list("Night", ["c"])
        var book = PlaylistBook([road, middle, night])
        _ = book.restore([(middle.id, PlaylistState(name: "Middle 2", items: ["a", "b"]))], known: book.knownItems, at: now)
        #expect(book.playlists.map(\.id) == [road.id, middle.id, night.id], "undo or restore of a playlist between two others leaves it where it was in the list")
        #expect(book.playlists[1].name == "Middle 2")
        #expect(book.playlists[1].updatedAt == now && book.playlists[1].createdAt == then, "a restored playlist that already existed is marked changed now and keeps when it was made")
    }

    @Test func restoreWithAnUnknownSongChangesNothing() {
        let road = list("Road", ["a"])
        var book = PlaylistBook([road])
        let r14 = book.restore([(road.id, PlaylistState(name: "Road", items: ["a", "z"]))], known: book.knownItems, at: now)
        #expect(r14 == nil)
        #expect(book.playlists == [road])
        let other = book.restore([(road.id, PlaylistState(name: "Road", items: ["a"])),
                                  (UUID(), PlaylistState(name: "Night", items: ["z"]))], known: book.knownItems, at: now)
        #expect(other == nil, "an unknown song in any of the playlists stops the whole restore")
        #expect(book.playlists == [road])
        let gone = UUID()
        let dropped = book.restore([(road.id, PlaylistState(name: "Road", items: ["a"])), (gone, nil)], known: book.knownItems, at: now)
        #expect(dropped?.map(\.id) == [road.id, gone], "a playlist taken away asks for no songs")
    }
}
