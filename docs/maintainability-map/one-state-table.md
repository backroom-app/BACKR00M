# One-state table (condition 1 of the main chat's one-state (a), Dec 12)

Every function that writes library data outside `LibraryState.apply`, every caller, and the change each caller will send. Read from the code at afd06a98 (`grep` of Backroom and BackroomTests, the Now Playing port included). "Held" means the file is on the bug branch's hold list: those sites change only when the token commit forces a one-line edit, after the bug branch lands.

Activity notes (`LibraryState.report`) show in the Queue tab's Recent section in every build (`QueueTabView.recentSection`, fed by `ActivityFeed`). A migrated call must not add or drop a note there, so every new case joins `report`'s `break` list, and callers that today write without a note do not move onto a case that writes one.

## PlaylistStore (Backend/Library/PlaylistStore.swift)

| Mutator | Callers today | Change to send | Note today | Note after |
|---|---|---|---|---|
| `create(name:) -> UserPlaylist` | PlaylistsView.swift:248 (New Playlist, Move to new); LibraryImporter.swift:71 (held: Backend/Import) | `.playlistCreated(id: UUID, name:)`; the caller makes the UUID; `create(id:name:)` | none | none |
| `rename(id:name:)` | PlaylistsView.swift:185 | `.playlistRenamed(id:, name:)` | none | none |
| `delete(id:)` | PlaylistsView.swift:193 | `.playlistDeleted(id:)` | none | none |
| `add(_:to:)` | PlaylistsView.swift:252, :442; PlaylistHistoryView.swift:360; LibraryImporter.swift:108 (held) | `.playlistItemsAdded(items, playlistID:)` | none | none |
| `remove(itemID:from:)` | LibraryState (writer.removePlaylistItem, the precedent); PlaylistsView.swift:162 (direct) | `.playlistItemRemoved` (exists; adds "Removing a song from" today) | PlaylistsView: none | must stay none: PlaylistsView gets a non-reporting case or the existing case stops reporting (owner's call; see below) |
| `reorder(id:orderedItemIDs:)` | PlaylistsView.swift:166 | `.playlistReordered(id:, itemIDs:)` | none | none |
| `move(itemIDs:from:to:)` | PlaylistsView.swift:250, :440 | `.playlistItemsMoved(itemIDs:, from:, to:)` | none | none |
| `replaceArtwork(file:where:)` | LibraryState (writer.playlistArtwork, exists) | `.playlistArtwork` | "Playlist artwork" | unchanged |
| `applyHistory(_:kind:undoes:)` (async) | HistoryStore.swift:411 (Undo), :428 (Restore) | `.playlistHistory(targets, kind:, undoes:)`; it is async and returns what it applied, so it does not fit a Void, synchronous apply: needs the main chat's decision (keep it as the one store entry History calls, behind its own single-purpose token, or split it) | none | none |

## FavoritesStore (Backend/Library/FavoritesStore.swift)

| Mutator | Callers today | Change to send | Note today | Note after |
|---|---|---|---|---|
| `toggle(_:)` | LibraryState (writer.favorite, via `.favorite`, which notes "Favorite"/"Unfavorite"); direct: QueueListView.swift:124, :147 (held), NowPlayingView.swift:644, :667 (held), PlaybackMenuContent.swift:295 (held), AlbumDetailView.swift:654, :1495 (held), BackroomAccessories.swift:115, :136, LocalArtistCatalogView.swift:553 | the direct callers: a new non-reporting case (for example `.favoriteToggled(item)`), so the Queue tab shows nothing new | direct: none | none |
| `remember(_:)` | LibraryState (writer.remember, via `.remember`); BackroomTests/StreamedFavoriteTests.swift:19 (test) | `.remember` (exists, no note) | none | none |

## DatabaseStore (Backend/Library/DatabaseStore.swift)

| Mutator | Callers today | Change to send | Note |
|---|---|---|---|
| `writeTagOverridesFile(_:)` | LibraryState (writer.tags); DatabaseStore.setTagOverrides (inside the store); OfflineDownloadManager.swift:613 (held: the one allowed write) | `.tags` for LibraryState; OfflineDownloadManager last (condition 6) | unchanged |
| `applyOverridesToEntriesAndPersist()` | LibraryState (writer.tags); setTagOverrides (inside) | stays inside the writer | unchanged |
| `setTagOverrides(_:)` | DatabaseStore.mergeAlbums:313, unmergeAlbums:369 (inside the store) | stays inside the store (called by the merge writes, which go through apply) | unchanged |
| `mergeAlbums(...)` | LibraryState (writer.merge) | `.merge` (exists) | unchanged |
| `unmergeAlbums(recordID:)` | LibraryState (writer.unmerge) | `.unmerge` (exists) | unchanged |
| `replaceArtwork(file:where:)` | AlbumFactsStore.swift:152 | not a library-data write in the guard's list today (album artwork file swap); left out of the token unless the main chat adds it | none |

## Open for the main chat
1. `applyHistory` is async and returns what it applied; apply is Void and synchronous (condition 2). Options above.
2. PlaylistsView.swift:162 removes a song directly with no note; the existing `.playlistItemRemoved` notes "Removing a song from". Moving it there adds a Queue-tab line.
3. Ten of the eleven direct favorite toggles are in held files; until the bug branch lands only BackroomAccessories (2) and LocalArtistCatalogView (1) can move.

## Main chat's answers (Dec 12, 05:47)
- History undo and restore: one async history entry on LibraryState next to apply (a LibraryWriter closure; LibraryWriter.disk passes the token to PlaylistStore.applyHistory); HistoryStore:411 and :428 call it; it reports exactly what undo and restore report today.
- Notes: no second case per change. `apply(_:reported:)` (default true); the quiet sites pass false and keep showing nothing in Queue › Recent: PlaylistsView.swift:162 (`.playlistItemRemoved`) and the eleven direct favorite toggles (`.favorite`). The owner picks always or never (TODO.md, Library and album); then the parameter is deleted or renamed.
- DatabaseStore.replaceArtwork (AlbumFactsStore:152) stays a known writer outside apply, to move with the cover writes.
- Order: playlist callers that are not held, one per commit; the history entry; the three favorite sites that are not held; push alone after two reviewers. After the bug branch lands: the held callers, then the token commit alone.

## Done (Dec 12, branch head before the push)
Every caller outside held files now sends a change: playlist remove (unreported), rename, delete, reorder, create (`.playlistCreated`, the caller makes the id; `create(name:)` stays for the held importer), add (`.playlistItemsAdded`, PlaylistsView x2 and History's Add Back), move (`.playlistItemsMoved`, PlaylistsView x2); History's Undo and Restore through `LibraryState.applyHistory(PlaylistHistoryChange)`; the three unheld favorite toggles through `.favorite` with `reported: false`. Left for after the bug branch lands: LibraryImporter's create and add, the eight held favorite toggles, OfflineDownloadManager's tag write, then the token commit alone.
