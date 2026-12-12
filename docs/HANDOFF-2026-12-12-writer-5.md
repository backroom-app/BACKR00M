# Hand-off: fifth writer, Dec 12 night (session_017c3W6pai5idm3uDsWkoQBG)

Main chat: session_017c3W6qyRrRaqpP6wzEsRrJ (two-line reports per batch; no check-ins). Area (owner, Dec 12): song state (SongShown and every screen reading it), then the library (one source every screen reads). Other writers: covers + cache session_017c3W6qSn8EUvJ42JECfHNK; threads + downloads session_017c3W6sM5cifYW76rVHEwPv. Reviewer for a new front door: session_017c3W6teX8qQxMY4Vf6mKn3 (reads only, one turn).

## Rules that hold
- Push only after the full local gate on the exact merged tree, 0 failed. Writers take turns: ask the others to hold, say "pushed" after.
- No new guards, lints, probes or baselines unless one replaces an old one. Tests for logic moved to Core are part of the work.
- Every app change only an iPhone build proves gets a line in docs/maintainability-map/mac-owed.md. "Done" means an iPhone build passed; until then it is "pushed".
- Helper commits can come back unsigned or without trailers: re-sign with `git commit-tree -S <tree> -p <parent>` (same trees, proofs stay valid) and run `AMR_GATE_LISTS=scripts/gate/portable.txt zsh scripts/tdd-check.sh` before gating. A new suite for moved code needs `Test-edit: <suite>, a new suite for code moved unchanged`; a changed test folder file needs the driver named too.

## Pushed by this writer
- 9df429d4: R23 (Notice must-not-compile cases), Swift. key-path lint, Z8, R5 count, X1+X9, playlist history and library lists logic in Core, album page follows its album (AlbumLookup), edits own their reload (FileTags), favorites read from LibraryState, SongShown built, Create reads favorites from LibraryState.
- dc23a64b: one file = one library row (SongKey.rowKey, ScanDiff), song state front door (Core/SongState, LibraryState.shown, reviewed OK), library-decode test fix, code map.

## Local, not pushed (gate after the covers writer pushes; head c599702b + this file)
- Favorites follow a download (FavoriteMove, Closes-bug duplicate favorites); LibraryWriter closures override/reload/moveFavorites without defaults again; album rows' star and E/C letter, album download summary, Library song rows, Add to Playlist Favorites row, queue/menu/music-bar stars, Search rows' letter all read SongShown; TODO lines corrected.

## Next
1. Merge origin (06ca3f87 has `.createTrack` → `.skipped`), regenerate `python3 scripts/code-map.py --write` and `python3 scripts/design-map.py --write`, gate, push.
2. Apply the held download-mark patches (owner chose one mark everywhere, Dec 12): docs/maintainability-map/pending/download-mark/rows4-row-marks.patch (album rows) and rows2-download-mark.patch (playlist/favorites rows); they may need rebasing. Name in each commit where the mark changes: local songs in Playlists and Favorites now show as on the phone; video previews downloaded before Dec 12 lose the mark.
3. Still on old paths: album rows' playing bars and loading ring (song-loading.test.sh pins `.songLoading(`), LocalArtistCatalogView, the mini bar's loading, pinned tiles' playing state. View files working out song state: 27 by the grep in this file's history (docs/maintainability-map notes).
4. Measure on the phone: LibraryState.shown checks the file and copies on each call (album sections, music bar).
5. Library next: MediaLibrary.albums still has ~20 readers besides LibraryState (map in docs/map/Backend-Library.md); Queue tab counts are private @State copies refreshed only at scan end; QueueFileRows' deleteMissing/regenerate are in one-state.baseline.

## Late notes (21:30)
- Writers now: covers + cache session_017c3W6t2L3E1tf2MDWpgTKY; threads + downloads session_017c3W6sVSv3W1dntgrLSGWw; a fourth writer inside the main chat takes Library loose ends in Backend/Core callers (send notes for it to the main chat). Push rule: after a 0-failed local gate, fetch; if the remote moved, merge, regenerate the maps, re-run the steps the merge touches, push, then read GitHub's Gate for that push.
- Five helpers (helper/le1..le5, base 67da5adf) move Views/* and App/Debug library loose ends onto LibraryState as it is; they list door functions they need (to the reviewer before adding). Door functions the fourth writer found missing: wait-until-loaded (MediaLibrary.ready), archive a file/album and rescan through apply, same-recording copies, play history, path/key helpers (exempt in API.md or hand out), Core value helpers placement.
- GitHub: 9df429d4 IPA green (built); dc23a64b IPA and Release red on LibraryScanner.swift:274 (ScanDiff.Row.version Int vs Int?), fixed in 67da5adf.
- Helper commits ready for the next batch (call sites only, each moves Views reads onto LibraryState; cherry-pick and re-sign, then gate): 5ae31116 (helper/le1, pins), 3dc0a914 and 4bea17f4 (helper/le2, online album match, Merge Albums, archive copy), a923465c (helper/le3, Stats' Go to Album), 0a18d5e6 (helper/le4, Search's lyric index). Skipped on purpose: f43c3c63 (only hid a type name) and 50fc99b5 (no count fall). Library 190 → about 185 with these. Owed lines for mac-owed.md are in each commit message.
- The door functions the helpers needed (review first; no one-to-one forwards): a reload / rescan through apply; isScanning / settled; recentAlbums (LibraryListsMemo reads MediaLibrary under contentVersion: stale after edits); add-to-library, forget songs and rebuild database as LibraryChange cases (QueueFileRows' two one-state.baseline lines); a play-history door (12 NowPlaying/Stats loose ends).
