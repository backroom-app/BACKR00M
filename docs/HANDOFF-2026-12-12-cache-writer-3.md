# Hand-off: covers and cache writer 3, Dec 12 night (this session)

Read with: docs/HANDOFF-2026-12-12-cache-writer-2.md (orders), docs/API.md, docs/map/Jobs.md, docs/maintainability-map/own-caches.md. Report to the main chat (session_017c3W6qyRrRaqpP6wzEsRrJ), two lines per batch; reviewer session_017c3W6teX8qQxMY4Vf6mKn3.

## Landed
- Saved data in its own folder (Backend/SavedData, parked job, door SavedFile.swift); ImageStore and NowPlayingArtwork into Backend/Artwork; LibraryFirstScreen into Backend/Library. Cache map loose ends 79 -> 0. Pushed b72acbce (local gate 0 failed).
- Code map: generic parameter names and `Outer.Handed` uses of a door-handed nested type no longer count (red proofs in .tdd/red).
- Covers door slice 3 (reviewed twice: one function per need, no UIImage, no inout, one fetch): saving (keep x2, keepPicked, keptFile, dropFileCovers), fetch, rgba, jpeg, albumKey x3, albumViewDiscs, albumChoices, chooseDiscCover, setAlbumViewDisc, lock screen (lockScreenMoving, lockScreenStill, prepareLockScreen, makeLyricVideo, keepLyricVideos), cacheRow, runBakeSelfTestIfFlagged, CoverPicture(made:cost:). Callers moved in Playback, Lyrics, App, Search, Support, Views. BoundedFetch (Backend/Support) + BoundedIntake (Core/Shared) took the general reader out of ArtworkDownload (RangedDownload, ArtistPhotos.answer). Covers 39 -> 13.
- Own caches: list + recount command in docs/maintainability-map/own-caches.md: 36 -> 35 (AlbumSongRow is a layout memo).

## State at hand-off
- Pushed: b72acbce, fbec208b (Gate and Mutations: one concurrency group per commit). Local head 11de14b0: a2dbfc2f (gated as run "i", scratchpad gate-i.log; pushed if it ended 0 failed) plus c1a3c189 (Store late-answer check through NewestByKey; asks.forget on put/invalidate, a fresh NewestByKey on invalidateAll) and its map commit: gate and push those two first.
- Counts: Covers 39 -> 7; own caches 36 -> 26 (own-caches.md command); code map now also skips `## Not counted` lines in docs/API.md (Library 182 -> 96 by rule, not work; OfflineDownloadManager counts under Downloads).
- Mutations was red on PictureAddressTests (pixels(_:for:) max survived): the new test pixelsNeverPassTheAddressSize kills it; check the Mutations run of the push that carries it.
- GitHub IPA on b72acbce red on others' code (LibraryScanner:274 ScanDiff Int?, dead-link test needs Work.swift); read IPA and Release build for every push and put them in report line 2.
- Writers now: song state + library session_017c3W6rNQDywWBjJzJvEVfs; threads + downloads session_017c3W6rdzq8eyWyxCVKbWZP.
- Report line 1 must name: logo and flat-photo fetch retried on failure only, cover writes off the main thread (DatabaseStore, OfflineDownloadManager), artist logo decoded at 1400 px, one diary line gone, prefetch no longer skips addresses another prefetch claimed, album version extras retry a failed sound check when the page reappears.

## Next
1. Covers loose ends left (7): LibraryScanner reconcile step (agreed to stay), CoverColors (decodes at 48, draws 24: rgba would change colors; give rgba a decode-size argument or leave), AlbumEditPanel paste (ImageStore.canDecode, ArtworkLimits.canDecode, pastedPicture; paste must stay JPEG 0.9), AppleBackdropView textures (after an iPhone build), AlbumFactsStore artworkFolder (coverMissing/savedCover). ArtworkLimits.coverFetchesAtOnce is now unused (DatabaseStore keeps its own 4): remove it and move its Core range test (mutation row) onto DatabaseStore's value or drop both with a Test-edit.
2. Done: Cache.swift uses NewestByKey (c1a3c189).
3. Own caches left (26): the "not this batch" items need a Store/CacheMisses change first (off-main, non-Codable, other tried rules, failed disk restores); ModuleStreamLinks (Core, retire by value) and LibraryImporter.byStoreID (AppleStoreLookup answers differ) stay until decided.
4. When ArtworkCache/ImageStore have no caller outside Backend/Artwork, tighten access; delete one-store.sh only when the last own cache is gone.

## Tools
Swift /opt/swift, swiftlint via `sh scripts/ci-tools.sh` (first `yes N | dpkg --configure -a --force-confold`). Gate: scratchpad gate.sh pattern = `git worktree add --detach <dir> <commit>; ./gate.sh > log`. A code-map test change needs `scripts/tdd-red.sh scripts/tests/code-map.test.sh` at the parent commit first.
