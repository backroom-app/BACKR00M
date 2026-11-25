# Library state

One main-actor `@Observable LibraryState` (Backend/State/LibraryState.swift) holds what screens show: albums, songs, favorites, playlists, downloads and the queue, each in a per-id dictionary.

## Rules
1. Screens keep ids, not `LocalAlbum` / `MediaItem` copies, and read the state in `body`.
2. Every change goes through `LibraryState.shared.apply(_ change: LibraryChange)`. It updates memory in the same call and writes to disk through the existing stores (`SavedFile`, `DatabaseStore`).
3. Background work (scans, regroups) runs on `Work.background` and comes back through `apply(.albums(...))`.
4. A renamed or merged album keeps its old id working: `album(id)` and `resolve(id)` follow `renamed`, so an open page lands on the new album.
5. Only the albums that changed get a new `version(of:)`; `listVersion` moves only when the grid order changes.
6. No new library-change notifications, `albumIndexDidChange` listeners, or writes outside `apply` (`scripts/one-state.sh`; `scripts/one-state.baseline` lists today's sites and only shrinks).

DatabaseStore is the disk layer behind `apply`: its own tag writes for a song it just downloaded are the one allowed write outside `apply` (the gate skips exactly those).

## Read API
- Albums: `albumIDs`, `album(id)`, `resolve(id)`, `version(of:)`, `listVersion`
- Songs: `song(id)` (library first, then kept copies of streamed songs)
- Favorites: `isFavorite(songID)`, `favorites`
- Playlists: `playlistIDs`, `playlistNames[id]`, `playlistSongs(id)`
- Downloads: `download(songID)`, `downloads`
- Queue: `queue`, `queuePosition`, `nowPlaying`

## Changes
`albums`, `tags`, `merge`, `unmerge`, `cover`, `favorite`, `favorites`, `remember`, `playlist`, `playlistDeleted`, `playlistItemRemoved`, `playlistArtwork`, `playlists`, `download`, `downloads`, `queue`, `refreshed`, `downloadBatchFinished`, `albumIndexChanged`.

Non-view code that must react to a refresh or a new album index calls `LibraryState.shared.watch(.refreshed / .albumIndexChanged) { ...; return keepWatching }`. Views read the counters in `body`.

## Who feeds it today
- `MediaLibrary` is the loader: every published album list goes in as `.albums`.
- `LibraryMirrors` copies `FavoritesStore`, `PlaylistStore`, `OfflineDownloadManager` and the player queue in as they change.
- Disk writes in `apply`: tags, merge and favorite. Cover, playlist, download and queue writes stay in their stores until their screens move.

## Moving a screen
One screen per commit. Switch its copies to ids, read from `LibraryState.shared`, send edits through `apply`, and remove its lines from `scripts/one-state.baseline`.
