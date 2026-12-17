import Foundation
import Observation

nonisolated(unsafe) var failures = 0
func expect(_ ok: Bool, _ what: String) {
    print(ok ? "ok: \(what)" : "FAIL: \(what)")
    if !ok { failures += 1 }
}

final class Calls: @unchecked Sendable {
    var removed: [(String, UUID)] = []
    var renamed: [(UUID, String)] = []
    var deleted: [UUID] = []
    var reordered: [(UUID, [String])] = []
    var history: [PlaylistHistoryChange] = []
    var favorited: [(String, Bool)] = []
    var moved: [([String], UUID, UUID)] = []
    var added: [([String], UUID)] = []
    var created: [(UUID, String)] = []
    var addedToLibrary: [[String]] = []
}

func spelled(_ id: String) -> MediaItem {
    MediaItem(id: id, title: "Song", artistName: "Artist", albumTitle: "Album", albumArtistName: nil,
              duration: nil, artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: id), trackNumber: 1)
}
let firstSpelling = spelled("local./var/mobile/Containers/Data/Application/A/Documents/Q/01.mp3")
let secondSpelling = spelled("local./private/var/mobile/Containers/Data/Application/B/Documents/Q/01.mp3")

@MainActor func run() {
    let calls = Calls()
    let writer = LibraryWriter(tags: { _ in }, downloadTags: { _, _ in }, merge: { _, _, _ in },
                               favorite: { item, on in calls.favorited.append((item.id, on)) }, remember: { _ in },
                               unmerge: { _ in }, removePlaylistItem: { item, list in calls.removed.append((item, list)) },
                               playlistArtwork: { _, _ in },
                               renamePlaylist: { id, name in calls.renamed.append((id, name)) },
                               deletePlaylist: { id in calls.deleted.append(id) },
                               reorderPlaylist: { id, itemIDs in calls.reordered.append((id, itemIDs)) },
                               createPlaylist: { id, name in calls.created.append((id, name)) },
                               addToPlaylist: { items, id in calls.added.append((items.map(\.id), id)) },
                               moveBetweenPlaylists: { itemIDs, source, target in calls.moved.append((itemIDs, source, target)) },
                               playlistHistory: { change in calls.history.append(change); return true }, restoreRows: { rows in calls.addedToLibrary.append(rows.map(\.id)) }, deleteRows: { _ in }, missingSongs: { [] }, override: { _ in nil }, reload: {}, moveFavorites: { _, _ in }, files: .unused)
    let state = LibraryState(writer: writer)
    let list = UUID()

    Activity.notes = []
    state.apply(.playlistItemRemoved(itemID: "a", playlistID: list))
    expect(calls.removed.count == 1 && calls.removed[0].0 == "a" && calls.removed[0].1 == list,
           "a reported removal calls the writer once with the same song and playlist")
    expect(Activity.notes == ["Removing a song from"], "a reported removal adds the note it adds today")

    Activity.notes = []
    calls.removed = []
    state.apply(.playlistItemRemoved(itemID: "b", playlistID: list), reported: false)
    expect(calls.removed.count == 1 && calls.removed[0].0 == "b" && calls.removed[0].1 == list,
           "an unreported removal calls the writer once with the same song and playlist")
    expect(Activity.notes.isEmpty, "an unreported removal adds no note")

    Activity.notes = []
    state.apply(.playlistRenamed(id: list, name: "Road"))
    expect(calls.renamed.count == 1 && calls.renamed[0].0 == list && calls.renamed[0].1 == "Road",
           "a rename calls the writer once with the same playlist and name")
    expect(Activity.notes.isEmpty, "a rename adds no note, as the playlist page's rename adds none today")

    Activity.notes = []
    state.apply(.playlistDeleted(id: list))
    expect(calls.deleted == [list], "a delete calls the writer once with the same playlist")
    expect(Activity.notes.isEmpty, "a delete adds no note, as the playlist page's delete adds none today")

    Activity.notes = []
    state.apply(.playlistReordered(id: list, itemIDs: ["b", "a"]))
    expect(calls.reordered.count == 1 && calls.reordered[0].0 == list && calls.reordered[0].1 == ["b", "a"], "a reorder calls the writer once with the same playlist and order")
    expect(Activity.notes.isEmpty, "a reorder adds no note, as the playlist page's drag adds none today")

    Activity.notes = []
    let made = UUID()
    state.apply(.playlistCreated(id: made, name: "Night"))
    expect(calls.created.count == 1 && calls.created[0].0 == made && calls.created[0].1 == "Night",
           "a new playlist calls the writer once with the id the caller made and the name")
    expect(Activity.notes.isEmpty, "a new playlist adds no note, as New Playlist adds none today")

    Activity.notes = []
    let added = MediaItem(id: "m.t9", title: "Song", artistName: "Artist", albumTitle: "Album", albumArtistName: nil,
                          duration: nil, artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: "t9"), trackNumber: 1)
    state.apply(.playlistItemsAdded([added], playlistID: list))
    expect(calls.added.count == 1 && calls.added[0].0 == ["m.t9"] && calls.added[0].1 == list,
           "adding songs calls the writer once with the same songs and playlist")
    expect(Activity.notes.isEmpty, "adding songs adds no note, as Add to Playlist adds none today")

    Activity.notes = []
    let target = UUID()
    state.apply(.playlistItemsMoved(itemIDs: ["a", "b"], from: list, to: target))
    expect(calls.moved.count == 1 && calls.moved[0].0 == ["a", "b"] && calls.moved[0].1 == list && calls.moved[0].2 == target,
           "moving songs calls the writer once with the same songs, source and target")
    expect(Activity.notes.isEmpty, "moving songs adds no note, as Move to Playlist adds none today")

    Activity.notes = []
    AlbumDownloads.uncancelled = []
    state.apply(.addedToLibrary([added]))
    expect(AlbumDownloads.uncancelled == [["m.t9"]], "adding to the library lets those songs download again, once: \(AlbumDownloads.uncancelled)")
    expect(calls.addedToLibrary == [["m.t9"]], "adding to the library hands exactly those songs to the writer's row restore once: \(calls.addedToLibrary)")
    expect(Activity.notes.isEmpty, "adding to the library adds no note, as Add to Library adds none today")
    calls.addedToLibrary = []
    state.apply(.addedToLibrary([]))
    expect(calls.addedToLibrary.isEmpty && AlbumDownloads.uncancelled == [["m.t9"]], "adding no songs to the library calls nothing")

    Activity.notes = []
    let track = MediaItem(id: "m.t1", title: "Song", artistName: "Artist", albumTitle: "Album", albumArtistName: nil,
                          duration: nil, artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: "t1"), trackNumber: 1)
    state.apply(.favorite(track, true), reported: false)
    expect(calls.favorited.count == 1 && calls.favorited[0].0 == "m.t1" && calls.favorited[0].1,
           "an unreported favorite calls the writer once with the same song and answer")
    expect(Activity.notes.isEmpty, "an unreported favorite adds no note, as the menus' and accessories' toggles add none today")
    state.apply(.favorite(track, true))
    expect(Activity.notes == ["Favorite"], "a reported favorite still adds the note the star adds today")
    expect(calls.favorited.count == 2 && calls.favorited[1].1, "a reported favorite calls the writer too")
    Activity.notes = []
    state.apply(.favorite(track, false), reported: false)
    expect(calls.favorited.count == 3 && calls.favorited[2].0 == "m.t1" && !calls.favorited[2].1,
           "an unfavorite calls the writer with false")
    state.apply(.favorite(track, false))
    expect(Activity.notes == ["Unfavorite"], "a reported unfavorite adds the Unfavorite note")

    Activity.notes = []
    calls.favorited = []
    state.apply(.favoriteToggled(track))
    expect(calls.favorited.count == 1 && calls.favorited[0].0 == "m.t1" && calls.favorited[0].1 && state.isFavorite("m.t1"),
           "a star tap on a song that is not a favorite favorites it")
    state.apply(.favoriteToggled(track))
    expect(calls.favorited.count == 2 && !calls.favorited[1].1 && !state.isFavorite("m.t1"),
           "a star tap on a favorite unfavorites it")
    expect(Activity.notes.isEmpty, "a star tap adds no note, as the stars and menus that send it add none today")

    calls.favorited = []
    state.apply(.favoriteToggled(firstSpelling))
    expect(state.isFavorite(firstSpelling.id) && state.isFavorite(secondSpelling.id),
           "a star tap on a file favorites it under every spelling of its path")
    state.apply(.favoriteToggled(secondSpelling))
    expect(!state.isFavorite(firstSpelling.id) && !state.isFavorite(secondSpelling.id) && calls.favorited.map(\.1) == [true, false],
           "a star tap on another spelling of a favorite file unfavorites it: \(calls.favorited)")
}

@MainActor func runHistory() async {
    let calls = Calls()
    let writer = LibraryWriter(tags: { _ in }, downloadTags: { _, _ in }, merge: { _, _, _ in }, favorite: { _, _ in }, remember: { _ in },
                               unmerge: { _ in }, removePlaylistItem: { _, _ in }, playlistArtwork: { _, _ in },
                               renamePlaylist: { _, _ in }, deletePlaylist: { _ in }, reorderPlaylist: { _, _ in },
                               createPlaylist: { _, _ in }, addToPlaylist: { _, _ in }, moveBetweenPlaylists: { _, _, _ in },
                               playlistHistory: { change in calls.history.append(change); return change.kind == .undo }, restoreRows: { _ in }, deleteRows: { _ in }, missingSongs: { [] }, override: { _ in nil }, reload: {}, moveFavorites: { _, _ in }, files: .unused)
    let state = LibraryState(writer: writer)
    let list = UUID(), operation = UUID()
    Activity.notes = []
    let other = UUID()
    let undone = await state.applyHistory(.init(targets: [(list, PlaylistState(name: "Road", items: ["a"])), (other, nil)],
                                                kind: .undo, undoes: operation))
    let sent = calls.history.first?.targets ?? []
    expect(undone && calls.history.count == 1 && sent.count == 2
           && sent[0].0 == list && sent[0].1 == PlaylistState(name: "Road", items: ["a"])
           && sent[1].0 == other && sent[1].1 == nil && calls.history[0].undoes == operation,
           "an undo calls the writer once with every playlist (a named state and a removed one) and the operation, and returns its answer")
    let restored = await state.applyHistory(.init(targets: [(list, nil)], kind: .restore, restoredFrom: operation, label: "Monday"))
    expect(!restored && calls.history.count == 2 && calls.history[1].restoredFrom == operation && calls.history[1].label == "Monday",
           "a restore passes its version and label and returns what the writer answered")
    expect(Activity.notes.isEmpty, "undo and restore add no note, as they add none today")
}

@MainActor func runDisk() async {
    let state = LibraryState.shared
    let store = PlaylistStore.shared
    let list = UUID(), other = UUID(), made = UUID(), operation = UUID()
    let song = MediaItem(id: "m.d1", title: "Song", artistName: "Artist", albumTitle: "Album", albumArtistName: nil,
                         duration: nil, artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: "d1"), trackNumber: 1)
    store.log = []
    state.apply(.playlistCreated(id: made, name: "Night"))
    state.apply(.playlistItemsAdded([song], playlistID: made))
    state.apply(.playlistItemsMoved(itemIDs: ["m.d1"], from: made, to: other))
    state.apply(.playlistRenamed(id: list, name: "Road"))
    state.apply(.playlistReordered(id: list, itemIDs: ["b", "a"]))
    state.apply(.playlistItemRemoved(itemID: "a", playlistID: list), reported: false)
    state.apply(.playlistDeleted(id: list))
    state.apply(.catalogCover(file: URL(fileURLWithPath: "/tmp/cover.jpg"), where: { _ in true }))
    expect(store.log == [
        "create \(made) Night",
        "add [\"m.d1\"] to \(made)",
        "move [\"m.d1\"] from \(made) to \(other)",
        "rename \(list) Road",
        "reorder \(list) [\"b\", \"a\"]",
        "remove a from \(list)",
        "delete \(list)",
        "artwork cover.jpg [\"keep\", \"other\"]",
    ], "the disk writer makes the store calls the views made, with the same arguments, in order: \(store.log)")

    store.log = []
    store.historyAnswer = false
    let undone = await state.applyHistory(.init(targets: [(list, PlaylistState(name: "Road", items: ["a"])), (other, nil)],
                                                kind: .undo, undoes: operation))
    let restored = await state.applyHistory(.init(targets: [(other, PlaylistState(name: "", items: [])), (made, PlaylistState(name: "Night", items: ["b", "a"]))],
                                                  kind: .restore, restoredFrom: operation, label: "Monday"))
    expect(!undone && !restored, "undo and restore return the store's answer")
    expect(store.log == [
        "history undo [\"\(list)=Road[\\\"a\\\"]\", \"\(other)=nil\"] undoes \(operation.uuidString) from - label -",
        "history restore [\"\(other)=[]\", \"\(made)=Night[\\\"b\\\", \\\"a\\\"]\"] undoes - from \(operation.uuidString) label Monday",
    ], "the disk writer passes every target of undo and restore to the store as History sent them, names and removals kept: \(store.log)")

    let favorites = FavoritesStore.shared
    favorites.toggled = []
    state.apply(.favorite(song, false), reported: false)
    state.apply(.favorite(song, true), reported: false)
    state.apply(.favorite(song, true), reported: false)
    state.apply(.favorite(song, false), reported: false)
    expect(favorites.toggled == ["m.d1", "m.d1"], "the disk writer toggles only when the stored answer differs")
    favorites.toggled = []
    state.apply(.favoriteToggled(song))
    state.apply(.favoriteToggled(song))
    expect(favorites.toggled == ["m.d1", "m.d1"] && !favorites.favorite.contains("m.d1"),
           "two star taps toggle the store twice and leave the song as it was")
    favorites.toggled = []
    state.apply(.favoriteToggled(firstSpelling))
    state.apply(.favoriteToggled(secondSpelling))
    expect(favorites.toggled == [firstSpelling.id, secondSpelling.id] && favorites.favorite.isEmpty,
           "star taps on two spellings of one file favorite it in the store, then unfavorite it: \(favorites.toggled) \(favorites.favorite)")

    store.log = []
    state.apply(.catalogCover(file: URL(fileURLWithPath: "/tmp/new.jpg"), where: { $0.id == "keep" }))
    expect(store.log == ["artwork new.jpg [\"keep\"]"], "the disk writer hands the store the caller's match, which still refuses songs: \(store.log)")

    favorites.remembered = []
    state.apply(.remember([song]))
    expect(favorites.remembered == ["m.d1"], "the disk writer remembers the shown songs in the favorites store")

    favorites.moved = []
    state.apply(.favorite(song, true), reported: false)
    state.apply(.streamDownloaded(streamIDs: ["m.d1"], as: firstSpelling), reported: false)
    state.apply(.streamDownloaded(streamIDs: ["m.d1"], as: firstSpelling), reported: false)
    expect(favorites.moved.map(\.copy) == [firstSpelling.id] && favorites.moved.first?.streamIDs == ["m.d1"],
           "the disk writer moves a downloaded favorite in the favorites store once: \(favorites.moved)")

    let tracks = ["t1", "t2"].map {
        MediaItem(id: $0, title: "Old \($0)", artistName: "Artist", albumTitle: "Album", albumArtistName: nil, duration: nil,
                  artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: $0), trackNumber: 1)
    }
    state.apply(.albums([LocalAlbum(id: "album.x", title: "Album", artistName: "Artist", artworkURL: nil, tracks: tracks)]))
    DatabaseStore.log = []
    Activity.notes = []
    state.apply(.tags(["t1": DatabaseStore.TagOverride(title: "New"), "t2": Optional<DatabaseStore.TagOverride>.none, "gone": DatabaseStore.TagOverride(title: "X")]))
    expect(DatabaseStore.log == ["tags gone=X,key.t1=New,key.t2=nil"],
           "a tag edit writes the overrides on the caller and leaves the entry rebuild to the io lane: \(DatabaseStore.log)")
    await LibraryWriter.settled()
    expect(DatabaseStore.log == ["tags gone=X,key.t1=New,key.t2=nil", "persist"],
           "a tag edit writes every song under its override key, a cleared one as nil and one the state does not hold under the key its id names, then rebuilds the entries: \(DatabaseStore.log)")
    expect(Activity.notes == ["Editing tags for"], "a reported tag edit adds its note")
    DatabaseStore.log = []
    Activity.notes = []
    state.apply(.tags(["t2": DatabaseStore.TagOverride(title: "Quiet")]), reported: false)
    await LibraryWriter.settled()
    expect(DatabaseStore.log == ["tags key.t2=Quiet", "persist"] && Activity.notes.isEmpty,
           "an unreported tag edit still writes and adds no note: \(DatabaseStore.log)")

    DatabaseStore.log = []
    Activity.notes = []
    let downloaded = URL(fileURLWithPath: "/var/mobile/Containers/Data/Application/A/Documents/Q/02.mp3")
    state.apply(.downloadTagged(file: downloaded, tags: DatabaseStore.TagOverride(title: "Fetched")))
    expect(DatabaseStore.log == ["tags Documents/Q/02.mp3=Fetched"] && Activity.notes.isEmpty && state.song(downloaded.path) == nil,
           "a downloaded file's tags are written at once under its canonical path, with no note and nothing new shown: \(DatabaseStore.log)")

    DatabaseStore.log = []
    state.apply(.merge(albumIDs: ["album.x", "album.none"], title: "Joined", artist: "Duo"))
    state.apply(.merge(albumIDs: ["album.x"], title: "", artist: nil))
    state.apply(.unmerge(recordID: "r1"))
    expect(DatabaseStore.log.isEmpty, "merges and unmerges run on the io lane, not on the caller: \(DatabaseStore.log)")
    await LibraryWriter.settled()
    expect(DatabaseStore.log == ["merge [\"album.album\"] Joined Duo", "unmerge r1"],
           "a merge writes the known albums (an old id follows the regroup the tag edit made) with the title and artist, an empty title writes nothing, an unmerge passes its record: \(DatabaseStore.log)")

    Activity.notes = []
    Activity.subjects = []
    state.apply(.mirrored(.playlists([UserPlaylist(id: list, name: "Road", items: [], createdAt: Date(), updatedAt: Date())])))
    Activity.notes = []
    Activity.subjects = []
    state.apply(.playlistItemRemoved(itemID: "a", playlistID: list))
    expect(Activity.subjects == ["Road"], "a reported removal names the playlist")
}

@MainActor func runState() {
    let writer = LibraryWriter(tags: { _ in }, downloadTags: { _, _ in }, merge: { _, _, _ in }, favorite: { _, _ in }, remember: { _ in },
                               unmerge: { _ in }, removePlaylistItem: { _, _ in }, playlistArtwork: { _, _ in },
                               renamePlaylist: { _, _ in }, deletePlaylist: { _ in }, reorderPlaylist: { _, _ in },
                               createPlaylist: { _, _ in }, addToPlaylist: { _, _ in }, moveBetweenPlaylists: { _, _, _ in },
                               playlistHistory: { _ in true }, restoreRows: { _ in }, deleteRows: { _ in }, missingSongs: { [] }, override: { _ in nil }, reload: {}, moveFavorites: { _, _ in }, files: .unused)
    let state = LibraryState(writer: writer)
    func item(_ id: String, album: String) -> MediaItem {
        MediaItem(id: id, title: "Old \(id)", artistName: "Artist", albumTitle: album, albumArtistName: nil, duration: nil,
                  artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: id), trackNumber: 1)
    }
    func holder(_ songID: String) -> LocalAlbum? {
        state.albumIDs.compactMap { state.album($0) }.first { $0.tracks.contains { $0.id == songID } }
    }
    state.apply(.albums([LocalAlbum(id: "album.first", title: "First", artistName: "Artist", artworkURL: nil,
                                    tracks: [item("s1", album: "First"), item("s2", album: "First")])]))

    state.apply(.tags(["s1": DatabaseStore.TagOverride(title: "New Title")]))
    expect(state.song("s1")?.title == "New Title" && holder("s1")?.tracks.first { $0.id == "s1" }?.title == "New Title",
           "a tag edit shows the new title on the song and in the album that holds it")

    DatabaseStore.fileTagsTable = ["s1": FileTags(item("s1", album: "First")), "s2": FileTags(item("s2", album: "First"))]
    state.apply(.tags(["s1": Optional<DatabaseStore.TagOverride>.none]))
    expect(state.song("s1")?.title == "Old s1" && holder("s1")?.tracks.first { $0.id == "s1" }?.title == "Old s1",
           "Reset to File Tags shows the file's own title at once, on the song and in its album: \(state.song("s1")?.title ?? "none")")

    let streamed = item("m.s9", album: "Elsewhere")
    state.apply(.queue([streamed], position: 0))
    state.apply(.tags(["m.s9": DatabaseStore.TagOverride(title: "Kept Title")]))
    expect(state.song("m.s9")?.title == "Kept Title", "a tag edit to a song kept outside the library shows on that song")

    state.apply(.merge(albumIDs: [holder("s2")?.id ?? "none"], title: "Joined", artist: nil))
    expect(holder("s2")?.title == "Joined", "a merge moves the songs into an album with the merged title: \(holder("s2")?.title ?? "none")")

    let cover = URL(fileURLWithPath: "/tmp/cover.jpg")
    let joined = holder("s2")?.id ?? "none"
    state.apply(.cover(albumID: joined, cover))
    expect(state.album(joined)?.artworkURL == cover && state.album(joined)?.tracks.allSatisfy { $0.artworkURL == cover } == true
           && state.song("s2")?.artworkURL == cover,
           "a new cover shows on the album, on each of its songs in the album, and on the song itself")

    DatabaseStore.unmergeTable["r9"] = ["key.s1": Optional<DatabaseStore.TagOverride>.none, "key.s2": Optional<DatabaseStore.TagOverride>.none]
    state.apply(.unmerge(recordID: "r9"))
    expect(holder("s2")?.title == "First" && holder("s1")?.title == "First",
           "Unmerge puts the songs back in their own album at once: \(holder("s2")?.title ?? "none")")
    DatabaseStore.fileTagsTable = [:]
    DatabaseStore.unmergeTable = [:]

    state.apply(.downloads(["s1": .init(progress: 0.25)]))
    state.apply(.downloads(["s1": .init(progress: 0.75), "s2": .init(progress: 0.5)]))
    expect(state.downloads == ["s1": .init(progress: 0.75), "s2": .init(progress: 0.5)], "every new download list replaces the shown one")

    state.apply(.queue([item("q1", album: "Q"), item("q2", album: "Q"), item("q3", album: "Q")], position: 2))
    expect(state.queue == ["q1", "q2", "q3"] && state.queuePosition == 2, "the queue and its position show as sent")

    let road = UUID(), night = UUID()
    let lists = [UserPlaylist(id: road, name: "Road", items: [item("p1", album: "P")], createdAt: Date(), updatedAt: Date()),
                 UserPlaylist(id: night, name: "Night", items: [], createdAt: Date(), updatedAt: Date())]
    state.apply(.mirrored(.playlists(lists)))
    state.apply(.mirrored(.playlists([lists[0]])))
    expect(state.playlistIDs == [road.uuidString] && state.playlistNames[night.uuidString] == nil
           && state.playlistSongs(night.uuidString).isEmpty && state.playlistNames[road.uuidString] == "Road",
           "a deleted playlist leaves the shown list, its name and its songs")

    let starred = item("m.star", album: "Out")
    state.apply(.favoriteToggled(starred))
    expect(state.song("m.star")?.id == "m.star", "a star tap on a streamed song keeps the song readable from the state")
    state.apply(.favoriteToggled(item("s1", album: "First")))
    expect(state.favoriteSongs.map(\.id) == ["s1", "m.star"], "favorites list the newest star first: \(state.favoriteSongs.map(\.id))")
    state.apply(.favoriteToggled(item("s1", album: "First")))
    expect(state.favoriteSongs.map(\.id) == ["m.star"] && !state.favoriteOrder.contains("s1"),
           "an unfavorited song leaves the favorites and their order: \(state.favoriteOrder)")
}

run()

@MainActor func runDownloadedFavorite() {
    let moves = Calls()
    let writer = LibraryWriter(tags: { _ in }, downloadTags: { _, _ in }, merge: { _, _, _ in }, favorite: { _, _ in }, remember: { _ in },
                               unmerge: { _ in }, removePlaylistItem: { _, _ in }, playlistArtwork: { _, _ in },
                               renamePlaylist: { _, _ in }, deletePlaylist: { _ in }, reorderPlaylist: { _, _ in },
                               createPlaylist: { _, _ in }, addToPlaylist: { _, _ in }, moveBetweenPlaylists: { _, _, _ in },
                               playlistHistory: { _ in true },
                               restoreRows: { _ in }, deleteRows: { _ in }, missingSongs: { [] }, override: { _ in nil }, reload: {}, moveFavorites: { ids, copy in moves.favorited.append((ids.joined(separator: ",") + ">" + copy.id, true)) }, files: .unused)
    let state = LibraryState(writer: writer)
    let stream = spelled("module.yt:1")
    let other = spelled("catalog.9")
    state.apply(.favoriteToggled(stream))
    state.apply(.favoriteToggled(other))
    state.apply(.streamDownloaded(streamIDs: ["module.yt:1"], as: firstSpelling), reported: false)
    expect(state.isFavorite(firstSpelling.id) && state.isFavorite(secondSpelling.id) && !state.isFavorite("module.yt:1"),
           "a downloaded favorite shows a filled star on the file's row and not on the stream id")
    expect(state.favoriteOrder == ["catalog.9", firstSpelling.id], "it keeps its place among the favorites: \(state.favoriteOrder)")
    expect(moves.favorited.map(\.0) == ["module.yt:1>" + firstSpelling.id], "the writer is told once: \(moves.favorited)")
    state.apply(.favoriteToggled(secondSpelling))
    expect(!state.isFavorite(firstSpelling.id) && state.favoriteOrder == ["catalog.9"],
           "a star tap on the downloaded row unstars it, never adds a second favorite: \(state.favoriteOrder)")
    state.apply(.streamDownloaded(streamIDs: ["catalog.9"], as: firstSpelling), reported: false)
    state.apply(.streamDownloaded(streamIDs: ["m.none"], as: secondSpelling), reported: false)
    expect(moves.favorited.count == 2,
           "a download of a song that is not a favorite tells the writer nothing: \(moves.favorited)")
}

runDownloadedFavorite()
final class Woke: @unchecked Sendable {
    var names: [String] = []
}

@MainActor func runObservation() {
    let writer = LibraryWriter(tags: { _ in }, downloadTags: { _, _ in }, merge: { _, _, _ in }, favorite: { _, _ in }, remember: { _ in },
                               unmerge: { _ in }, removePlaylistItem: { _, _ in }, playlistArtwork: { _, _ in },
                               renamePlaylist: { _, _ in }, deletePlaylist: { _ in }, reorderPlaylist: { _, _ in },
                               createPlaylist: { _, _ in }, addToPlaylist: { _, _ in }, moveBetweenPlaylists: { _, _, _ in },
                               playlistHistory: { _ in true }, restoreRows: { _ in }, deleteRows: { _ in }, missingSongs: { [] }, override: { _ in nil }, reload: {}, moveFavorites: { _, _ in }, files: .unused)
    let state = LibraryState(writer: writer)
    var woke = Woke()
    func watchAll() {
        let round = Woke()
        woke = round
        withObservationTracking { _ = state.favorites } onChange: { round.names.append("favorites") }
        withObservationTracking { _ = state.queue } onChange: { round.names.append("queue") }
        withObservationTracking { _ = state.playlistNames } onChange: { round.names.append("playlistNames") }
        withObservationTracking { _ = state.downloads } onChange: { round.names.append("downloads") }
        withObservationTracking { _ = state.albumIDs } onChange: { round.names.append("albumIDs") }
    }
    let song = MediaItem(id: "m.o1", title: "Song", artistName: "Artist", albumTitle: "Album", albumArtistName: nil,
                         duration: nil, artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: "o1"), trackNumber: 1)
    watchAll()
    state.apply(.favoriteToggled(song))
    expect(woke.names == ["favorites"], "a star tap wakes a reader of favorites and no reader of another field: \(woke.names)")
    watchAll()
    state.apply(.queue([song], position: 0))
    expect(woke.names == ["queue"], "a new queue wakes a reader of the queue and no reader of another field: \(woke.names)")
    watchAll()
    state.apply(.downloads(["m.o1": .init(progress: 0.5)]))
    expect(woke.names == ["downloads"], "a new download list wakes a reader of downloads and no reader of another field: \(woke.names)")
    watchAll()
    state.apply(.mirrored(.playlists([UserPlaylist(id: UUID(), name: "Road", items: [], createdAt: Date(), updatedAt: Date())])))
    expect(woke.names.sorted() == ["playlistNames"], "a new playlist wakes a reader of playlist names and no reader of another field: \(woke.names)")
}


final class Reloads: @unchecked Sendable {
    var count = 0
}

@MainActor func runReload() async {
    let reloads = Reloads()
    let writer = LibraryWriter(tags: { _ in }, downloadTags: { _, _ in }, merge: { _, _, _ in }, favorite: { _, _ in }, remember: { _ in },
                               unmerge: { _ in }, removePlaylistItem: { _, _ in }, playlistArtwork: { _, _ in },
                               renamePlaylist: { _, _ in }, deletePlaylist: { _ in }, reorderPlaylist: { _, _ in },
                               createPlaylist: { _, _ in }, addToPlaylist: { _, _ in }, moveBetweenPlaylists: { _, _, _ in },
                               playlistHistory: { _ in true }, restoreRows: { _ in }, deleteRows: { _ in }, missingSongs: { [] }, override: { _ in nil }, reload: { reloads.count += 1 }, moveFavorites: { _, _ in }, files: .unused)
    let state = LibraryState(writer: writer)
    func settle() async { for _ in 0..<5 { await Task.yield() } }
    let song = MediaItem(id: "r1", title: "Song", artistName: "Artist", albumTitle: "Album", albumArtistName: nil, duration: nil,
                         artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: "r1"), trackNumber: 1)
    state.apply(.albums([LocalAlbum(id: "album.album", title: "Album", artistName: "Artist", artworkURL: nil, tracks: [song])]))
    await settle()
    expect(reloads.count == 0, "a new album list does not reload the library")
    DatabaseStore.mergeTable = [.init(id: "m1"), .init(id: "m2")]
    expect(state.mergeRecords.map(\.id) == ["m1", "m2"], "the merge list is read from disk until an edit sets it")
    state.apply(.tags(["r1": DatabaseStore.TagOverride(title: "New")]))
    await settle()
    expect(reloads.count == 1, "a tag edit reloads the library itself, so no screen has to: \(reloads.count)")
    state.apply(.tags([:]))
    state.apply(.merge(albumIDs: ["album.none"], title: "Joined", artist: nil))
    await settle()
    expect(reloads.count == 1, "an empty edit and a merge of no album reload nothing: \(reloads.count)")
    state.apply(.merge(albumIDs: ["album.album"], title: "Joined", artist: nil))
    await settle()
    expect(reloads.count == 2, "a merge reloads the library itself: \(reloads.count)")
    state.apply(.unmerge(recordID: "m1"))
    expect(state.mergeRecords.map(\.id) == ["m2"], "an unmerged record leaves the merge list at once")
    DatabaseStore.mergeTable = [.init(id: "m2"), .init(id: "m3")]
    await settle()
    expect(reloads.count == 3 && state.mergeRecords.map(\.id) == ["m2", "m3"],
           "an unmerge reloads the library, then the merge list is read again from disk: \(reloads.count) \(state.mergeRecords.map(\.id))")
    DatabaseStore.mergeTable = []
    DatabaseStore.fileTagsTable = [:]
}

final class FileCalls: @unchecked Sendable {
    var rescans = 0
    var loaded = false
    var archived: [String] = []
    var replaced: [String] = []
    var covers: [String] = []
    var replaceFails = false
    var isLoaded = false
    var isScanning = false
    var searched: [String] = []
    var soundChecks = 0
    var recordingsAsked = 0
    var dropped = 0
    var droppedBeforeRescan = -1
    var heard = 0
    var discCovers: [String] = []
    var downloadRows: [String] = []
}

@MainActor func runFiles() async {
    let calls = FileCalls()
    let files = LibraryFiles(
        isLoaded: { calls.isLoaded }, isScanning: { calls.isScanning },
        loaded: { calls.loaded = true }, rescan: { calls.rescans += 1 }, sameRecordings: {
            calls.recordingsAsked += 1
            return SameRecordings(groups: [["a", "b"]], copies: ["a": [.init(sourceID: "b", albumTitle: "Two")]])
        },
        soundVerdicts: { calls.heard },
        dropFileRows: { calls.dropped += 1; calls.droppedBeforeRescan = calls.rescans },
        discCover: { album, disc, contentID in calls.discCovers.append("\(album) \(disc) \(contentID ?? "none")") },
        downloadRows: { repairs, retired, reapplying in calls.downloadRows.append("\(repairs.count) \(retired.sorted()) \(reapplying)") },
        duplicatePairs: { LibraryDuplicatePairs(versions: [], unchecked: []) },
        archive: { songs in
            calls.archived += songs.map(\.id)
            return LibraryArchive(moved: songs.filter { $0.id != "stays" }, emptiedFolders: [])
        },
        replaceAudio: { original, _ in
            if calls.replaceFails { throw CocoaError(.fileWriteUnknown) }
            calls.replaced.append(original.lastPathComponent)
        },
        catalogCover: { file, _ in calls.covers.append(file.lastPathComponent) },
        archived: { [] }, archivedInfo: { _ in nil }, restoreArchived: { _ in }, deleteArchived: { _ in },
        emptyArchive: {}, removeEmptiedFolder: { _ in }, importItem: { _ in 0 },
        search: { text in
            calls.searched.append(text)
            return [.album(LocalAlbum(id: "found", title: text, artistName: "Artist", artworkURL: nil, tracks: []))]
        },
        versions: { [$0] }, related: { _ in ([], []) },
        checkSounds: { songs in calls.soundChecks += 1; return songs.contains { $0.id == "b" } },
        savedID: { $0.id == "saved-stream" ? "b" : nil })
    let writer = LibraryWriter(tags: { _ in }, downloadTags: { _, _ in }, merge: { _, _, _ in }, favorite: { _, _ in }, remember: { _ in },
                               unmerge: { _ in }, removePlaylistItem: { _, _ in }, playlistArtwork: { file, _ in calls.covers.append("playlists " + file.lastPathComponent) },
                               renamePlaylist: { _, _ in }, deletePlaylist: { _ in }, reorderPlaylist: { _, _ in },
                               createPlaylist: { _, _ in }, addToPlaylist: { _, _ in }, moveBetweenPlaylists: { _, _, _ in },
                               playlistHistory: { _ in true }, restoreRows: { _ in }, deleteRows: { _ in }, missingSongs: { [] }, override: { _ in nil }, reload: {}, moveFavorites: { _, _ in }, files: files)
    let state = LibraryState(writer: writer)
    func settle() async { for _ in 0..<5 { await Task.yield() } }
    func track(_ id: String, _ album: String) -> MediaItem {
        MediaItem(id: id, title: id, artistName: "Artist", albumTitle: album, albumArtistName: nil, duration: nil, artworkURL: nil,
                  source: .localFile(fileURL: URL(fileURLWithPath: "/Documents/\(album)/\(id).m4a")), trackNumber: 1)
    }
    let one = LocalAlbum(id: "album.one", title: "One", artistName: "Artist", artworkURL: nil, tracks: [track("a", "One"), track("stays", "One")])
    let two = LocalAlbum(id: "album.two", title: "Two", artistName: "Artist", artworkURL: nil, tracks: [track("b", "Two")])
    state.apply(.albums([one, two]))

    let woke = Reloads()
    withObservationTracking { _ = state.isLoaded; _ = state.isScanning } onChange: { woke.count += 1 }
    calls.isLoaded = true
    calls.isScanning = true
    state.apply(.albumIndexChanged, reported: false)
    expect(woke.count == 1 && state.isLoaded && state.isScanning,
           "isLoaded and isScanning read the disk's own flags and wake a reader when the library says its index or load changed: \(woke.count)")
    let hits = state.search("Tw")
    expect(calls.searched == ["Tw"] && hits.map(\.id) == ["album found"],
           "library search is the disk's own search, handed the text as typed: \(calls.searched) \(hits.map(\.id))")
    let loaded = await state.songsOnceLoaded()
    expect(calls.loaded && loaded.map(\.id) == ["a", "stays", "b"], "songs once loaded waits for the load, then lists every song in list order: \(loaded.map(\.id))")
    expect(state.sameRecordings().isEmpty && state.copies(of: [track("a", "One")]).isEmpty && calls.recordingsAsked == 0,
           "before the first scan finishes no song is a copy of another")
    calls.isScanning = false
    expect(state.sameRecordings() == [["a", "b"]], "same recordings come from the one disk answer")
    expect(state.copies(of: [track("a", "One"), track("stays", "One")]) == ["a": [.init(sourceID: "b", albumTitle: "Two")]],
           "a song's copies come from the same answer as its recording group")
    expect(calls.recordingsAsked == 1, "groups and copies are one answer, worked out once per library version: \(calls.recordingsAsked)")
    calls.heard += 1
    _ = state.copies(of: [track("a", "One")])
    expect(calls.recordingsAsked == 2, "a new sound verdict works the answer out again: \(calls.recordingsAsked)")
    calls.isScanning = true
    calls.heard += 1
    expect(state.sameRecordings() == [["a", "b"]] && state.copies(of: [track("a", "One")]).count == 1 && calls.recordingsAsked == 2,
           "while a rescan runs the last groups stay shown and nothing new is worked out: \(calls.recordingsAsked)")
    calls.isScanning = false
    let held = state.libraryAlbum(holding: [track("b", "Two")])
    expect(held.inLibrary && held.album?.id == "album.two", "songs the library holds open the album that holds them")
    let stream = MediaItem(id: "saved-stream", title: "b", artistName: "Artist", albumTitle: "Two", albumArtistName: nil, duration: nil,
                           artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: "b"))
    let viaDownload = state.libraryAlbum(holding: [stream])
    expect(viaDownload.inLibrary && viaDownload.album?.id == "album.two", "a song saved as a download opens the album holding the saved file")
    let partly = state.libraryAlbum(holding: [track("b", "Two"), track("elsewhere", "Two")])
    expect(!partly.inLibrary && partly.album == nil, "an album with a song the library lacks is not in the library")
    expect(!state.libraryAlbum(holding: []).inLibrary, "no songs are not in the library")
    let contentBefore = state.contentVersion
    let indexBefore = state.albumIndexes
    await state.listenForSameRecordings(of: [track("a", "One")])
    expect(state.contentVersion == contentBefore && state.albumIndexes == indexBefore, "a sound check that finds nothing changes nothing")
    await state.listenForSameRecordings(of: [track("b", "Two")])
    expect(calls.soundChecks == 2 && state.contentVersion == contentBefore + 1 && state.albumIndexes == indexBefore + 1,
           "a sound check that finds the same recording moves the content version and wakes the album pages")

    let archived = state.archive([track("a", "One"), track("stays", "One"), track("b", "Two")])
    expect(archived.moved.map(\.id) == ["a", "b"], "archive returns the songs whose files moved")
    expect(state.albumIDs == ["album.one"] && state.album("album.one")?.tracks.map(\.id) == ["stays"],
           "archived songs leave the shown albums at once and an emptied album goes: \(state.albumIDs)")
    expect(state.song("a") != nil, "an archived song is still found by id while it plays")
    await settle()
    expect(calls.rescans == 1, "an archive starts one rescan: \(calls.rescans)")
    let shownBefore = state.listVersion
    let none = state.archive([track("stays", "One")])
    await settle()
    expect(none.moved.isEmpty && calls.rescans == 1 && state.listVersion == shownBefore, "an archive that moves nothing changes nothing and does not rescan")

    do {
        try state.replaceAudio(of: MediaItem(id: "s", title: "S", artistName: "A", albumTitle: nil, albumArtistName: nil, duration: nil,
                                             artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: "s")),
                               with: URL(fileURLWithPath: "/tmp/new.m4a"))
        expect(false, "replacing the audio of a song that is no phone file throws")
    } catch {
        expect(calls.replaced.isEmpty, "a song that is no phone file moves nothing")
    }
    try? state.replaceAudio(of: track("stays", "One"), with: URL(fileURLWithPath: "/tmp/new.m4a"))
    await settle()
    expect(calls.replaced == ["stays.m4a"] && calls.rescans == 2, "a replaced file rescans once so its new length shows: \(calls.rescans)")
    calls.replaceFails = true
    expect((try? state.replaceAudio(of: track("stays", "One"), with: URL(fileURLWithPath: "/tmp/new.m4a"))) == nil, "a failed swap throws")
    await settle()
    expect(calls.rescans == 2, "a failed swap does not rescan")
    await state.reloadLibrary()
    expect(calls.dropped == 1 && calls.droppedBeforeRescan == 2 && calls.rescans == 3,
           "Reload Library drops the file rows, then runs the one rescan before it returns: \(calls.dropped) \(calls.droppedBeforeRescan) \(calls.rescans)")
    await state.chooseDiscCover(album: "one\0artist", disc: 2, contentID: "cover-b")
    await state.chooseDiscCover(album: "one\0artist", disc: 1, contentID: nil)
    expect(calls.discCovers == ["one\0artist 2 cover-b", "one\0artist 1 none"],
           "a disc cover choice is written only through the door's disc cover pass, in order: \(calls.discCovers)")
    state.writeDownloadRows([], retiring: ["s2", "s1"], reapplyingTagEdits: true)
    expect(calls.downloadRows == ["0 [\"s1\", \"s2\"] true"],
           "downloaded rows are written only through the door's download row pass: \(calls.downloadRows)")

    state.apply(.albums([one, two]))
    let cover = URL(fileURLWithPath: "/Artwork/apple.jpg")
    state.apply(.catalogCover(file: cover, where: { $0.albumTitle == "Two" }))
    expect(calls.covers == ["apple.jpg", "playlists apple.jpg"], "a catalog cover is written to the saved songs and to playlists: \(calls.covers)")
    expect(state.song("b")?.artworkURL == cover && state.album("album.two")?.artworkURL == cover,
           "a catalog cover shows on its songs and their album at once")
    expect(state.song("a")?.artworkURL == nil, "a song the match refuses keeps its cover")
    let version = state.contentVersion
    state.apply(.catalogCover(file: cover, where: { $0.albumTitle == "None" }))
    expect(state.contentVersion == version, "a catalog cover no song takes changes nothing shown")
}

final class RowCalls: @unchecked Sendable {
    var restored: [[String]] = []
    var deleted: [[String]] = []
    var rescans = 0
    var reloads = 0
}

@MainActor func runDownloadRemoval() async {
    let calls = RowCalls()
    let writer = LibraryWriter(tags: { _ in }, downloadTags: { _, _ in }, merge: { _, _, _ in }, favorite: { _, _ in }, remember: { _ in },
                               unmerge: { _ in }, removePlaylistItem: { _, _ in }, playlistArtwork: { _, _ in },
                               renamePlaylist: { _, _ in }, deletePlaylist: { _ in }, reorderPlaylist: { _, _ in },
                               createPlaylist: { _, _ in }, addToPlaylist: { _, _ in }, moveBetweenPlaylists: { _, _, _ in },
                               playlistHistory: { _ in true },
                               restoreRows: { rows in calls.restored.append(rows.map(\.id)) },
                               deleteRows: { ids in calls.deleted.append(ids.sorted()) }, missingSongs: { [] },
                               override: { _ in nil }, reload: { calls.reloads += 1 }, moveFavorites: { _, _ in },
                               files: LibraryFiles.unused.rescanning { calls.rescans += 1 })
    let state = LibraryState(writer: writer)
    func settle() async { for _ in 0..<5 { await Task.yield() } }
    let stream = MediaItem(id: "m.s1", title: "Song", artistName: "Artist", albumTitle: "Album", albumArtistName: nil, duration: nil,
                           artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: "s1"), trackNumber: 1)
    Activity.notes = []
    AlbumDownloads.uncancelled = []
    AlbumDownloads.cancelled = []
    state.apply(.addedToLibrary([stream]))
    expect(AlbumDownloads.uncancelled == [["m.s1"]], "stream rows brought back by a deleted download may download again: \(AlbumDownloads.uncancelled)")
    expect(calls.restored == [["m.s1"]] && calls.rescans == 0,
           "a deleted download's stream rows are written back at once, with no folder scan of their own: \(calls.restored) \(calls.rescans)")
    state.apply(.addedToLibrary([]))
    await settle()
    expect(AlbumDownloads.uncancelled == [["m.s1"]] && calls.restored == [["m.s1"]],
           "a deleted download with no stream rows writes nothing and lets nothing download again: \(calls.restored)")
    expect(AlbumDownloads.cancelled.isEmpty, "bringing stream rows back cancels no download")
    state.apply(.albumDeleted(songIDs: ["b", "a"]))
    expect(AlbumDownloads.cancelled == [["a", "b"]], "deleting an album cancels and forgets its songs' downloads, once: \(AlbumDownloads.cancelled)")
    expect(calls.deleted == [["a", "b"]], "deleting an album removes its rows once, with the same ids: \(calls.deleted)")
    await settle()
    expect(calls.rescans == 1 && calls.reloads == 0, "deleting an album rescans the music folder once: \(calls.rescans)")
    state.apply(.forgetSongs(["c"]))
    expect(AlbumDownloads.cancelled == [["a", "b"], ["c"]], "forgetting songs cancels and forgets their downloads: \(AlbumDownloads.cancelled)")
    state.apply(.forgetSongs([]))
    expect(AlbumDownloads.cancelled.count == 2, "forgetting no songs cancels nothing")
    expect(Activity.notes.isEmpty, "deleting downloads or an album adds no note, as they add none today")

    DatabaseStore.log = []
    MediaLibrary.shared.scans = []
    LibraryState.shared.apply(.addedToLibrary([stream]))
    LibraryState.shared.apply(.addedToLibrary([]))
    LibraryState.shared.apply(.albumDeleted(songIDs: ["t2", "t1"]))
    expect(DatabaseStore.log == ["add rows [\"m.s1\"]", "delete rows [\"t1\", \"t2\"]"],
           "the disk writer adds the stream rows back (none when there are none) and deletes the album's rows: \(DatabaseStore.log)")
    await settle()
    expect(MediaLibrary.shared.scans == [true], "the disk writer forces a folder scan after a deleted album: \(MediaLibrary.shared.scans)")
}

final class MissingCalls: @unchecked Sendable {
    var deleted: [[String]] = []
    var rescans = 0
}

@MainActor func runMissing() async {
    let calls = MissingCalls()
    func file(_ path: String, album: String, added: Double) -> MediaItem {
        MediaItem(id: "local." + path, title: path, artistName: "Artist", albumTitle: album, albumArtistName: nil,
                  duration: nil, artworkURL: nil, source: .localFile(fileURL: URL(fileURLWithPath: path)), trackNumber: 1,
                  dateAdded: Date(timeIntervalSince1970: added))
    }
    let gone = file("/m/gone.mp3", album: "New", added: 5)
    let twin = file("/private/m/gone.mp3", album: "New", added: 5)
    let other = file("/m/a.mp3", album: "Old", added: 1)
    let found = [twin, gone, other]
    let writer = LibraryWriter(tags: { _ in }, downloadTags: { _, _ in }, merge: { _, _, _ in }, favorite: { _, _ in }, remember: { _ in },
                               unmerge: { _ in }, removePlaylistItem: { _, _ in }, playlistArtwork: { _, _ in },
                               renamePlaylist: { _, _ in }, deletePlaylist: { _ in }, reorderPlaylist: { _, _ in },
                               createPlaylist: { _, _ in }, addToPlaylist: { _, _ in }, moveBetweenPlaylists: { _, _, _ in },
                               playlistHistory: { _ in true }, restoreRows: { _ in },
                               deleteRows: { ids in calls.deleted.append(ids.sorted()) }, missingSongs: { found },
                               override: { _ in nil }, reload: {}, moveFavorites: { _, _ in }, files: LibraryFiles.unused.rescanning { calls.rescans += 1 })
    let state = LibraryState(writer: writer)
    let old = LocalAlbum(id: "album.old", title: "Old", artistName: "Artist", artworkURL: nil, tracks: [other])
    let new = LocalAlbum(id: "album.new", title: "New", artistName: "Artist", artworkURL: nil, tracks: [gone])
    state.apply(.albums([old, new]))
    for _ in 0..<50 where state.missingSongs.isEmpty { await Task.yield() }
    expect(state.missingSongs.map(\.id) == found.map(\.id),
           "a new album list shows the writer's missing songs as they come, rows the albums leave out included: \(state.missingSongs.map(\.id))")
    state.apply(.forgetSongs([gone.id, twin.id]))
    expect(calls.deleted == [[twin.id, gone.id].sorted()] && state.missingSongs.map(\.id) == [other.id],
           "forgotten songs leave the missing list at once")
    for _ in 0..<20 { await Task.yield() }
    expect(calls.rescans == 0, "forgetting missing songs deletes their rows without a folder scan")
    state.apply(.forgetSongs([]))
    expect(calls.deleted.count == 1, "forgetting no songs deletes nothing")
    state.apply(.albumDeleted(songIDs: [other.id]))
    expect(state.missingSongs.isEmpty, "a deleted album leaves the missing list at once")
    for _ in 0..<20 where calls.rescans == 0 { await Task.yield() }
    expect(calls.rescans == 1, "a deleted album rescans after its rows go")
}

final class ArchiveCalls: @unchecked Sendable {
    var restored: [[String]] = []
    var deleted: [[String]] = []
    var emptied = 0
    var removedFolders: [String] = []
    var imported: [String] = []
    var rescans = 0
    var asked: [String] = []
}

@MainActor func runArchiveDoors() async {
    let calls = ArchiveCalls()
    let newest = ArchivedSong(url: URL(fileURLWithPath: "/Archive/b.m4a"), filename: "b.m4a", byteSize: 2, modifiedDate: Date(timeIntervalSince1970: 2))
    let saved = MediaItem(id: "saved", title: "Saved", artistName: "A", albumTitle: nil, albumArtistName: nil, duration: nil,
                          artworkURL: nil, source: .localFile(fileURL: URL(fileURLWithPath: "/Archive/b.m4a")))
    let files = LibraryFiles.unused.rescanning { calls.rescans += 1 }
    let doors = LibraryFiles(
        isLoaded: files.isLoaded, isScanning: files.isScanning, loaded: files.loaded, rescan: files.rescan, sameRecordings: files.sameRecordings, soundVerdicts: files.soundVerdicts, dropFileRows: files.dropFileRows, discCover: files.discCover, downloadRows: files.downloadRows, duplicatePairs: files.duplicatePairs,
        archive: files.archive, replaceAudio: files.replaceAudio, catalogCover: files.catalogCover,
        archived: { [newest] },
        archivedInfo: { file in
            calls.asked.append(file.lastPathComponent)
            return file.lastPathComponent == "b.m4a" ? saved : nil
        },
        restoreArchived: { urls in calls.restored.append(urls.map(\.lastPathComponent)) },
        deleteArchived: { urls in calls.deleted.append(urls.map(\.lastPathComponent)) },
        emptyArchive: { calls.emptied += 1 },
        removeEmptiedFolder: { folder in calls.removedFolders.append(folder.name) },
        importItem: { file in
            calls.imported.append(file.lastPathComponent)
            if file.lastPathComponent == "bad.mp3" { throw CocoaError(.fileReadCorruptFile) }
            return file.pathExtension == "zip" ? 3 : 1
        },
        search: { _ in [] },
        versions: files.versions, related: files.related, checkSounds: files.checkSounds, savedID: files.savedID)
    let writer = LibraryWriter(tags: { _ in }, downloadTags: { _, _ in }, merge: { _, _, _ in }, favorite: { _, _ in }, remember: { _ in },
                               unmerge: { _ in }, removePlaylistItem: { _, _ in }, playlistArtwork: { _, _ in },
                               renamePlaylist: { _, _ in }, deletePlaylist: { _ in }, reorderPlaylist: { _, _ in },
                               createPlaylist: { _, _ in }, addToPlaylist: { _, _ in }, moveBetweenPlaylists: { _, _, _ in },
                               playlistHistory: { _ in true }, restoreRows: { _ in }, deleteRows: { _ in }, missingSongs: { [] }, override: { _ in nil },
                               reload: {}, moveFavorites: { _, _ in }, files: doors)
    let state = LibraryState(writer: writer)
    func settle() async { for _ in 0..<5 { await Task.yield() } }
    let one = URL(fileURLWithPath: "/Archive/a.m4a")
    let two = URL(fileURLWithPath: "/Archive/b.m4a")

    expect(await state.archivedFiles() == [newest], "the archive list comes from the one disk answer")
    expect(await state.archivedSong(newest)?.id == "saved" && calls.asked == ["b.m4a"], "an archived file's details are asked for that file only")
    let cover = URL(fileURLWithPath: "/Covers/saved.jpg")
    let held = MediaItem(id: "held", title: "Saved", artistName: "A", albumTitle: "Held", albumArtistName: nil, duration: nil,
                         artworkURL: nil, source: .localFile(fileURL: URL(fileURLWithPath: "/Documents/Held/held.m4a")))
    state.apply(.albums([LocalAlbum(id: "album.held", title: "Held", artistName: "A", artworkURL: cover, tracks: [held])]))
    expect(await state.archivedSong(newest)?.artworkURL == cover,
           "an archived song whose cover file is gone shows the cover of the library album holding the same song")
    let here = FileManager.default.temporaryDirectory.appendingPathComponent("removal-\(UUID().uuidString).m4a")
    _ = FileManager.default.createFile(atPath: here.path, contents: Data())
    defer { try? FileManager.default.removeItem(at: here) }
    func song(_ id: String, _ source: TrackSource) -> MediaItem {
        MediaItem(id: id, title: id, artistName: "A", albumTitle: "R", albumArtistName: nil, duration: nil, artworkURL: nil, source: source)
    }
    let mixed = LocalAlbum(id: "album.r", title: "R", artistName: "A", artworkURL: nil,
                           tracks: [song("on", .localFile(fileURL: here)), song("gone", .localFile(fileURL: URL(fileURLWithPath: "/nowhere/gone.m4a"))),
                                    song("stream", .moduleTrack(moduleID: "m", trackID: "s"))])
    let removal = LibraryState.removal(of: mixed)
    expect(removal.archivesFiles && removal.files.map(\.id) == ["on"],
           "an album delete moves only its songs' files that are on the phone: \(removal.files.map(\.id))")
    let streamed = LocalAlbum(id: "album.s", title: "S", artistName: "A", artworkURL: nil, tracks: [song("stream", .moduleTrack(moduleID: "m", trackID: "s"))])
    expect(!LibraryState.removal(of: streamed).archivesFiles, "an album with no file on the phone is only forgotten")

    Activity.notes = []
    state.apply(.archiveRestored([one, two]))
    expect(calls.restored == [["a.m4a", "b.m4a"]] && calls.rescans == 0,
           "a restore moves exactly those files back at once and leaves the rescan to its own task: \(calls.restored) \(calls.rescans)")
    await settle()
    expect(calls.rescans == 1, "a restore rescans the music folder once: \(calls.rescans)")
    state.apply(.archiveRestored([]))
    await settle()
    expect(calls.restored.count == 1 && calls.rescans == 1, "restoring nothing moves nothing and does not rescan: \(calls.rescans)")

    state.apply(.archiveDeleted([two]))
    state.apply(.archiveDeleted([]))
    await settle()
    expect(calls.deleted == [["b.m4a"]], "a delete removes exactly those files, and deleting nothing calls nothing: \(calls.deleted)")
    expect(calls.rescans == 1, "deleting archived files does not rescan, as it does not today: \(calls.rescans)")
    state.apply(.archiveEmptied)
    await settle()
    expect(calls.emptied == 1 && calls.rescans == 1, "emptying the archive empties it once and does not rescan")
    expect(Activity.notes.isEmpty, "archive changes add no note, as they add none today")

    state.removeEmptiedFolder(EmptiedFolder(url: URL(fileURLWithPath: "/Documents/Queen"), contents: []))
    expect(calls.removedFolders == ["Queen"], "an emptied folder is handed to the disk once: \(calls.removedFolders)")

    let none = await state.importFiles([])
    expect(none == LibraryImport(total: 0) && calls.imported.isEmpty && calls.rescans == 1, "importing nothing reads nothing and does not rescan")
    let run = await state.importFiles([URL(fileURLWithPath: "/In/a.m4a"), URL(fileURLWithPath: "/In/bad.mp3"), URL(fileURLWithPath: "/In/box.zip")])
    expect(calls.imported == ["a.m4a", "bad.mp3", "box.zip"], "every picked item is imported once, in order: \(calls.imported)")
    expect(run == LibraryImport(total: 3, imported: 4, failed: 1), "an import counts the files brought in and the items that failed: \(run)")
    expect(calls.rescans == 2, "an import ends with one rescan, already done when it returns: \(calls.rescans)")
}

final class EditDisk: @unchecked Sendable {
    var overrides: [String: DatabaseStore.TagOverride] = [:]
    var tagWrites: [[String: DatabaseStore.TagOverride?]] = []
    var unmerged: [String] = []
}

@MainActor func runEditUndo() async {
    let disk = EditDisk()
    let writer = LibraryWriter(tags: { keyed in disk.tagWrites.append(keyed) }, downloadTags: { _, _ in },
                               merge: { _, _, _ in Work.io.write { DatabaseStore.mergeTable.append(.init(id: "made")) } },
                               favorite: { _, _ in }, remember: { _ in },
                               unmerge: { id in disk.unmerged.append(id) }, removePlaylistItem: { _, _ in }, playlistArtwork: { _, _ in },
                               renamePlaylist: { _, _ in }, deletePlaylist: { _ in }, reorderPlaylist: { _, _ in },
                               createPlaylist: { _, _ in }, addToPlaylist: { _, _ in }, moveBetweenPlaylists: { _, _, _ in },
                               playlistHistory: { _ in true }, restoreRows: { _ in }, deleteRows: { _ in }, missingSongs: { [] },
                               override: { disk.overrides[$0.id] }, reload: {}, moveFavorites: { _, _ in }, files: .unused)
    let state = LibraryState(writer: writer)
    func item(_ id: String, album: String) -> MediaItem {
        MediaItem(id: id, title: "Old \(id)", artistName: "Artist", albumTitle: album, albumArtistName: nil, duration: nil,
                  artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: id), trackNumber: 1)
    }
    func holder(_ songID: String) -> LocalAlbum? {
        state.albumIDs.compactMap { state.album($0) }.first { $0.tracks.contains { $0.id == songID } }
    }
    state.apply(.albums([LocalAlbum(id: "album.first", title: "First", artistName: "Artist", artworkURL: nil,
                                    tracks: [item("u1", album: "First"), item("u2", album: "First")]),
                         LocalAlbum(id: "album.second", title: "Second", artistName: "Artist", artworkURL: nil,
                                    tracks: [item("u3", album: "Second")])]))
    expect(state.editUndo == nil, "nothing is offered for undo before an edit")
    DatabaseStore.fileTagsTable = ["u1": FileTags(item("u1", album: "First")), "u2": FileTags(item("u2", album: "First"))]

    disk.overrides["u1"] = DatabaseStore.TagOverride(title: "Was")
    state.apply(.tags(["u1": DatabaseStore.TagOverride(title: "Now"), "u2": DatabaseStore.TagOverride(title: "Also"),
                       "unknown": DatabaseStore.TagOverride(title: "X")]))
    let edit = state.editUndo
    expect(edit?.kind == .tags(songs: 2), "a tag edit of two known songs offers an undo for two songs: \(String(describing: edit?.kind))")
    expect(state.song("u1")?.title == "Now", "the edit shows before any undo")
    disk.tagWrites = []
    let undone = await state.undoEdit(edit?.id ?? UUID())
    expect(undone && state.editUndo == nil, "Undo takes the offer back and says it worked")
    let wrote = disk.tagWrites.first ?? [:]
    expect(disk.tagWrites.count == 1 && wrote["key.u1"] == .some(DatabaseStore.TagOverride(title: "Was")) && wrote["key.u2"] == .some(nil)
           && wrote["unknown"] == nil,
           "Undo writes back each song's own earlier override, none where there was none, and leaves unknown songs alone: \(disk.tagWrites)")
    expect(state.song("u1")?.title == "Was" && state.song("u2")?.title == "Old u2", "the songs show what they had before at once")
    expect(state.editUndo == nil, "an undo offers no undo of its own")
    let again = await state.undoEdit(edit?.id ?? UUID())
    expect(!again && disk.tagWrites.count == 1, "the same undo twice writes nothing the second time")

    disk.overrides = ["u1": DatabaseStore.TagOverride(title: "Was")]
    state.apply(.tags(["u1": DatabaseStore.TagOverride(title: "Was")]))
    expect(state.editUndo == nil, "an edit that changes nothing offers no undo")
    state.apply(.tags(["u1": Optional<DatabaseStore.TagOverride>.none]))
    expect(state.editUndo?.kind == .reset(songs: 1), "Reset to File Tags offers its own undo: \(String(describing: state.editUndo?.kind))")
    let first = state.editUndo?.id
    disk.overrides = [:]
    state.apply(.tags(["u3": DatabaseStore.TagOverride(title: "Newer")]))
    let stale = await state.undoEdit(first ?? UUID())
    expect(!stale && state.editUndo?.kind == .tags(songs: 1), "a newer edit replaces the offer, and the older undo does nothing")

    let cover = URL(fileURLWithPath: "/tmp/new-cover.jpg")
    let album = holder("u1")?.id ?? "none"
    state.apply(.tags(["u1": DatabaseStore.TagOverride(title: "Cover 1"), "u2": DatabaseStore.TagOverride(title: "Cover 2")]))
    state.apply(.cover(albumID: album, cover))
    expect(state.editUndo?.kind == .cover, "a new album cover offers Undo as a cover change: \(String(describing: state.editUndo?.kind))")

    DatabaseStore.mergeTable = [.init(id: "older")]
    disk.unmerged = []
    state.apply(.merge(albumIDs: [holder("u1")?.id ?? "none", holder("u3")?.id ?? "none"], title: "Joined", artist: nil))
    let merge = state.editUndo
    expect(merge?.kind == .merge(albums: 2, title: "Joined"), "a merge of two albums offers its undo under the merged title: \(String(describing: merge?.kind))")
    let unmerged = await state.undoEdit(merge?.id ?? UUID())
    await LibraryWriter.settled()
    expect(unmerged && disk.unmerged == ["made"], "Undo unmerges only the merge record this merge made, never an older one: \(disk.unmerged)")
    expect(state.editUndo == nil, "an unmerge from Undo offers nothing")
    DatabaseStore.mergeTable = []
    DatabaseStore.fileTagsTable = [:]
}

runObservation()
runState()
await runMissing()
await runArchiveDoors()
await runDownloadRemoval()
await runReload()
await runHistory()
await runDisk()
await runFiles()
await runEditUndo()
exit(failures == 0 ? 0 : 1)
