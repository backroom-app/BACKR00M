# Hand-off, Dec 15: Round 3 Speed and Cache (branch claude/r3-speed-2)

Branch `claude/r3-speed-2`: the work of `claude/r3-speed-rebased` replayed on `claude/build-dec14` at 76474b905, where LibraryFiles lives in Backend/State/LibraryFiles.swift. `enum LibraryChange` moved whole into Backend/State/LibraryChange.swift to make room for the two doors in LibraryState.swift (they read the private writer). Two commits were left out: the Wikidata album search fix (build-dec14 moved Wikipedia into modules, so that code is gone) and the LibraryDuplicatePairs move into Core (no longer needed for room; it stays in LibraryFiles.swift). The old `claude/r3-speed` is from before the history rewrite: do not merge it.

## Done (code and test in)
- One-state baseline 3 -> 0: Queue tab Regenerate calls `LibraryState.reloadLibrary()`; a disc cover choice goes through `LibraryState.chooseDiscCover` (LibraryFiles.discCover in LibraryDisk.swift); the download row repair goes through `LibraryState.writeDownloadRows` (LibraryFiles.downloadRows). Tests: library-apply.test.sh, download-one-write.test.sh, one-state.sh.
- Cache review of all 29 Store/Shelf users. Fixed, each red first:
  - waveform and loudness kept for a file rewritten at the same path (audio-envelope-key.test.sh);
  - a failed tracker link lookup saved as a dead song forever: `LinkAnswer` (.found, .none, .failed) in TrackerKit (tracker-link-failure.test.sh, TrackerKit testAFailedLookupIsNotANoLinkAnswer).
- Album download button reads `AlbumDownloads.statuses` directly instead of building a full SongShown per song per body pass (SongShownTests pins that the download answer passes through).
- `VersionDuplicates.copies` indexes only group members (10k songs 11 -> 8 ms, 30k 37 -> 30 ms, Linux -O).
- `LocalArtistSectionsTests` compiles against today's API through `LibraryArtistLookup.songs(creditedTo:index:)`.

## Confirmed by the owner
Nothing in this round; all items were code work, and phone checks are listed in docs/maintainability-map/mac-owed.md.

## Next
- Descriptions through modules: `ModuleRegistry.description` returns nil both for "no page" and for a module call that failed, and DescriptionLookup saves either as a miss fresh for 7 days (the same bug the dropped Wikidata fix closed, now in the module path). Needs the module answer to say failed apart from none.
- Move the same-recordings grouping (`LibraryState.recordings`) off the main thread (~10-30 ms per library change at 10k songs); LibraryState.swift is at the 1,000-line limit, so new code goes in another file.
- Album page per-pass work once AlbumDetailView's split lands: `shownByID` per section per pass (one file stat per local song), `AlbumSection.groups` up to 3 times a pass, `Covers.albumMotionNow` in init.
- Artist photo: tracker failure saved as "no photo" for 3 days (three text tests pin the call's spelling). Session origin key misses playlist names (low).
- Artist pages: needs the phone's `artist first paint` / `artist part` timing lines before changing more.
- Gate failures already on the base, not from this branch: module-song-length.test.sh; song-list-page.test.sh and module-reorder.test.sh name Backroom/ files directly; tdd-check flags many older base commits after the history rewrite.
