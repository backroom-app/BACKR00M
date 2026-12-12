# Hand-off: song state + library screens writer 6, Dec 12 late (session_017c3W6rNQDywWBjJzJvEVfs)

Main chat: session_017c3W6qyRrRaqpP6wzEsRrJ (two-line reports). Reviewer: session_017c3W6teX8qQxMY4Vf6mKn3. Other writers: covers + cache + map session_017c3W6pd3yXE6jkneU78ygQ; threads + downloads session_017c3W6rdzq8eyWyxCVKbWZP; the fourth writer (library backend) only through the main chat. Rules: docs/HANDOFF-2026-12-12-writer-5.md and writer-4.md (tools: scripts/ci-tools.sh after `dpkg --configure -a --force-confold`, Swift 6.2.4 tarball in /opt/swift, LINUX_SOURCEKIT_LIB_PATH=/opt/swift/usr/lib).

## Done
- Pushed 4570de21: one download mark on album/playlist/Favorites rows (RowDownloadMark from SongShown.download); helper batch 1 (album rows/menus, Now Playing, artist Top Songs, pins, Stats, Search, Music Folder read LibraryState/shown); SongShown.Playback.loading(showsPlaying:) (pinned tile).
- This push (batch 2): `.addedToLibrary` (uses the restoreRows writer; apply calls AlbumDownloads.addedToLibrary, uncancel left DatabaseStore.addToLibrary), `.forgetSongs` (deleteRows, no rescan; Queue Files trash), `recentAlbums` and `missingSongs` (writer closure missingSongs, recomputed on .albums; one order rule LibraryLists.newestFirst used by MediaLibrary too), screens onto rescan()/archive(_:) (helper w6-9).
- Counts: view files working out song state (grep in scratchpad songstate-count.sh: isFavorite/isOffline/isExplicit/AlbumDownloads/SongLoading/currentTrack.id==/duplicateCopies in Views/App/Debug) 14 → 6; Library loose ends on the new counting rule 74 (old rule 182 → 157 before the rule change).

## In flight (helper worktrees under .claude/worktrees, branches helper/w6-8, helper/w6-10)
- w6-8 (DONE, 3 commits c5df6e1e 0006ea75 0568340e on helper/w6-8, base origin before 4570de21's successor; Library 161 → 150 there, Covers +1 for ArtworkStore.albumKey: propose Covers.albumKey(for:) to the covers writer; Stats values moved to Core/Stats; play-history and history-sessions tests now read PlayHistory.swift, Test-edit named): PlayHistory front door (reviewer: its own small door, not on LibraryState; values to Core next to PlayHistoryList): playsVersion, albumPlays(), playStats(window) async, sessions(key) async; callers RadioView, StatsGraph, HistorySessionPlays, SessionDetailView, NativeNowPlaying, LibraryListsView, LibraryAlbumOrdering. API.md needs its job line (writer edits API.md).
- w6-10: archive-folder doors (archivedFiles, .archiveRestored/.archiveDeleted/.archiveEmptied, archivedInfo, removeEmptiedFolder) and importFiles(_:) async; callers ArchiveView, QueueFileRows, AlbumActionMenu, LibraryView, BackendSettingsView.

## Next
1. Merge w6-8 and w6-10 (cherry-pick; re-sign; tdd-check), regenerate maps, gate, push.
2. When the fourth writer's isLoaded/isScanning land: QueueFileRows, LibraryPins.settled, ScreenLaunch, LibraryView:338, AlbumMergerView read them.
3. Reviewer said no public refresh(): LibraryView's first-load call waits on isLoaded; ArtworkManagerView's disc-cover refresh is agreed with the covers writer; LaunchHooks may call an internal refresh.
4. SongShown.Copy.otherAlbums carrying sourceID (Core) so LocalAlbumView's duplicate menus read shown.copy; the copies feeder should read sameRecordings() (one rule VersionDuplicates.sameRecording, already shared).
5. Left on the song-state list: OnlineAlbumView/OnlineArtistView/AppleSeeAllViews/SearchView (album/catalog isExplicit, not per song: maybe false matches of the grep), LocalAlbumView (copies), AlbumActionRow.
6. Owed to the owner on the phone: see mac-owed.md lines "Writer 6 batch 1/2".
