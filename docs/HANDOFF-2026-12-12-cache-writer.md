# Hand-off: cache writer (was the Mac writer), Dec 12 night

Branch `claude/back-room-history-versioning-2phpu7`. Report to the main chat (session_017c3W6qyRrRaqpP6wzEsRrJ), two lines per batch. Read first: docs/API.md (the backend as API files, owners), docs/maintainability-map/cover-map.md, docs/HANDOFF-2026-12-12-writer-4.md (tool setup: Swift 6.2.4 tarball in /opt/swift, `sh scripts/ci-tools.sh` after `dpkg --configure -a --force-confold`).

## Owned
Cache, Network, Pictures, Lyrics APIs (docs/API.md); folders Backend/Store, Artwork, Lyrics, LastFM, Tracker and their Core counterparts; .github, scripts/screens, scripts/mac-day.sh. Work.swift went to the threads writer (session_017c3W6qMjG3xpSj1WVqdSyT, a successor comes). Library writer: session_017c3W6pai5idm3uDsWkoQBG (Metadata.swift; SongCover folds into it when it says "take it").

## Done
- Core/Artwork/SongCover.swift + Tests/BackroomCoreTests/SongCoverTests.swift (14 mutation rows "cover rule"): pick, rebased, latest (player copy follows the library), known, isCurrent, listCover, tag; Shown{art, dimmed}; CoverMisses (30 s doubling to 15 min).
- Owner pick: a song whose audio is gone shows its cover dimmed (Design.Shared.goneCoverOpacity, ArtworkView(cover:)). Wired: Now Playing (NativeNowPlaying, MCUI tile), music bar (ContentView barCoverKey, baked dim), lock screen (NowPlayingArtworkStore, dim render, CoverMisses). Not yet dimmed: Up Next, History, Search, Library rows (need the gone fact from SongShown's place).
- AlbumFactsStore tried sets and the lock screen's failed set are CoverMisses; lyric still named by cover tag; list covers via listCover.
- docs/API.md.

## In flight
- Helper: Backend/Store/Cache.swift merging Store, StoreDisk, LRUCache, ImageStore (+ArtworkCache, inside #if canImport(UIKit)) and CacheBook/CacheRow; test harness paths moved. Then: rename CoverMisses into Cache as CacheMisses (keep Core tests), make old spellings unavailable, delete scripts/one-store.sh + its test + baseline + gate lines in that batch.
- Helper: scripts/code-map.py -> docs/map/ (INDEX.md with loose-end count, per-folder files, map.json, network.html), its test; the writer adds the gate step `python3 scripts/code-map.py --check` and a CLAUDE.md row, then tells the other two writers and the main chat.
- Cache places outside Cache.swift: start 64 files (17 build their own Store; the rest own cache/tried/failed dictionaries or sets). Recount: grep in this file's history (scratchpad list is gone with the container).

## Next
Network.swift, Pictures.swift (ArtworkStore, AnimatedArtworkService, LyricVideoStore covers, ArtworkView's loading), Lyrics.swift. Album identity (three keys: ArtworkStore.albumKey, AlbumFactsStore key, motion key) should become one, in Metadata.

## Bar
Full gate on the exact merged tree before each push (run it in a separate worktree so edits don't race it); never on the stop hook. New Core tests: Test-edit trailer naming the test file "new with the code it tests" plus mutation rows. Warnings are errors in the Core build.
