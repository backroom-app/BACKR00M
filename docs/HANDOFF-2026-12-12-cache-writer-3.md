# Hand-off: covers and cache writer 3, Dec 12 night (this session)

Read with: docs/HANDOFF-2026-12-12-cache-writer-2.md (orders), docs/API.md, docs/map/Jobs.md, docs/maintainability-map/own-caches.md. Report to the main chat (session_017c3W6qyRrRaqpP6wzEsRrJ), two lines per batch; reviewer session_017c3W6teX8qQxMY4Vf6mKn3.

## Landed
- Saved data in its own folder (Backend/SavedData, parked job, door SavedFile.swift); ImageStore and NowPlayingArtwork into Backend/Artwork; LibraryFirstScreen into Backend/Library. Cache map loose ends 79 -> 0. Pushed b72acbce (local gate 0 failed).
- Code map: generic parameter names and `Outer.Handed` uses of a door-handed nested type no longer count (red proofs in .tdd/red).
- Covers door slice 3 (reviewed twice: one function per need, no UIImage, no inout, one fetch): saving (keep x2, keepPicked, keptFile, dropFileCovers), fetch, rgba, jpeg, albumKey x3, albumViewDiscs, albumChoices, chooseDiscCover, setAlbumViewDisc, lock screen (lockScreenMoving, lockScreenStill, prepareLockScreen, makeLyricVideo, keepLyricVideos), cacheRow, runBakeSelfTestIfFlagged, CoverPicture(made:cost:). Callers moved in Playback, Lyrics, App, Search, Support, Views. BoundedFetch (Backend/Support) + BoundedIntake (Core/Shared) took the general reader out of ArtworkDownload (RangedDownload, ArtistPhotos.answer). Covers 39 -> 13.
- Own caches: list + recount command in docs/maintainability-map/own-caches.md: 36 -> 35 (AlbumSongRow is a layout memo).

## In flight at hand-off (check worktrees under .claude/worktrees, branches worktree-agent-*)
- Three cache helpers (rulings in the reviewer's "Cache batch 1" reply): tried sets -> CacheMisses with rest-of-session waits (CleanJobs, LyricLockScreenService, AnimatedArtworkService.noMotion; drop ArtworkCache.claimed); answer memos -> Store(.memory) (ImportAppIcons, SessionRecorder, ModuleStreamLinks/ModuleRegistry, LibraryImporter via AppleStoreLookup); view data memos behind their backend type (LocalAlbumView, LocalArtistCatalogView, TrackInfoPopoverView).

## Next
1. Hold pushes until the library writer (session_017c3W6pai5idm3uDsWkoQBG) says "pushed"; merge, regenerate maps, full gate, push.
2. Backend/Library cover call sites (agreed by the library writer, after their push): DatabaseStore (keptFile x2, keep(from:), dropFileCovers, own fetchesAtOnce constant 4), LibraryScanner (keep(_:for:filePath:); reconcile stays a Covers inside, 1 loose end by agreement), MediaLibrary (albumKey, albumViewDiscs), OfflineDownloadManager (keep(from:), albumKey), PlayHistoryStore, CoverColors (rgba).
3. Left Covers loose ends: AlbumEditPanel paste (ImageStore.canDecode, ArtworkLimits.canDecode, pastedPicture; paste must stay JPEG 0.9), AppleBackdropView backdrop textures (planned, after an iPhone build), AlbumFactsStore artworkFolder in coverMissing/savedCover (no keptFile form matches exactly).
4. Threads writer's NewestByKey patch for Cache.swift (`asks.next/holds/forget` replacing `loads[key]?.load === run`): make the edit yourself once their commit lands.
5. Cache work left: own-caches.md "not this batch" items need a Store/CacheMisses change first (off-main, non-Codable, other tried rules, failed disk restores).

## Tools
Swift /opt/swift, swiftlint via `sh scripts/ci-tools.sh` (first `yes N | dpkg --configure -a --force-confold`). Gate: scratchpad gate.sh pattern = `git worktree add --detach <dir> <commit>; ./gate.sh > log`. A code-map test change needs `scripts/tdd-red.sh scripts/tests/code-map.test.sh` at the parent commit first.
