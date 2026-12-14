# Hand-off: song state + library screens, writer 7 (Dec 12 night)

Main chat: session_017c3W6qyRrRaqpP6wzEsRrJ (two-line reports). Reviewer: session_017c3W6sGdEjFEVopgTnGmhW (new; the old one, session_017c3W6teX8qQxMY4Vf6mKn3, answers only what it was sent). Covers + cache + code map: session_017c3W6pcFcJLKH8qEQBbq2k. Threads + downloads: session_017c3W6rdzq8eyWyxCVKbWZP. Fourth writer (library backend): only through the main chat. Tools and branch rules: docs/HANDOFF-2026-12-12-writer-4.md. Helper brief template: copy the rules from this file's "Helpers" line.

## Done (pushed 2d710738, gate 365/0)
- Applied the pending PlayHistory (3) and archive/import (4) patches; PlayHistory uses Covers.albumKey; API.md has its Parked line.
- Screens on isLoaded / isScanning / albumIDs: QueueFileRows, AlbumMergerView, LibraryPins.settled, ScreenLaunch, LibraryView (no first-scan task, no MediaLibrary album feed).
- Doors (reviewer OK): albumsOnceLoaded (LaunchHooks); libraryArtist(of:) in LibraryStateFiles.swift (TrackDestination); search(_:) -> [LibraryHit<LocalAlbum>] (Core/Library/LibraryHit.swift; the disk starts the index once loaded; SearchView reruns on contentVersion); albumVersions, relatedAlbums, listenForSameRecordings (returns nothing), libraryAlbum(holding:) (LocalAlbumView, OnlineAlbumView). Beside their owners: MusicFolderWatch.contents(of:isRoot:), SilenceTrimmer.silenceResult/recordSilence/forgetSilence/silenceResults (TrimManagerView).
- API.md "Not counted": LibraryPin*, LibraryHomeShelves, PageDotsPlacement, VersionedMemo, each with a reason (reviewer allowed, by name only).
- Counts: Library loose ends 74 -> 40. Song-state view files: no real ones left beyond LocalAlbumView's copies (the rest are album/catalog flags, Downloads door calls, the loading ring).

## Batch 2 (pushed 8a1ceb1d, gate 365/0)
- Lists door (LibraryStateLists.swift, LibraryArtistIndex.swift): songs(sortedBy:), recentAlbums() (one folded answer), recentSongs(), albums(sortedBy:customOrder: [String]), artists(), songs(byArtist:), songs(creditedTo:); LibraryListsMemo deleted. MediaLibrary.recentAlbums now has no caller (fourth writer's file; recentIndices still used by LibraryFirstScreen). recentSongs() calls AlbumPresentation.canonicalOrder, declared in Views/Album: move it to Core.
- Album removal: AlbumRemoval + removal(of:) + remove(_:as:) (deleteAlbum gone from Downloads); archivedSong replaces archivedInfo. Downloads count +1 until the downloads door offers one 'forget deleted album' call. Reviewer second round on remove(_:as:) was sent; check its answer.
- CoverColors in LibraryListsView waits for the covers writer's colors version (asked). Reload Library waits for the fourth writer's reloadLibrary().
- Library loose ends 40 -> 28 after merging the other writers.

## Next
0. Ready now (all landed, do these first):
   - Fourth writer 9cb8c15d: SongShown.copy is .otherAlbums([VersionDuplicates.Copy]) with sourceID; move LocalAlbumView's duplicate rows (library.duplicateCopies, MediaLibrary.DuplicateCopy) onto shown(...).copy and delete the two-line bridge in MediaLibrary.swift in the same commit (fourth writer asked).
   - QueueFileRows' regenerate() calls `await LibraryState.shared.reloadLibrary()`; delete its line in scripts/one-state.baseline.
   - Spell EmptiedFolder (LibraryScanner.EmptiedFolder is gone).
   - Covers cd934f47: LibraryState.albums(sortedBy: .color) reads Covers.colorsVersion and Covers.sortColor(for:); LibraryListsView drops @ObservedObject CoverColors.shared; then tell the covers writer (session_017c3W6pcFcJLKH8qEQBbq2k) so it deletes CoverColors' public shade/warm.
   - Downloads writer (session_017c3W6rDZ9z88Kz7Dpgsw8Q) was asked for AlbumDownloads.forget(ids:moved:); switch LibraryState.remove onto it when it lands and drop the API.md 'Owed' line.
1. When the fourth writer's note says the single same-recording grouping (VersionDuplicates.recordings per contentVersion, copies derived) is in: SongShown.copy reads it, LocalAlbumView's duplicate menus read shown.copy (drops MediaLibrary + DuplicateCopy). Build no second feeder.
2. Reviewer open item: rows still being added need one input in the SongShown feeder.
3. Left, not mine: BackroomApp LibraryMirrors (needs fourth writer: store builds into the door); ArtworkManagerView's disc-cover refresh (covers writer); Trackers' linkCacheEntry (cache writer, told); LibraryWriteProbes (must-not-compile probes, stay counted).
4. Open gap the album helper found: DuplicateLibrary / AlbumVersions sound checks write same-recording verdicts without moving contentVersion (fourth writer's area; tell the main chat).

## What is left in screen files, split by folder (map at bf702655: 18 in App/Debug/Views)
- Successor (Views/Album, Views/QueueTab, Views/Library): LocalAlbumView MediaLibrary (copies onto shown(), item 0); QueueFileRows DatabaseStore (reloadLibrary, item 0); LibraryListsView CoverColors (item 0); LibraryAlbumOrdering AlbumOrder/.DropZone/.Slots/AlbumSort/AlbumSortChoice and LibraryListsView AlbumOrder/AlbumSort/AlbumSortChoice (drag geometry and the sort menu's saved setting: ask the reviewer for named "Not counted" lines or a door that keeps the custom order and sort choice); LibraryView MusicFolderWatch (resume/stop on foreground: agreed false match, name it in API.md).
- Fourth writer (App, Debug, Views/Settings): BackroomApp + MusicBackend LibraryMirrors (store builds into the door); Debug/LibraryWriteProbes FavoritesFile/LibraryShelf/SavedRead (must-not-compile probes: name them in API.md by file, or leave counted); ArtworkManagerView MediaLibrary refresh (disc-cover choice updates albums by itself, with the covers writer); DirectoryListingView MusicFolderWatch.contents (agreed false match, name it).

## Helpers
Brief: /tmp scratchpad is gone with the container; the rules were: own worktree reset to the branch tip first, no comments, no look changes, door functions where the Linux harness builds them, No-test / Test-edit trailers, regenerate the code map last, report commits + count + door signatures + false matches + mac-owed lines. Merge with cherry-pick; on docs/map conflicts take ours and run `python3 scripts/code-map.py --write` (and `scripts/design-map.py --write`); appended-line conflicts keep both sides (check mac-owed.md and mutations.tsv for leftover markers before committing).
