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

Dec 16, second round (claude/r6-map-2):
- Time slider: one knob, Now Playing's `ProgressBarView` reused as is (owner): the bar's right end is now, the knob picks how far back the path shows, the trail runs from the knob to now; a knob at now still shows the last day (`MapScrub`, `MapKnobTests`). The range menu sets only the bar's left end.
- Speed limits: our own packs. `.github/workflows/road-packs.yml` (monthly, the 3rd, and by hand) downloads each Geofabrik US state and Canadian province (`scripts/roads/regions.json`), keeps highways with a maxspeed (osmium), cuts them into the app's half-degree tiles with `scripts/roads/tile.py` (v1 JSON: per way the limit in m/s and points as 1e-5 degree steps; a manifest names each tile's hash) and uploads changed tiles gzip-encoded to the R2 bucket `backroom-roads` with wrangler. The app reads `https://roads.joinbackroom.app/v1/manifest.json` once per launch, downloads listed tiles from there (again when their hash changes) and asks Overpass only for tiles the packs do not cover (`RoadPack`, `RoadManifest`, `RoadPacks.download`). Tests: `RoadPackTests` (reads `Tests/RoadPacks/v1`, which `scripts/tests/road-tiler.test.sh` holds the tiler to). Owner steps (bucket, domain, token) in TODO.md. Known edge: a border tile carries only the roads of the regions built, so its Mexican side has no limits; empty tiles are not marked (regions have no box), so a covered tile with no limits still asks Overpass once.
- Overpass, interim (unproven): User-Agent names the app, version and contact; at most 8 Overpass tiles per download, nearest the middle of the screen first.

Still to do (next chat):
1. Done (claude/r6-map-2, Dec 16): HistoryMapBar sits in `.barAccessory(holds: true) { }` (chrome's 4de8bcb8 merged in), the call site's own padding is gone; `history-map.test.sh` holds it. Still open: the speed-limit download cause (overpass-api.de resets every TLS handshake from cloud sessions, so no real answer could be captured).
2. The time slider must reuse Now Playing's old `ProgressBarView` (Backroom/Views/NowPlaying/NowPlayingProgressBars.swift:11), not `HistoryMapBar.track`. Add a song-free mode (a fraction over a date range) to that view without changing how it looks or behaves in Now Playing (owner: "super sick, works so well"). The two-handle range (`MapScrub`) then needs a decision: one ProgressBarView for the end handle (undraw from now) plus the range menu, or two; ask the manager.
