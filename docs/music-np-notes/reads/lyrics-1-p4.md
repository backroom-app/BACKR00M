# lyrics-1-p4 reads (Ghidra decompile, Music.app iOS 27.0.1)

Source: /home/user/ghidra-out/batches/small/lyrics-1-p4.c (1427 lines, read in full).
Notes only. "inferred" marks interpretation; everything else is read from the decompile.

## 0x10033489c StaticLyricsViewController::init (fatal path, called by initWithCoder:)
- Does: writes default field values, then calls `_assertionFailure` ("Fatal error", file `Music/StaticLyricsViewController.swift`, line 0x26 = 38). The path never returns; the code after the assert is a SoftwareBreakpoint.
- Fields w (Apple names): `StaticLyricsViewController::playActivityFeature` (set from `MusicUI.Metrics.FeatureName.nowPlaying` rawValue String), `isInModal` = 0, `modelPlayEvent` = 0, `visibleDuration` = 0, `lyricsVisibilityStart` (Foundation.Date optional, set to nil), `isVisible` = 0, `backgroundObserver`, `foregroundObserver`, `presentationObserver`, `dismissalObserver` = 0, `___lazy_storage___overflowMenuElement` = 0, `___lazy_storage___actionMetricsReportingContext` (set to nil optional).
- Calls out: `FUN_100005760`-style type metadata accessors (`_$s7MusicUI0A7MetricsO11FeatureNameOMa`, `_$s10Foundation4DateVMa`, `_$s9MusicCore7ActionsO23MetricsReportingContextVMa`), `FeatureName.rawValue` getter, `_$ss17_assertionFailure...`.
- Values: assert line 38 (0x26); extra arg 0x93 (unsure what it encodes).
- Unsure: nothing beyond the fatal-path nature.

## 0x10032becc StaticLyricsViewController::viewDidLoad
- Does: calls `super.viewDidLoad`, sets the view background, builds the static-lyrics layout (stack view, a 1-px separator view, a 60-pt artwork constraint set, a content child view, and an activity indicator), registers four notification observers, and, if `song.catalogID` is non-nil, sends a `MetricsEvent.Page("Lyrics")` and a group-activities metrics call. Two Swift `Task`s are spawned on the MainActor.
- Fields r: `StaticLyricsViewController::song` (MusicKit Song), `::contentViewController` (child, reads `StaticLyricsContentViewController::lyrics`/`translation` indirectly), `::stackView`, `::artworkImageView`, `::activityIndicator`, `::isInModal`.
- Fields w: `::backgroundObserver`, `::foregroundObserver`, `::presentationObserver`, `::dismissalObserver` (each a `MusicUtilities.NotificationObserver` with weak self).
- Calls out:
  - ObjC: `[super viewDidLoad]` (`_objc_msgSendSuper2`), `UIView.backgroundColor` setter with `UIColor.systemBackgroundColor`, `[UIView init]`, `setTranslatesAutoresizingMaskIntoConstraints:`, `addSubview:` (x4), `addChildViewController:`, `didMoveToParentViewController:`, `UIActivityIndicatorView.startAnimating`, `setHidden:`, `NSLayoutConstraint.activate:`, `NSLayoutAnchor` constraint builders (leading/trailing/top/bottom/centerX/centerY/width/height), `traitCollection.displayScale`, `UIApplication.sharedApplication`.
  - Swift concurrency: `_swift_task_create` x2 (MainActor executor via `_$sScM6sharedScMvgZ`, `_$sScA15unownedExecutor...`), closures at `0x1011000c8`/`0x1011000e0`-`0x1011000d8`.
  - MusicKit/Metrics: `Song.catalogID` getter (`_$s8MusicKit4SongV0aB8InternalE9catalogID...`), `Song.id`, `MetricsEvent.Page.init(pageIdentifier:pageType:url:details:...)` (`_$s9MusicCore12MetricsEventV4PageV14pageIdentifier...`), `MetricsReportingController.shared`, `GroupActivitiesManager.hasJoined` / `participantsCount` / `maxParticipantsCount` (static once-init `FUN_10036e818`), vtable slot 0xa0 call on the page object (inferred: reports the page event with group-activity context).
  - Notifications: `NotificationObserver(name:object:dispatchOnMainThread:usesLocalNotificationCenter:handler:)` with handlers `FUN_100334824` (background), `FUN_10033482c` (foreground), `FUN_100334834` (presentation), `FUN_10033483c` (dismissal). Notification names are not visible in this batch.
  - Helpers: `FUN_1003314a4` (singleton metadata), `FUN_1000f5e60` (outlined destroy, inferred), `FUN_100334844` (outlined destroy of `MetricsEvent.Page`, inferred), `FUN_100304bec` (returns an object checked against a protocol conformance, then `FUN_100930f74`; unsure), `FUN_10102a5c0(contentVC.view, 1)` (unsure).
  - Other objc_stubs: `FUN_101014ee0` (UIColor from a class reference, inferred), `FUN_101019820` (constraintEqualToAnchor:constant:, inferred), `FUN_101019860` (constraintEqualToConstant:, inferred), `FUN_101025340` (safeAreaLayoutGuide, inferred), `FUN_101018980` / `FUN_101018960` (x/y center or similar anchors, inferred), `FUN_10101cfe0` / `FUN_101030340` (dimension anchors, inferred).
- Values:
  - Background: `systemBackgroundColor`.
  - Side inset `dVar19`: 32.0 when `isInModal` != 0, else 20.0. Used for stackView leading (+dVar19), stackView trailing (-dVar19), separator leading (+dVar19), separator trailing (equal, no constant).
  - Separator view height: `1.0 / displayScale` (hairline, inferred).
  - Separator top = stackView.bottom + 16.0 (0x4030000000000000).
  - artwork dimension constraint constant 60.0 (0x404e000000000000), plus an equality between two artwork anchors (inferred: width == height).
  - Constraint array: 15 constraints (count field 0xf); activity indicator centers via two equality constraints, no constant.
  - Task flags `0x1c00` (priority/flags, unsure).
- Unsure: exact anchor identities for FUN_101018980/960 and FUN_101025340; the exact meaning of `FUN_10102a5c0`, `FUN_100304bec`, and `FUN_100930f74`. Early return (value 0) occurs when `song.catalogID` is nil, before the page event; the observers and layout are already set up at that point.

## 0x1003314a4 (FUN_1003314a4) singleton metadata accessor
- Does: if `DAT_101430040 == 0`, calls `_swift_getSingletonMetadata` on `TargetClassDescriptor_101187b40`. Otherwise returns.
- Trivial helper.

## 0x100330454 StaticLyricsViewController::viewDidDisappear (report static PAF event)
- Does: if `contentViewController.lyrics` is non-nil and `visibleDuration > 0`, it builds an `MPCReportingLyricsViewEvent` from the catalog lyrics, sets song, duration, language, flags and source, decides whether translation changed, passes the event to `MPCLyricsReportingController`, and logs "Recorded Static PAF Event". `visibleDuration` is reset to 0 before reporting. Otherwise it returns early.
- Fields r: `StaticLyricsViewController::contentViewController`, `::song`, `::visibleDuration`, `::modelPlayEvent`; `StaticLyricsContentViewController::lyrics`, `::translation`.
- Fields w: `StaticLyricsViewController::visibleDuration` = 0.
- Calls out:
  - `StaticLyricsContentViewController.lyrics` getter (vtable 0xe8 on lyrics object), `CatalogLyrics` optional witness calls (0x30 tag check, 0x20/0x10/0x38 copy and store), `FUN_1003301e8` (unknown, called right after the lyrics read).
  - `MPCReportingLyricsViewEvent.init(catalogLyrics:)` (`_$sSo27MPCReportingLyricsViewEventC35_MusicKitInternal_MediaPlaybackCoreEyAB0efG007CatalogB0VcfC`), `.song` setter.
  - `objc_stub::FUN_10102c940(event, duration)` (duration setter, inferred), `FUN_101028d40(event, languageIdentifier)` (inferred setLanguage), `FUN_101027c20(event, 0)` (unsure), `FUN_101029720(event, modelPlayEvent)` (inferred), `FUN_101028140(event, "now_playing")` (inferred source/context), `FUN_101027be0(event, flag)` (inferred set translation-changed flag).
  - `Locale.Language.languageCode.identifier` (inferred for the language string).
  - `_$s7LyricsX0A0C11TranslationV23__derived_struct_equals` (Translation ==), `FUN_100112ac4` (optional copy, arg order unclear), `FUN_10033459c` / `FUN_1003340c0` (copy helpers, inferred).
  - `MPCLyricsReportingController` alloc/init, `FUN_101024100(controller, event)` (inferred: report the event).
  - Logging: `Logger.LyricsX.logObject`, `os_log_type_enabled`, `__os_log_impl` with format "Recorded Static PAF Event with id=%{public}s; duration=%{public}ss; song=%{public}s".
  - Song string is built from `song.title` + " (id=" + `song.id` + " catalogID=" + `song.catalogID` (or empty) + ")".
  - Helpers: `FUN_100012840` (String interpolation, inferred), `FUN_100334844` (outlined destroy), `FUN_100005e48` (class/metadata accessor, inferred).
- Values:
  - "now_playing" source string (0x79616c705f776f6e + 0xeb00000000676e69 = "now_playing", 11 bytes).
  - Duration early-exit condition: `visibleDuration <= 0.0`.
  - Log format string as above; catalog id separator " catalogID=".
  - The translation-changed flag: 0 when both optionals are nil; 1 when exactly one is nil; otherwise `!(a == b)`, as written in the branch structure.
- Unsure: meaning of flag passed to `FUN_101027be0`; meaning of `FUN_101027c20(event, 0)`; which optional is compared against which in the translation section (copy-helper argument order not known).

## 0x10043e3b0 MusicLyricsBackgroundView::initWithFrame:
- Does: initializes the stored fields, calls `super.initWithFrame:`, sets up a Combine subscription on a published player-path publisher (received on the main queue, sunk into `playerPathSubscription`), sizes and styles a gradient subview, and adds it to the view.
- Fields w: `MusicLyricsBackgroundView::metalView` = nil, `::___lazy_storage___gradientView` = nil, `::renderer` = nil, `::playerPathSubscription` (set to AnyCancellable from sink), `::isPaused` = true, `::resetDurationTask` = nil, `::crossfadeDuration` = 0 (with optional flag byte 1, i.e. nil, inferred), `::defaultDuration` = 0 (same flag byte).
- Fields r: `::playerPathSubscription` (self + offset, read-side of the write above).
- Calls out:
  - `FUN_10043f8a8` (called before super init, unknown), `_objc_msgSendSuper2` "initWithFrame:", `FUN_10043f1b0` (unknown, after super init), `FUN_100009860` (once-init), vtable 0x180 on `DAT_1014d28b8` (unknown), `FUN_10003913c` (scheduler/queue helper, inferred), `OS_dispatch_queue.main`, `SchedulerOptions` metadata.
  - Combine: `FUN_100027454` (Published publisher construction, inferred), `FUN_10043fa9c` (receive(on:) style chain, inferred), `Publisher.receive(on:options:)`, `Publisher.sink(receiveValue:)` with closure `FUN_10043fae4`, `_swift_unknownObjectWeakInit` on self.
  - `objc_stub::FUN_10043e298()` returns the gradient view (inferred), `objc_stub::bounds`, `setFrame:`, `FUN_101026780(gradientView, 0x12)` (inferred autoresizing mask), `setAlpha:`, `addSubview:`.
- Values:
  - Gradient view alpha: 0.4 (0x3fd999999999999a).
  - Autoresizing mask 0x12 (inferred UIViewAutoresizingFlexibleWidth | FlexibleHeight).
  - Initial `isPaused` = true; crossfade and default durations start at 0.
- Unsure: what the Published player-path stream carries; what `FUN_10043e298` / `FUN_10043f1b0` / `FUN_10043f8a8` do.

## 0x10043f9cc MusicLyricsBackgroundView::initWithCoder: (fatal path)
- Does: writes the same default field values as the frame init, then `_assertionFailure` ("Fatal error", file `Music/LyricsBackgroundView.swift`, line 0x20 = 32). Never returns.
- Fields w: `::metalView`, `::___lazy_storage___gradientView`, `::renderer`, `::playerPathSubscription`, `::isPaused` = true, `::resetDurationTask`, `::crossfadeDuration` = 0, `::defaultDuration` = 0 (optional flags 1).
- Values: assert line 32 (0x20), extra args 0x33, 0 (unsure).
- Unsure: nothing further.

## 0x10043f054 MusicLyricsBackgroundView::didMoveToWindow
- Does: calls `super.didMoveToWindow`, then sets the metal view's preferred frames per second. If `DeviceCapabilities.supportsHighFrameRateLyricsBackground` is false, it uses the `BackdropO22PerformanceConcessions` value (inferred: the static `preferredFramesPerSecond` from the MediaCoreUI tuple). If true, it uses the window's screen max FPS (`FUN_101021680`, default 60 when there is no window). The value is capped at 60 when the renderer is nil or `isBehindLyrics` is false, and capped at 120 when `renderer.isBehindLyrics` is true.
- Fields r: `::metalView`, `::renderer`.
- Calls out: `FUN_10043f8a8` (before super call), `_objc_msgSendSuper2` "didMoveToWindow", `DeviceCapabilities.supportsHighFrameRateLyricsBackground` (static getter), `MediaCoreUI.Backdrop.PerformanceConcessions` static getter (returns tuple: preferredFramesPerSecond, transition, blurDownsample), `CompositeRenderer.isBehindLyrics` getter (`...Tj` witness, inferred), `objc_stub::window`, `objc_stub::screen`, `FUN_101021680` (screen max FPS, inferred), `FUN_10102a360(metalView, fps)` (setPreferredFramesPerSecond, inferred).
- Values:
  - Fallback FPS when no window: 60 (0x3c).
  - Cap 60 (0x3c) when value > 59 (0x3b).
  - Cap 120 (0x78) when value > 119 (0x77) in the behind-lyrics branch.
- Unsure: the exact device-capability fallback path when `supportsHighFrameRateLyricsBackground` is false (returns the PerformanceConcessions value directly, which the decompile does not show as capped).

## 0x10073a9dc MusicNowPlayingLyricsTranslationButton::init
- Does: initializes the stored fields (icon view, menu, toggle and menu blocks, accessibility flags, specs), calls `super.initWithFrame:` with zero rect, sets maximum content size category, builds a symbol image (translate), adds a container, enables context menu as primary action, sets accessibility button trait, pins the icon and container with six constraints, and registers for trait changes.
- Fields w: `::availableOptions` = empty Set singleton, `::___lazy_storage___containerView` = nil, `::iconView` (UIImageView forAutolayout), `::menu` = nil, `::isOn` = false, `::translationToggleBlock` / `::transliterationToggleBlock` / `::menuOpenedBlock` / `::menuClosedBlock` = nil, `::accessibilityTranslationEnabled` / `::accessibilityTransliterationEnabled` = false, `::specs` (set from `FUN_10073b7d0` plus two extra values).
- Fields r: `::iconView`, `::containerView`, `::specs`.
- Calls out:
  - ObjC: `UIImageView init`, `UITraitCollection init`, `super.initWithFrame:` (zero), `setMaximumContentSizeCategory:` (`UIContentSizeCategoryLarge`), `UIImageSymbolConfiguration` via `FUN_101019240` with font, `setPreferredSymbolConfiguration` (`FUN_10102be00`, inferred), `UIImage(systemName:)` via `_systemImageNamed:` with "translate", `setImage:`, `contentView`, `addSubview:`, `setContextMenuInteractionEnabled:`, `setShowsMenuAsPrimaryAction:`, accessibility trait button (`FUN_101025b40`, `UIAccessibilityTraitButton`), `UIFont.preferredFont(forTextStyle:weight:)` (MediaCoreUI extension).
  - Accessibility: `AccessibilityIdentifier.translationButton` → `musicAccessibilityIdentifier` setter.
  - Constraints: 6 total (count field 6): icon anchors `FUN_101018980` and `FUN_101018960` equal to contentView counterparts (centerX/centerY, inferred); container top, trailing, bottom, leading equal to the button's counterparts; `NSLayoutConstraint.activate`.
  - Trait changes: `UITraitChangeRegistration` via `registerForTraitChanges:handler:` with `thunk_FUN_10073b8ec`.
  - `FUN_10073b5a8` returns a constant class reference (`0x101401298`).
- Values:
  - Symbol: "translate" (0x74616c736e617274 + 0xe900000000000065, 9 bytes).
  - Font: `UIFontTextStyleBody`, weight `UIFontWeightMedium`.
  - Max size category: `UIContentSizeCategoryLarge`.
  - Super init rect: zero.
  - Constraint count 6.
- Unsure: `objc_stub::setImage_(0, image)` has a literal 0 receiver in the decompile (decompiler artifact or a missed value, unsure); `FUN_10073b7d0` (specs builder); `FUN_101016660` / `FUN_101025b40` identities; which view IVar10 refers to (appears to be the button itself, inferred).

## 0x10073b9b8 MusicNowPlayingLyricsTranslationButton::initWithCoder: (fatal path)
- Does: writes the same field defaults as the frame init, then `_assertionFailure` ("Fatal error", file `Music/NowPlayingLyricsTranslationButton.swift`, line 45 = 0x2d, extra 0xa5). Never returns.
- Fields w: same set as the frame init (`availableOptions`, `containerView` nil, `iconView`, `menu` nil, `isOn` false, four blocks nil, two accessibility flags false, `specs`).
- Unsure: nothing further.

## 0x10073b5a8 FUN_10073b5a8 (trivial)
- Returns a constant address `0x101401298` (a class reference via `_objc_opt_self`, inferred). Called from `FUN_100284084`, `FUN_10073a9dc`, `FUN_10073b19c`, and `MusicNowPlayingLyricsTranslationButton::layoutSubviews`.

## Summary
- Classes covered: `StaticLyricsViewController` (init fatal path, viewDidLoad, viewDidDisappear), `MusicLyricsBackgroundView` (initWithFrame:, initWithCoder: fatal path, didMoveToWindow), `MusicNowPlayingLyricsTranslationButton` (init, initWithCoder: fatal path). Also touched: `StaticLyricsContentViewController` (lyrics, translation fields), `DeviceCapabilities`, `MediaCoreUI.Backdrop`.
- Flows seen:
  1. Static lyrics screen setup: `viewDidLoad` builds the layout, starts activity indicator, spawns two MainActor tasks, registers four notification observers, and, if the song has a catalog id, sends the Lyrics page metrics event.
  2. Static PAF reporting: `viewDidDisappear` (0x100330454) builds `MPCReportingLyricsViewEvent` from catalog lyrics and visible duration, reports it through `MPCLyricsReportingController`, and logs.
  3. Background view: init subscribes to a player-path publisher on the main queue; `didMoveToWindow` picks a frame rate (60 or 120 cap) for the Metal view.
  4. Translation button: builds a "translate" symbol button with a context menu and six layout constraints, and registers for trait changes.
  5. Several `initWithCoder:` paths are fatal stubs (assert "Fatal error"), so these classes can only be created programmatically.
- Most important addresses:
  - 0x10032becc: StaticLyricsViewController::viewDidLoad (layout constants, observers, metrics).
  - 0x100330454: StaticLyricsViewController::viewDidDisappear (PAF event report and log).
  - 0x10043e3b0: MusicLyricsBackgroundView::initWithFrame: (Combine subscription, gradient alpha 0.4).
  - 0x10043f054: MusicLyricsBackgroundView::didMoveToWindow (60/120 FPS caps).
  - 0x10073a9dc: MusicNowPlayingLyricsTranslationButton::init (translate symbol, constraints).
