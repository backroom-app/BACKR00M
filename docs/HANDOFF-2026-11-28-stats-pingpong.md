# Handoff 2026-11-28: Stats ping-pong swipe

## Goal
Stats page swipes feel smooth when swung back and forth and when cancelled (owner: "I don't control the bounce").

## Done (committed)
- 1de6b43d: swipe drag lives in shared `PageSwipeState` (SwipePager.swift); pages slide with `.pageSwipeShift` so finger moves don't rebuild pages. Used by RadioView (Stats), LibraryListsView (artist pages), SwipePager (Song Info, lyrics). Gate: scripts/page-swipe-one-path.sh + page-swipe-guard test.
- d64a0875: Stats page content wrapped in `StatsPageBody(key:)` + `.equatable()` (RadioView.swift bottom); PlayHistoryStore.clear bumps statsRevision. Did NOT remove the freeze.
- bdf404e0: tdd-open-bugs hook only lists this chat's reports, once.
- Build 1:47pm (d64a0875) is on the phone.

## Measured (AMR_STALLS=20, owner ping-ponging on Stats)
- Every catch of a page mid-slide ("page swipe began") freezes main 100-120 ms, before and after d64a0875. Without the catch there is no stall.
- Owner, latest: smooth between Artists and Albums, NOT between the other pages (Stats/overview <-> Artists, Albums <-> Songs).
- Artists/Albums default to Grid; overview (50 recent rows) and Songs (List, 50 rows) have a `NativeDotsMenu` (UIKit representable) on every row. Prime suspect: those ~50 representables updating when the catch flips `isCurrent` / page (scrollDisabled, allowsHitTesting, side) or when the page re-renders. Test: switch Songs to Grid and see if Albums<->Songs becomes smooth; or temporarily drop the dots menus.

## Next
1. Confirm the suspect with a Time Profiler while the owner ping-pongs ON STATS (last trace caught Search instead):
   `xcrun xctrace record --template 'Time Profiler' --device 00008110-001604603645A01E --attach <pid> --time-limit 25s --output pp.trace` (pid from `xcrun devicectl device info processes --device FF21BA15-09C3-540F-83CC-702FA21B0F90`). Parser: export `table[@schema="time-profile"]`, aggregate main-thread frames (scratchpad scripts were parse.py/buckets.py, rewrite as needed). Ask the owner to say "go" from the Stats tab first.
2. Fix the root cause (likely: keep dots menus lightweight / not rebuilt on catch), reinstall, re-measure with AMR_STALLS=20 + AMR_TAB=radio via `xcrun devicectl device process launch --device FF21BA15-09C3-540F-83CC-702FA21B0F90 --terminate-existing --console com.thirdparty.musicreplica` with DEVICECTL_CHILD_AMR_STALLS/AMR_TAB exported.
3. Library menu question from docs/HANDOFF-2026-11-28-stats-swipe-lag.md item 2 is still open.
4. Push when the owner says fixed.

## Other chats
- Search chat (applemusicreplica-2e) is testing Search on the phone; message it before installing.
