# Hand-off: Round 3 bug lists (Dec 15, branch claude/r3-bugs)

Area: TODO.md "Bug list (Dec 11)", "Bug list round 2", "Owner bugs (Dec 12)", "Screen pictures", "Corners", and the review N list (docs/HANDOFF-2026-12-12-review-n-list.md). Manager: session_017c3W6sNFaCHC3JTbrvgDv9.

## Done (code + test, pushed; not compiled for iOS yet, IPA queued)
- Loading ring on Trackers rows and the Stats songs grid (round 2 #35): song-loading.test.sh.
- Up Next swipe tip through .anchoredTip: tip-anchor-one-path.test.sh.
- Tour step "Social and Inbox" (round 2 #68): tour-inbox.test.sh.
- Debug meter for the Social to Inbox swipe (SwipeMeasure, Core): SwipeMeasureTests.
- Screen pictures log their main-thread time: screen-pictures.test.sh.
- Review N6, N7, N8 (session places follow the switch and the screen), N3 (default modules save and record in Core), N5 (honest row). Status in docs/maintainability-map/review-bug-branch-2026-12-12-n.tsv.
- Phone checks for all of these: docs/maintainability-map/mac-owed.md.

## Confirmed by the owner
Nothing in this chat.

## Next
- CI's test-first check times out on this branch: the green commits GitHub lists are not ancestors after build-dec14's history was rewritten; set AMR_TDD_START to a commit on the new history (manager told).
- Pre-existing reds on build-dec14: module-song-length.test.sh, tests-leave-app-tree-alone (song-list-page, module-reorder tests).
- Read the IPA result for 03e63f8e and fix any compile error.
- Waiting on the owner: HandDrawnBig removal (never drawn, 3 MB), N9a upload wording, screenshots for the pink Reset button and pixelated names, touch logs for the swipe meter and screen-picture timing, amr-freezes.log for the Settings › Debug hang.
- Not started: module scripts off the main thread (needs its own session with an iOS compile loop); #60 school page drop; NowPlayingView tips (after its split).
