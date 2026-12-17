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

## Presentations hide the bars (Dec 16, second task from the manager)
- Owner rule: "Popovers do not show music bar or tab bar." Sheets, popovers and covers hide the music bar, tab bar and accessories; pushed pages keep the music bar.
- `BarCover` (Views/Shared/BarCover.swift): a count of holds, settled on the next main-actor turn so a sheet swapping items does not flicker. `.coversBars()` holds while its view is on screen; `BarCover.hold()` for UIKit controllers, released in their own close callback. ContentView drops `isBarPresented` while covered (not while Now Playing is open); the tab bar is hidden with `setTabBarHidden` only when BarCover hid it; `.barAccessory` fades out.
- Gate: the same one-pushed-page test now also checks every `.sheet`, `.popover`, `.fullScreenCover`, `HostedSheet.present` and UIKit `.present(x, animated:)` (Debug and the alternate Now Playing host skipped; alerts and `.fullScreen` pass).
- Unknown until the phone: the music bar slides down and back up with each sheet (LNPopup dismisses and re-presents it); whether that is what the owner wants, or the bar should only fade.

## Later rounds (Dec 16, same branch; all written on Linux, none compiled, none confirmed by the owner)
- 2d1ccb5: PageLink builds its page and label at once (the Debug IPA failed on OnlineArtistView+Header.swift:132, an escaping capture).
- 6b7a0fa: page dots centered on the screen's middle inside the bar's lane (`.barAccessory(centersOnScreen: true)`, `BottomStack.centered`; `page-dots-centered.test.sh`).
- 58c06aa: bar accessories stay put and only fade while BarCover is on or Now Playing opens/is open (`BottomStack.pinned`), wait for the bar to come back (`BottomStack.settled`), ignore the keyboard (`bar-accessory-pinned.test.sh`).
- 68c9497: the weekly recap's Share button rides the lane; `floating-button-on-lane.test.sh` refuses any button floated by its own bottom overlay, inset or bottom-aligned stack (Now Playing and onboarding exempt). The DMCA page's "Email a Takedown Notice" must use `.floatingUniversalButton` when it lands.
- 545bc841: bar-accessory-pinned test spells its paths through app=Backroom (tests-leave-app-tree-alone).

## Open
- build-dec14 already contains this branch; pushing its tip here is refused by the push hook because of 9371dcad (no Test-edit for settings-general-order.test.sh) and 53496edd (Changelog.tsv, no test or No-test). Manager told; merge 545bc841 into build-dec14 instead.
- tests-leave-app-tree-alone fails on build-dec14 because of other chats' tests: settings-general-order, changelog (writes into Backroom/), settings-legal-links. Manager told.
- Phone checks (none done): pushed pages (tab bar hides, bar settles, back swipe follows), sheets/popovers hide bars and dots, dots centered and pinned (New Playlist, Add to Playlist, Now Playing tap and drag), recap Share above the bar.
- Risks: a drag-open of Now Playing may move the dots one frame before progress reports; after a cover closes, if the bar's rest is lower than before, the dots wait for the next bar move; the music bar slides down and up with each sheet (LNPopup dismisses and re-presents it).
- Next chat: start here, merge origin/claude/build-dec14 only once its two commits are fixed, read the manager's messages first.
