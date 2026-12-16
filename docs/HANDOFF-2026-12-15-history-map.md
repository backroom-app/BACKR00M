# Hand-off: History map (Dec 15, branch claude/r4-map)

Owner's Dec 14 list for the History map, built in one session. Design: the owner's "Listening Map mockup" (https://claude.ai/artifact/N1EAk1CG9wUrG17idy7aEn). Written on Linux; nothing compiled for iOS yet (the IPA job compiles it). Phone checks: docs/maintainability-map/mac-owed.md (the "History map" lines).

## Done (code + tests, full gate green at 1b33206cd)
- Stats top bar Map button (location.fill) pushes `HistoryMapView` full screen; one ask first ("Maps Load from Apple", `ModSettings.mapTilesAllowed`).
- Day paths (`MapDays`): one per local day, broken where nothing played 10+ min; color from the album page's blurred backdrop of the day's most-listened artist or album (`TrailColor`, never beige/white/black/gray); Settings › Map Colors.
- Floating glass range bar (`MapSpan`, `MapScrub`): ends now, Past Month default, Past Year, All Time; two handles undraw from either end; marks only where music played.
- Art bubbles (`MapBubble`): middle of the path's longer side, grows with zoom, fades without room, overlaps hidden.
- Trail (`TrailFilter`, `TrailRecorder`, `TrailStore` in History/Trail): only while music plays with Keep a Listening Map on; about 110 m; vague, software-made and impossible (VPN-style) fixes dropped; keeps speed; location background mode on.
- Speeding (`SpeedLimit`, `OverpassRoads`, `RoadLimits`, `RoadTile`, `Speeding`, `RoadPacks` in History/Roads): OpenStreetMap limits from overpass-api.de in 0.5° tiles (no own hosting); past month auto on Wi-Fi, ••• › Download Speed Limits Here for the area on screen; red ticks beside the path, "82 in a 55 / during <song>" callout (worst stretch or tapped), red marks on the bar, green Speeding switch, OSM credit. A tile not downloaded shows no marks.
- Network Activity (`NetworkLedger`, `NetworkActivity`): Settings and the map menu; per host this month, recent lines like the mockup.
- Privacy policy, website and the location prompt describe all of it.
- Tests: Core suites TrailFilter, MapDays, MapSpan, TrailColor, MapBubble, RoadLimits, Speeding, NetworkLedger; 28 mutation rows killed; `scripts/tests/history-map.test.sh`.

## Confirmed by the owner (via the manager)
Trail kept on the phone; background location; map-tile ask; speed limits as in the mockup, just for fun, no alerts; settings stay in Settings (Map Colors not in the map menu).

## Next
- Compile on the IPA job and fix any errors (MapContentBuilder `if` blocks, `onTapGesture` on Map, `CLBackgroundActivitySession`).
- Phone checks in mac-owed.md; tune `RoadLimits.near`, `Speeding.margin` and tile size on real drives.
- Not built: a Clear Listening Map button; downloads continuing while the app is in the background (URLSession background session); naming downloads by state ("Florida") instead of nearest town.

## Dec 16 round (branch claude/r4-toolbar-circles, from the owner's phone)
Done here:
- Toolbar circles: map ••• is `ellipsis`, Modules legend `list.bullet.rectangle`, Create Account `person.fill`; `scripts/tests/top-bar-no-circle.test.sh` + CLAUDE.md row (13674e7e2).
- Blue location pill: the trail records only while music plays with the app open; no location background mode, no `CLBackgroundActivitySession`, no background flags (7241a6ddd). Lost: stretches listened to locked or with another app in front (significant-change and visits need Always permission).
- Speed limit download failure: the toast now says the server's own error or the connection error (`OverpassRoads.problem`, `OverpassFailure`, `RoadPacks.cause`, test from a real mirror answer). Cause on the owner's phone NOT proven: overpass-api.de is unreachable from cloud sessions (connection reset by the proxy), and the mirror overpass.private.coffee answered a database error. Next: read the toast's words from the owner's next try; if it is HTTP 406/403, try an Accept header or a mirror; if "too big", shrink `RoadTile.side`.

Still to do (next chat):
1. Map panel width = the music bar's: wrap `HistoryMapBar` in chrome's `.barAccessory { }` (Backroom/Views/Shared/BarAccessory.swift, branch claude/floating-one-lane, session_017c3W6t3FbM55Nu14p9mTva sends the commit). Remove the bar's own `.padding(.horizontal, Design.Space.xl)` / bottom padding in HistoryMapView's `.safeAreaInset`. Their gate check covers it.
2. The time slider must reuse Now Playing's old `ProgressBarView` (Backroom/Views/NowPlaying/NowPlayingProgressBars.swift:11), not `HistoryMapBar.track`. Add a song-free mode (a fraction over a date range) to that view without changing how it looks or behaves in Now Playing (owner: "super sick, works so well"). The two-handle range (`MapScrub`) then needs a decision: one ProgressBarView for the end handle (undraw from now) plus the range menu, or two; ask the manager.

## Stats paged tabs: shared controls stay put (owner bug, Dec 16, from the manager; not started, chat full)
Owner: "when swiping between dot tabs, the list/grid and 1 month controls should stay put if they're visible in the tab you're switching to (Artists, Albums, Songs)."
Where (Backroom/Views/Stats/RadioView.swift on claude/build-dec14 2d1ccb5ad): each ranked page draws its own `rankedHeader(layout:)` (line ~336: the List/Grid `Picker("Layout")` plus the period `Picker("Period", selection: $window)`, ~312), called inside the Artists, Albums and Songs pages (~465, ~523, ~608), so the page swipe (`PageSwipeState`, `swipe.grab`) slides both pickers away with the page. The period (`window`) is already one state for all pages; the layout is per page (`artistsLayout`, `albumsLayout`, `songsLayout`).
Plan: take `rankedHeader` out of the three pages and draw it once above the pager, shown while the page or its swipe neighbour is a ranked page (Overview has neither control). The period picker stays put. The List/Grid picker stays put too but binds to the shown page's layout (switches its value at the landing, no slide). It fades only when swiping to or from Overview, by how far the swipe has gone. Test first: a text test (scripts/tests/stats-shared-controls.test.sh) that fails while `rankedHeader(` is called inside a page body and passes once it is called once outside the pages; red proof with scripts/tdd-red.sh. Merge origin/claude/build-dec14 first; don't start builds.
