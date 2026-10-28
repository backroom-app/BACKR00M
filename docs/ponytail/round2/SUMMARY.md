# Ponytail audit — AppleMusicReplica, round 2 (delta, read-only)

2026-10-27. Solo follow-up to round 1 (2026-10-25). Round 1's must-fixes are
in; since then Builds 20–24 landed plus a large uncommitted tree (landscape
Now Playing, search-tab rewiring, queue-drag rework, toolbar setting,
redesign switch, row-menu removal, mini-bar limits). This round audits only
that delta. Nothing was built, run, or changed.

Skill: `docs/ponytail/PONYTAIL-SKILL.md` (same as round 1).

## Scope and load

Same as round 1: one person, one Mac, a local library that can reach
thousands of tracks. State audited, not diffs: the current content of
`ContentView.swift`, `Views/PlaceholderViews.swift` (SearchView, LibraryView),
`Views/HomeExploreView.swift`, `Views/AlbumDetailView.swift`,
`Views/LibraryListsView.swift`, `Views/QueueListView.swift` (drag math),
`Views/ToolbarChrome.swift`, `Backend/Playback/PlaybackCoordinator.swift`
(session throttle), `Backend/Local/MediaLibrary.swift` (tag-save path),
`Backend/ModSettings.swift`, `Theme.swift`, `project.yml`,
`scripts/sign-install.sh`, plus the `AlbumDetailView`/`MusicViews` tag-edit
save paths and the stale-file check in `project.pbxproj`.

## What this repo does

Same as round 1: a local-first Apple Music clone — own library from the
Files app, on-device playback and queue, online catalog search, Now Playing
with mini-bar.

## Must fix

1. **Dead 3-dot button in every local album header** (`Views/AlbumDetailView.swift:19-21`, `:167-180`)
   - **What this is:** The detail screen's toolbar shows an ellipsis. Albums
     pass no `menuActions` ("albums have no header menu yet"), so the button
     is `Button(action: {})` — it taps and nothing happens.
   - **Problem:** Every local album screen carries a visibly dead control,
     exactly the stray-dots complaint behind this round.
   - **Fix:** Emit the trailing `ToolbarItem` only when
     `!menuActions.isEmpty` (one `if`, nothing else changes).
   - **If we skip it:** Users keep tapping a button that does nothing.

2. **Song titles stop ~44pt short of the edge for buttons that no longer
   exist** (`Views/AlbumDetailView.swift:821-840`)
   - **What this is:** `SongRow` pads its text
     `.trailing, isDuplicate ? 58 : 44` plus another 26.67pt below, measured
     for the removed row Menu ("dots right edge 363.33pt").
   - **Problem:** The per-row 3-dot Menu is gone (long-press now), but its
     reserved strip is still there, so every title truncates earlier than
     the screen allows — on album AND playlist rows, which share the view.
   - **Fix:** Shrink the reservation to the duplicate badge's real
     footprint (badge rows only, ~12–16pt otherwise) and fix the two
     comments that still point at the deleted `rowMenu`.
   - **If we skip it:** Long titles ellipsize with a third of the row width
     sitting empty.

## Should fix

3. **Clearing custom tags rescans the whole music folder**
   (`Views/MusicViews.swift:2453-2470`)
   - **What this is:** `resetOverrides()` clears the DB overrides, then calls
     `refresh(forceScan: true)`, which walks the folder and re-parses files.
   - **Problem:** Overrides live in the database, not the files — the single
     save path right above it (`:2947-2948`) already regroups from cache
     with `refreshAfterTagEdit()` in a fraction of the time.
   - **Fix:** Call `refreshAfterTagEdit()` instead of the forced rescan.
     One line.
   - **If we skip it:** Every "clear tags" on a big library spins through
     the whole folder for no reason.

4. **38KB of notes ship inside the app bundle**
   (`AppleMusicReplica.xcodeproj/project.pbxproj:102,177,326,688`)
   - **What this is:** `Views/MusicViews2.txt` (38KB, Oct 13) is a member of
     the Resources build phase, and `ContentView.swift.orig` /
     `AppleMusicReplicaApp.swift.orig` are tracked in git.
   - **Problem:** Notes and backup copies ride into the release bundle and
     the repo; the next person diffs against a stale `.orig` and loses.
   - **Fix:** Delete the three files and their project refs. Nothing
     references their contents (verified by grep).
   - **If we skip it:** Dead weight in every install, and a stale copy
     waiting to be mistaken for the truth.

## Nice to have

Skipped (empty group by design — see Lean for the deletions).

## Verdict

Fix 1 and 2 first (both are visible on every album screen), then 3 and 4.
Nothing here loses data or crashes.

## Lean

-54KB and 0 dependencies possible: finding 4 plus the `rowMenu` deletion
already in the tree. The `HStack` left behind in `row()` now holds only the
duplicate badge and could go, but it costs nothing — left alone.

## Not checked

- Unchanged since round 1, still covered by it: Vitrine, Last.fm, Lyrics,
  artwork renderers, catalog/ranking internals, `SearchService`,
  `DatabaseStore`/`LibraryScanner` core, vendored `LNPopupController`,
  `ArtistGridKit` (except an 8-line `TrackDownloader` change, not read).
- Needs the device, not read-able from here: whether the restored inner
  search field puts search in the minimized pill; `Section` inside the
  long-press menu on the duplicate-songs path; the top-drawer fields
  against the custom chrome; tab tint on the detached search button; the
  mini bar snapping back after a barred swipe; queue-drag feel;
  save-lag timing. The `Yhandi [V2]` album is a metadata problem in the
  user's files (being redownloaded), not a code finding.
