# Architecture

A short map of the main subsystems, written from the code on Nov 10 2026.
`PROJECT.md` has the per-file inventory; `docs/DEBUG-HOOKS.md` has the launch
hooks used to measure all of this. Paths are under `Backroom/`.

## Shape of the app

- `BackroomApp.swift` is `@main`. It shows `ContentView` (or
  `MenuLabView` under `-AMR-menu-lab`).
- `ContentView.swift` is the root `TabView` (Home, Stats, Library, Create,
  Search) and owns the LNPopup presentation of the mini bar and Now Playing.
  The bar's own pieces (buttons, docking watch, progress feed) are in
  `Views/PopupBar.swift`.
- `LaunchHooks.swift` holds the hands-off test hooks that need the tab, the
  player or the popup (`docs/DEBUG-HOOKS.md` is their index). ContentView
  calls it once, last, from its launch `.task`.
- `Backend/MusicBackend.swift` is the composition root: it builds the shared
  `PlaybackCoordinator` and wires its hooks (`streamResolver`, started-hook) to
  the resolver, modules, lyrics and scrobbling.
- `Core/` holds the logic that needs only Foundation. The root `Package.swift`
  builds it on Linux as `BackroomCore` (`scripts/core-package.sh`); the app
  compiles the same files.
- Everything under `Backend/` is non-UI and talks in the plain `Sendable`
  models of `Core/Models/MusicModels.swift` (`MediaItem`, `TrackSource`).
  Everything under `Views/` is on screen.
- Most services are `@MainActor` singletons (`X.shared`). Work that must not
  block the main thread is `nonisolated static` (see the remap index below).

## Where the screens live

One screen (or one shared piece) per file. `Views/`:

| File | What |
|---|---|
| `HomeExploreView.swift` | Home tab: the ArtistGrid artist grid. |
| `ArtistCatalogView.swift` | One artist's tracker page and its era download confirmation. Also pushed from the queue. |
| `RadioView.swift` | Stats tab (`RadioView` is its historical name) with its chrome/swipe state objects. Its page swipe is `HorizontalPageSwipe.swift`, its page dots `StatsPageDots.swift`. |
| `LibraryView.swift` | Library tab: `LibraryChromeState`, `LibraryView`, `LibraryRow` and the row editor. |
| `LibraryListsView.swift`, `PlaylistsView.swift`, `FavoritesView.swift` | Library drill-downs. |
| `SearchView.swift` | Search tab. |
| `LocalAlbumView.swift` | Library album page (feeds the traced `AlbumDetailView`), `AlbumDownloadIcon` (its ring reads `AlbumDownloads.phase` and `.fraction`, like the album page). |
| `ArtworkView.swift` | `ArtworkView` (every cover) and `ArtworkLoader` (bar image bake, placeholder). |
| `TagEditorPopoverView.swift`, `AlbumMergerView.swift`, `TrackInfoPopoverView.swift` | Editors and info presented from album pages and menus. |
| `QueueListView.swift`, `UpNextList.swift` | Now Playing's queue/history overlay and its Up Next rows. |
| `LyricsPane.swift` | The lyrics pane in that overlay. |
| `LyricsPopovers.swift` | The meaning sheet and popover, the Genius button, the offset popover. |
| `AttachLyricsSheet.swift` | The attach-lyrics sheet. |
| `ShareKit.swift`, `NativeDotsMenu.swift`, `MenuHealth.swift` | Shared UIKit helpers: share sheet from menu actions, the three-dot menu button, context-menu repair after a popup transition. |
| `Settings/BackendSettingsView.swift` | The Settings sheet. |
| `Settings/ArchiveView.swift`, `TrimManagerView.swift`, `ArtworkManagerView.swift`, `DirectoryListingView.swift`, `RoadmapView.swift` | Screens Settings pushes. |
| `Settings/DebugEraStaging.swift` | TEMP DEBUG era staging (an extension of the Settings view). Delete the file, its Section and its two `@State` flags together. |

Rules that used to live on views and are now plain types under `Backend/`
(the first three have tests in `BackroomTests/`):

- `Backend/Tracker/TrackerRules.swift`: how a tracker row is read (recording
  and quality filters, title/artist/year/cover). Shared by the artist page and
  the era staging.
- `Backend/Local/AlbumMergeSuggestions.swift`: which library albums look like
  one album split in two. Shared by Settings and the merger.
- `Backend/Search/RecentSearches.swift`: the recent-search list rules.
- `Backend/Modules/ModuleSearchFanout.swift`: `ModuleRegistry.searchSections`,
  the concurrent per-module search with its 12 s timeout.

## State: who owns what

- Services own app state and are `@MainActor` singletons. Views observe them
  with `@ObservedObject private var x = X.shared` and call their methods;
  nothing is injected through the environment. The player is always
  `MusicBackend.shared.player`.
- `ContentView` owns the selected tab, the search text and focus, whether the
  popup is open, and the latch that keeps Now Playing mounted.
- A screen owns its own presentation state (`@State` booleans and items for
  its sheets, popovers and alerts).
- Toolbar fades use small shared objects (`LibraryChromeState`,
  `StatsChromeState`, `StatsSwipeState`) instead of `@State` on the screen, so
  only the toolbar items re-render. `PlaybackClock` and
  `PopupBarMinimizationWatch` exist for the same reason: observe the fast
  thing in the smallest view that needs it.
- The two persisted UI lists are `@AppStorage` in the view that uses them
  (`amr.libraryRowOrder.v1` in LibraryView, `amr.recentSearches.v1` in
  SearchView); owner switches are in `Backend/ModSettings.swift`.

## Presentation

- No central router. Each screen declares its own `.sheet` / `.popover` /
  `.alert` next to the state that drives it. The only app-level cover is
  ContentView's `fullScreenCover(item: $autoAlbum)`, used by the autoalbum
  launch hook.
- Settings is the same `BackendSettingsView` sheet, presented separately by
  Home, Stats and Library from their toolbar ellipsis.
- "Add to Playlist" opens only through `AddToPlaylist.present(items)`
  (`Views/Library/PlaylistsView.swift`). It shows the half-height
  `AddToPlaylistSheet` through `HostedSheet` (`Views/Shared/SheetHeights.swift`)
  from the controller on top of everything, so it opens from menus, Search,
  Now Playing and over another sheet. No screen keeps its own sheet for it: a
  screen's own `.sheet` set from a menu action was cancelled by the menu
  closing, and a screen already showing a sheet could not show a second one
  (`scripts/tests/add-to-playlist-one-path.test.sh`).
- Shared alert pairs are view modifiers (`albumDeleteAlerts` in
  `Views/AlbumActionMenu.swift`).
- Tabs are `AppTab` in `ContentView.swift`. Apart from a tap, the tab is
  only set by the Create sign-in callback (`onOpenURL`) and, at launch, by
  `LaunchHooks.tab`.

## Playback

`Backend/Playback/PlaybackCoordinator.swift` owns "what is playing": the
AVPlayer, queue, audio session, lock screen info, remote commands, crossfade,
speed, sleep timer and session restore.

Starting a track, in order:

1. `play(_:queue:)` bumps `playGeneration`; every later await checks it so a
   newer tap cancels an older one.
2. `playbackURL(for:)` picks the audio, offline first:
   downloaded copy from the remap index, then a title+artist fallback match
   over local files, then the preload disk cache (`PreloadStore`), then an
   already-resolved link, and only then `streamResolver`.
3. `streamResolver` (set in `MusicBackend`) calls
   `Backend/Search/PlaybackResolver.swift`: catalog rows (Apple, Deezer) only
   license a 30 s preview, so the row is matched to a full-length source
   through a module. The row keeps the catalog metadata; only the source swaps.
4. `startEngine` builds the player item. `StreamAssetLoader.swift` and
   `RangedDownload.swift` exist because YouTube's CDN refuses requests
   AVFoundation makes on its own (no `Range`, open-ended ranges); the loader
   feeds AVFoundation closed-range chunks.
5. The periodic tick publishes position through `PlaybackClock` (its own
   object, so a 0.2 s tick does not invalidate `ContentView`).

Preloading: `PreloadStore` keeps disk copies of the previous, current and next
streamed songs in Caches (never Documents, which is the library folder).
`PlaybackSessionStore` persists the queue and position for relaunch.

Timing: `[AMR][timing]` lines (Debug) give tap to URL, engine start and
audible. Drive them with `AMR_PLAYTEST` / `AMR_SEARCHTEST`.

## Library, database and downloads

- `Backend/Local/DatabaseStore.swift` owns `Documents/Library Database.json`.
  Launch reads it first so the library shows instantly; `LibraryScanner` then
  re-parses only files that are new or whose modification date changed.
  `MediaLibrary` publishes the albums/songs the views read.
- `OfflineDownloadManager` (same file) downloads streamed tracks into
  Documents so they become ordinary library files. `AutoLibraryDownloader`
  drives it for the "Auto Download Library" setting.
- **The remap index** is how a streamed row finds its downloaded file:
  remote id to local path, stored in UserDefaults under `amr.offlineRemap.v1`.
  Things to know before touching it:
  - Paths are stored absolute but the container id changes on reinstall, so
    `loadRemap()` rebases every path onto the current Documents folder.
  - The rebased map is memoized (`remapCache`); rebuilding it per lookup cost
    about 1 s of main thread per song start. Every write goes through
    `storeRemap`, which clears the cache.
  - Writes are read-modify-write under `remapLock`. The functions are
    `nonisolated static` so the playback path can call them from any actor.
  - `recordFallbackMatch` records a title+artist match to the owner's own
    file; it is a match, not a download.

## Search

`Backend/Search/SearchService.swift` (see its header for the six design rules).
One search:

1. Fan out concurrently to every provider in `CatalogProviders.swift` /
   `SearchProvider.swift` (Apple/iTunes, Deezer, Audius, the module source),
   each with a hard timeout; a provider that keeps failing is benched briefly.
2. In parallel, `AppleSearchRanking` fetches Apple's own ranked page and
   `AppleStoreLookup` turns its ids into rows. Apple's order is the spine of
   the list because it is the only source that ranks songs, albums, playlists
   and artists together.
3. `CatalogMerge.merge` collapses the same recording from several sources into
   one row (`matchKey`: normalized title + leading artist). The row is chosen
   on metadata; the audio source is chosen separately by `audioOrder`.
4. `rank` orders merged rows by the ranking authority, then `demoteVariants`
   pushes a remix/live/sped-up cut below its plain twin when both are present.
5. Results publish twice (songs first, albums second) and are cached
   last-known-good per query.

`AppleSearchSuggestions` supplies suggestions and album facts
(`AlbumFactsStore` caches them). `LocalSearchIndex` covers the user's library.
`BackroomTests/SearchLogicTests.swift` pins the merge key, variant
demotion and Library row order.

## Modules (JS engine)

- `Backend/Modules/ModuleEngine.swift` hosts 8SPINE modules in JavaScriptCore:
  plain JS scripts that return an object with `searchTracks`,
  `getTrackStreamUrl` and so on. The host injects `fetch`, `AsyncStorage` and
  `console`. One `JSContext` per module, with the storage namespace bound
  natively, so one module cannot read another's stored credentials.
- The engine is main-actor only (JSContext is not thread-safe); network runs
  natively off the JS thread.
- `ModuleRegistry.swift` owns the catalog and installed modules: fetches
  scripts, keeps them in Application Support/Modules, loads them into the
  engine and exposes them to search, stream resolution and animated artwork.

## Animated covers

Two separate consumers of Apple's motion artwork:

- `Backend/Artwork/AnimatedArtworkService.swift`: lock screen. Resolves the
  track to an Apple album id (iTunes Search), asks the artwork module for the
  album's editorial video, downloads and crops it, and builds an
  `MPMediaItemAnimatedArtwork` that `PlaybackCoordinator` attaches on each
  now-playing push. Any failure falls back to the static cover.
- `Views/AnimatedCover.swift`: in-app covers via the `.animatedCover(...)`
  modifier laid over the static cover. At most 4 play at once in grids
  (`AnimatedCoverPool`); the album page cover is exempt. `amrCoverLog` traces
  its lifecycle into `Documents/amr-tx.log` (Debug).

`LyricVideoRenderer` / `LyricClipRenderer` bake lyric video for the lock
screen; `Vitrine/` is the ported fullscreen now-playing engine.

## Now Playing transition (LNPopup)

- The mini bar and the Now Playing sheet are LNPopupUI's (`Packages/`,
  vendored and **patched**: see the warning in `project.yml` before updating).
- `amrFrameworkTransition` in `Views/PopupTransition.swift` is currently
  `true`: LNPopup's built-in iOS 26 content transition runs the flight and the
  app's own flight machinery stands down. The live path is therefore LNPopup's
  animators. Measure it with `Documents/amr-tx.log`.
- Still in the tree for the `false` setting: `PopupTransitionProgress` (the
  tick-driven progress), `GlassMorph.swift`, `SharedGlassController.swift`,
  `ArtMorphController.swift` and
  `Views/NativeMorphDriver.swift` (declares end states inside LNPopup's own
  `UIViewPropertyAnimator` through the `_AMRNativeMorphJoin` seam patched into
  `LNPopupController.mm`). Do not delete these as dead code without asking:
  they are the previous choreography, kept on purpose.
- `Views/BackdropEngine.swift` / `BackdropRenderer+Analysis.swift` / `AppleBackdropView.swift` / `BackdropTuning.swift` /
  `NativeBackdrop.swift` / `PanacheDirect.swift` draw the animated backdrop. Their numbers are device-measured.

## Conventions worth keeping

- `project.yml` is the only source of the Xcode project. Every build makes
  `Backroom.xcodeproj` from it with `xcodegen generate` (CI, sign-install.sh,
  app-typecheck.sh); the project is not in git, so adding or removing a file
  needs no project edit.
- One screen or one shared piece per file, named for its main type. A screen
  Settings pushes goes in `Views/Settings/`. Logic that does not need a view
  (parsing, filtering, list rules) goes under `Backend/` as a plain type, not
  as statics on the view.
- Debug-only code goes behind `#if DEBUG`; timing lines go through
  `amrTimingLog`, launch milestones through `LaunchProbe.mark`.
- Owner-facing switches live in `Backend/ModSettings.swift`.
- One commit per fix.
