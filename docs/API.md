# Jobs and their front doors

The owner (Dec 12): "Maybe if we have a folder per job." Five areas are being untangled now; everything else is parked.

## Rules
- A job lives in its folders. One file in them, named for the job, is the front door: the only functions the rest of the app may call. The other files are its insides; keep them private or fileprivate wherever Swift allows.
- When a Mac builds the app again, each job's folders become their own module, so the compiler shuts everything but the front door. Front-door signatures carry no view types.
- A second way of doing a job's work is moved onto its front door and deleted in the same batch.
- Screens (`Backroom/Views`) show what a front door hands them and send actions to it; they work none of the five out themselves.
- A loose end is a file outside a job's folders that names something of that job other than its front door. `docs/map/INDEX.md` counts them per job (written from the code by `scripts/code-map.py`).
- Before adding a type or function, read `docs/map/<folder>.md` for the folder you work in: a job that already has an owner is used, not rebuilt.
- A big move is "pushed" after the Linux gate and "done" only after an iPhone build of it passes (`docs/maintainability-map/mac-owed.md`).

## The five
- Song state: `Backroom/Backend/State/LibraryStateShown.swift` — folders: `Backroom/Core/SongState`, `Backroom/Backend/State/LibraryStateShown.swift` — what a song is and its state, read by every screen through LibraryState.shown (one song or a list) and audioGone(of:); SongShown is what it hands back, SongShown.make, .list and .State are insides (library writer)
- Library: `Backroom/Backend/State/LibraryState.swift` — folders: `Backroom/Backend/State`, `Backroom/Backend/Library`, `Backroom/Core/Library` — the songs, albums, playlists, favorites and queue, changed only through apply (library writer)
- Covers: `Backroom/Backend/Artwork/Covers.swift` — folders: `Backroom/Backend/Artwork`, `Backroom/Core/Artwork` — which picture a song shows and the picture itself (cache writer)
- Cache: `Backroom/Backend/Store/Cache.swift` — folders: `Backroom/Backend/Store` — keeps, reads, expires and throws away fetched answers, and remembers misses; a miss waits through CacheMisses (Core/Shared/StoreLookup.swift, beside StoreLookup), never a store's own tried set; two kinds of cache, one file: `Store` (Codable values, main actor, one load per key, optional disk) and `Shelf` (memory only, any thread, any value: pictures, frames, decoded sound), both on the one LRUCache (Core/Shared) (cache writer)
- Threads: `Backroom/Backend/Work/Work.swift` — folders: `Backroom/Backend/Work`, `Backroom/Core/Work` — work off the main thread, and late answers dropped (threads writer)
- Downloads: `Backroom/Backend/Downloads/Downloads.swift` — folders: `Backroom/Backend/Downloads`, `Backroom/Core/Downloads`, `Backroom/Backend/Library/OfflineDownloadManager.swift` — saving songs to the phone and whether they are saved (threads writer)

## Not counted
- Library: `DatabaseStore.folder`, `DatabaseStore.localID`, `DatabaseStore.overrideKey`, `DatabaseStore.canonicalOverrideKey`, `DatabaseStore.canonicalLocalPath`, `DatabaseStore.rebasedToDocuments` — the path and id helpers CLAUDE.md names as the one way; a file that uses only these of DatabaseStore goes through the door
- Library: `AlbumEditionKey`, `LibraryAlbumIndex.artistKeys`, `ArtistCredits`, `PlayCount`, `UserPlaylist`, `HomePage`, `SongKey` — plain value rules every screen shares, not the library's state
- Library: `PlayHistoryStore`, `PlayHistoryEntry` — History's (parked)
- Library: `LibraryPin`, `LibraryPinKind`, `LibraryPinList` — Core value rules for the home pins (limit 8, pin, unpin, reorder, history); the pins themselves are a home-layout setting, not library data (reviewer, Dec 12)
- Library: `LibraryHomeShelves`, `LibraryHomeShelves.PlaylistsHeader` — Core rule for which Library home shelves show; holds no library state (reviewer, Dec 12)
- Library: `PageDotsPlacement` — where the page dots sit; its file is in Core/Library but it holds no library state (reviewer, Dec 12)
- Library: `VersionedMemo` — the shared memo rule CLAUDE.md names for "did the list change" memos

## Not seen by the map
- Covers: the views' own retry loops around Covers.load move to CacheMisses in a later slice: ArtworkView (4 tries), ArtworkLoader.uiImage (3 tries), ContentView's music-bar art (20 tries).
- Covers: ArtworkLoader (Views/Shared/ArtworkView.swift) still loads the full-size cover and bakes the bar picture in a screen file; it moves behind Covers.

- Covers: a moving cover is picked two ways: by song (Covers.motion, motionNow) and by album title and artist (Covers.albumMotion, albumMotionNow). Now Playing's tall cover (NowPlayingView), the flight video (FlightVideo, NativeMorphDriver) and AnimatedCover still pick by title and artist though they have a song: the open Blue/Green self-titled bug. They move to the song path in their own commit; albumMotion stays for album pages and should be keyed by album id where one exists.
- Cache: ImageStore (Backend/Artwork) keeps its own memory LRU by byte cost; it moves onto the shared LRUCache later (reviewer, Dec 12).
- Covers: Now Playing's backdrop textures (AppleBackdropView.BackdropTextures) still use ImageStore and ImageKey. Plan: a generation raised where BackdropEngine wipes its palette lists, key backdrop-<key>-<generation>, saved through Covers.made; do it after an iPhone build confirms the engine path (reviewer, Dec 12).

## Parked
Network, Lyrics, History, Import, Search, Modules, Clean, Social, Playback: touched only where one of the five needs it.
Play history (front door `Backroom/Backend/History/PlayHistory.swift`, folders that file and `Backroom/Core/Stats`): the plays Stats, History's sessions, Most Listened and Now Playing's history read (playsVersion, albumPlays, playStats, sessions); PlayHistoryStore and PlayHistoryEntry are its insides.
Saved data (front door `Backroom/Backend/SavedData/SavedFile.swift`, folder `Backroom/Backend/SavedData`): the owner's files in Documents (SavedFile, SavedFolder), the launch check of them (AppDataRegistry) and the sealed secrets file (CredentialsFile).

## Threads: the answers
- Off the main thread: `Work.background` (awaited), `Work.later` (fire and forget), `Work.io` (one serial lane for disk writes). A time limit: `Work.deadline`, or `Work.value(of:within:)` for a task that cannot be cancelled. A wait for a signal: `Work.Latch`.
- Back to the main thread: from code that is not async and does not wait, `Work.onMain { }` (always later, never inline, in order with every other main-queue job); from async code that waits for the answer, `await MainActor.run`. Combine: `.receive(on: Work.main)`.
- Which hops are `Work.onMain`: every `Task { @MainActor in }` whose body has no `await` and whose Task is not kept, returned, cancelled or awaited. Both run later, never inline; `Work.onMain` keeps send order (main-queue order), a `Task { @MainActor }` does not, so a moved site that relies on running after a Task it started just before is checked by hand. Stays a `Task { @MainActor in }`: a body that awaits, or a Task that is kept or cancelled. Stays `await MainActor.run`: async code that waits for or uses the answer, also as the last line of a `Work.later` body. One answer per edge: the `if Thread.isMainThread { MainActor.assumeIsolated } else { ... }` shape keeps its inline branch and its else is `Work.onMain`; a body that captures a non-Sendable value (an `AVPlayer`, an `AVPlayerItem`) stays a Task until an iPhone build shows `Work.onMain` takes it (mac-owed); a KVO change is read into a local first; a hop inside a Timer callback is `Work.onMain`; Debug launch hooks that only start a `Task { play }` stay. Held by review only (Swift cannot stop a closure attribute).
- Only the newest answer counts: `Newest` (Core/Work): `let t = asks.next()`, then after the await `guard asks.holds(t)`. `next()` starts a new ask and every older answer stops counting; a stop is a `next()` with its ticket thrown away; `latest` reads the newest ticket without starting one; `holds(nil)` is false (a holder like `resolving: Newest.Ticket?`); a ticket from another counter never counts. `next()` cancels no work: the older ask runs to its end and only its answer is dropped; a caller that wants the work stopped cancels its own Task. A `Newest` is a value: keep it in a MainActor-isolated holder or inside an actor.
- `NewestByKey` does the same per key (Store's loads, per-song caches): `next(key)`, `holds(ticket)`, `latest(key)`, `forget(key)` when a key is thrown away.
- `Newest` answers "is this still the newest ask". "Does this answer still fit what is shown" is the job's own question (`SongCover.isCurrent`, the Store's versioned keys), not this one.

## Downloads: the answers
- One answer per song: `TrackDownloadStatus` (Core/Downloads) through `AlbumDownloads` (`Backend/Downloads/Downloads.swift`): `status`, `statuses`, `isSaved`, `savedFile(for:)`, `phase`, `fraction`, `failure`, `cancel`.
- Starting: `download(_ items:, label:)` (a batch: the label feeds the status line and the saved resume list), `downloadSong(_ item:, into: .library | .favorites, streamURL:)` (one song), `file(for:)` (download one song and hand back its file), `resumeAtLaunch()`. Every start outside the door is user-asked; automatic starts live inside (AutoLibraryDownloader). Loose end, not a rule: a single song differs from a batch of one (no resume entry, no status line, lost when the app closes). A song with a running job is not started again (`DownloadPlan.toStart`); a saved song comes back as a finished job with no new download. One stop: `cancel(_ items:)`; a saved song's finished job is not touched.
- The downloader's own files (never a recorded match): `ownFile(id:)`, `ownFiles()`, `hasOwnCopies`, `deleteOwnCopy(id:)`, `downloadedVideoIDs()`. Anything that deletes, archives or hides a song asks these, never `saved` or `savedFile`. Playback's match from the library: `matchFromLibrary(for:)`. Job log: `jobs`, `batchLine`, `waitingBatches()` (`DownloadBatchSnapshot`, Core).
- `removedFromLibrary(ids:)` and `addedToLibrary(ids:)` are called only from `LibraryState.apply`. Deleting an album's downloads (`removeOwnCopies(_:)`, `removeOwnCopies(ids:)`) moves the files in this door (Backend/Downloads/OwnCopies.swift: Archive, forget the index entries, opt out of Auto Download) and changes the rows through `LibraryState.apply(.downloadRemoved(restoring:))`; deleting a downloaded album (`deleteAlbum(_:files:)`) archives its files and removes its rows through `LibraryState.apply(.albumDeleted(songIDs:))`. Apply rescans the music folder itself, so no screen calls `MediaLibrary.refresh` after either.
- App closed mid-download: user batches resume whole at launch (waiting for the network), automatic batches are dropped and Auto Download plans again, a single-song download is lost. Out of space: the song is `.failed(reason)`; a batch tries it up to 3 times.
- Saved (on the phone) wins over everything: a running, failed or finished job of a saved song shows saved. A preview-only video is skipped and never counts for the album. A failed download is `.failed(reason)`: no ring, the album names the first reason. A finished job whose file is gone (deleted outside the app) is not saved. Any of a song's ids counts (catalog id or track id), and a recorded match (the same recording on another album) counts once playback recorded it.

