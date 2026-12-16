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

## Next task, not started (owner via the manager, Dec 16)
Pushed and slide-over pages (every page that opens over a tab, Library > album included):
- The tab bar hides; the music bar stays and does not slide in with the page. As the page slides over, the tab bar slides away underneath and the music bar settles into the tab bar's spot; going back, it rises again; an interactive back swipe follows the finger.
- Bar accessories (`.barAccessory`) and list bottom insets follow the bar's new spot: nothing covered, no gap.
- One shared mechanism, with a gate test that every pushed or slide-over page uses it (no page can opt out by accident). Test first, red proof.
- Start: merge origin/claude/build-dec14 into claude/floating-one-lane. Report before and after and the list of pages covered to the manager (session_017c3W6sNFaCHC3JTbrvgDv9). Don't start builds.
- Where to look: MiniBarFrame (Views/Onboarding/Tips.swift) already reads the bar and tab bar frame by frame while they move, so the accessories follow wherever the bar settles; what decides today that pushed pages hide the music bar is in the Now Playing host (Views/NowPlaying/PopupBar.swift, NativeNowPlaying.swift, App/ContentView.swift, Views/MCUIHost); find every `.toolbar(.hidden, for: .tabBar)` / hidesBottomBarWhenPushed / popup-bar hide.
