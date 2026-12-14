# Hand-off: Duet writer, library, threads, downloads, covers, saved data and play history (Dec 14)

Read with: docs/API.md, docs/maintainability-map/mac-owed.md (every "Duet writer" and "Duet helper" line), docs/map/INDEX.md, docs/maintainability-map/pending/downloads-screens/README.md.

## Base and how to apply
- Base: branch `claude/back-room-history-versioning-2phpu7` at `df107c4412498a92fcdb2c40d2d1fc6e803a4e6f`.
- Bundle (keeps every commit and the two helper merges): `git fetch /path/duet-library-restructure.bundle duet/library-restructure:duet/library-restructure`.
- Or one diff: `git checkout -b duet/library-restructure df107c44 && git apply --index full.diff`.
- Nothing was pushed (GitHub refused pushes for this org from Duet).

## Checks
- Swift could not be installed: download.swift.org is not reachable from Duet's machine. zsh, SwiftLint 0.65.1, deno and node from scripts/ci-tools.sh are installed, but SwiftLint needs the Swift toolchain's sourcekit to run.
- Portable gate steps run one by one: 318 of 365 pass. The 47 that fail all build Swift or run SwiftLint, and failed the same way before these changes (design-map and scoreboard were fixed here). `scripts/tdd-check.sh` only runs inside gate.sh.
- So nothing here is compiled. On the Mac run: `./gate.sh` (full), the iPhone build, and the phone checks in mac-owed.md.

## Loose ends
| Job | Start | Now |
|---|---|---|
| Library | 35 | 6 |
| Threads | 22 | 0 |
| Downloads | 24 | 0 |
| Covers | 3 | 2 |
| Song state, Cache | 0 | 0 |
| Saved data (un-parked) | 8 | 0 |
| Play history (un-parked) | 16 | 0 |
| Total (five + new two) | 84 (+24) | 8 |

Left on purpose:
- ArtworkStore.swift names DatabaseStore, LibraryScanner, MediaLibrary (cover cleanup under the write lock; a test guards against taking it twice, not safe to move blind).
- Debug/LibraryWriteProbes.swift (3): deliberate probes.
- AppleBackdropView ImageKey/ImageStore (2): reviewer wants it after an iPhone build (API.md).

## What changed, by area
- Library (Duet writer): album page copies, Reload, album delete, music-folder watch and listing, tracker song links, artwork reread, launch mirrors, auto-downloads all go through LibraryState (LibraryStateFiles.swift forwarders; `rereadLibrary()` in LibraryState.swift). Test edit: folder-watch-rescan.test.sh.
- Threads: API.md counts `Locked` as the threads answer (one-work.sh tells every file to use it). Policy call for the reviewer; revert efcc829f alone if refused.
- Downloads: DownloadNames moved to Core/Shared (shared title naming). DownloadsForOthers.swift forwarders for Clean, Favorites, duplicates, launch and missing-file playback. Helper branch duet/dl redid the stale pending downloads-screens batch by hand: LibraryState carries DownloadJobSnapshot and `.downloadLine`, eight album/library/tracker views and the Queue tab stop observing OfflineDownloadManager, album page asks AlbumDownloads. Not done from the reviewer's list: one failure field on DownloadJobSnapshot, DownloadJobRows.
- Covers: helper branch duet/cov. The artwork pass takes plain `CoverSlot` values, CoverColors moved to Backend/Artwork (reached as `Covers.colors`), API.md adds CoverShade to the AlbumOrder not-counted line (reviewer call).
- API.md "Not counted" additions marked "(Duet writer/helper, Dec 14; for the reviewer)": Library Core sort/list rules and two constants, Locked, CoverShade.

## Second round (helpers on Opus, merged)
- Downloads reviewer leftovers done: `DownloadFailure` is a struct (kind + words), `JobProgress` and `DownloadJobSnapshot` keep only `failure`; `DownloadJobRows` (Core) orders the Queue log with DownloadJobRowsTests and two new mutation rows; the Queue tab asks `AlbumDownloads.jobRows`.
- Mutations red: it was the LRUCache cost survivor, already killed by 2099b6a5 and green since; every mutations.tsv row still matches (mutations-rows.sh passes). Watch the first Mutations run after this lands.
- Saved data and Play history moved from Parked into the jobs list in API.md and brought to 0: typealiases on the doors (SavedFolder, SavedFolderRead, PlayHistory.Totals/Day/Ranked/TopArtist/TopSong/TopAlbum), `SavedFiles.onReload(of:)` replaces DatabaseStore's DecodedLibraryReset. New Not counted lines (reviewer): CredentialsFile.name/.format, PlayCount and StatsGraphHold for Play history.

## Look at first when it builds
- Generic inference through the new typealiases (`SavedFolder<...>`, `SavedFolderRead<[String: Entry]>`).
- `DownloadFailure.Kind` changes inside OfflineDownloadManager's task group tuple.
- Downloads redraw now relies on views reading `LibraryState.downloads` through AlbumDownloads; check an album whose songs are all saved updates its mark after one is removed.
- Generic where-clauses on `LibraryState.followDownloads` / `LibraryMirrors.watchDownloads`; overloads `phase(of:)`/`phase(_:)`, `fraction(of:)`/`fraction(_:)`.
- `DatabaseStore.mutate { entries in ... }` in ArtworkStore.applyArtworkPass writes `entries[path]` (needs the named parameter to be inout).
- Nonisolated forwarders on @MainActor enums (AlbumDownloads, Covers, LibraryState statics) called from nonisolated code.
- library-apply and library-write harness stubs were edited (DownloadJobSnapshot, libraryCopy).
