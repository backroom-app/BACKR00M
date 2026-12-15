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
