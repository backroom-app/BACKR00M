# Worker 17 — LNPopupUI package

**What this slice does:** a vendored copy of the upstream LNPopupUI SwiftUI
wrapper around LNPopupController. It presents a UIKit mini player bar and an
expandable popup from SwiftUI, pages between popup items, hosts custom bar
content, and hands the transition to private UIKit APIs.

**Load assumed:** one user, one app, 60 fps UI. The app hands the whole
playback queue to the bar (`ContentView.swift:138`), which can be hundreds of
tracks, and the player publishes on every play/pause, track change and clock
tick. Everything below was judged at that load.

Note: this package is vendored verbatim, not app code. Items 1 and 2 are the
ones the app actually hits; the rest are patch-or-upgrade candidates.

## Must fix

### 1. The bar's item identity is a queue position, not a track (`ContentView.swift:138-139`, `ContentView.swift:395`)

- **What this is:** the app pages the popup bar with
  `.popupItems(selection: queueIndex) { player.queue.indices.map { popupItem(at: $0) } }`,
  so each `PopupItem.id` is an array index and the selection binding is an
  index too.
- **Problem:** an index names whatever occupies that slot now. With queue
  `[A, B, C]` playing B (index 1), removing B leaves `[A, C]`; the bar's
  selected id `1` now means C, so the mini player silently starts displaying
  C while B's audio is still playing. Selecting the bar calls
  `playAtQueueIndex(1)`, which plays C. The package's own contract says ids
  must be stable and hashable; positions are neither.
- **Fix:** give each item the track's stable id and keep the paging selection
  in track-id space, translating to an index only in the setter. One
  `PopupItem(id: track.id, …)` plus a `Binding<Track.ID>` replaces the index
  binding. (Cross-slice: `ContentView.swift` belongs to worker 1.)
- **If we skip it:** any queue edit — remove, reorder, clear-and-play — can
  make the bar show one song while another plays, and tapping it plays the
  wrong song.

### 2. The fallback selection is written during the SwiftUI update (`LNPopupPreferences.swift:19-31`)

- **What this is:** when the selected id is no longer in the item list,
  `selectedPopupItem()` writes the first item's id back into the selection
  binding before returning it.
- **Problem:** that method is called from `onPreferenceChange` in
  `LNPopupContentHostingController+Private.swift`, i.e. while SwiftUI is
  updating the view graph. Writing a `Binding` there logs “Modifying state
  during view update” and the write may be dropped, leaving the selection
  pointing at the removed id. With finding 1's index ids, the dropped write
  means the next bar tap resolves to an index that no longer maps to the
  visible song.
- **Fix:** return `popupItems.first` without writing, and schedule the binding
  correction once with `DispatchQueue.main.async` (or in the bar's delegate
  callback, outside the update).
- **If we skip it:** noisy console warnings and a selection that can stay
  pinned to a deleted item.

## Should fix

### 3. Every preference update scans the whole queue (`LNPopupPreferences.swift:20`, `LNPopupContentHostingController+Private.swift:157-190`)

- **What this is:** `selectedPopupItem()`, `popupItemBefore()` and
  `popupItemAfter()` each do a linear `first(where:)` / `firstIndex(where:)`
  over every popup item.
- **Problem:** the app passes one item per queue entry. A 500-track queue
  means 500 comparisons on every player publish, and another 500 for each bar
  swipe (before and after are both queried). The list is also rebuilt by the
  app each render, so nothing can be cached downstream.
- **Fix:** build `[AnyHashable: Int]` alongside `popupItems` when
  `LNPopupItemData` is created, then index in O(1). The neighbour lookups are
  then array indexing.
- **If we skip it:** the mini bar's per-update cost grows with queue length — a
  large queue makes playback UI work harder the longer the user listens.

### 4. The preference wrapper is always unequal, so the bar item is re-applied every render (`LNPopupPreferences.swift:40-47`)

- **What this is:** `LNPopupPreferenceValue`'s non-`Equatable` `==` always
  returns false. `PopupItem` holds `AnyView`s and is not `Equatable`, so the
  common single/paged item preference fires `onPreferenceChange` on every
  parent update.
- **Problem:** each firing calls `updateOrSetPopupItem`, which rebuilds the
  title adapter, image view (`image.resizable().aspectRatio(…)`) and button
  adapters on the live `LNPopupItem`. The app's own comment at
  `ContentView.swift:140-145` records that a 5 Hz rebuild made the app feel
  heavy while music played; this path is why.
- **Fix:** compare the fields that actually change the bar — id, title,
  subtitle, progress — and treat equal ones as equal. Keep “always unequal”
  only for the view-builder titles, where the content cannot be compared.
- **If we skip it:** every play/pause or clock publish does UIKit hosting work
  for an item that did not change.

### 5. Environment consumers hold `unowned` references (`LNPopupEnvironment.swift:20`, `LNPopupEnvironment.swift:50`)

- **What this is:** `LNPopupEnvironmentConsumer` and its nullable twin keep the
  proxy as `unowned` and compare identity in `consume`.
- **Problem:** if a SwiftUI environment snapshot outlives the proxy that first
  consumed it — a transition view or a child hosting controller torn down
  later — reading the dangling reference traps. `weak` gives the same
  “first consumer wins” behaviour without the crash.
- **Fix:** `private weak var consumer: AnyObject?`.
- **If we skip it:** a teardown-order crash that is very hard to reproduce.

### 6. The pending-state closure retains its own proxy (`LNPopupProxyViewController.swift:418`)

- **What this is:** when the proxy has not laid out yet, `handlePopupState`
  stores `handler` in `waitingStateHandle`. The handler captures `self`
  strongly and is stored on `self`.
- **Problem:** a view that is created and removed before its first layout
  (a sheet dismissed immediately, a tab that never appears) never clears the
  closure, so the proxy, its popup content and their model references leak for
  the life of the process.
- **Fix:** capture `[weak self]` in the stored handler, or clear
  `waitingStateHandle` in `deinit`/when removed from the hierarchy.
- **If we skip it:** slow leaks in exactly the screens that create popups
  dynamically.

### 7. Keyboard observers use `[unowned self]` (`LNPopupCustomBarHostingController.swift:41-49`)

- **What this is:** the two block observers fire a `Task { @MainActor in self… }`
  through an `unowned` capture.
- **Problem:** a custom bar dismissed while the keyboard is hiding can receive
  the notification after the controller is deallocated, and the unowned access
  traps. The task is also unstructured, so it is not cancelled with the bar.
- **Fix:** `[weak self]` and return if nil; the task body then does nothing
  after dismissal.
- **If we skip it:** a crash when a song/queue sheet closes with the keyboard
  up.

### 8. Two public shadow modifiers force-unwrap optional appearance values (`LNPopupUI.swift:168`, `LNPopupUI.swift:213`)

- **What this is:** `popupBarFloatingBackgroundShadow` and `popupBarImageShadow`
  configure a default appearance and then read
  `standardAppearance.floatingBarBackgroundShadow!` /
  `standardAppearance.imageShadow!`.
- **Problem:** those are optional UIKit appearance properties. If a future
  appearance style returns nil, the force unwrap kills the app on the main
  thread from a SwiftUI modifier body.
- **Fix:** `guard let shadow = … else { return environment(…) }`, or fall back
  to a fresh `NSShadow()` with the requested values.
- **If we skip it:** an iOS-version dependent crash in a public API.

### 9. A visible green debug view is planted in the popup bar (`LNPopupProxyViewController.swift:332-336`)

- **What this is:** `popupBarContextMenu` installs a 2×2
  `Color.green.frame(width: 2, height: 2)` hosting view at (-2, -2) so UIKit
  has something to attach a context menu to.
- **Problem:** it is a real, drawn green view in the bar's hierarchy. Any
  layout or clipping change can expose it as a green speck at the bar's
  corner, and it appears in screenshots/recordings. The app does not call this
  modifier today, so it is latent rather than visible now.
- **Fix:** use `Color.clear` (still hit-testable, nothing drawn).
- **If we skip it:** the first use of the context menu adds a debug artifact to
  the product.

### 10. Four private KVC reads are force-cast on every title layout (`Utils.swift:98-101`)

- **What this is:** `TitleContentView.body` reads `_titleFont`, `_subtitleFont`,
  `_titleColor`, `_subtitleColor` from `LNPopupBar` with `as!`.
- **Problem:** these are private ivars of the vendored controller. A controller
  update that renames one — or a bar in a state where one is nil — traps on the
  main thread while laying out the mini bar. Each body evaluation also pays
  four KVC lookups.
- **Fix:** optional casts with fallbacks (`UIFont.preferredFont`, `.label`).
  Cache them per popup bar instead of reading in `body`.
- **If we skip it:** the app crashes after an LNPopupController upgrade instead
  of losing a font.

### 11. The package has no test target (`Package.swift:18-37`)

- **What this is:** `Package.swift` declares the library and its dependency,
  and nothing else. There is no test target anywhere in the package.
- **Problem:** the app depends on exactly the logic that is easiest to get
  wrong: selection fallback (finding 2), neighbour paging (finding 3), and the
  preference dedupe (finding 4). One small test target would pin the id →
  neighbours mapping and the fallback without a simulator.
- **Fix:** add `testTarget(name: "LNPopupUITests")` with a handful of tests
  over a pure `LNPopupItemData`/`PopupItem` model; no UI test needed.
- **If we skip it:** a refactor of the preference code can silently change
  which song the bar shows, and only a device run will notice.

## Nice to have

### 12. The CALayer swizzle stays installed for the life of the app (`LNPopupTransitionUtils.swift:90-145`)

- **What this is:** the first popup transition replaces the implementations of
  `CALayer.cornerRadius`, `masksToBounds` and `shadowOpacity` process-wide to
  suppress corner/shadow changes during the transition.
- **Problem:** the replacement stays installed after the popup closes, so every
  layer in the app pays an `objc_getAssociatedObject` on those three setters
  forever, including SwiftUI's own layout animations. This is a deliberate
  hack, but the cost is paid by unrelated UI.
- **Fix:** if the private transition API allows it, scope the swizzle to the
  transition lifetime; otherwise document it as a permanent process-wide hook
  and keep the check as cheap as it is.
- **If we skip it:** a small but permanent tax on every layer layout in the
  app, for a feature used only while a popup is moving.

### 13. Two public initializer spellings are byte-for-byte duplicates (`PopupItem.swift:122`, `135`, `221`, `234`)

- **What this is:** every `title:`/`subtitle:` initializer has an identical
  `verbatimTitle:`/`verbatimSubtitle:` twin; both build the same
  `StringTitleContainer`. Four pairs, about 120 lines of duplication.
- **Problem:** they must change together, and callers cannot tell which to
  use (`@_disfavoredOverload` only affects overload resolution).
- **Fix:** keep one family and give the other deprecated forwarding aliases, or
  delete the aliases from this vendored copy if the app does not use them.
- **If we skip it:** every future initializer change is made twice.

### 14. `popupBarBackgroundStyle` can never run (`LNPopupUI.swift:613-618`)

- **What this is:** the method is marked `@available(*, unavailable,
  renamed:)` and its body is `fatalError("Use popupBarBackgroundEffect(_:)
  instead")`.
- **Problem:** an unavailable declaration cannot be called, so the body is
  unreachable dead code and the `fatalError` is misleading to readers.
- **Fix:** delete the body or the method.
- **If we skip it:** six lines that suggest a runtime path that does not exist.

### 15. The shadow modifiers build a full appearance on every body evaluation (`LNPopupUI.swift:161-176`, `206-221`)

- **What this is:** each modifier allocates an `LNPopupBarAppearance`,
  configures a default floating background, copies one shadow and discards the
  appearance.
- **Problem:** this runs every time the host view's body is evaluated (any
  player publish in this app), for a value that is effectively static.
- **Fix:** a `static let` default shadow per modifier, then copy and adjust it.
- **If we skip it:** avoidable allocation in the app's most frequently rendered
  view.

**Verdict:** usable, but not safe for this app's index-based paging. Fix the
item id contract first (finding 1), then the update-during-update fallback
(finding 2) and the per-render re-application (finding 4).

**Lean:** about −250 lines possible in the vendored copy (duplicate
initializers, deprecated wrappers, the unavailable stub); no dependency
changes.

**Not checked:** no build, tests or device run (read-only worker with no
terminal). Only this package was read in full, plus the `ContentView` call
sites used as evidence. `LNPopupController` and `LNSwiftUIUtils` were not
audited here.
