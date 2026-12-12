# Library state

One main-actor `@Observable LibraryState` (Backend/State/LibraryState.swift) holds what screens show: albums, songs, favorites, playlists, downloads and the queue, each in a per-id dictionary.

## Rules
1. Screens keep ids, not `LocalAlbum` / `MediaItem` copies, and read the state in `body`.
2. Every change goes through `LibraryState.shared.apply(_ change: LibraryChange)`. It updates memory in the same call and writes to disk through the existing stores (`SavedFile`, `DatabaseStore`).
3. Background work (scans, regroups) runs on `Work.background` and comes back through `apply(.albums(...))`.
4. A renamed or merged album keeps its old id working: `album(id)` and `resolve(id)` follow `renamed`, so an open page lands on the new album.
5. Only the albums that changed get a new `version(of:)`; `listVersion` moves only when the grid order changes.
6. No new library-change notifications, `albumIndexDidChange` listeners, or writes outside `apply`. Playlist and favorite data live in `LibraryShelf`s (Backend/State/LibraryShelf.swift) that are built and changed only with a `LibraryWrite`, a non-copyable token made only in LibraryState.swift: by `LibraryWriter.disk` (private to that file) for every write `apply` sends, and by the two shared builders `PlaylistStore.shared` and `FavoritesStore.shared`, whose inits save at launch (playlist restore, favorites moved out of settings, kept items restored): those launch saves are the one intended write path outside `apply`. The compiler stops a store call with no token, a shelf built or set with no token, a key-path write to a shelf's value, and Mirror reaching the writer, a shelf or its file (Mirror on a store still reaches its shelf; see out of scope below); a shelf hands out no publisher (a `Published.Publisher` is a write handle: `assign(to:)` on a copy writes the property), only `watch`, `watchChanges` and `LibraryShelf.watch(_:and:)` callbacks, and library-write.test.sh fails when any member of the library types mentions `Published` in the compiler's symbol graph (an `AnyPublisher` of it would not be caught) (`scripts/tests/library-write.test.sh` against the real files on Linux, `scripts/library-write-probes.sh` against the whole app on the Mac). LibraryState's fields live in a fileprivate observable class (`LibraryFields`, in LibraryState.swift) and are read through get-only properties, so no key path from another file can write them, and observation still tracks each field on its own. Not stopped by type yet: a second `SavedFile` on a library file name, inside a store or outside one (T5, right after R6). Inside a store, the store method text check in library-write.test.sh holds only `func` declarations: 19 member kinds with no token compile and save through a second `SavedFile`, among them a computed var, a stored closure, a didSet, a convenience init, a deinit, a subscript, an operator, a lazy var, a property wrapper's setter, an overload sharing a read's name, a default whose text is LibraryWrite, `consuming LibraryWrite? = nil`, a closure parameter that mentions LibraryWrite, an extension placed before `final class`, and a private func called from a computed var. That check is not grown; T5's file-name types replace it. Also not stopped: a token forged from raw memory (R5), and setters of R2b's fields beyond what the key-path probe lists (R16). Out of scope for these locks: deliberate tricks (Mirror, which reaches a store's shelf and its forwarding cancellables; key-path casts; unsafe casts; copying a publisher to assign into it). Six lint rules stop those spellings in app code outside Debug and the Now Playing port (no_reflection_reach, no_bit_cast, no_writable_key_path_cast, no_publisher_copy_assign, no_raw_object_write, no_token_from_memory; the existing users are excluded by file, none baselined); they are text rules, so other spellings of the same tricks (a cast through a typealias) are not stopped. DatabaseStore's tag, merge and entry writes are held by `scripts/one-state.sh`, which stops only the plain `DatabaseStore.name(` spelling; `scripts/one-state.baseline` pins the sites not moved yet by text and count (a second copy of a pinned line is new), and only shrinks. Writers the guard matches by nothing, until Z2 gives DatabaseStore's writers a token: `migrateTrackNumberPrefixes` (MediaLibrary at launch), `commitScanResults` (LibraryScanner), `plantCachedArtwork` (inside DatabaseStore's artwork pass) and `replaceArtwork` (AlbumFactsStore).

DatabaseStore is the disk layer behind `apply`. A downloaded file's tags go through `apply(.downloadTagged(file:tags:))` (written at once under the file's canonical path; no note, nothing new shown until the next reload). Writes still outside it, pinned in the baseline: the entry writes (`DatabaseStore.mutate`, `deleteFromDatabase`, `regenerateDatabase`) from the Queue tab's file rows, the album menu's Delete, the artwork pass and the download repair; they reach the state through the next reload's `.albums`. `AlbumFactsStore`'s `DatabaseStore.replaceArtwork` stays outside until the cover writes move.

## Read API
- Albums: `albumIDs`, `album(id)`, `resolve(id)`, `version(of:)`, `listVersion`
- Songs: `song(id)` (library first, then kept copies of streamed songs)
- Favorites: `isFavorite(songID)`, `favorites`
- Playlists: `playlistIDs`, `playlistNames[id]`, `playlistSongs(id)`
- Downloads: `download(songID)`, `downloads`
- Queue: `queue`, `queuePosition`, `nowPlaying`

## Changes
`albums`, `tags`, `downloadTagged`, `merge`, `unmerge`, `playlistItemRemoved`, `playlistRenamed`, `playlistReordered`, `playlistDeleted`, `playlistCreated`, `playlistItemsAdded`, `playlistItemsMoved`, `playlistArtwork`, `cover`, `favorite`, `favoriteToggled`, `mirrored` (made only in LibraryState.swift), `remember`, `downloads`, `queue`, `refreshed`, `downloadBatchFinished`, `albumIndexChanged`. History's Undo and Restore go through `applyHistory(PlaylistHistoryChange)` (async; it returns whether the store could apply it).

`apply(_:reported:)`: `reported: false` keeps a change out of Queue › Recent; it stays only on Favorite All and the playlist page's swipe until the owner picks always or never. A star tap sends `.favoriteToggled`, which is quiet.

Debug builds log `state apply <case> <ms>` for changes over 2 ms. A store change made inside `apply` comes back through `LibraryMirrors` as a nested `apply(.mirrored(...))`, so one tap can log an outer and a nested line.

Non-view code that must react to a refresh or a new album index calls `LibraryState.shared.watch(.refreshed / .albumIndexChanged) { ...; return keepWatching }`. Views read the counters in `body`.

## Who feeds it today
- `MediaLibrary` is the loader: every published album list goes in as `.albums`.
- `LibraryMirrors` copies `FavoritesStore`, `PlaylistStore`, `OfflineDownloadManager` and the player queue in as they change (the favorites and playlist feeds live in LibraryState.swift, the only file that can make a `LibraryMirror`).
- Disk writes in `apply` (through `LibraryWriter.disk`): tags, merge, unmerge, favorites, remember, and every playlist write (create, rename, delete, add, remove, reorder, move, artwork, history). The list logic of playlists is `PlaylistBook` (Core); the store publishes, saves and records history. Cover, download and queue writes stay in their stores until their screens move.

## Moving a screen
One screen per commit. Switch its copies to ids, read from `LibraryState.shared`, send edits through `apply`, and remove its lines from `scripts/one-state.baseline`.
