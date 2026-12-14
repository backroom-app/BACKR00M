# Session A: "song state and library screens (3)" (writer 7)

Session: session_017c3W6sPzywV95nXNbH79xD. Repo backroom-app/BACKR00M, branch claude/back-room-history-versioning-2phpu7.
Reconstructed from list_events (assistant + result events, 24 pages, oldest page reached). Helper sessions (Helper F, Helper G, Helper A/B/D/E) were run by this session as worktree subagents; their commits were cherry-picked into the integration worktree /home/user/w7int.

## State at the end of the transcript (read this first)

- Batch 1 was pushed as 2d710738 (local gate 365 steps, 0 failed; earlier GitHub runs on 3faeef9b: Gate and Mutations green, IPA and Release cancelled by newer pushes).
- Batch 2 (album removal, archived songs, list doors, search door, album pages, hand-off file) was NOT pushed. The last full gate (gate4.log) was started in the background; its result is not in the transcript. The transcript ends with the session hitting its weekly usage limit: "You've hit your weekly limit · resets Dec 15, 3pm (UTC)". Treat batch 2 as unverified: the commits below were rebased and cherry-picked by the writer, but the final gate on batch 2 is not recorded.
- Library loose-end count (code-map line 5 of docs/map/Jobs.md): 74 at start of writer 7 -> 40 after batch 1 -> 32 after batch 2 (writer's own final figure). Intermediate figures reported by helpers: lists helper 40 -> 35 (then 36/37 on rework); removal helper 40 -> 37 (then 36, then 35 with the rework); album-pages helper 63 -> 60 (search) and 70 -> 67 (album doors).

## Ordering of work (what was cherry-picked into /home/user/w7int)

Integration worktree /home/user/w7int (branch w7-int) was reset to the branch tip and the helpers' commits were cherry-picked in this order:

1. List doors (Helper F, the "list sorting" helper): 62f228d8, 46210b19, 4feadea5, 9c38fb8e (rework), d77f3f67 (code map).
2. Album removal (Helper G, the "small loose ends" helper): e914ef16 (door and callers), 2502ba86 (delete old Downloads functions, API.md), 1fa5525f (code map). Rebased onto b5b8f783 (the downloads writer's push).
3. Search door, album-pages door, LibraryView change, test updates: commits 1a10d6d6, 5483072d, fa780c9b, a59eb234 (search helper); then album-page commits 2b6aa425, c2c1a873, 10a07aca, a0832e25 (helper with Core SongShown.otherCopies and album-doors) and e045592e, 80f51642, 9cd1ac9b, 670439ab (album-door rework); then the LibraryView/first-scan commit and test-update commits.
4. Mac-owed and hand-off commits (see unit B8).

## Change units (commit-sized, in the order a redo should apply them)

### Unit 1. Batch 1 (already pushed as 2d710738, for context only)
- Applied the pending PlayHistory (3) and archive/import (4) patches. PlayHistory uses Covers.albumKey. API.md gets a "Parked" line. pending/play-history and pending/archive-import removed (git rm).
- Screens moved off isLoaded/isScanning/albumIDs internals: QueueFileRows, AlbumMergerView, LibraryPins.settled, ScreenLaunch, LibraryView (no first-scan task, no MediaLibrary album feed).
- Doors (reviewer OK): albumsOnceLoaded (LaunchHooks); libraryArtist(of:) in LibraryStateFiles.swift; search(_:) returning [LibraryHit<LocalAlbum>]; albumVersions, relatedAlbums, listenForSameRecordings, libraryAlbum(holding:).
- Beside their owners (not the door): MusicFolderWatch.contents(of:isRoot:), SilenceTrimmer.silenceResult/recordSilence/forgetSilence/silenceResults.
- API.md "Not counted" section (reviewer allowed, by name only): LibraryPin*, LibraryHomeShelves, PageDotsPlacement, VersionedMemo, each with a reason.

### Unit 2. Lists door (Helper F). Files: Backroom/Backend/State/LibraryState.swift, new Backroom/Backend/State/LibraryStateLists.swift, new Backroom/Backend/State/LibraryArtistIndex.swift, Backroom/Views/Library/LibraryListsView.swift, LibraryAlbumOrdering.swift, LibraryHome.swift, LibraryPins.swift, Views/Artist/ArtistPhotoView.swift, Views/Artist/LocalArtistSections.swift, Views/Album/OnlineAlbumView.swift, scripts/tests/library-apply/main.swift, scripts/tests/artist-index.test.sh.
- Before: each Library screen sorted albums, songs and artists itself; LibraryListsMemo (a @MainActor class in LibraryListsView.swift) held the memoized lookups; LibraryLists, AlbumOrder and CoverColors were used directly by views.
- After (final doors, from the helper's final report):
  - LibraryState.swift: `func songs(sortedBy sort: LibrarySongSort) -> [MediaItem]` (memoized per contentVersion with VersionedMemo).
  - LibraryStateLists.swift (needs PlayHistory, CoverColors, ArtistCredits, so not in the Linux harness file):
    - `func recentAlbums() -> [LocalAlbum]` (folded, newest first; replaces the unfolded LibraryState var `recentAlbums` and recentlyAddedAlbums()).
    - `func recentSongs() -> [MediaItem]` (recentAlbums() flatMapped through AlbumPresentation.canonicalOrder).
    - `func albums(sortedBy choice: AlbumSortChoice, customOrder: [String]) -> [LocalAlbum]` (customOrder is album ids; calls CoverColors.shared.warm itself, once per content version).
    - `func artists() -> [LibraryArtistRow]`.
    - `func songs(byArtist name: String) -> [MediaItem]`.
    - `func songs(creditedTo artist: String) -> [(song: MediaItem, album: LocalAlbum)]`.
  - LibraryArtistIndex.swift: LibraryArtistLookup and ArtistSongIndex moved unchanged out of LocalArtistSections.swift (they are used only inside the door now).
  - LibraryListsMemo deleted. LibraryHome, LibraryPins, ArtistPhotoView, OnlineAlbumView and LocalArtistSections call the door directly. LocalArtistSections.build now takes `found: [(song: MediaItem, album: LocalAlbum)]`.
  - AlbumOrder.decode / encode stay beside the screen's @FileStorage (a screen setting).
  - warmAlbumColors() is gone from the door in the final rework (reviewer ruling 4).
- Tests: library-apply/main.swift loses its expectation on the removed unfolded recentAlbums var (Test-edit trailer). Core test LibraryListsTests.recentAlbums still holds the newest-first rule. artist-index.test.sh reads ArtistSongIndex from LibraryArtistIndex.swift (Test-edit trailer).
- Helper F's remaining loose ends (its report): LibraryAlbumOrdering.swift (AlbumOrder, DropZone, Slots, AlbumSort, AlbumSortChoice) and LibraryListsView.swift (AlbumOrder, AlbumSort, AlbumSortChoice, CoverColors) are left as false matches or waiting on the covers writer. `recentSongs()` calls AlbumPresentation.canonicalOrder declared in Views/Album (a Foundation-only file) and the handoff asks to move it to Core.
- Commit messages (the final rework used this shape): "Library door answers recently added, artist songs and credits; LibraryListsMemo goes" with "No-test: same lists in the same order; only where they are worked out moved" and Test-edit lines for library-apply/main.swift and artist-index.test.sh.

### Unit 3. Album removal and archived songs (Helper G). Files: Backroom/Backend/State/LibraryState.swift, Backroom/Backend/State/LibraryStateFiles.swift, Backroom/Views/Album/AlbumActionMenu.swift, Backroom/Views/Album/LocalAlbumView.swift, Backroom/Views/Settings/ArchiveView.swift, Backroom/Views/QueueTab/QueueFileRows.swift (reverted in final), scripts/tests/library-apply/main.swift, scripts/tests/library-apply.test.sh, scripts/tests/lib/library-harness.sh, scripts/tests/library-apply/stubs.swift. Commit e914ef16 (final).

Final door (verbatim shape from the final report):
- LibraryState.swift: `struct AlbumRemoval: Sendable { let files: [MediaItem]; var archivesFiles: Bool { !files.isEmpty }; fileprivate init(files: [MediaItem]) }`.
- LibraryState.swift: `nonisolated static func removal(of album: LocalAlbum) -> AlbumRemoval`. The one rule: the album's song files that are on the phone (localFileURL exists on disk). Replaces LocalAlbumPageModel.existingFiles and the screens' LibraryScanner.albumHasLocalFiles.
- LibraryStateFiles.swift: `func remove(_ album: LocalAlbum, as shown: AlbumRemoval) -> Bool`. With no files: apply(.albumDeleted(songIDs:)), return true. With files: ids = album track ids plus OfflineDownloadManager.remoteIDs(forLocalPath:) for each moved file; archived = LibraryScanner.archiveAlbum(tracks: shown.files); EmptiedFolderPrompt.shared.offer(archived.emptiedFolders); guard !archived.moved.isEmpty else return false ("Nothing to delete"); OfflineDownloadManager.forgetDownload(remoteID:) for ids; forgetDownload(localPath:) for moved paths; takeRetiredStreamRows(matching: ids); apply(.albumDeleted(songIDs:)); return true.
- LibraryState.swift: `func archivedSong(_ file: ArchivedSong) async -> MediaItem?` replaces `archivedInfo(_:)` (deleted; ArchiveView was its only caller). It loads writer.files.archivedInfo(file.url) and, if the archived file's cover is missing, gives it the cover of the library album holding the same song (Covers.albumKey match first, then ArchiveTitle.isSameSong on the file stem).
- rebuildLibrary() was proposed, then DROPPED in the final rework (reviewer ruling 2 and the note "Reload Library waits for the library backend's own reload"). QueueFileRows is restored to the branch tip; its `DatabaseStore.regenerateDatabase()` line stays, so scripts/one-state.baseline keeps its QueueFileRows line.
- Callers after the change:
  - AlbumActionMenu.swift: `if LibraryState.removal(of: album).archivesFiles { ... }` and `guard LibraryState.shared.remove(album, as: LibraryState.removal(of: album)) else { nothingFound = true; return }`.
  - LocalAlbumView.swift: heldDeletable and deletable become AlbumRemoval; setDeletable takes AlbumRemoval; existingFiles removed; `resolvedDeletable() -> AlbumRemoval { page.deletable ?? LibraryState.removal(of: page.snapshot.currentAlbum) }`; deleteFromLibrary(_ deletable: AlbumRemoval) calls `LibraryState.shared.remove(currentAlbum, as: deletable)`; the precomputed page.deletable count is `page.deletable?.files.count ?? tracks.count`.
  - ArchiveView.swift: private archivedTrack(...) removed; `await state.archivedSong(file)`.
- Reviewer ruling on this unit (relayed by the writer): one door for album delete, LibraryState.remove(_:as:). AlbumDownloads.deleteAlbum(_:files:) leaves Backend/Downloads/Downloads.swift (its OwnCopies work moves into remove), in its own commit, with the downloads writer's agreement (see Unit 4).
- Tests (library-apply/main.swift, Test-edit trailer): archivedInfo check now reads archivedSong; new check that a missing cover takes the library album's cover; checks that removal(of:) moves only the album's on-phone files (`removal.files.map(\.id) == ["on"]`) and that an album with no file on the phone is only forgotten. stubs.swift gets `enum Covers { static func albumKey(for item: MediaItem) -> String? }` (lowercased album title plus album artist). library-harness.sh builds ArchiveTitle.swift next to LibraryArchive.swift.
- An earlier variant had `LibraryState.remove(_ album:)` with `.forgetsSaved`/`.archivesFiles` enum and `rebuildLibrary()`; it was reworked after the reviewer's rulings (1a: one door; 1b: door decides which files count; 1c: files gone between alert and tap still return false; 3: archivedInfo deleted).
- Commit trailers used: "No-test: the same decisions moved behind the door; the album page and menu are compiled only by the iOS build" and "Test-edit: scripts/tests/library-apply/main.swift: its archivedInfo check now reads archivedSong (archivedInfo is gone) ...".

### Unit 4. Downloads side of album delete (commit 2502ba86 in the final rework)
- Files: Backroom/Backend/Downloads/Downloads.swift (delete `static func deleteAlbum(_ album: LocalAlbum, files: [MediaItem]) -> Bool { OwnCopies.deleteAlbum(album, files: files) }`), Backroom/Backend/Downloads/OwnCopies.swift (delete `static func deleteAlbum`), docs/API.md.
- Message: "Album delete leaves Downloads: LibraryState.remove is the one way ... No-test: deletes the now unused path; its work moved unchanged into the door".
- docs/API.md Downloads line: the old wording "deleting a downloaded album (`deleteAlbum(_:files:)`) archives its files through `LibraryState.archive`" was replaced with "deleting a whole album from the library is the Library door's `LibraryState.remove(_:as:)` (which files count: `LibraryState.removal(of:)`), which archives its files through `LibraryState.archive`, forgets their download index entries and removes its rows through `LibraryState.apply(.albumDeleted(songIDs:))`".
- The downloads writer (session_017c3W6rDZ9z88Kz7Dpgsw8Q) agreed; its push b5b8f783 (OwnCopies on LibraryState.archive, .downloadRemoved gone) landed before the rework was rebased onto it. Count after: Downloads 24 -> 25 (remove calls OfflineDownloadManager directly until the downloads writer offers a door).
- OPEN DOOR REQUESTED OF THE DOWNLOADS WRITER (not in this session's code): `AlbumDownloads.forget(ids: [String], moved: [URL])`, doing exactly: remoteIDs(forLocalPath:), forgetDownload(remoteID:) / forgetDownload(localPath:) for the album's ids and moved paths, and takeRetiredStreamRows. Only remove(_:as:) calls it. API.md Downloads line lists it as owed. (The downloads writer's reply is in session_017c3W6rDZ9z88Kz7Dpgsw8Q; see file B.)

### Unit 5. Search through the door (search helper; 1a10d6d6, 5483072d, fa780c9b, a59eb234 in the integration tip)
- LibraryState.swift (last extension): `func search(_ text: String) -> [LibraryHit<LocalAlbum>]` calls a new LibraryFiles closure `search`, wired in LibraryDisk.swift to LocalSearchIndex.shared.ranked.
- Start of the index: LibraryFiles.disk is `startingSearch(LibraryFiles(...))`, which waits for files.loaded() and then starts LocalSearchIndex.shared. ContentView no longer calls prepareSearch(); the reviewer dropped prepareSearch() as a screen call.
- SearchView: no longer @ObservedObject LocalSearchIndex; it reruns library hits on LibraryState.contentVersion while the Library scope shows. (New behaviour: hits refresh after a scan or import; before, they reran only on typing or scope switch.)
- Core: Backroom/Core/Library/LibraryHit.swift: `enum LibraryHit<Album: Identifiable & Sendable>` with `.album` and `.song(MediaItem)`. LibrarySearch.Hit moved there unchanged; LocalSearchIndex keeps `typealias Hit = LibraryHit<LocalAlbum>`. Generic because LocalAlbum lives in MediaLibrary.swift, which the writer may not edit.
- Tests: library-harness.sh and library-search.test.sh build LibraryHit.swift (and TagFold.swift); library-apply stubs and main pass the new closure with one check that search hands the text over and returns the disk's hits; search-open-light.test.sh checks the start in LibraryDisk's startingSearch after `await files.loaded()`.
- Helper's false match: `VersionedMemo` in SearchGenres (Core memo type that CLAUDE.md names as the rule for these memos).

### Unit 6. Album pages on the door (album helper; commits e045592e, 80f51642, 9cd1ac9b, 670439ab in the rework; the earlier version used 2236456e, 3833235b, 479c5432, 8014aeef, 2ce80f67)
- Core: SongState/SongShown gets `otherCopies: [VersionDuplicates.Copy]` beside `copy` (ids for the "Also in" and archive menus). Final decision (reviewer ruling 4e, and the main chat's later decision): NO memoized copies feeder, NO transitivity test; the grouping rule stays VersionDuplicates.sameRecording + SameRecording.known. The copies feeder was not switched to sameRecordings().
- LibraryState.swift (last extension), door jobs:
  - `func albumVersions(of album: LocalAlbum) -> [LocalAlbum]` (through AlbumEditions.group, the same regular/deluxe rule Library and Search share; reads MediaLibrary.versions via a LibraryFiles closure).
  - `func relatedAlbums(of album: LocalAlbum) -> (sameArtist: [LocalAlbum], sameTitle: [LocalAlbum])`.
  - `func listenForSameRecordings(of songs: [MediaItem]) async` (final: returns nothing). When the sound check finds a same recording: `fields.contentVersion += 1` and `apply(.albumIndexChanged, reported: false)`. The screen's Bool-driven page.refresh() is gone. (An earlier version returned Bool.)
  - `func libraryAlbum(holding songs: [MediaItem]) -> (inLibrary: Bool, album: LocalAlbum?)`: a song is in the library if holds(key: SongKey.stable(id)) or it is saved as a download (LibraryFiles.savedID -> DatabaseStore.localID). Reads LibraryState's own albums, not a DatabaseStore read.
- LibraryFiles closures added (LibraryDisk.swift wires them): `versions`, `related`, `checkSounds`, `savedID` (and in the search variant `search`).
  - Wiring: `versions: { MediaLibrary.shared.versions(of: $0) }`, `related: { album in let index = MediaLibrary.shared.albumIndex; return (index.sameArtist(as: album), index.sameTitle(as: album)) }`, `checkSounds: { await MediaLibrary.shared.checkDuplicateSounds(of: $0) }`, `savedID: { AlbumDownloads.savedFile(for: $0).map(DatabaseStore.localID) }`.
- LocalAlbumView.swift: no MediaLibrary or MediaLibrary.DuplicateCopy use; rails read `state.relatedAlbums(of: found)`; the copy to archive is `LibraryState.shared.songs[sourceID]`; the duplicate-copy menus read `shown.copy` and `shown.otherCopies`. The sound check is `await LibraryState.shared.listenForSameRecordings(of: page.snapshot.tracks)`.
- OnlineAlbumView.swift: refreshInLibrary() becomes `let held = LibraryState.shared.libraryAlbum(holding: tracks); inLibrary = held.inLibrary; libraryAlbum = held.album; guard held.inLibrary else { return }; TouchLog.log...`. No DatabaseStore use.
- Tests: library-apply stubs and main gain 5 checks and closures: "songs the library holds open the album that holds them", "a song saved as a download opens the album holding the saved file", "an album with a song the library lacks is not in the library", "no songs are not in the library", "a sound check that finds nothing changes nothing", "a sound check that finds the same recording moves the content version and wakes the album pages". The sound-check stub counts calls (`var soundChecks = 0`).
- Mutation row 490 pins the Copy.otherAlbums line; the helper did not change that line. Suggested new mutation row (helper's suggestion, not applied): `otherCopies: state.copies[item.id] ?? []` -> `otherCopies: []` (SongShownTests).
- SongShownTests: 3 checks of the new otherCopies field (Test-edit trailer on Tests/BackroomCoreTests/SongShownTests.swift).

### Unit 7. LibraryView and the first scan (commit "The Library page stops starting the first scan and stops following MediaLibrary's albums")
- Backroom/Views/Library/LibraryView.swift: remove `.task { if !library.hasScannedOnce { await library.refresh() } }`, remove `private let library = MediaLibrary.shared`, remove `@StateObject private var albumsFeed = LibraryAlbumsFeed()` and the `LibraryAlbumsFeed` class (Combine feed that re-ran the body on every MediaLibrary album change). The body reads only LibraryState.albumIDs and isLoaded (observed).
- The fourth writer (library backend) must start the first scan itself once the full load is in; that was requested in session A's message and is a dependency (not present in this session's code).
- Test updates (Test-edit trailer): scripts/tests/library-load-off-main.test.sh (condition now `if LibraryState.shared.albumIDs.isEmpty, LibraryState.shared.isLoaded {`); scripts/tests/folder-watch-rescan.test.sh now refuses any scan the Library page starts itself: `grep -qE 'hasScannedOnce|\.refresh\(' $view && { echo "FAIL the Library page starts a scan of its own: the loader starts the first scan"; fail=1 }`.
- design map regenerated (scripts/design-map.py --write).

### Unit 8. Mac-owed and hand-off commits (the final hand-off)
- docs/maintainability-map/mac-owed.md gets lines such as: "Writer 7: LibraryView no longer starts the first scan ... Not compiled for iOS."; "Writer 7 helpers: LaunchHooks read LibraryState.albumsOnceLoaded ... -AMR-autoalbum and -AMR-openplayer still pick an album on a fresh launch"; "Search's library hits rerun on LibraryState.contentVersion, so they refresh after an import while the Library scope is open"; "LocalAlbumView and OnlineAlbumView compile on albumVersions / relatedAlbums / listenForSameRecordings / libraryAlbum(holding:)"; list-door line "LibraryStateLists.swift and LibraryArtistIndex.swift compile; ... the Albums Color sort still fills in as cover colors arrive."
- docs/HANDOFF-2026-12-12-writer-7-song-state.md: written in batch 1 (commit "Hand-off of the seventh writer"), then batch 2 replaced its "## In flight" section with "## Batch 2 (this push)" (see Verbatim snippets).

### Unit 9. Batch 1 (pushed) recap of the "Screens read loaded and scanning from LibraryState" commit
- Reload Library's row, the Album Merger's list and buttons, the pin list's settled check, the empty Library hint and the Debug screen launcher read isLoaded, isScanning and albumIDs from LibraryState (observed). The empty Library hint had read MediaLibrary through a plain let, so it did not wake when the first load ended.

## Harness fixes (test scripts touched)

- scripts/tests/lib/library-harness.sh: builds VersionedMemo.swift (list door, Test-edit); builds ArchiveTitle.swift after LibraryArchive.swift (album removal, Test-edit); builds LibraryHit.swift, LibrarySearch and TagFold (search, Test-edit).
- scripts/tests/library-apply.test.sh and scripts/tests/library-apply/stubs.swift and main.swift: new closures (search, versions, related, checkSounds, savedID); archivedSong checks; Covers stub.
- scripts/tests/play-history.test.sh: the Most Listened check reads the door's file (LibraryStateLists.swift) instead of LibraryAlbumOrdering.swift.
- scripts/tests/artist-index.test.sh: reads ArtistSongIndex from LibraryArtistIndex.swift.
- scripts/tests/search-open-light.test.sh: the index start lives in LibraryDisk's startingSearch.
- scripts/tests/library-load-off-main.test.sh and folder-watch-rescan.test.sh: LibraryView's new lines.
- scripts/one-state.baseline: the QueueFileRows `DatabaseStore.regenerateDatabase()` line remains (QueueFileRows restored to the tip). An earlier helper plan to drop it was tested and rejected (the one-state test then fails); the line stays.

## Reviewer rulings received (API reviewer session_017c3W6sGdEjFEVopgTnGmhW, as relayed in this transcript)

- Album removal: one door (LibraryState.remove); AlbumDownloads.deleteAlbum leaves Downloads.swift; callers LocalAlbumView (two deleteAlbum calls and a second removal(of:)) and AlbumActionMenu move onto remove; the door decides which files count (removal(of:)); files gone between alert and tap make remove return false.
- rebuildLibrary(): OK at first; then dropped (rework) since the library backend writer adds reloadLibrary(); QueueFileRows keeps its line.
- archivedSong: OK with changes: replaces public archivedInfo; delete archivedInfo; move callers and library-apply checks in the same batch.
- SilenceMarks: NO as proposed (mutable struct handed out and taken back). Instead SilenceTrimmer gets static silenceResult(for:), recordSilence(_:for:), forgetSilence(_:). folderContents: OK as backend but not on LibraryState; put it beside MusicFolderWatch.
- libraryArtist(of:): OK.
- list doors (round 1): OK WITH CHANGES: one "recently added" answer (folded recentAlbums(); delete LibraryState's unfolded var); delete LibraryListsMemo entirely; add recentSongs(), songs(byArtist:), songs(creditedTo:) and artist index; customOrder takes album ids; drop warmAlbumColors from the door (Covers warms colours inside albums(sortedBy: .color)); songs(sortedBy:) and artists() OK.
- search door: OK WITH CHANGES: keep search(_:); drop prepareSearch() (disk starts the index); keep the rerun on library change (LibraryState.contentVersion) rather than observing the index; LibraryHit must be a Core value.
- album pages: 4a albumVersions OK only through AlbumEditions.group; 4b relatedAlbums OK; 4c listenForSameRecordings returns nothing (contentVersion moves; page redraws); 4d libraryAlbum(holding:) OK, reading LibraryState's own songs and albums; 4e copies must be one answer; the main chat then decided: the library backend writer makes the transitive VersionDuplicates.recordings the only grouping (once per contentVersion), so no memoized feeder, no otherCopies-from-feeder change, no transitivity test.
- Door-review round (second review of the list and search doors): asked to answer OK / OK WITH CHANGES / NO per door item; answers not all visible in this transcript.
- Other reviewer-side items: LibraryPin / LibraryPinList / LibraryHomeShelves / PageDotsPlacement / VersionedMemo are false matches for the Library count and belong in API.md "Not counted" with reasons (the writer was not allowed to edit API.md in that round; it did so in batch 1). LibraryWriteProbes stay counted (must-not-compile probes). DatabaseStore.linkCacheEntry / saveLinkCacheEntry (Views/Trackers ArtistCatalogView, TrackerSongs) moved to the covers + cache writer's list. MusicFolderWatch.resume/stop in LibraryView and MusicFolderWatch.contents in DirectoryListingView were agreed false matches.

## Verbatim snippets

Commit trailer shape used throughout:
```
No-test: <why>
Test-edit: <files>: <reason>
Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
```

Album removal door (final signature list, reviewer-facing):
```
struct AlbumRemoval: Sendable {
    let files: [MediaItem]
    var archivesFiles: Bool { !files.isEmpty }
    fileprivate init(files: [MediaItem]) { self.files = files }
}
nonisolated static func removal(of album: LocalAlbum) -> AlbumRemoval   // LibraryState.swift
func remove(_ album: LocalAlbum, as shown: AlbumRemoval) -> Bool        // LibraryStateFiles.swift
func archivedSong(_ file: ArchivedSong) async -> MediaItem?              // LibraryState.swift
```

List door signatures (final):
```
func songs(sortedBy sort: LibrarySongSort) -> [MediaItem]
func recentAlbums() -> [LocalAlbum]
func recentSongs() -> [MediaItem]
func albums(sortedBy choice: AlbumSortChoice, customOrder: [String]) -> [LocalAlbum]
func artists() -> [LibraryArtistRow]
func songs(byArtist name: String) -> [MediaItem]
func songs(creditedTo artist: String) -> [(song: MediaItem, album: LocalAlbum)]
```

Album-page door signatures (final):
```
func albumVersions(of album: LocalAlbum) -> [LocalAlbum]
func relatedAlbums(of album: LocalAlbum) -> (sameArtist: [LocalAlbum], sameTitle: [LocalAlbum])
func listenForSameRecordings(of songs: [MediaItem]) async
func libraryAlbum(holding songs: [MediaItem]) -> (inLibrary: Bool, album: LocalAlbum?)
func search(_ text: String) -> [LibraryHit<LocalAlbum>]
```

Hand-off file, first version (written in batch 1 as docs/HANDOFF-2026-12-12-writer-7-song-state.md; the batch 2 edit below replaced its "## In flight" section):
```
# Hand-off: song state + library screens, writer 7 (Dec 12 night)

Main chat: session_017c3W6qyRrRaqpP6wzEsRrJ (two-line reports). Reviewer: session_017c3W6sGdEjFEVopgTnGmhW (new; the old one, session_017c3W6teX8qQxMY4Vf6mKn3, answers only what it was sent). Covers + cache + code map: session_017c3W6pcFcJLKH8qEQBbq2k. Threads + downloads: session_017c3W6rdzq8eyWyxCVKbWZP. Fourth writer (library backend): only through the main chat. Tools and branch rules: docs/HANDOFF-2026-12-12-writer-4.md. Helper brief template: copy the rules from this file's "Helpers" line.

## Done (pushed 2d710738, gate 365/0)
- Applied the pending PlayHistory (3) and archive/import (4) patches; PlayHistory uses Covers.albumKey; API.md has its Parked line.
- Screens on isLoaded / isScanning / albumIDs: QueueFileRows, AlbumMergerView, LibraryPins.settled, ScreenLaunch, LibraryView (no first-scan task, no MediaLibrary album feed).
- Doors (reviewer OK): albumsOnceLoaded (LaunchHooks); libraryArtist(of:) in LibraryStateFiles.swift (TrackDestination); search(_:) -> [LibraryHit<LocalAlbum>] (Core/Library/LibraryHit.swift; the disk starts the index once loaded; SearchView reruns on contentVersion); albumVersions, relatedAlbums, listenForSameRecordings (returns nothing), libraryAlbum(holding:) (LocalAlbumView, OnlineAlbumView). Beside their owners: MusicFolderWatch.contents(of:isRoot:), SilenceTrimmer.silenceResult/recordSilence/forgetSilence/silenceResults (TrimManagerView).
- API.md "Not counted": LibraryPin*, LibraryHomeShelves, PageDotsPlacement, VersionedMemo, each with a reason (reviewer allowed, by name only).
- Counts: Library loose ends 74 -> 40. Song-state view files: no real ones left beyond LocalAlbumView's copies.

## Helpers
Brief: /tmp scratchpad is gone with the container; the rules were: own worktree reset to the branch tip first, no comments, no look changes, door functions where the Linux harness builds them, No-test / Test-edit trailers, regenerate the code map last, report commits + count + door signatures + false matches + mac-owed lines. Merge with cherry-pick; on docs/map conflicts take ours and run `python3 scripts/code-map.py --write` (and `scripts/design-map.py --write`); appended-line conflicts keep both sides.
```

Hand-off "## Batch 2 (this push)" block (inserted in place of "## In flight"):
```
## Batch 2 (this push)
- Lists door (LibraryStateLists.swift, LibraryArtistIndex.swift): songs(sortedBy:), recentAlbums() (one folded answer), recentSongs(), albums(sortedBy:customOrder: [String]), artists(), songs(byArtist:), songs(creditedTo:); LibraryListsMemo deleted. MediaLibrary.recentAlbums now has no caller (fourth writer's file; recentIndices still used by LibraryFirstScreen). recentSongs() calls AlbumPresentation.canonicalOrder, declared in Views/Album: move it to Core.
- Album removal: AlbumRemoval + removal(of:) + remove(_:as:) (deleteAlbum gone from Downloads); archivedSong replaces archivedInfo. Downloads count +1 until the downloads door offers one 'forget deleted album' call. Reviewer second round on remove(_:as:) was sent; check its answer.
- CoverColors in LibraryListsView waits for the covers writer's colors version (asked). Reload Library waits for the fourth writer's reloadLibrary().
- Library loose ends 40 -> 32.
```

Commit message for the album-delete unit (2502ba86 shape):
```
Album delete leaves Downloads: LibraryState.remove is the one way

AlbumDownloads.deleteAlbum(_:files:) and OwnCopies.deleteAlbum go; their
work (archive, forget the download index for the album's ids and moved
paths, drop retired stream rows, apply .albumDeleted) is LibraryState.remove.

No-test: deletes the now unused path; its work moved unchanged into the door
```

Message from A to the downloads writer (the door owed to it):
```
Writer 7 (library screens) to the threads + downloads writer, one ask from the reviewer: album delete now has one door, LibraryState.remove(_:as:) ... Please add one Downloads door call, e.g. `AlbumDownloads.forget(ids: [String], moved: [URL])`, doing exactly that, called only from LibraryState.remove; ... It is listed in docs/API.md under Downloads as owed.
```

## Not recovered in this transcript
- The gate result for batch 2 (gate4.log): not in the transcript.
- The reviewer's own replies (the text of the rulings as the reviewer wrote them): this file records them as the writers relayed them. The reviewer transcript itself is separate.
- Exact final commit ids on w7-int after the last cherry-pick: the transcript shows 1fa5525f, 2502ba86, e914ef16 and the list commits 62f228d8, 46210b19, 4feadea5, 9c38fb8e, d77f3f67; the later album-page and search commit ids are in the transcript but were superseded by reworks.
