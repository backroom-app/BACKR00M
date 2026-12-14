# Hand-off: chrome bugs and Stats / Weekly Recap (Dec 14)

Two branches, both pushed; nothing compiled for iOS (Linux session). Phone checks for every item are in `docs/maintainability-map/mac-owed.md` ("Chrome writer" and "Stats writer" lines).

## Done

### claude/bugs-chrome (from df107c44, base branch merged up to bf702655+)
- Pictures have no glass edge (`PictureEdge` gone; `scripts/one-picture.sh` refuses one).
- Home top bar hides only for the shown page's own scroll (`HomeChrome`, Core/Library/HomePage.swift; Library, Social feed and Inbox each report theirs).
- Social ↔ Inbox title holds the widest home title's width (`SlidingPageTitle(holdsWidthOf:)`; cause of the nudge not proven).
- New Drop is a floating half-width universal button (`floatingHalfUniversalButton`).
- Trackers' artists use Library's grid (`TileGridView` + `GridTile`), held by `tile-grid-one-path`.
- Context menus never repeat the row's own tap (`scripts/menu-repeats-tap.py` + test); Show Session (History) and Show Time (chat bubbles) removed.
- One gear for Settings in every top bar (`SettingsTopBarButton`, `scripts/one-settings-button.sh` + test): Stats and Trackers lost their •••.
- Trackers' title is the system large title (collapses like Queue); its search sits on the page inside the stack (pinned drawer). Both unproven on the phone.

### claude/bugs-stats-recap (on top of 1b9039e)
- History sessions: date title, most-played album picture (`PlaySessions.cover`), twice the gap between sessions, place line with a location icon (`Listing.places`).
- Recap card: `WeeklyRecapCard` (Core/Stats) countdown "N more days until weekly recap"; locked gray card with the "?" placeholder (`ArtworkView(blank: .question)`); no date, no album hint; Inbox fades around a ready, unopened recap.
- Recap screen: album-page backdrop (`AlbumBackdrop.base` / `.shade`), no confetti, vertical `SwipePager` pages, chevron-up arrow under Share, share icon, zoom push with back button, medal border only around the number, 4th/5th stacked. Held by `scripts/tests/recap-screen.test.sh`.

## Confirmed by the owner
Nothing yet: every item waits for a phone check.

## Next
- Commit bd0b346 on claude/bugs-chrome lacks its `Test-edit:` trailer, so tdd-check fails on it; no force push (manager): fix when the branches are merged.
- Floating arrow: the owner is to say which screen.
- Universal button press swell clipped: needs the phone's "row unclip" line from amr-touch.log.
- Session place showed Ruskin while the owner was in Parrish, FL: the bundled list is GeoNames cities15000 (34,249 towns), which has Ruskin and not Parrish. The owner decided (Dec 14, via the manager), not built yet, on claude/bugs-stats-recap:
  1. Ask once, in plain words: "Send your location to Apple for more accurate place names?" (Allow / Don't Allow), with a Settings switch (`SettingRow`) to change it later, off until the user agrees. Timing (owner): show it the second time the user opens Stats, never the first, and never again after an answer (count Stats opens in saved data); test that timing rule in Core (second open only, never after an answer).
  2. Allowed: reverse geocode the session's coordinates (CLGeocoder or MapKit, locality), cache the name per rounded coordinate in saved data (SavedFile), and send nothing while it is off.
  3. Off, or the lookup fails: the bundled list, rebuilt from GeoNames cities1000 with `scripts/place-names.py` (about 140k towns, about +3 MB).
  4. Update the CLAUDE.md session-places row, `scripts/tests/session-places.test.sh` (allow geocoding only behind the consent setting; prove red that it is never called while off), and the privacy text in docs/legal/PRIVACY.md and website/privacy.html ("exact location is only sent to Apple if you allow it").
  Put the choice (geocoded name wins over the bundled nearest town; nothing asked while off) in Core with a red-proven test. Places are found in Backend/History/SessionPlaceFinder.swift (PlaceNames.nearest).
- Recap notice and past recaps are built (local notice through `WeeklyRecapNotifier`, Past Recaps.json); cloud-synced notifications wait for the Social backend.
