# Hand-off: covers and cache writer 2, Dec 12 night (session_017c3W6qSn8EUvJ42JECfHNK)

Read with it: docs/HANDOFF-2026-12-12-cache-writer.md (the plan and the reviewed door), docs/API.md, docs/map/Jobs.md. Report to the main chat (session_017c3W6qyRrRaqpP6wzEsRrJ), two lines per batch. Reviewer: session_017c3W6teX8qQxMY4Vf6mKn3.

## Landed by this writer
- Covers door `Backend/Artwork/Covers.swift` (slice 1 reviewed with two changes, both done): CoverPicture (UIImage opener `uiImage` and maker `init?(drawn:)` beside ArtworkView, Views/Shared/ArtworkView.swift); `pixels(points:)`, `image`, `has`, `load`, `prefetch(_:pixels:inOrder:)`, `made` (async, one make per key), `madeNow`, `shown(for:audioGone:)`, `listCover`.
- Moved onto it: ArtworkView (all its own decode statics gone), ArtworkLoader, AlbumBackdrop, AlbumZoomPush, AlbumDrawClock, SongShareSheet (own loader deleted), ContentView, SearchService, OnlineArtistView prefetch, AvatarPicture, Vitrine, the player's displayCover, five list-cover screens.
- Core: `PictureAddress.fetched` (fetch size, PictureAddressTests, 4 rows); `CacheMisses` in Core/Shared/StoreLookup.swift (was CoverMisses; own waits; CacheMissesTests, 4 rows).
- Cache door: Store.swift renamed `Backend/Store/Cache.swift` (no code change).
- Code map: Song state's door is LibraryStateShown.swift; a type a door's functions take or hand back is part of the door; `## Not seen by the map` lines in docs/API.md print under their job. A prefix rule (outer type of a handed nested type) was tried and dropped: it exempted DatabaseStore and OfflineDownloadManager whole.
- Numbers at 8b4ccf24: Covers loose ends 72 -> 39; Cache 135 -> 79 (Locked went to the threads writer) (rename and CacheMisses; nothing of the 64 cache places moved yet).

## Next, in order
1. Done (8b4ccf24): the motion slice (Covers.motion/motionNow/albumMotion/albumMotionNow/forgetMotion/forgetMotionMisses/sweepMotionFiles/lockScreenMotion). Left, its own commit (behavior change): NowPlayingView, NativeMorphDriver, FlightVideo and AnimatedCover pick by title and artist though they have a song (Blue/Green bug; reviewer: move them to motion(for song), key albumMotion by album id).
2. ArtworkLoader.uiImage's 6 callers (AppleBackdropView, PopupTransition, AnimatedArtworkService, PlaybackCoordinator, Vitrine, barImage) and the three retry loops: one Covers call with CacheMisses (needs the reviewer; it changes retry timing, so say so).
3. NowPlayingArtwork's lock-screen MPMediaItemArtwork through `made` (needs CoverPicture's second init for a made object; reviewer note).
4. Cache places: 17 files build their own Store; the other own tried/failed sets (AlbumFactsStore's two already use CacheMisses). Decide with the main chat where saved-data types go (SavedFile, SavedFolder, AppDataRegistry, CredentialsFile, LibraryFirstScreen: ~44 of Cache's 97 loose ends are saved user data, not caches). ImageStore (~36) is the picture cache only Covers should touch; Locked (18) moves to the threads writer's Backend/Work (their push).
5. When ArtworkCache has no caller outside Backend/Artwork, make it fileprivate-ish (private init is there) and delete one-store.sh only when the last own cache is gone.

## Tools
Swift 6.2.4 in /opt/swift, swiftlint 0.65.1 (LINUX_SOURCEKIT_LIB_PATH=/opt/swift/usr/lib), zsh: `dpkg --configure -a --force-confold` (answer N), then `sh scripts/ci-tools.sh`. Gate in a separate worktree (scratchpad gate.sh: checkout commit, ./gate.sh, log).

## Orders from the main chat, 21:14-21:20 (not started)
- First: move SavedFile, SavedFolder, AppDataRegistry, CredentialsFile (and their private helpers) into their own folder as one commit of file moves and path updates only (guard scripts, .swiftlint.yml paths, CLAUDE.md rows, docs/STORE.md, the map); docs/API.md lists it under Parked as "Saved data", door SavedFile.swift. If it drags in more than paths, stop and tell the main chat. Then report Cache's number without them.
- Then the 64 own cache places and the remaining cover callers, through five helpers in their own worktrees, file-disjoint, split by folder; the writer only merges, gates and pushes. Nothing that does not lower the loose-end counts.
- The threads writer (session_017c3W6sVSv3W1dntgrLSGWw) sends a patch making Cache.swift's `loads[key]?.load === run` checks use Newest (Core/Work/Newest.swift); take it as the Store owner.
- Reports: two lines; line 2 gives the local gate and GitHub's Gate for that push. GitHub Gate has been red since 18:27 on push-tdd-check.test.sh only (the threads writer is fixing it, may touch .github: let it); after each push check that is the only failure.
- Unpushed at hand-off: this note's commits (gated green at 5a016a7b). The library writer pushes first (gate until ~21:45); merge theirs, gate, then push.
