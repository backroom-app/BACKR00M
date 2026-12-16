# Hand-off: floating accessories on the music bar (Dec 16, branch claude/floating-one-lane)

Writer: chrome. Manager session: session_017c3W6sNFaCHC3JTbrvgDv9. Base: origin/claude/build-dec14 at 9e16101a. Tip: 4de8bcb8.

## Done (pushed; not compiled for iOS, not confirmed by the owner)
- Owner's rule: every floating thing above the music bar is the bar's width, moves with it, never overlaps it.
- Regression: 09ef2c6e3 (Dec 12) removed the bar poll and the minimized hook; the follower eased on a guessed curve, so the page dots lagged and could overlap the bar.
- `.barAccessory { }` (Views/Shared/BarAccessory.swift): the bar's width, one gap above it. MiniBarFrame reads the bar's on-screen place from layer.presentation() every frame through one CADisplayLink while it moves and stops on a still frame (BarTrack, Core, tested). BarMotion and the curve copying are gone.
- On it: the page dots, Import Audio / Import Library, the floating buttons, Create's New Drop row.
- Check: scripts/one-bar-accessory.sh + test (portable list, red proof): no view outside BarAccessory.swift and MiniBarFrame reads the lane.

## Open
- Map chat (session_017c3W6pPFWSc4bLEDE9g2TX, claude/r6-map-2) wraps HistoryMapBar in `.barAccessory` and drops its own padding.
- Create: no separate glass panel above the bar was found; owner to say which one if it isn't the New Drop row.
- Local tdd-check times out on about 2,200 complaints about base commits; run from 9e16101a it passes this branch.
- Phone: scroll Library, Social, Settings, Create; open and close Now Playing; start and stop a song. Nothing should overlap, lag or crash.

## Earlier round
- docs/HANDOFF-2026-12-15-fix-chrome.md (claude/fix-chrome).

## Music bar on pushed pages (done Dec 16, 4401391 test, 3114560 fix; not compiled)
- Before: only HistoryMapView hid the tab bar; every other push kept the tab bar, so the music bar stayed above it.
- After: every push goes through Views/Shared/PushedPage.swift (`PageLink`, `.pageDestination(isPresented:/item:/for:)`, `PushedPage.prepare(host)` before the album zoom's `pushViewController`), which hides the tab bar like a UIKit push. The vendored LNPopup (`_ln_hideLogicWithTransition`, transition 1 = push) settles the bar into the tab bar's spot alongside the push and back, interactive swipe included. Accessories ride the lane already.
- Gate: scripts/tests/one-pushed-page.test.sh (guard in its folder): no raw NavigationLink (value links allowed), .navigationDestination, bare pushViewController / setViewControllers, or `for: .tabBar` outside PushedPage.swift.
- Not covered: Search (a full-screen cover over everything, not a push); Now Playing and its sheets.
- Unknown until the phone: that SwiftUI's `.toolbar(.hidden, for: .tabBar)` on iOS 26 runs through UIKit's push hide (so LNPopup moves the bar with the page). If the bar jumps instead, set `hidesBottomBarWhenPushed` on SwiftUI's hosting controllers through one probe in PushedPage.
- Pre-existing gate failures from build-dec14 (same on the base): library-load-off-main, tests-leave-app-tree-alone.
