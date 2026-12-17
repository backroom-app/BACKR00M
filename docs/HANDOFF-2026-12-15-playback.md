# Hand-off: playback writer, Dec 15

## Done (in build-dec14)
- #44 module errors name the module and cause, with a Modules button; #45 no Apple or Deezer preview audio for songs, Track Info shows the real source; #46 and section 1 lines 82-84 stall recovery (StallWatch) and the real length; section 1 line 89 the lock screen follows the app's play button; YouTube Music and Web Catalog install by default in every build; the randomized PlaybackInvariantTests harness.
- "Can't reorder modules": one saved list order (ModuleRank.listOrder / roleOrder / moving).

## Confirmed by the owner
Nothing yet: everything waits for the merged IPA on the phone.

## Next
- Branch claude/fix-reorder-test, commit 983d7160c: module-reorder.test.sh reads the probe-tree copy (tests-leave-app-tree-alone). NOT pushed: the push hook judges ~15 old commits by others since the history rewrite. Waiting on the manager to apply it or to create the remote branch at build-dec14's tip.
- Fix any compile errors the merged IPA reports (nothing here was compiled for iOS).
- Not mine: scripts/tests/song-list-page.test.sh also fails tests-leave-app-tree-alone (library writer).
- On the phone: a streamed song never pauses by itself; tapping play never pauses it again; Track Info's Source says "YouTube Music"; a module failure toast has a Modules button; a module dragged across roles stays where it was dropped.
