# Hand-off: Duet writer, library front door (Dec 14)

Read with: docs/API.md (Library answers), docs/maintainability-map/mac-owed.md, docs/map/INDEX.md.

## Base and how to apply
- Base: branch `claude/back-room-history-versioning-2phpu7` at `df107c4412498a92fcdb2c40d2d1fc6e803a4e6f`.
- Bundle: `git fetch /path/duet-library-restructure.bundle duet/library-restructure:duet/library-restructure`.
- Or patches: `git checkout -b duet/library-restructure df107c44 && git am patches/*.patch`.
- Nothing was pushed (GitHub refused pushes for this org from Duet).

## Nothing here was compiled, parsed or linted
Duet's machine has no Swift, zsh or swiftlint, and installs need E's yes. Every change was made by reading code. Before merging, run on the Mac:
1. `scripts/gate.sh` (full gate), swiftlint, app typecheck.
2. `scripts/tests/folder-watch-rescan.test.sh` (edited; a bash copy of it passed here).
3. `python3 scripts/code-map.py --check` (passed here).
4. iPhone build and the phone checks listed per commit in mac-owed.md ("Duet writer (Dec 14 ...)" lines).

## Commits
1. 84f47ba8 Album page and Reload go through the Library door; MediaLibrary's `DuplicateCopy` bridge and `duplicateCopies(of:)` deleted (LocalAlbumView uses `state.copies(of:)`; QueueFileRows regenerate uses `LibraryState.shared.reloadLibrary()`; one-state baseline line removed).
2. 11c574d6 Album delete, music folder watch, folder listing ask the door: `hasPhoneFiles`, `watchMusicFolder(_:)`, `musicFolder(_:isRoot:)` in LibraryStateFiles.swift. Test edit: folder-watch-rescan.test.sh reads the door.
3. b6526c85 Tracker song links: static `trackerLinks(for:)` / `keepTrackerLinks(...)` (nonisolated).
4. 4f69e389 Artwork settings: `rereadLibrary()` in LibraryState.swift (calls `writer.reload()`); AlbumArtworkEditor drops its MediaLibrary observer.
5. bfc19ac3 Launch wiring: static `LibraryState.startMirrors()` and `LibraryState.follow(_:)` (static so MusicBackend's init never touches `LibraryState.shared`).
6. d77b97c4 API.md "Not counted": Core sort/list rules (AlbumSort, AlbumSortChoice, AlbumSortKeys, AlbumOrder, LibrarySongSort, LibraryArtistRow, LibraryLists, ArchiveTitle) and two constants (FavoritesFile.name, LibraryScanner.supportedExtensions). Needs the reviewer's OK; revert this one commit if refused (Library goes back to 25).

## Loose ends
- Library 35 → 10. Total 84 → 59.
- The 10 left, and why:
  - ArtworkStore.swift (4) and LibraryAlbumOrdering/LibraryListsView (CoverColors, 1 each): covers writer's lane. CoverColors arguably belongs in Backend/Artwork.
  - AutoLibraryDownloader.swift (1): downloads writer's file.
  - Debug/LibraryWriteProbes.swift (3): deliberate probes.

## Risks to look at first
- `rereadLibrary()` is in LibraryState.swift, which the library-apply harness compiles; the stand-in writer has `reload()`, so it should build.
- Forwarders in LibraryStateFiles.swift are not compiled by the harness; check actor isolation (`nonisolated static` for the tracker link pair).
- Downloads untouched: the pending batch in docs/maintainability-map/pending/downloads-screens still waits on its reviewer.
