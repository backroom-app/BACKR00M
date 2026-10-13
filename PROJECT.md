# AppleMusicReplica — what this project is, and what every file does

A SwiftUI rebuild of the Apple Music app for **iOS 26 / 27**, traced from Apple's
own pixels and bytes rather than redesigned. Single app target,
`AppleMusicReplica`, plus four vendored packages under `Packages/`.

- **Deployment target** iOS 26.0, built against the iPhoneOS 26.2 SDK, Swift 6
  (`-swift-version 6`, whole-module optimisation in Release).
- **No Apple Music account.** Catalog search, artwork and previews come from
  key-free providers (iTunes Search / store lookup, Deezer, Audius, YouTube
  Music), and the user's own files come from a local library scan.
- **Traced, not guessed.** The UI is measured against reference screenshots and
  SVGs; every shipped constant carries a provenance comment. `CHECKLIST.md` is
  the rulebook and is worth reading before changing anything numeric.

---

## 1. Repo layout

```
AppleMusicReplica.xcodeproj   generated from project.yml by xcodegen, then hand-patched
project.yml                   xcodegen input; `sources: - AppleMusicReplica` (whole dir)
AppleMusicReplica/            the app target
  Backend/                    everything that is not a View
  Views/                      everything on screen
  Vitrine/                    ported animated now-playing engine
  Resources/                  bundled JS modules + Apple's Panache metallib
Packages/                     vendored SPM packages (LNPopupUI + friends, ArtistGridKit)
scripts/                      device install and pixel-comparison rigs
re/ reverse/                  reverse-engineering notes and decoders
*.md                          planning docs (see §5)
```

### Build / install

```bash
# device (Release, signs with the sideload profile, installs, launches)
AMR_SKIP_METAL=1 ./scripts/sign-install.sh          # ~4 min, run it detached

# simulator (compile check only)
xcodebuild -project AppleMusicReplica.xcodeproj -scheme AppleMusicReplica \
  -destination 'generic/platform=iOS Simulator' -configuration Debug build \
  CODE_SIGNING_ALLOWED=NO
```

**Adding a file is a two-step job.** The app target's sources are listed
explicitly in `project.pbxproj`; it is *not* a filesystem-synced group, so a new
`.swift` file must be added to `project.pbxproj` by hand (PBXBuildFile,
PBXFileReference, the group's `children`, and the Sources build phase) or by
running `xcodegen generate`. Two red builds have already come from forgetting
this.

---

## 2. App target — root

| File | LOC | What it is |
|---|---|---|
| `AppleMusicReplicaApp.swift` | 204 | `@main`. Also carries two sideload-only debug hooks: `amrInstallStallWatchdog()` (watchdog for a stalled launch) and `amrInstallCrashHandler()`, plus `-vitrineSelfTest=` / `-vitrinePlay=` / `-AMR-stall` / `-AMR-crash` launch arguments. |
| `ContentView.swift` | 493 | The root `TabView`: Home, Radio, Library, Search, with `.tabBarMinimizeBehavior(.onScrollDown)`. Owns the **tab-bar setting** (`Tab(role: .search)` vs a plain tab), the LNPopupUI presentation of the mini bar + Now Playing, and `snapshotTab` (a launch-argument hook that opens straight onto a tab). |
| `Models.swift` | 160 | The original traced value types: `Song`, `Album`, `AlbumSection` (+ `Album` helpers). Older than `MediaItem`; still used by the traced screens. |
| `Theme.swift` | 53 | `Palette`, `Color(hex:)`, and small `View` conveniences. The app is dark-mode only. |
| `PlaybackState.swift` | 10 | Tiny `ObservableObject` holding playback state for views that must not observe the whole coordinator. |
| `BackdropBlurMask.swift` | 174 | Blur-mask geometry used by the backdrop pipeline. |
| `BackdropLUT.swift` | 1180 | The decoded backdrop model: `BackdropBlob` and `BackdropLUT` — the colour lookup table and gaussian-blob description reproduced from Apple's own render. |
| `ImpressionistPalette.swift` | 790 | Colour extraction from artwork (`ImpressionistPalette`, `ImpressionistColorCount`) — feeds tinted backgrounds and the animated artwork. |

---

## 3. App target — `Backend/`

### `Backend/` root

| File | LOC | What it is |
|---|---|---|
| `ModSettings.swift` | 121 | **Owner-facing feature switches**, UserDefaults-backed: lock-screen lyrics, pinned animated cover, tick-free art morph, hide-toolbar-background, connected/separate search tab. `connectedSearchTab` cannot be applied live, so setting it quits the app (`relaunchForTabRoleChange`) — and it now flushes to disk first, because `exit(0)` does not run UserDefaults' own flush. |
| `MusicBackend.swift` | 178 | The app-wide backend singleton: owns the playback coordinator, scrobble service and friends, and exposes `warmUp()` (one Last.fm auth + flush of queued scrobbles at launch). |

### `Backend/Artwork/`

| File | LOC | What it is |
|---|---|---|
| `AnimatedArtworkService.swift` | 530 | Resolves and caches animated album artwork (Apple's motion art). |
| `ArtworkCache.swift` | 185 | Disk/memory artwork cache + `ArtworkDiary` (a log of what was fetched, used when debugging missing covers). |
| `BakeSelfTest.swift` | 52 | Self-test for the artwork "bake" path — asserts the renderer produces what it should before the app relies on it. |
| `LyricClipRenderer.swift` | 740 | Renders a lyric line as a clip for the lock screen / animated artwork. |
| `LyricVideoRenderer.swift` | 1750 | The heavy one: renders timed lyric **video** (Metal/CoreImage), plus `LyricVideoStore` for the results. |

### `Backend/Audio/`

| File | LOC | What it is |
|---|---|---|
| `LyricLockScreenService.swift` | 191 | Puts the current lyric line on the lock screen in place of the static artwork (the "lock-screen lyrics" setting), switching as the song plays. |

### `Backend/LastFM/`

| File | LOC | What it is |
|---|---|---|
| `LastFMClient.swift` | 307 | `actor` talking to Last.fm: auth, `track.scrobble`, `nowplaying`; `FMResponse` is the envelope. |
| `LastFMSettings.swift` | 33 | API key + shared secret, UserDefaults-backed. |
| `ScrobbleService.swift` | 165 | Decides *when* to scrobble, queues offline scrobbles, and retries them. |

### `Backend/Local/` — the on-device library

| File | LOC | What it is |
|---|---|---|
| `LibraryScanner.swift` | 444 | Walks the media directory and reads tags. |
| `DatabaseStore.swift` | 185 | `Library Database.json` — the scan result, plus missing-track detection. |
| `MediaLibrary.swift` | 342 | The observable library: albums, artists, songs; `LocalAlbum`; canonical album ordering (disc → track → title) because the raw scan order was scrambled. |
| `ArtworkStore.swift` | 601 | Find/replace/regenerate album artwork inside the user's files, including `ArtworkStore.AlbumArtworkOptions`. |
| `FavoritesStore.swift` | 30 | Starred tracks. |
| `PlayHistoryStore.swift` | 61 | Recently played (`PlayHistoryEntry`). |
| `PlaylistStore.swift` | 126 | User playlists (`UserPlaylist`). |
| `LocalSearchIndex.swift` | 39 | In-memory index over the local library for instant local search. |

### `Backend/Lyrics/`

| File | LOC | What it is |
|---|---|---|
| `LyricsService.swift` | 1174 | Fetches time-synced lyrics from several free providers and normalises them; no accounts needed. |
| `TTMLParser.swift` | 164 | Parses Apple's TTML lyric format into `Lyrics`/`LyricLine`/`LyricWord`. |

### `Backend/Models/`

| File | LOC | What it is |
|---|---|---|
| `MusicModels.swift` | 137 | The shared model layer: `MediaItem`, `TrackSource`, `LyricWord`, `LyricLine`, `Lyrics`, `ScrobbleItem`. `MediaItem` is `Codable`, which is why it can be persisted (e.g. as the pinned-artwork track). |

### `Backend/Modules/` — the plug-in system

| File | LOC | What it is |
|---|---|---|
| `ModuleEngine.swift` | 678 | Runs JavaScript modules in a `JSContext`, with a bridge for search/stream calls. |
| `ModuleModels.swift` | 85 | The module ABI: `ModuleTrack`, `ModuleSearchResult`, `ModuleStreamResult`, `ModuleSetting`, `ModuleInfo`. |
| `ModuleRegistry.swift` | 426 | Installs, enables and stores modules; publishes them to the search UI. |

### `Backend/Playback/`

| File | LOC | What it is |
|---|---|---|
| `PlaybackCoordinator.swift` | 1138 | The player. Owns the `AVPlayer`, queue, shuffle/repeat, `play(_:queue:startAt:)`, `startEngine(for:url:startAt:)`, `togglePlayPause`, `seek`, and session persistence/restore. |
| `StreamAssetLoader.swift` | 423 | `AVAssetResourceLoaderDelegate` that resolves and serves streaming audio (and handles the providers' redirects and headers). |
| `PlaybackResolver.swift` | 330 | Turns a catalog item into a playable URL: tries providers in order, falls back through the quality ladder. |
| `PlaybackSessionStore.swift` | 89 | Persists the session (`SavedPlaybackSession`: track, queue, position) so a relaunch resumes exactly where it stopped. |
| `PlaybackClock.swift` | 17 | Ticking clock used by progress UI so views do not observe the whole coordinator. |
| `AudioEnvelope.swift` | 117 | Decodes a coarse waveform envelope from the stream, for the seek bar. |
| `NowPlayingArtwork.swift` | 260 | Publishes artwork to `MPNowPlayingInfoCenter`, including the animated variant (`NowPlayingAnimatedArtwork`, `NowPlayingArtworkStore`). |
| `SystemVolume.swift` | 60 | Reads/writes the system output volume via `MPVolumeView`. |

### `Backend/Search/`

| File | LOC | What it is |
|---|---|---|
| `SearchService.swift` | 799 | The search orchestrator: fans a query out to providers and modules, merges, and publishes grouped results. |
| `CatalogProviders.swift` | 1077 | The key-free catalog providers: `ITunesProvider`, Apple playlist/artist-page fetching (`AppleArtistPage`, `AppleArtistPageFetch`, `ApplePageCard`), `AppleArtistArtwork`, `MusicVideoPlayer`. |
| `SearchProvider.swift` | 612 | The provider protocol and its shared types: `SearchProviderID`, `AudioQuality`, `ProviderHealth`, `OnlineAlbum`, `OnlineArtist`, `OnlineVideo`. |
| `AppleStoreLookup.swift` | 85 | iTunes store lookup for album/artist metadata. |
| `AppleSearchRanking.swift` | 371 | Ranks and interleaves results the way Apple's page does (one list, every kind). |
| `AppleSearchSuggestions.swift` | 359 | The "suggestions" rows above the results. |
| `ApplePlaylist.swift` | 229 | Apple playlist fetch + `OnlinePlaylist`, `ApplePlaylistStore`. |
| `CatalogMerge.swift` | 208 | Merges the same album/artist arriving from several sources into one row. |
| `SpotifyClient.swift` | 226 | Optional Spotify metadata client. |
| `SpotifySettings.swift` | 62 | Its credentials. |

---

## 4. App target — `Views/`

### The traced screens

| File | LOC | What it is |
|---|---|---|
| `AlbumDetailView.swift` | 812 | The traced album screen (toolbar chevron + ⋯, 254 pt art, title/artists/genre·year), plus row menus (`AlbumMenuAction`). |
| `AlbumPresentation.swift` | 146 | Adapts a `LocalAlbum` or `OnlineAlbum` into one presentation type so the traced album screen can draw either. |
| `HomeExploreView.swift` | 662 | Home tab (Apple's "Home" cards) and `ArtistCatalogView`. |
| `LibraryListsView.swift` | 305 | Library drill-downs: songs, artists, albums, and `LibraryAlbumCell`. |
| `PlaceholderViews.swift` | 1596 | The biggest grab-bag: `LibraryView`, `HomeView`, `RadioView`, **`SearchView`** (landing genre grid, suggestions, results, scope switcher, the search field), `ShareKit`, `NativeDotsMenu`. |
| `NowPlayingView.swift` | 1470 | The Now Playing screen: art, transport, lyrics, queue hooks, `AnimatedArtworkBackground`. |
| `QueueListView.swift` | 1218 | The queue sheet: `QueueTab`, `QueueHeaderOverlay`, `ListFadeMask`. |
| `PlaylistsView.swift` | 378 | Playlists list/detail, `MosaicArtworkView`, `AddToPlaylistSheet`. |
| `OnlineAlbumView.swift` | 158 | Catalog album screen (thin wrapper over the traced album view). |
| `OnlineArtistView.swift` | 1005 | Catalog artist page, including `ArtistMotionHeader` and the always-on logo lettering. |
| `OnlinePlaylistView.swift` | 127 | Catalog playlist screen. |
| `AppleSeeAllViews.swift` | 300 | "See all" grids for Apple's Home cards and top songs. |
| `ModulesView.swift` | 203 | Module browser/installer UI. |
| `MusicViews.swift` | 893 | Backend-bound glue and the **Settings sheet**: `LocalAlbumView`, `ArtworkView`, `ArtworkLoader`, `BackendSettingsView` (Last.fm, Spotify, Mod sections, artwork, database, Party components entry). |

### Chrome, transitions and the popup

| File | LOC | What it is |
|---|---|---|
| `ToolbarChrome.swift` | 125 | `circularEllipsisChrome()` — the 44×44 circular glass behind the ⋯ buttons — and `ToolbarBackgroundSettingModifier` / `usesToolbarBackgroundSetting()`, which implement the "hide the tool-bar background" setting via the scroll-edge effect. |
| `PopupTransition.swift` | 2995 | The mini-bar ↔ Now Playing morph: `GlassMorph` geometry, `SharedGlassController`, `ArtMorphController`, `PopupTransitionProgress`. |
| `NativeMorphDriver.swift` | 248 | Drives the artwork morph off LNPopup's own animator instead of the per-tick follower (the "tick-free art morph" spike). |
| `LNPopupSkipInstaller.swift` | 225 | Swipe-to-skip gestures on the popup bar: `SkipSwipeAnchor`, `SkipDragRecognizer`, `LNPopupSkipGate`, `SwipePreview`. |
| `PanacheDirect.swift` | 189 | Loads **Apple's own** `Panache.metallib` and renders it unmodified through a 688-byte uniform block (`PanacheField`, `PanacheUniformBuffer`). The golden rule: run Apple's bytes, never transcribe them. |
| `BackdropEngine.swift` | 2744 | The animated backdrop: `BackdropRenderer` (MTKViewDelegate), `BackdropTextureStore`, `AppleBackdropView`, and `BackdropTuning` / `BackdropTimingFunction`. |
| `BackdropShaders.metal` | 693 | The Metal shaders for that engine. |
| `OwnSheet/SheetState.swift` | 59 | Observable state for the app's own sheet presentation. |
| `OwnSheet/SheetContainer.swift` | 131 | The sheet chrome. |
| `OwnSheet/GlassLayout.swift` | 74 | `GlassBox`, `GlassLayout`, `MorphNamespaceKey` — the shared glass geometry. |
| `OwnSheet/MiniBarView.swift` | 84 | The floating mini bar. |

### PartyKit (dependency-free PartyUI reimplementation)

| File | LOC | What it is |
|---|---|---|
| `PartyKit.swift` | 913 | Components from [PartyUI](https://github.com/jailbreakdotparty/PartyUI) (MIT) reimplemented directly against SwiftUI/UIKit: button styles, labels, `HeaderDropdown`, platters, `PlainToggle`/`PlatterToggle`, alerts, `InfoBadge`, settings cells, `LicenseView`, plus `cornerRad` / `EdgeInsets.sectionInsets` / `Animation.iconUpdate`. |
| `PartyUtilities.swift` | 218 | `Haptic`, `Alertinator` (UIKit alerts), `exitinator()`, `presentShareSheet(with:)`, and `VariableBlurView` (private-CAFilter progressive blur). |
| `PartyComponentsView.swift` | 389 | The live gallery of all of the above, pushed from Settings. |

### `Views/Vitrine/`

| File | LOC | What it is |
|---|---|---|
| `VitrineFullscreenPlayer.swift` | 311 | Animated fullscreen album art + time-synced lyrics; the engine is ported verbatim from `My-Name-Is-Jeff/vitrine` (GPL-3.0). |
| `VitrineNowPlayingAdapter.swift` | 109 | Bridges the app backend into that player: `ArtworkCache` covers, synced lines, playback state. |
| `VitrineWordTiming.swift` | 106 | Word-timing estimate, ported from the same project's `KaraokeTiming.m`. |

### `Views/` data files

| File | What it is |
|---|---|
| `Resources/BundledModules/youtubeMusicDirect.js` | The bundled JS module: YouTube Music search + direct stream resolution, run by `ModuleEngine`. |
| `Resources/Panache.metallib` | Apple's compiled shader library, byte-identical to the reverse-engineered copy; loaded by `PanacheDirect.swift`. |
| `Assets.xcassets/` | App icon, accent colour, `CoverArt` and `CoverArt2020` placeholders. |

---

## 5. Vendored packages (`Packages/`)

These are third-party sources vendored rather than fetched, so they can be
patched (the popup framework is central to this app's look).

| Package | What it is |
|---|---|
| `LNPopupController/` | **LNPopupController 4.5.9**, mostly Objective-C. Presents the mini bar and the Now Playing popup with UIKit-quality transitions. Notable files: `LNPopupController+Swift`, `LNPopupSettings/SettingsViewController.swift` (the upstream settings browser, 1342 loc), `Private/Swift/LNPopupController+SwiftSupport.swift`. |
| `LNPopupUI/` | The SwiftUI layer over it: `.popup(isBarPresented:isPopupOpen:)`, `PopupItem`, `LNPopupUI.swift` (the modifier surface), `PopupItem.swift`, plus the private transition support (view- and layer-based) and `Utils.swift`. |
| `LNSwiftUIUtils/` | Small SwiftUI helpers: `AttributeContainerUtils`, `FontUtils`, `LocalizedStringKeyUtils`. |
| `LNSystemMarqueeLabel/` | The marquee label used for long titles in the popup bar. |
| `ArtistGridKit/` | The (unofficial) **ArtistGrid / TrackerHub** client: the artist catalog CSV, per-artist tracker sheets, fuzzy track search, link resolution and downloads, with an in-memory + disk cache revalidated by `ETag`. It has its own `Package.swift`, `README.md` and test target, and is consumed as a static library (not embedded). **This one is the app's own code, not third-party** — it was a sibling checkout at `../ArtistGridKit` until it was vendored here, because the Home tab cannot compile without it. |

The Home tab (`Views/HomeExploreView.swift`, the app's only importer) is the
ArtistGrid explorer: `ArtistGridAPI.shared.fetchArtists()` for the catalog,
`fetchTracker(for:)` for eras and tracks, `artistImageURL(for:)` for the cards,
plus `TrackSearch` and `TrackLinkResolver`.

---

## 6. Scripts

| Path | What it is |
|---|---|
| `scripts/sign-install.sh` | Build (Release, `generic/platform=iOS`) → pick a provisioning profile **by matching the built bundle id** → sign with the profile's `application-identifier` → install → launch. Bundle id today is `music.test`; the WARNING about the profile's App ID differing is expected. |
| `scripts/ensure-metal-toolchain.sh` | Re-attaches Xcode 26's Metal toolchain disk image. Hangs intermittently with no output, which is why `AMR_SKIP_METAL=1` exists. |
| `scripts/album-snapshots/` | The pixel-comparison engine (`workflow.py`) + fixtures: builds an album-only host, boots a pinned iOS simulator device, screenshots, and scores per-region ink/edge/pixel deltas against a reference. |
| `scripts/search-snapshots/` | Search screen version of the same rig (regions from the trace's 1170×2532 space), plus `probe-suggestions.py`. |
| `scripts/artist-snapshots/` | Artist page version. |
| `scripts/toolbar-video/` | Captures the toolbar/transition as video frames for comparison. |
| `scripts/overlay.py` | Overlay two images into a red/blue difference for eyeballing. |

---

## 7. Docs in the repo

| File | What it holds |
|---|---|
| `README.md` | Original orientation: what the replica is, how to run it, per-screen layout notes. |
| `CHECKLIST.md` | **Read first.** The paid-for rules: run Apple's bytes never transcribe them; every constant carries provenance (`DECODED` / `REFLECTED` / `OURS`); no invented tuning values. |
| `GOAL.md` | The deep record of the backdrop work: how Apple's backgroundLayer was decoded, and the local (no-device) comparison loop. |
| `REQUIREMENTS.md`, `RESEARCH-BRIEF.md`, `REMOTE-DEV-LOOP.md` | Scope, research questions, and how the device loop is run. |
| `SEARCH-LIST-SPEC.md` | The search screen spec (rows, order, metrics). |
| `TRANSITION_GEOMETRY_MAP.md`, `PIXEL-MATCH-STATE.md`, `now-playing-animation.md`, `now-playing-issues.md` | The popup morph geometry and its current pixel-match state. |
| `library-issues.md`, `FIXES-2026-10-13.md` | Open library issues; the log of the 2026-10-13 bug round and its device confirmations. |
| `re/`, `reverse/` | The reverse-engineering tree: shader decodes, metallib reflection (`re/panache-air.txt`), reference manifests and Python decoders. |

---

## 8. Invariants worth knowing before you touch this

1. **`project.pbxproj` is explicit, not synced.** New file ⇒ hand-edit it, or run
   `xcodegen generate`.
2. **`Tab(role:)` is fixed when the `TabView` is built.** A setting that changes
   it cannot be applied live, so the app writes the value, flushes
   (`defaults.synchronize()`), and quits.
3. **Sideload sign-in:** the install is signed with the profile's
   `application-identifier`, not the bundle id; iOS validates the signature
   against the embedded profile, so a mismatched App ID is fine and the app still
   gets its own container.
4. **iOS 27's top-bar background is the scroll-edge effect**, not
   `toolbarBackgroundVisibility` — see `ToolbarBackgroundSettingModifier`.
5. **A `.searchable` field lives inside the navigation bar.** Hiding that bar
   with `.toolbar(.hidden, for: .navigationBar)` leaves the field drawn but dead
   — no taps, no keyboard, in any tab-bar style. Hide only the bar's background.
6. **The app is dark-mode only** (`.preferredColorScheme(.dark)`), and the traced
   screens assume black backgrounds.
