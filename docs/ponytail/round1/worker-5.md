# Worker 5 — Explore, online catalogs, library lists, playlists

Read in full: `Views/HomeExploreView.swift`, `Views/OnlineAlbumView.swift`,
`Views/OnlineArtistView.swift`, `Views/OnlinePlaylistView.swift`,
`Views/AppleSeeAllViews.swift`, `Views/LibraryListsView.swift`,
`Views/PlaylistsView.swift`. Read-only; nothing was built or run.

**What this repo does:** Backroom, a native SwiftUI music player for iPhone. It
plays a local music folder and also searches and streams Apple/Deezer catalog
tracks, with an ArtistGrid tracker browser (community leak spreadsheets) and a
parallel online artist/album/playlist UI. This slice is the browsing half: the
Home artist grid, the tracker artist screen, the online album/artist/playlist
screens, the see-all lists, the library's Songs/Artists/Albums lists and the
user playlist screens.

**Load assumed:** one person on one iPhone, with two things that get big: an
ArtistGrid tracker (Kanye's is 9,587 rows across 48 eras) and a local library
in the thousands of songs. Everything below is judged against that, not against
many users.

## Must fix

1. **Leaving the artist page does not stop link checking**
   (`Views/HomeExploreView.swift:L468-535`)
   - **What this is:** Opening an artist starts a pass that asks the tracker's
     hosts for a playable URL for every row, four at a time, and fills the list
     in as answers arrive.
   - **Problem:** The pass runs inside a `Task` created *inside* an
     `AsyncStream`, so it is not a child of the view's `.task`. SwiftUI cancels
     the view's task when you leave; the producer task keeps going. Cancelling
     the consumer only stops the printing — all 9,587 resolutions still run,
     on the network, after the screen is gone. The comment at L458 claims the
     opposite ("cancellation … propagates into the resolve pass's TaskGroup").
   - **Fix:** Keep the producer handle and tie it to the consumer:
     `let producer = Task { … }` inside the stream closure, then
     `continuation.onTermination = { _ in producer.cancel() }`. The group
     already checks `Task.isCancelled`.
   - **If we skip it:** Backing out of a big artist quietly burns data and
     battery for minutes, and results are written into a view that no longer
     exists.

2. **Every screen update rebuilds all tracker rows, with a fresh regex per row**
   (`Views/HomeExploreView.swift:L430-466`, called from L547, L896, L928, L1133)
   - **What this is:** `catalogRows` filters the tracker into display rows,
     dropping low-quality and non-recording entries. It runs inside `body`
     (`catalog`) and again in `playableGroups()`, which the toolbar menu calls.
   - **Problem:** `isLowQuality` calls
     `range(of:options:.regularExpression)`, which compiles the pattern on every
     call, and `isRecording` builds a joined lowercase string per row. Each
     resolve result updates `checkedCount`/`resolvedURLs`, so body re-runs
     thousands of times; `catalog` then filters the 9,587 rows once per era
     (`rows.filter { $0.eraName == eraName }`), which is O(rows × eras). A
     48-era tracker is roughly 460,000 comparisons per update. That is the
     "artist page crawl" the code's own comments describe.
   - **Fix:** Build the rows once when the tracker lands and keep them in
     `@State`; group them once per body with
     `Dictionary(grouping: rows, by: \.eraName)` and pass `byEra[name]` to each
     section. Compile the bitrate regex once into a `static let`.
   - **If we skip it:** A big artist page stays slow exactly while it is doing
     the most work, and scrolling or typing keeps paying the same cost.

3. **A row tagged "320/128" is thrown away**
   (`Views/HomeExploreView.swift:L1088-1116`)
   - **What this is:** The quality filter drops rows whose bitrate is below
     192 kbps, keeping dual listings where the better decode wins.
   - **Problem:** The pattern excludes a number followed by `/` (so
     "128/320" survives) but not one *preceded* by `/`. "320/128" ends at the
     128, matches, and the entire row disappears from the tracker even though
     it has a 320 copy.
   - **Fix:** One character in the lookbehind: `(?<![\d/])`.
   - **If we skip it:** Whole songs vanish from artist pages with no error or
     hint, and the fix is invisible unless you know the tag format.

## Should fix

4. **Every queued row claims to be loading**
   (`Views/HomeExploreView.swift:L687`, L702-708)
   - **What this is:** Rows whose link is not resolved yet should show a gray
     ghost, and only the four actually in flight should show a spinner.
   - **Problem:** `markResolving` runs on each era's `onAppear` and inserts
     *every* unresolved row of that era into `resolvingIDs`. A 300-row era adds
     300 ids in one main-thread loop, and every visible row shows a spinner
     even though at most four requests exist.
   - **Fix:** Delete `markResolving` from `.onAppear`; in the resolve loop,
     insert `row.track.stableID` into `resolvingIDs` just before
     `group.addTask`.
   - **If we skip it:** Scrolling a big era does hundreds of state writes, and
     the ghost/spinner distinction never shows.

5. **An era that was already resolved shows "Checking 0/0…" until the pass ends**
   (`Views/HomeExploreView.swift:L512-536`, L711-716)
   - **What this is:** On re-entry the pass resumes only the missing rows and
     marks an era done when its new results equal its pending count.
   - **Problem:** Those counts skip rows that were resolved before. If every
     row in an era is already resolved, its queue is empty, its expected count
     is zero, and the comparison never fires; `resolvedEraNames` is only filled
     for it at the very end of the whole pass. The section shows a spinner and
     "Checking 300/300…" the entire time.
   - **Fix:** Cache the rows as in finding 2; when the first pass finishes an
     era (or its queue is empty), insert its name into `resolvedEraNames`
     immediately.
   - **If we skip it:** A resumed artist page shows a spinner over content that
     is already fully loaded.

6. **"Download Era" silently exports a partial era**
   (`Views/HomeExploreView.swift:L873-877`)
   - **What this is:** The button opens a confirmation sheet with the era's
     playable rows preselected.
   - **Problem:** It filters to rows with a resolved URL at tap time. Tap it
     while the era is still checking and the sheet lists only the few rows that
     have answered; the rest are not shown and never downloaded, with no hint.
   - **Fix:** Disable the button until `resolvedEraNames.contains(name)`, or
     pass all rows and let the sheet show "still checking" rows disabled.
   - **If we skip it:** A user asks for an era and gets a fraction of it,
     believing the download is complete.

7. **Two versions of one song share a player item id**
   (`Views/HomeExploreView.swift:L1222-1240`)
   - **What this is:** `makeItem` builds the `MediaItem` for a tracker row.
   - **Problem:** The id is `artistgrid.<sheet>.<stableID>`, but the file's own
     comment (L269-271) says 629 stableIDs repeat because two versions share
     the primary link. Both versions are on screen and in one era queue, so
     they become two `MediaItem`s with the same `id`. Current-row highlighting,
     queue dedupe and the downloader all key on that id.
   - **Fix:** Include the same disambiguator the row uses:
     `artistgrid.<sheet>.<era>.<index>.<stableID>`.
   - **If we skip it:** The player can highlight two rows at once or skip one
     version when deduping a queue or a download.

8. **The Artists list rescans every song for every artist row**
   (`Views/LibraryListsView.swift:L229-231`)
   - **What this is:** Each artist row draws a cover, found with
     `index.songs.first { $0.artistName == artist }`.
   - **Problem:** That is a linear scan per row, per body evaluation. An
     8,000-song library with 600 artists is 4.8 million name comparisons each
     time the list redraws.
   - **Fix:** Build one `[String: URL]` map in `rows` while the counts are
     being collected, and read it from there.
   - **If we skip it:** The Artists list gets slower as the library grows, and
     it is the screen people open to browse.

9. **The artist logo is read from disk inside `body`**
   (`Views/OnlineArtistView.swift:L177`)
   - **What this is:** The header shows the artist's own wordmark image when
     one was downloaded.
   - **Problem:** `UIImage(contentsOfFile: logoFile.path)` runs in the view
     body, so every re-render of the header (bio toggle, sheets, image loads)
     reads and decodes the PNG again on the main thread.
   - **Fix:** Decode once when `logoFile` is set and store the `UIImage` in
     state; render that.
   - **If we skip it:** The artist page stutters on touches that should only
     change one row.

10. **Tapping a tracker row compiles two date regexes per song in the queue**
    (`Views/HomeExploreView.swift:L1119-1168`, L1222; queue built at L1133)
    - **What this is:** A tap builds the era queue, and every item records its
      release year from the tracker's date strings.
    - **Problem:** `trackerDate` builds an `NSRegularExpression` for the month
      pattern and another for the bare year, per item. A 300-row era costs up
      to 600 regex compilations on the tap, before playback starts.
    - **Fix:** Compile both patterns once as `static let`, or store the year on
      `CatalogRow` when rows are built (finding 2 already makes that one pass).
    - **If we skip it:** Taps on a large era feel unresponsive.

11. **The two-column grids are wider than common iPhones**
    (`Views/HomeExploreView.swift:L33-37`, L98; `Views/PlaylistsView.swift:L20-23`, L35)
    - **What this is:** Artist cards and playlist tiles use two fixed 169 pt
      columns with 12 pt between them and 21.33 pt side padding.
    - **Problem:** That is 169 + 12 + 169 + 42.66 = 392.66 pt. An iPhone 14 is
      390 pt and an SE is 375 pt, so the right column is clipped by 3 and 18
      points. The grid does not scroll sideways.
    - **Fix:** Use flexible columns
      (`GridItem(.flexible(), spacing: 12)`) and let the art size itself, as
      `LibraryAlbumsView` already does.
    - **If we skip it:** The newest phone looks fine and older ones do not,
      which is the easiest bug to ship.

12. **Top Songs pages drift by 40 pt per swipe**
    (`Views/OnlineArtistView.swift:L293-335`)
    - **What this is:** Four songs per page, swiped horizontally.
    - **Problem:** Each page is `UIScreen.main.bounds.width - 40` wide, but
      `.scrollTargetBehavior(.paging)` advances by the scroll view's width
      (the full screen). Page two starts 350 pt in but the scroll moves to
      390, so the left 40 pt of the page is cut on every swipe.
    - **Fix:** Use `.scrollTargetLayout()` on the `HStack` and
      `.scrollTargetBehavior(.viewAligned)`, or make the page frame the full
      container width and pad inside it.
    - **If we skip it:** The second and third pages look broken after the first
      swipe.

13. **Screen-size math breaks in split view and Stage Manager**
    (`Views/LibraryListsView.swift:L254-257`, `Views/OnlineArtistView.swift:L325`)
    - **What this is:** Album tile width and Top Songs page width come from
      `UIScreen.main.bounds`.
    - **Problem:** On iPad split view or a resized window, the screen stays
      full-width while the app's container is narrower, so the tiles and the
      paging stride are both too wide for the space they are drawn in.
    - **Fix:** Read the container with `GeometryReader` (or
      `onGeometryChange`) at the two call sites.
    - **If we skip it:** The app only lays out correctly full-screen on one
      device class.

14. **A failed play start is silent**
    (`Views/HomeExploreView.swift:L249`, L1131-1144)
    - **What this is:** `play()` sets `playbackFailure` when a row has no URL
      and wraps the real play call in `try?`.
    - **Problem:** `playbackFailure` is never read by any view, and the `try?`
      throws away the error. A stream that refuses to start leaves the row
      looking normal, with no message.
    - **Fix:** Draw `playbackFailure` near the header (or as a status row) and
      set it in the `catch`; delete the state if the app decides playback
      errors belong to the player instead.
    - **If we skip it:** "I tapped it and nothing happened" has no explanation
      anywhere on screen.

15. **The debug "Add to Library" menu ships in every build**
    (`Views/HomeExploreView.swift:L343-362`)
    - **What this is:** An ellipsis menu that stages eras into the library
      without downloading, labelled "DEBUG · ADD TO LIBRARY".
    - **Problem:** It is not behind `#if DEBUG`, so users see a debug menu, and
      its `playableGroups()` call runs `catalogRows` before the cache check on
      every body evaluation (finding 2).
    - **Fix:** Gate the whole `ToolbarItem` with `#if DEBUG`, or delete it.
    - **If we skip it:** Shipping UI says "DEBUG", and the artist page pays for
      it on every redraw.

## Nice to have

16. **`ArtistCatalogView.hex` is dead** (`Views/HomeExploreView.swift:L947-955`)
    - **What this is:** A "#rrggbb" parser kept for a future era accent.
    - **Problem:** No caller anywhere in the tree (grepped the whole app).
    - **Fix:** Delete it. Git has it if the accent ever happens.
    - **If we skip it:** It reads like wiring that exists; the next person will
      try to use it.

17. **Two more dead view builders**
    (`Views/OnlineArtistView.swift:L413-430`; `Views/AppleSeeAllViews.swift:L114`, L196-225)
    - **What this is:** `OnlineArtistView.essentialCard` and
      `AppleCardsSeeAllView.Style.square` plus its `.square` cell branch.
    - **Problem:** Nothing constructs either. The essentials section uses
      `pageAlbumCell`, and every see-all call site passes `.video` or `.circle`.
    - **Fix:** Delete all three; about 45 lines.
    - **If we skip it:** Two ways to draw an album card that will drift apart.

18. **Write-only state and a pointless binding**
    (`Views/OnlineArtistView.swift:L36`, L866-890)
    - **What this is:** `logoFetcher` is assigned but never read or cancelled;
      `warmups` is assigned then discarded with `_ =`.
    - **Problem:** The intent was to keep the tasks alive, but a stored task
      that is never used is the same as not storing it, and neither is
      cancelled when the page closes.
    - **Fix:** Drop `logoFetcher` and call the detached task without a binding;
      if cancellation matters, use `.task` instead of `Task.detached`.
    - **If we skip it:** Two lines imply lifecycle handling that does not exist.

19. **Small helpers copied across this slice**
    - **What this is:** The 12×12 "E" badge appears in `OnlineArtistView`
      (L~370), `AppleSeeAllViews` (L~300) and a variant in `LibrarySongsView`;
      `year(from:)` appears in `OnlineArtistView` and `AppleCardsSeeAllView`;
      `time(_:)` repeats duration formatting already in `LibraryListsView` and
      `LocalArtistCatalogView`; `start(shuffled:)` + `play(at:)` are repeated in
      `OnlineAlbumView`, `OnlinePlaylistView` and `PlaylistDetailView`.
    - **Problem:** The copies must change together and already differ (badge
      styling, title line limits).
    - **Fix:** One `ExplicitBadge` view, one `ApplePageCard.year`, one duration
      formatter on `MediaItem`, one `PlayableQueue` helper for the four start
      methods.
    - **If we skip it:** A style or a rule changes in one screen and not the
      others.

20. **Stale comments describe code that is no longer there**
    - **What this is:** `ArtistCatalogView`'s header says every link is resolved
      up front; `OnlineArtistView`'s header says Essential Albums is "the two
      oldest full-lengths"; `resolveConcurrency`'s comment says 8 concurrent,
      the constant is 4.
    - **Problem:** These are the comments the next reader trusts first.
    - **Fix:** Update the three comments to the per-era pass, the page shelf and
      four at a time.
    - **If we skip it:** The next change is made against the wrong model.

Left out: about six smaller items (style-only inconsistencies, a one-line
`Text(" ")` spacer, and preferring `localizedStandardCompare` in one sort).

**Verdict:** Fix findings 1 and 2 first — the runaway resolve pass and the
per-render row rebuild are what make big artist pages expensive. The rest is
correctness and polish.

**Lean: -120 lines, -0 dependencies possible.**

**Not checked:** nothing was built or run, so the paging/clipping claims are
read from the layout math, not a device. Only these seven files were read; the
other slices own the player, stores, search and album detail code.
