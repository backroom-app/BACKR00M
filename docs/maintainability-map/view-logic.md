# View logic map (read-only survey)

Scope: 179 .swift files under Backroom/Views, excluding MCUI/ and Settings/Chroma/ (47,931 lines). Counts are `grep` over those files; hits are lines, not unique uses.

## 1. How views get state today

| Pattern | Files | Hits | Notes |
|---|---|---|---|
| `X.shared` singleton called from view code | 102 | 622 | Top: LibraryState 59, PopupTransitionProgress 49, MusicBackend 36 (35 are `.player`), MediaLibrary 32, CreateService 31, OfflineDownloadManager 26, FileDefaults 22, SharedGlassController 21, ArtMorphController 21, ImageStore 20, ArtworkCache 16, LibraryListsMemo 15 |
| `@State` | 80 | 555 | Many hold real logic (sort choice, load status, scan tasks, drafts) |
| `@ObservedObject` | 61 | 139 | Mostly `PlaybackCoordinator` (9), `LibraryChromeState` (4), `PlaybackClock` (3) |
| `@Environment(...)` | 31 | 54 | Only system and UI keys (`dismiss` 18, `socialPush` 8, `scenePhase`). Not used for state injection |
| `@StateObject` | 6 | 10 | |
| `@EnvironmentObject` | 0 | 0 | Never used. Dependencies come from singletons, not injection |
| `ObservableObject` classes declared in Views | 26 | 31 | e.g. `LocalAlbumPageModel`, `LibraryAlbumsFeed`, `HomeUnread`, `DownloadAccessoryIDs`, `ArtistCustomGroups`, `EmptiedFolderPrompt`, `StatsChromeState` |
| `@Observable` declared in Views | 6 | 7 | `AlbumEditDraft`, `AlbumBackdrop`, `LibraryAlbumOrdering`, `AlbumRowDownloads`, `SwipePager`, `NativeMorphState` |
| `@Bindable` / `@AppStorage` | 1 / 2 | 1 / 3 | Settings go through `FileDefaults.shared` (22 calls), not `@AppStorage` |

- Source of truth for library data is `@MainActor @Observable LibraryState` (Backend/State/LibraryState.swift). It is a singleton, `LibraryState.shared`. It has an injected `LibraryWriter`, so tests build their own.
- Two generations coexist: `@Observable` (LibraryState, new) and `ObservableObject` (24 files in Backend plus 26 in Views).
- View-owned models import SwiftUI or Combine, so they cannot compile on Linux. Example: `LocalAlbumPageModel` (Album/LocalAlbumView.swift) holds snapshot building, timing logs and `FileManager.fileExists`.
- `Views/Library/LibraryAlbumOrdering.swift` is `import SwiftUI` and an `@Observable`. It holds ordering logic that sits on the Foundation-only `AlbumOrder` (Backend/Library/AlbumOrder.swift).

## 2. How views send actions today

| Pattern | Count | Example |
|---|---|---|
| Reducer: `LibraryState.shared.apply(LibraryChange)` | 16 call sites in Views (59 `LibraryState.shared` refs total, mostly reads) | AlbumEditPanel (`.tags`, `.cover`), AlbumMergerView (`.merge`, `.unmerge`), TagEditorPopoverView (`.tags`), OnlineAlbumView (`.remember`) |
| Direct call on a service singleton, inside `Task { await ... }` | many; `Task {}`/Timer/onReceive on 56 files, 150 hits | `OfflineDownloadManager.shared.downloadBatch` (AlbumActionMenu, OnlineAlbumView), `MediaLibrary.shared.refresh(forceScan: true)` (TrimManagerView, AlbumActionMenu, BackendSettingsView, AlbumEditPanel), `SearchService.shared.tracks(for:)`, `CreateService.shared.*`, `DatabaseStore.addToLibrary`, `LibraryPins.shared.unpin` |
| Player calls | 35 | `MusicBackend.shared.player.playNext/...` (via `SongVideoChoice.shared.queue(...)` first) |
| Closures passed down (`action:`, `onChange:`) | pervasive | Layout pieces such as `sectionHeaderButton(... action:)` |
| Static helper enums in view files that do side effects | ~6 | `AlbumEdits.applyCover/resetTags/refresh`, `AlbumOfflineCopies.remove/deleteAlbum`, `SocialListening.start/share`, `AddToPlaylist.present` |

- There is no action enum for views other than `LibraryChange`. No view-level `Action` type exists. Views decide which of several backend calls to make, in what order, and then refresh.
- Typical shape: a button builds an array, calls `LibraryState.apply`, then `Task { await MediaLibrary.shared.refresh() }`. The sequence is repeated per view (AlbumMergerView lines 130-175, TagEditorPopoverView 204-223).

## 3. Top 25 view files by non-layout logic

Ranked by a hit count of sort/filter/map/reduce/grouping/formatters/FileManager/Task/Timer/`.shared.x(` plus a read of the function list. Lines = file length.

| # | File (under Views/) | Lines | Logic inside | Should live |
|---|---|---|---|---|
| 1 | Album/LocalAlbumView.swift | 763 | `LocalAlbumPageModel`: snapshot build, parts/compose, deletable-file checks (`FileManager`), catch-up and hold-while-closed rules, timing | Foundation-only `AlbumPageModel` (state + `reduce`), view renders |
| 2 | Search/SearchView.swift | 1475 | Debounced search task, module search fan-out, search history, scope swipe state machine, glass morph phases, UIKit mini-bar probing | `SearchModel` (query, scope, results, history) plus extend `SearchSwipeModel`; UIKit probe stays in a bridge |
| 3 | Social/SocialProfile.swift | 917 | `SocialGhost.current`, `SocialListening` (start, share, signedIn, ghost sync via FileDefaults), friend list filtering, add/remove friend tasks | Backend/Social (Foundation): `SocialListening`, `SocialGhost`; `FriendListModel` |
| 4 | Album/AlbumEditPanel.swift | 416 | `AlbumEdits` (cover store, reset tags, refresh), `AlbumEditDraft` undo/redo/save, `LibraryState.apply(.tags)` | Foundation `AlbumEditDraft` + `AlbumEdits` in Backend/Albums |
| 5 | Artist/OnlineArtistView.swift | 1202 | Single detection, release filtering, year parsing, album-for-song lookup, shelf selection, library-vs-Apple merge | Foundation `ArtistPageModel` (next to `ArtistSectionOrder`, `LocalArtistSections`) |
| 6 | Settings/TrimManagerView.swift | 406 | Scan task group, trim cache validation (`attributesOfItem`), per-song state machine (`TrimRowState`), trim-all loop, refresh | `TrimScanModel` in Backend (uses `SilenceTrimmer`) |
| 7 | Library/LocalArtistCatalogView.swift | 584 | `ArtistAlbumGroup.of` classification, `ArtistCustomGroups` store, page sections, release/era filtering, `SearchService` track loading | Foundation `ArtistCatalogModel`; `ArtistAlbumGroup` and `ArtistCustomGroups` into Backend |
| 8 | Album/AlbumActionMenu.swift | 523 | `AlbumOfflineCopies` (file paths, remove, delete album, archive, refresh), `EmptiedFolderPrompt`, download/queue decisions | `AlbumOfflineCopies` to Backend/Downloads; menu emits actions |
| 9 | Album/OnlineAlbumView.swift | 371 | Load status, in-library check, version partner fetch, download/cancel/add-to-library flows, `ShelfItem.shelf`/`releases` ordering | Foundation `OnlineAlbumModel`; `ShelfItem` logic to Backend |
| 10 | Library/LibraryListsView.swift | 446 | `LibraryListsMemo` (recent albums/songs, artists index), song sort (`ordered`, `albumOrder`), sort persisted in FileDefaults | Memo and sorts to Backend/Library (partly there: `TrackOrder`, `AlbumOrder`) |
| 11 | Trackers/ArtistCatalogView.swift | 792 | Catalog load/regroup, concurrent link resolution (producer + task group + pump), link cache, era scroll, selection and download | `ArtistCatalogModel` in TrackerKit/Backend; extend `ArtistCatalogRegroup` |
| 12 | Create/CreateView.swift | 619 | Sign-in/verify/forgot flows (`run(failure:action:)`), photo remove, create/delete account, drops load | `CreateAccountModel` (state machine over `CreateService`) |
| 13 | Library/LibraryHome.swift | 504 | `LibraryHomeShelf` item building, `shelves(pinned)`, `songIDs(entry, lookup)`, artist set filter | `LibraryHomeShelves` (exists in Backend) should own all of it |
| 14 | Settings/BackendSettingsView.swift | 461 | Spotify/Last.fm connect tasks, animated-artwork prepare, library rescan on toggle, FileDefaults writes | `SettingsModel` with actions per setting |
| 15 | History/PlaylistHistoryView.swift | 410 | Revision compare/restore, snapshot lines, add-back decisions, section preview/expand | `PlaylistHistoryModel` (Foundation) over `HistoryStore` |
| 16 | Album/AlbumPresentation.swift | 233 | Song/album model building, credit parsing, canonical order (already Foundation) | Keep; move to Backend/Albums (no SwiftUI import) |
| 17 | NowPlaying/PlaybackMenuContent.swift | 451 | Menu item selection by queue state, plain-menu setting read, `UIMenuElement` building | `PlaybackMenuModel` returning item descriptors |
| 18 | Album/AlbumRowDownloads.swift | 282 | Download status per song, phase tracing, `DownloadAccessoryIDs` diff | `AlbumDownloadPhase`/status reducer in Backend |
| 19 | QueueTab/QueueTabView.swift | 234 | Job ranking (`rank`), title lookup, storage measurement task, activity watch | `QueueTabModel` (rows already derived from `LibraryState`) |
| 20 | Album/TagEditorPopoverView.swift | 244 | Initial values, override diff, cover store, `apply(.tags)` + refresh | Share `AlbumEditDraft`; one `TagEditModel` |
| 21 | Library/PlaylistsView.swift | 480 | Subtitle text, unpin, play-at index, add-to-playlist routing | `PlaylistsModel`; text via a formatter type |
| 22 | Library/LibraryView.swift | 421 | `LibraryAlbumsFeed`, `HomeUnread`, chrome flags, folder-watch resume, inbox close | Feed/unread to Backend; chrome flags stay UI |
| 23 | Settings/ModulesView.swift | 357 | Reorder (`moveModules`), install URL task, add custom, summary/job-icon text | `ModulesModel` over `ModuleRegistry` (Backend/Modules exists) |
| 24 | Album/AlbumMergerView.swift | 261 | Merge/unmerge sequences (`apply` + refresh), suggested groups, merged records | `AlbumMergeModel`; suggestion grouping in Backend |
| 25 | Stats/RadioView.swift | 740 | Page/layout swipe state machine, toolbar-scrolled and title sync, `StatsChromeState` | Reuse `SwipePager`/`SearchSwipeModel` pattern; Foundation `PagerModel` |

Not ranked (heavy, but render or animation, not business logic): NowPlaying/PopupTransition (1653), BackdropEngine (1624), SharedGlassController (1156), NativeMorphDriver (834), AlbumDetailView (1894; mixed, it contains pager and shelf logic), NowPlayingView (1626; mixed, queue/transport decisions). Those need a per-function read before assigning.

## 4. Good examples of the target pattern (Foundation-only, view renders, Linux-style test)

Test = `swiftc` of the file plus a `main.swift` under scripts/tests/, run by a zsh wrapper. `swiftc` is not installed in this sandbox, so none were run here.

| Type | Path | Test |
|---|---|---|
| `ArtistShelf`, section order | Backend-like, in Views/Artist/ArtistSectionOrder.swift | scripts/tests/artist-section-order.test.sh + artist-section-order/main.swift |
| `SearchSwipeModel` | Views/Search/SearchSwipeModel.swift | scripts/tests/search-swipe.test.sh + search-swipe/ |
| `SongLength` | Views/Shared/SongLength.swift | scripts/tests/one-song-length.test.sh, song-length-range.test.sh |
| `ArtistCatalogRegroup` | Views/Trackers/ArtistCatalogRegroup.swift | BackroomTests + tracker tests |
| `CatalogIdentity` | Backend/Search/CatalogIdentity.swift | scripts/tests/catalog-identity.test.sh |
| `AlbumOrder`, `TrackOrder`, `LibraryPinList`, `LibraryAlbumIndex` | Backend/Library/ | scripts/tests/album-order.test.sh, library-pins.test.sh; BackroomTests/AlbumOrderTests.swift |
| `LibraryState` + `LibraryChange` reducer with injected `LibraryWriter` | Backend/State/LibraryState.swift | BackroomTests/LibraryStateTests.swift |
| `AlbumPresentation`, `LocalArtistSections`, `HomePage`, `AlbumShelf`, `ScrubSnap`, `StatsGraphHold`, `TipRule` | Views/ (no SwiftUI import) | BackroomTests/LocalArtistSectionsTests.swift and scripts/tests/ |

- Views with no SwiftUI/UIKit import: about 30 of the 179 files (Design.swift and BackdropTuning are the largest; the rest are the table above). These sit in Views/ only by location, so moving them to Backend is cheap.
- Gap in the pattern: no example yet of a model type that takes an action enum and returns new state for a whole screen. `LibraryState.apply` is the only one, and it is shared state rather than screen state.

## 5. Three biggest obstacles to a strict split

1. **Singletons everywhere, no injection.** 622 `.shared` references in 102 files, 0 `@EnvironmentObject`. A view model that calls `MediaLibrary.shared`, `OfflineDownloadManager.shared`, `SearchService.shared` or `CreateService.shared` is neither testable on Linux nor swappable. A fix needs protocols (or closure structs) per service, injected at the root, before models can move. `LibraryState` shows the shape (`init(writer:)`), but only that one is done.
2. **Service and store types are not Foundation-only.** The services that views call (`MediaLibrary`, `OfflineDownloadManager`, `MusicBackend`, `PlaybackCoordinator`, `FileDefaults`, `ImageStore`) pull in AVFoundation, UIKit, Combine or `ObservableObject` (24 Backend files). Models that depend on them cannot compile with plain `swiftc` on Linux. Needs a split of each into a pure core plus an Apple adapter, one at a time.
3. **Models sit in the view files and use SwiftUI types.** 26 `ObservableObject` and 6 `@Observable` classes are in Views, import SwiftUI or Combine, and mix state with `Task`, `FileManager`, timing logs and UI flags (`LocalAlbumPageModel`, `LibraryAlbumsFeed`, `AlbumEditDraft`). Swipe, scroll, morph and popup state machines (SearchView, RadioView, ArtistCatalog, LocalArtistCatalog) are driven by `CGFloat` gestures and `Animation`. Needs a rule for where UI-only state (animation, scroll, haptics) ends and testable state starts, plus an action enum per screen (none exist besides `LibraryChange`).

Also relevant: CLAUDE.md enforces rules by about 450 grep scripts in scripts/tests plus baselines. Views that a type split would make unreachable (for example, `LibraryState.shared.apply` from a view) can be blocked by a compiler visibility boundary instead of a script.
