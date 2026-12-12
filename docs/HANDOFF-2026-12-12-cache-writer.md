# Hand-off: cache writer (was the Mac writer), Dec 12 night

Branch `claude/back-room-history-versioning-2phpu7`. Report to the main chat (session_017c3W6qyRrRaqpP6wzEsRrJ), two lines per batch. See also: docs/API.md (the backend as API files, owners), docs/maintainability-map/cover-map.md, docs/HANDOFF-2026-12-12-writer-4.md (tool setup: Swift 6.2.4 tarball in /opt/swift, `sh scripts/ci-tools.sh` after `dpkg --configure -a --force-confold`).

## Owned (plan of 19:50: a folder per job, five areas; docs/API.md)
Jobs Covers (front door Backend/Artwork/Covers.swift, folders Backend/Artwork + Core/Artwork) and Cache (front door Backend/Store/Cache.swift = Store.swift renamed, folder Backend/Store); .github, scripts/screens, scripts/mac-day.sh, the code map. Library writer session_017c3W6pai5idm3uDsWkoQBG has song state (SongCover stays in Core/Artwork as the covers decision; SongShown takes its answer) and the library. Threads and downloads: a third writer (id from the main chat). Everything else is parked. Front doors go to the reviewer session_017c3W6teX8qQxMY4Vf6mKn3 before callers move (sent 19:55 for Covers and Cache; wait for its OK). On an IPA compile failure, tell the writer whose push it was.

## Done
- Core/Artwork/SongCover.swift + Tests/BackroomCoreTests/SongCoverTests.swift (14 mutation rows "cover rule"): pick, rebased, latest (player copy follows the library), known, isCurrent, listCover, tag; Shown{art, dimmed}; CoverMisses (30 s doubling to 15 min).
- Owner pick: a song whose audio is gone shows its cover dimmed (Design.Shared.goneCoverOpacity, ArtworkView(cover:)). Wired: Now Playing (NativeNowPlaying, MCUI tile), music bar (ContentView barCoverKey, baked dim), lock screen (NowPlayingArtworkStore, dim render, CoverMisses). Not yet dimmed: Up Next, History, Search, Library rows (need the gone fact from SongShown's place).
- AlbumFactsStore tried sets and the lock screen's failed set are CoverMisses; lyric still named by cover tag; list covers via listCover.
- docs/API.md.

## In flight
- The one-file Cache.swift merge was stopped (plan changed); its worktree is not used.
- Code map helper: per-job loose ends (top of docs/map/INDEX.md and network.html); after it lands, push and tell the main chat the commit.
- Cache places outside the cache job: start 64 files (17 build their own Store; the rest keep their own cache/tried/failed dictionaries or sets).

## Review (reviewer, 19:51; my round-2 answer 19:58, OK given 19:52: move callers. Notes: AppleBackdropView keeps Metal textures, so CoverPicture gets a second init for a made object (do not widen `made`); Store's origin gets its own call or field, never a flag on `value`)
Covers door: shown(for song), shown(album:) (majority + disc choice), image/load(for Shown | url:, pixels) -> CoverPicture (opener `uiImage` only in Views/Shared/Picture.swift), prefetch([URL]), made/madeNow(key, pixels, make:) for screen-made pictures (backdrops, baked bar), motion(for song)/forgetMotion(moduleID:) (AnimatedArtworkService becomes insides), listCover, forget(file); no setter (cover writes stay LibraryState.apply). Artist photos stay with Search (parked). Cache door: Store value + cached only (answer, peek go); CacheMisses(firstWait:longestWait:), a cancelled load never a miss; motion keeps 1 week / 15 min.

## Next
After the reviewer's OK: make Covers.swift (SongCover decision + ImageStore/ArtworkCache/ArtworkLoader loading behind it), move callers in batches; rename Store.swift to Cache.swift and move CoverMisses in as CacheMisses; then the 64 cache places. Album identity (three keys) belongs to song state.

## Bar
Full gate on the exact merged tree before each push (run it in a separate worktree so edits don't race it); never on the stop hook. New Core tests: Test-edit trailer naming the test file "new with the code it tests" plus mutation rows. Warnings are errors in the Core build.
