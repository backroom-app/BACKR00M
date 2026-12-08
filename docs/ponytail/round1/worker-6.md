# Ponytail audit — worker 6 (views: chrome, search, stats, modules)

**Slice:** `PlaceholderViews.swift`, `ModulesView.swift`, `ToolbarChrome.swift`,
`ArrowPopover.swift`, `PanacheDirect.swift`, `LNPopupSkipInstaller.swift`,
`MenuLabView.swift`. All read in full.

**Load assumed:** one person on their own iPhone (project also declares iPad),
a local library of a few thousand tracks, up to 50k play-history rows, and a
handful of installed search modules.

`What this repo does:` This is Backroom, a music player for iOS: a SwiftUI shell
around a local music library (imported through the Files app), online catalog
search, streamed playback with an LNPopup-style now-playing bar, animated
artwork and Metal backdrops, and a stats page backed by play history and
Last.fm. The files in this slice are the library/stats/search screens, the
toolbar chrome, the swipe-to-skip gesture on the player, the module manager,
and a Metal shader bridge.

## Must fix

1. **The skip layer swallows the player's buttons in landscape**
   (`LNPopupSkipInstaller.swift:L58-68`, `L84-90`, `L184-190`)
   - **What this is:** A transparent view sits over the top of the player and
     owns the horizontal swipe that skips tracks. Its touch area is a fixed
     552 pt tall band traced from a portrait iPhone.
   - **Problem:** The app allows landscape (`Info.plist` lists both landscape
     orientations). On a 390 pt tall landscape screen the band is taller than
     the whole player, and `hitTest` returns that view for every point except
     the right-hand artwork column. Taps on play/pause and the scrubber go to
     the swipe recognizer instead of the buttons, so the transport stops
     responding after rotating the phone. The same happens in a short iPad
     window.
   - **Fix:** Let the player pass the top of the transport row (it already
     knows the layout) into `SkipSwipeAnchor`, and return `nil` from `hitTest`
     for `point.y >= controlTop`. One new stored value and one guard; the
     552 pt band stays for portrait.
   - **If we skip it:** Rotating the phone (or a split-screen iPad) leaves a
     playing track with dead controls.

2. **Share can be dropped when it is tapped from a menu or over a sheet**
   (`PlaceholderViews.swift:L1180-1203`; call sites `L1275`, `L2121`, `L2143`,
   `L2194`)
   - **What this is:** `ShareKit.present` builds a `UIActivityViewController`
     and presents it on the window's root controller, immediately, from the
     button's action.
   - **Problem:** The app already defers Add-to-Playlist from a context menu,
     with a comment saying a menu's own dismissal cancels a same-tick
     presentation (`L1564-1570`). Share does the opposite: it presents in the
     same tick. It also ignores anything the root is already presenting, so
     Share inside the Queue's album/artist sheets presents on a controller
     that is already showing a sheet. The share sheet can flash and vanish, or
     not appear at all.
   - **Fix:** In `ShareKit.present`, walk
     `while let next = top.presentedViewController { top = next }`, use
     `top.view` for the iPad anchor, and present inside
     `DispatchQueue.main.async`. One function, every call site fixed.
   - **If we skip it:** A user taps Share and nothing happens, in exactly the
     places the app offers it.

## Should fix

3. **Every keystroke fans out to every search module**
   (`PlaceholderViews.swift:L1571-1668`)
   - **What this is:** `SearchView.apply` runs the local index and the native
     catalog (which waits 300 ms and ignores queries under 2 characters), then
     starts a task that searches every installed non-playback module.
   - **Problem:** The module branch has no debounce and no minimum length. A
     single typed character starts a request to every source even though the
     rest of the screen shows nothing; typing "hello" starts five fan-outs.
     Community sources rate-limit, and the catalog's own comment names
     Apple's ~20 requests/minute budget.
   - **Fix:** Require `trimmed.count >= 2` before the module branch, and put a
     `try? await Task.sleep(nanoseconds: 300_000_000)` plus a
     `guard !Task.isCancelled` at the top of `searchTask`. The previous task is
     already cancelled, so only the last query in a burst reaches the network.
   - **If we skip it:** Sources get hammered while typing and start returning
     errors or empty sections.

4. **Go to Album can open the wrong album**
   (`PlaceholderViews.swift:L716-721`, used by `trackDotsMenu` at `L725`)
   - **What this is:** The search for the track's local album compares only the
     album title, case-insensitively.
   - **Problem:** Two albums with the same title (two "Greatest Hits", one per
     artist) return the first one. A track from the second album opens the
     first artist's album.
   - **Fix:** Match by membership first —
     `library.albums.first { $0.tracks.contains { $0.id == track.id } }` — and
     keep the title comparison only as a fallback.
   - **If we skip it:** The wrong album opens from the stats and search row
     menus.

5. **Play Last is missing from the album menu**
   (`PlaceholderViews.swift:L403-445`; `PlaybackCoordinator.playLast` at
   `Backend/Playback/PlaybackCoordinator.swift:L944`)
   - **What this is:** The menu's own comment promises Play, Play Next, Play
     Last and Shuffle; the menu renders Play, Play Next and Shuffle.
   - **Problem:** Long-pressing an album shows no Play Last, and `playLast` has
     no caller anywhere in the app, so forty lines of queue insertion are
     unreachable.
   - **Fix:** Add one button after Play Next:
     `Button { player.playLast(album.tracks) } label: { Label("Play Last", systemImage: "text.line.last.and.arrowtriangle.forward") }`.
     (Or delete `playLast` and correct the comment, if the item is unwanted.)
   - **If we skip it:** A documented menu item is silently absent and the code
     behind it stays dead.

6. **Grid cells are sized from the screen, not the window**
   (`PlaceholderViews.swift:L354-355`, `L832`, `L910`, `L1057`)
   - **What this is:** Library and stats grids compute their cell width from
     `UIScreen.main.bounds.width`.
   - **Problem:** In iPad Split View or Stage Manager the window is narrower
     than the screen, but the cells are still sized for the full screen, so the
     grid overflows and clips. The project declares iPad support.
   - **Fix:** Measure the actual container (`GeometryReader` or
     `onGeometryChange`) and compute the cell from that width.
   - **If we skip it:** Library and Stats grids break in every resized iPad
     window.

## Nice to have

7. **`ArrowPopover.swift` is unused** (`Views/ArrowPopover.swift:L1-75`)
   - **What this is:** A UIKit popover wrapper, its host controller and its
     delegate.
   - **Problem:** Nothing instantiates it; Track Info now uses SwiftUI's
     `.popover(item:)`. Its `onExpand` hook is never wired either.
   - **Fix:** Delete the file.
   - **If we skip it:** 75 lines of a second popover implementation to read and
     maintain.

8. **`HomeView` and `navButton` are dead**
   (`PlaceholderViews.swift:L475-479`, `L239-246`)
   - **What this is:** An empty Home screen struct and a nav-row button helper.
   - **Problem:** The Home tab shows `HomeExploreView`, and every library row
     uses `NavigationLink`; neither symbol has a call site.
   - **Fix:** Delete both.
   - **If we skip it:** Two unused views imply features that are not there.

9. **Two toolbar helpers are never called**
   (`ToolbarChrome.swift:L125-127`, `L140-144`)
   - **What this is:** `ToolbarContent.sharedChromeVisibility` and the no-argument
     `ToolbarContent.usesToolbarBackgroundSetting()`.
   - **Problem:** Only the `View` overload
     `usesToolbarBackgroundSetting(scrolledDown:)` is used. These two look like
     the intended API for per-item visibility but have no call site.
   - **Fix:** Delete both; the used modifier stays.
   - **If we skip it:** A future reader wires one up and expects a change that
     never happens.

10. **The skip closures are stored and never called**
    (`LNPopupSkipInstaller.swift:L87-88`, `L189-190`, `L217-218`;
    `ContentView.swift:L868-869`)
    - **What this is:** `onNext`/`onPrevious` are passed from ContentView through
      `SkipSwipeAnchor` into the recognizer.
    - **Problem:** A committed swipe is delivered through `commitToken` and
      handled in `NowPlayingView`; the recognizer never invokes these
      closures.
    - **Fix:** Delete the two properties, the two parameters and the two
      arguments passed at the call site.
    - **If we skip it:** Misleading plumbing suggests a second commit path.

11. **The same helper bodies are copied**
    (`PlaceholderViews.swift:L466-471`, `L748-753`, `L1565-1570` for the
    deferred playlist sheet; `L455-460` and `L2395-2402` for shuffle-play;
    `ModulesView.swift:L174-203` for install)
    - **What this is:** Three identical `presentAddToPlaylist` functions, two
      shuffle-start functions, and two install flows that differ only in the
      registry call.
    - **Problem:** The menu-dismissal workaround is copied three times, so a
      future fix has to find all three.
    - **Fix:** One file-scope `presentAddToPlaylist(_:)`, one
      `start(_ tracks:shuffled:)`, and one `ModulesView.install(urlString:)`.
    - **If we skip it:** About 30 duplicated lines and three places to fix the
      next presentation bug.

12. **The song row builds the same menu twice**
    (`PlaceholderViews.swift:L1915-1938`)
    - **What this is:** The `if let dotsAlbum` and `else` branches construct
      almost identical `NativeDotsMenu`s.
    - **Problem:** Only `hasAlbum` and `onGoToAlbum` differ, so every change to
      the menu must be made twice.
    - **Fix:** Compute `let dotsAlbum = albumForSong(song)` once and build one
      menu with `hasAlbum: dotsAlbum != nil` and an `onGoToAlbum` that checks
      the optional.
    - **If we skip it:** About 14 lines and a place for the two menus to drift.

13. **A tapped suggestion searches twice**
    (`PlaceholderViews.swift:L1815-1822`)
    - **What this is:** `suggestionRow` sets `query = term` and also calls
      `catalog.search(term)` directly; the `onChange(of: query)` then calls
      `apply(term)`, which searches again.
    - **Problem:** Every suggestion tap issues two catalog searches and two
      module fan-outs; the second cancels the first. The result is correct, the
      work is not.
    - **Fix:** Remove the direct `catalog.search(term)` and let `onChange` do
      it.
    - **If we skip it:** Double network work on every suggestion tap.

`MenuLabView.swift` and `PanacheDirect.swift` were read in full and had no
findings; the module manager has only the duplication noted above.

`Verdict:` Two real user-facing bugs (landscape controls, share presentation)
and a search fan-out worth fixing; the rest is about 150 lines of dead or
duplicated view code.

`Lean: -~150 lines, 0 dependencies possible.`

`Not checked:` The backend, playback engine, search providers, packages and
tests belong to other slices. Nothing was built or run (read-only, no
terminal), and no device or simulator was used.
