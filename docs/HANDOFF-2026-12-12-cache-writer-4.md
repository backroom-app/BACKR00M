# Hand-off: covers and cache writer 4, Dec 12 night (session_017c3W6pd3yXE6jkneU78ygQ)

Read with: docs/HANDOFF-2026-12-12-cache-writer-3.md (tools, gate pattern), docs/maintainability-map/own-caches.md (list, recount command, agreed not-caches), docs/STORE.md, docs/API.md (Cache line). Report to the main chat (session_017c3W6qyRrRaqpP6wzEsRrJ), two lines per batch; reviewer session_017c3W6teX8qQxMY4Vf6mKn3.

## Landed (pushed 1bfd06cb)
- Cache door (reviewed): LRUCache in Core (eviction .leastRecent/.oldestAdded/.everything, costLimit); Shelf in Cache.swift (memory only, any thread, any value; update(key){} for read-and-write in one lock); CacheMisses gains .flat(wait, after:, startsOver:, limit:), .untilForgotten, forgetAll, count; Store.restoring remembers .notSaved (NewestByKey guard). Tests: LRUCacheTests, CacheMissesTests, 8 mutation rows.
- Moved: StreamAssetLoader lengths, AudioEnvelope (512), AnimatedCover last frames, BackdropEngine maps, ContentView bar art, LyricVideoStore skips, AnimatedArtworkService refusals, SearchService bench, PlaybackCoordinator skip list, AlbumQuality, CoverColors. Own caches 26 -> 16 (8 real).
- Covers loose ends 7 -> 3: Covers.rgba(file:), Covers.pastedCover, Covers.savedCover(named:); coverFetchesAtOnce removed.
- Fixes for IPA on 8e992d96: WorkActivity no longer names Covers (ImageStore adds its row); NamedScreen imports CoreGraphics; AlbumFactsTests, ArtworkCacheTests (deleted).

## In flight at hand-off (helpers in .claude/worktrees, base 1bfd06cb)
- ImageStore memory onto LRUCache (reviewer OK; late answers via NewestByKey if it drops any). ImageStore then counts as the Covers door's own picture cache: take it off the own-caches list in the same batch.
- ArtistLogo PNGs into ImageStore's disk cache through Covers, session CacheMisses for failures (reviewer OK; visible difference: logos can be evicted and fetched again).

## Next
1. Downloads writer (session_017c3W6rdzq8eyWyxCVKbWZP) pings when its OfflineDownloadManager/AutoLibraryDownloader batch is pushed: then twinMisses and skipUntilRetry -> CacheMisses.untilForgotten + forgetAll (call sites only; remap memos stay).
2. New song-state writer session_017c3W6sPzywV95nXNbH79xD may ask for Covers.albumKey(for:) (it exists); MediaLibrary.recentCache is theirs to delete.
3. Trackers' link cache (DatabaseStore.linkCacheEntry / saveLinkCacheEntry, read and written by Views/Trackers/ArtistCatalogView and TrackerSongs; reviewer: a real cache, move behind Store keyed by artist id; writer 7 session_017c3W6sPzywV95nXNbH79xD left those calls for us; failed links are retried only on pull-to-refresh: keep that, and say if the move to Caches drops saved links once). Left: DatabaseStore Silence Cache file, LyricVideoStore.stillsInFlight, ModuleStreamLinks (undecided). Covers: AppleBackdropView after an iPhone build; then tighten ArtworkCache/ImageStore access (only AppleBackdropView reaches them from outside).
4. Not mine, seen red in the simulator job: CreateServiceTests lines 69/122/129 (Notice vs String).

## Gotchas
- tdd-check wants a red proof for any new test file in a commit that also changes code; new API tests can't be red, so name them in Test-edit.
- The local gate's tdd-check needs GitHub; if it can't ask, run `AMR_GATE_LISTS=scripts/gate/portable.txt AMR_TDD_GREEN=<green sha> zsh scripts/tdd-check.sh` with /opt/swift/usr/bin on PATH.
- Merges conflict only in docs/map: take theirs, `python3 scripts/code-map.py --write`.
