# Handoff 2026-11-28: Stats swipe lag, Library edge menu

## Done (committed)
- Stats quick swipes in a row no longer bounce back (PageSwipeDrag.catchLanding + PageSwipeMotion.grab onLand; test PageSwipeCatchTests).
- Stats pages keyed by page in RadioView (ForEach shownPages), so neighbour/current swap doesn't rebuild.
- Stats titles travel a full page width with their pages (StatsTitleItem).
- Stats page dots sit above Apple's music bar: MiniBarFrame.bar now set from MCUIMount (bottomAccessory.contentView); LNPopup customizer no longer sets it under MCUI_LIVE. Phone check: scripts/tests/stats-dots-above-bar.sh (relaunches app).
- Gate: scripts/lnpopup-no-new-uses.sh (owner: the live bar is Apple's, not LNPopup).
- App shows full red "Running tests" screen while unit tests run (BackroomApp TestRunScreen).
- Library edge menu (PullActions.swift): slide-down picker, opens only from upper-middle right edge, closes on swipe far left. Owner HATES this menu.

## Next
1. Stats fast back-and-forth swipe still lags. Stall recording (Debug build, AMR_STALLS=40, owner swiping): 29 main-thread stalls of 40-143ms, see docs/stats-swipe-stalls-2026-11-28.txt (includes [AMR][hang-stack] stacks if any). Read the stacks, find what rebuilds per swipe (currentPage body? summary recompute?). Also try an -O build to see if it's Debug-only.
2. Library menu: owner wants "swipe to switch mini tabs like Stats" instead of the edge menu (checklist item 12). Ask before rewiring (structural swap). Offered options were A buttons in corner / B hold title / C settings-only swipe.
3. Push when owner says fixed (nothing pushed yet this chat).
4. The DEBUG "stats dots" log line in StatsPageDots is used by the phone check; keep it.

## Owner notes from this chat
- No tests / no unit-test runs for feel tweaks (they take over the app). Tests only for real logic bugs.
- Another chat is editing SearchView concurrently.
