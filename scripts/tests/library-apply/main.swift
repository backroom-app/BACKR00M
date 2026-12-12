import Foundation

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
}

@MainActor func run() {
    let calls = Calls()
    var writer = LibraryWriter(tags: { _ in }, merge: { _, _, _ in }, favorite: { _, _ in }, remember: { _ in },
                               unmerge: { _ in }, removePlaylistItem: { item, list in calls.removed.append((item, list)) },
                               playlistArtwork: { _, _ in },
                               renamePlaylist: { id, name in calls.renamed.append((id, name)) },
                               deletePlaylist: { id in calls.deleted.append(id) },
                               reorderPlaylist: { id, itemIDs in calls.reordered.append((id, itemIDs)) })
    writer.createPlaylist = { id, name in calls.created.append((id, name)) }
    writer.addToPlaylist = { items, id in calls.added.append((items.map(\.id), id)) }
    writer.moveBetweenPlaylists = { itemIDs, source, target in calls.moved.append((itemIDs, source, target)) }
    writer.favorite = { item, on in calls.favorited.append((item.id, on)) }
    writer.playlistHistory = { change in calls.history.append(change); return true }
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
    state.apply(.playlistItemsAdded([], playlistID: list))
    expect(calls.added.count == 1 && calls.added[0].0.isEmpty && calls.added[0].1 == list,
           "adding songs calls the writer once with the same songs and playlist")
    expect(Activity.notes.isEmpty, "adding songs adds no note, as Add to Playlist adds none today")

    Activity.notes = []
    let target = UUID()
    state.apply(.playlistItemsMoved(itemIDs: ["a", "b"], from: list, to: target))
    expect(calls.moved.count == 1 && calls.moved[0].0 == ["a", "b"] && calls.moved[0].1 == list && calls.moved[0].2 == target,
           "moving songs calls the writer once with the same songs, source and target")
    expect(Activity.notes.isEmpty, "moving songs adds no note, as Move to Playlist adds none today")

    Activity.notes = []
    let track = MediaItem(id: "m.t1", title: "Song", artistName: "Artist", albumTitle: "Album", albumArtistName: nil,
                          duration: nil, artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: "t1"), trackNumber: 1)
    state.apply(.favorite(track, true), reported: false)
    expect(calls.favorited.count == 1 && calls.favorited[0].0 == "m.t1" && calls.favorited[0].1,
           "an unreported favorite calls the writer once with the same song and answer")
    expect(Activity.notes.isEmpty, "an unreported favorite adds no note, as the menus' and accessories' toggles add none today")
    state.apply(.favorite(track, true))
    expect(Activity.notes == ["Favorite"], "a reported favorite still adds the note the star adds today")
}

@MainActor func runHistory() async {
    let calls = Calls()
    var writer = LibraryWriter(tags: { _ in }, merge: { _, _, _ in }, favorite: { _, _ in }, remember: { _ in },
                               unmerge: { _ in }, removePlaylistItem: { _, _ in }, playlistArtwork: { _, _ in })
    writer.playlistHistory = { change in calls.history.append(change); return change.kind == .undo }
    let state = LibraryState(writer: writer)
    let list = UUID(), operation = UUID()
    Activity.notes = []
    let undone = await state.applyHistory(.init(targets: [(list, PlaylistState(name: "Road", items: ["a"]))], kind: .undo, undoes: operation))
    expect(undone && calls.history.count == 1 && calls.history[0].targets.first?.0 == list
           && calls.history[0].targets.first?.1?.items == ["a"] && calls.history[0].undoes == operation,
           "an undo calls the writer once with the same playlists and operation and returns its answer")
    let restored = await state.applyHistory(.init(targets: [(list, nil)], kind: .restore, restoredFrom: operation, label: "Monday"))
    expect(!restored && calls.history.count == 2 && calls.history[1].restoredFrom == operation && calls.history[1].label == "Monday",
           "a restore passes its version and label and returns what the writer answered")
    expect(Activity.notes.isEmpty, "undo and restore add no note, as they add none today")
}

await run()
await runHistory()
exit(failures == 0 ? 0 : 1)
