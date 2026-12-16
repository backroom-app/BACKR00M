# lyrics-1-p3 (Music.app iOS 27.0.1, Ghidra decompile)

Source: /home/user/ghidra-out/batches/small/lyrics-1-p3.c (1476 lines, read in full).
Class names come from the Ghidra "called by" header, so they are inferred unless the body shows them. Lazy-global values (DAT_*) are not in this file and are listed as "value not in file".

## 0x100284084 MusicNowPlayingLyricsViewController::viewDidLoad
- Does: Calls super viewDidLoad, subscribes to OptionsManager, builds the lyrics view hierarchy (container view with CAGradientLayer mask, static lyrics text view, SyncedLyricsViewController child, activity indicator, vocal attenuation slider, translation button, optional Tap-to-Radar button for internal installs), and registers notification, trait and ICEnvironmentMonitor observers.
- Fields r/w:
  - w: optionsObserver, vocalAttenuationToggleSlider, activityIndicator, container, syncedLyricsViewController, translationButton, tapToRadarButton (internal only), gradientMaskLayer, backgroundObserver, didActivateObserver, presentationObserver, dismissalObserver
  - r: nowPlaying (then tracklist/playingItem), lyricsCompositingFilter (set on container layer), ___lazy_storage___staticLyricsTextView, lyricsVisibilityStart (no), translationButton, activityIndicator
  - Writes into MusicNowPlayingLyricsTranslationButton closures: translationToggleBlock, transliterationToggleBlock, menuOpenedBlock, menuClosedBlock
- Calls out:
  - Super: viewDidLoad (_objc_msgSendSuper2)
  - OptionsManager.shared (`_$s7LyricsX0A14OptionsManagerC6sharedACvau`); options observer registered via vtable slot 0xe0 with closure FUN_1002a0918
  - SyncedLyricsViewController alloc/init (`_$s7LyricsX06SyncedA14ViewControllerCMa`, name read loosely); vtable slot 0x240 called with closure FUN_1002a0920; vtable slot 0x130 called with an item from playingItem (FUN_101020500), likely hands the current item to the synced controller (inferred)
  - Accessibility identifiers: `AccessibilityIdentifier.lyricsStaticView` / `lyricsSyncedView` via `musicAccessibilityIdentifier` setter
  - MusicCore DeviceCapabilities.isInternalInstall gate, then FUN_1002998b8 (Tap-to-Radar button) and FUN_10029bde8
  - Trait changes: UIViewController.registerForTraitChanges (two calls; second uses UITraitUserInterfaceIdiom, handler FUN_10029e7ac; first handler thunk_FUN_10029f000, trait type not resolved)
  - NotificationObserver init (`MusicUtilities.NotificationObserver`) x4, handlers FUN_1002a0948 (background), FUN_1002a0950 (didActivate), FUN_1002a0958 (presentation), FUN_1002a0960 (dismissal); notification names not resolved in this file
  - ICEnvironmentMonitor.shared (`objc_stub::sharedMonitor`) then registerObserver:
  - Translation-button block setters go through FUN_10002d600 (old closure release), handlers FUN_1002a0928/0930/0938/0940
  - FUN_100296cc0(0), FUN_100296d0c(0) (creates the vocal-attenuation slider, inferred), FUN_100112ac4 + FUN_10000ab18 (lyricsCompositingFilter read, bridged to ObjC via `_bridgeAnythingToObjectiveC`), FUN_100005760 and FUN_1000f3d54 (gradient color array), FUN_100289448, FUN_10003a688, FUN_100039dfc, FUN_10073b5a8
  - `_swift_once` lazy inits: DAT_10143a550 -> FUN_1005c45b8
- Values:
  - setAllowsGroupBlending: NO (0) on container/self layer
  - setViewRespectsSystemMinimumLayoutMargins: NO (0) on self
  - setInsetsLayoutMarginsFromSafeArea: NO (0) on self.view
  - FUN_10102a5c0(view, 1) on self.view and on container (arg 1; meaning not resolved)
  - FUN_101026ea0(0, DAT_1014d2da8) on activity indicator (value not in file)
  - FUN_1010286c0(activityIndicator, 1) (arg 1; meaning not resolved)
  - synced controller view alpha = 0
  - translationButton hidden = YES (1)
  - setMaximumContentSizeCategory: UIContentSizeCategoryLarge
  - CAGradientLayer colors array of 4: [UIColor.clear, UIColor.white, UIColor.white, UIColor.clear]; frame = container.bounds; attached to container layer via FUN_101029220 (inferred: mask)
  - Notification observers: dispatchOnMainThread = 1, usesLocalCenter = 1 (argument order inferred)
  - Tap-to-Radar only when isInternalInstall is true
- Unsure:
  - Receiver of the accessibility-identifier setter at 0x1002890... block (the FUN_100005e48 result) is not clearly traced.
  - addChildViewController_ and didMoveToParentViewController_ receivers/arguments partly lost in decompile.
  - Exact trait type of the first registerForTraitChanges array (DAT_10131a360 / FUN_10003a688 result).
  - Meaning of FUN_10029bf00-style helpers and FUN_1002a0918 closure body (not in this file).

## 0x100288520 MusicNowPlayingLyricsViewController::viewDidAppear:
- Does: Calls super viewDidAppear:, records lyricsVisibilityStart as the current Date (for visible-duration tracking, inferred), sets didAppearOnce, and if the translation button is visible calls an OptionsManager method with 5.
- Fields r/w:
  - w: lyricsVisibilityStart (Date?, non-nil, via modify access), didAppearOnce (true)
  - r: translationButton (isHidden check)
- Calls out: _objc_msgSendSuper2 "viewDidAppear:"; Date() init (`_$s10Foundation4DateVACycfC`); FUN_100194c70 (assigns into lyricsVisibilityStart); _swift_beginAccess/_swift_endAccess; OptionsManager.shared vtable slot 0xe8 (inferred: sets an option).
- Values: Date? tag args (0, 1); access flag 0x21 (modify); OptionsManager call arg 5 (meaning not resolved).
- Unsure: What the OptionsManager 0xe8 call does with 5; whether visibility-duration logic lives here (inferred only).

## 0x100288700 MusicNowPlayingLyricsViewController::viewDidDisappear:
- Does: Calls super viewDidDisappear:, runs two unnamed teardown helpers, cancels the current lyrics Task, clears currentLyricsTask, and calls FUN_100284044 with the old task pair.
- Fields r/w:
  - r: song (passed to FUN_10029c16c)
  - r/w: currentLyricsTask (the Task pointer and its second word are both zeroed)
- Calls out: _objc_msgSendSuper2 "viewDidDisappear:"; FUN_10029bf00(); FUN_10029c16c(song); Task.cancel (`_$sScT6cancelyyF`); FUN_100284044(old task words) (release or teardown, inferred).
- Values: none.
- Unsure: What FUN_10029bf00 and FUN_10029c16c do; FUN_100284044 is inferred to be release/cancel of the old task, the same helper used in the reachability handler.

## 0x100288820 MusicNowPlayingLyricsViewController::viewDidLayoutSubviews
- Does: Calls super, then lays out the container, static lyrics view, synced lyrics view, activity indicator (centered), vocal attenuation slider, translation button and Tap-to-Radar button. Two branches on the `layout` flag.
- Fields r/w:
  - r: container, syncedLyricsViewController, activityIndicator, vocalAttenuationToggleSlider, layout (byte, ==1 selects the second branch), nowPlaying (tracklist/playingItem), translationButton, tapToRadarButton
  - w: none directly (frames set through objc_stub calls)
- Calls out: _objc_msgSendSuper2 "viewDidLayoutSubviews"; FUN_10028a398 (returns a view or controller, not identified; its frame is set to self.view bounds when container exists); FUN_1002892fc (static lyrics view accessor, see 0x1002891c8); CGRect.centeringAlong(axes:in:) (`_$sSo6CGRectV11MediaCoreUIE14centeringAlong...`) with UIAxis 3; CGRectGetWidth/Height/MinX/MaxY; layoutMargins; intrinsicContentSize (slider); sizeThatFits:; playingItem; FUN_101030220 (tracklist item check); MPCPlayerResponseItem.hasStoreLyrics (`_$sSo21MPCPlayerResponseItemC5MusicE14hasStoreLyricsSbvg`); frame getter.
- Values:
  - UIAxis 3 (both axes) for activity indicator centering (raw value; enum name inferred as "both")
  - Literal 0.0 used for y/height in some branches
  - Lazy globals, values not in file: DAT_1014d2718 (FUN_100281d00), DAT_1014d2700 (FUN_100281cb8, used as a square side for the translation button), DAT_1014d2708 (FUN_100281cdc, slider y), DAT_1014d2710 (FUN_100281d24, spacing below max Y)
- Unsure:
  - Several objc_stub setFrame_ calls lost their receiver in decompile (shown as 0), so which view gets which frame is partly unknown.
  - Branch on `layout == 1` (no-layoutMargins path) meaning is inferred: probably a compact vs. regular arrangement.
  - Store-lyrics spacing: hasStoreLyrics true adds DAT_1014d2710 below Tap-to-Radar maxY (inferred).

## 0x1002891c8 MusicNowPlayingLyricsViewController::viewLayoutMarginsDidChange
- Does: Calls super, then pushes self.view.layoutMargins into the static lyrics view (via FUN_10102eda0 / FUN_10102c080), then clears those values on a second target.
- Fields r/w:
  - r: ___lazy_storage___staticLyricsTextView
- Calls out: _objc_msgSendSuper2 "viewLayoutMarginsDidChange"; FUN_1002892fc (static lyrics view); objc_stub layoutMargins; FUN_10102eda0; FUN_10102c080 (both inferred as margin setters).
- Values: none literal.
- Unsure: Exact meaning of FUN_10102eda0 and FUN_10102c080; second pair of calls with 0 arguments likely resets (inferred).

## 0x10029d2fc MusicNowPlayingLyricsViewController::contentScrollView
- Does: Returns the scroll view to use: nil unless state tag == 1; otherwise the static lyrics view when `lyrics` is nil, or the synced controller's scroll view (FUN_101019f20) when lyrics exist. Traps if the synced controller is nil.
- Fields r/w:
  - r: state (tag byte at +8), lyrics, syncedLyricsViewController
- Calls out: FUN_1002892fc; FUN_101019f20 (synced controller scroll view, inferred); SoftwareBreakpoint on nil.
- Values: state tag compared to 1.
- Unsure: Meaning of the state enum cases (tag 0 at init; tag 1 required here; the reachability handler treats nonzero as "already loaded", so tag 1 is likely "loaded/active", inferred).

## 0x10029d3b4 MusicNowPlayingLyricsViewController::initWithNibName:bundle:
- Does: Zeroes all stored properties, creates the SequentialVocalCommandsFilter bound to a shared playback controller, creates MPCLyricsReportingController, sets lyricsVisibilityStart to nil Date?, then calls super initWithNibName:bundle:.
- Fields r/w (all written to nil/0/false): nowPlaying, delegate (weak), layout, lyricsCompositingFilter, state, containerSize, artworkFrame, container, syncedLyricsViewController, ___lazy_storage___staticLyricsTextView, activityIndicator, gradientMaskLayer, translationButton, areControlsHidden, currentLyricsTask, song, modelPlayEvent, didAppearOnce, backgroundObserver, isBackgrounded, didActivateObserver, presentationObserver, dismissalObserver, optionsObserver, lyrics, activityIndicatorStartTask, sharingTransitionView, vocalAttenuationToggleSlider, tapToRadarButton
  - w: vocalCommandsFilter, reportingController, visibleDuration (0), lyricsVisibilityStart (nil)
- Calls out: SequentialVocalCommandsFilter.init(playbackController:) (`_$s9MusicCore29SequentialVocalCommandsFilterC18playbackControllerAcA...`); its metadata; _swift_once on DAT_101430cf0 -> FUN_10000944c; MPCLyricsReportingController alloc/init; Date? metadata; String bridge to NSString for nib name; _objc_msgSendSuper2 "initWithNibName:bundle:".
- Values: visibleDuration = 0; containerSize/artworkFrame zeroed; state tag 0.
- Unsure: Shared playback controller global DAT_1014d28b0 (not resolved).

## 0x10029d6f8 MusicNowPlayingLyricsViewController::initWithCoder:
- Does: Same stored-property initialization as initWithNibName:bundle:, then calls super initWithCoder:.
- Fields r/w: same set as 0x10029d3b4 (zeroed/nil); w vocalCommandsFilter, reportingController, visibleDuration, lyricsVisibilityStart.
- Calls out: as 0x10029d3b4 but without the nib-name bridge; _objc_msgSendSuper2 "initWithCoder:".
- Values: as 0x10029d3b4.
- Unsure: none beyond 0x10029d3b4.

## 0x10029db60 MusicNowPlayingLyricsViewController::environmentMonitorDidChangeNetworkReachability:
- Does: On a network reachability change, if a song is set and the environment monitor reports reachable, and no lyrics are already loaded and no lyrics task is in flight, it converts the song to a MusicKit Song, checks MusicKit Library ShowLyricsAction support, and if supported starts a MainActor Task (stored in currentLyricsTask) that performs the lyrics action; the previous task is released via FUN_100284044.
- Fields r/w:
  - r: song, state (tag byte), currentLyricsTask (the Task pointer)
  - w: currentLyricsTask (new task pair)
- Calls out:
  - objc_stub::FUN_1010203a0(param) (reachability check, returns int; inferred)
  - MusicKit.Song metadata; LegacyModelObjectConvertible conversion (`_$s29_MusicKitInternal_MediaPlayer28LegacyModelObjectConvertible...`)
  - Value-witness call to test an optional Song for nil (returns 1 when nil)
  - MusicKit.Library.ShowLyricsAction metadata and `.show` static getter (`_$s16MusicKitInternal0A13LibraryActionPAA0aB00aD0CAAE010ShowLyricsE0VRszrlE04showG0AHvgZ`)
  - MusicKit.Library.shared; Library.supportedStatus(for:action:) (`_$s8MusicKit0A7LibraryC0aB8InternalE15supportedStatus3for6action...`); SupportedStatus.isSupported getter (`..._15SupportedStatusO0A9UtilitiesE02isE0Sbvg`)
  - MainActor.shared (`_$sScM6sharedScMvgZ`) and its unownedExecutor (`_$sScA15unownedExecutorScevgTj`), _swift_task_create (task body closure DAT_1010fdb30)
  - FUN_100284044 (releases the previous currentLyricsTask pair)
  - FUN_1000f5e60 (cleanup of converted value)
  - Unreachable-block removals noted by Ghidra (no effect on reading)
- Values: Task priority/flags word 0x1c00 OR'd with the optional TaskPriority raw value (UInt8) when present; 0x1c00 alone when nil (meaning of 0x1c00 inferred as Task creation flags).
- Unsure:
  - Path where the "supported" check returns false: the function returns without starting work (inferred).
  - Whether the Task performs the ShowLyricsAction itself or only starts the lyrics fetch (the closure body is not in this file).
  - Meaning of the 1 test at the value-witness call (nil check inferred).

## 0x10029f17c LyricsSharingAnimationController::init (called from animationControllerForPresentedController:presentingController:sourceController:)
- Does: Allocates a LyricsSharingAnimationController, sets didPrepareAnimations to NO, creates a UIViewPropertyAnimator (stampAnimator) with a shared timing-parameter global, stores the source view controller (existential with a witness table), then calls super init.
- Fields r/w:
  - w: LyricsSharingAnimationController.didPrepareAnimations (false), stampAnimator (UIViewPropertyAnimator), sourceViewController (existential, two words)
- Calls out: FUN_10045f8c4(0) (superclass metadata); _objc_allocWithZone; _swift_once on DAT_101430588 -> FUN_100340970; objc_stub::FUN_10101e1c0 (UIViewPropertyAnimator init with args 0 and DAT_1014d2838; exact initializer not identified); _objc_msgSendSuper2 "init".
- Values: didPrepareAnimations = NO (0); animator init first arg 0; timing global DAT_1014d2838 (value not in file).
- Unsure: Which UIViewPropertyAnimator initializer (duration vs. timing parameters) is used; the content of the timing global.

## Summary

Classes covered:
- MusicNowPlayingLyricsViewController (lifecycle, layout, init/initWithCoder, reachability, content scroll view): inferred from "called by" headers.
- LyricsSharingAnimationController (one init, from the animation-controller factory).
- Referenced but not decompiled here: MusicNowPlayingLyricsTranslationButton (closure fields), SyncedLyricsViewController, MPCLyricsReportingController, SequentialVocalCommandsFilter.

Flows seen:
1. Load: viewDidLoad builds the hierarchy (container with gradient mask, static lyrics view, synced lyrics child, translation button, optional Tap-to-Radar) and subscribes to options, notifications, traits and the network monitor.
2. Appear: viewDidAppear records visibility start and conditionally calls OptionsManager.
3. Lyrics fetch: a reachability change with a song and no loaded lyrics starts a MainActor Task that checks MusicKit ShowLyricsAction support; viewDidDisappear cancels that Task.
4. Layout: viewDidLayoutSubviews and viewLayoutMarginsDidChange position subviews and apply margins; the layout flag selects one of two arrangements.

Most important addresses:
- 0x100284084 MusicNowPlayingLyricsViewController::viewDidLoad (main view construction and observer wiring)
- 0x10029db60 MusicNowPlayingLyricsViewController::environmentMonitorDidChangeNetworkReachability: (lyrics Task start, ShowLyricsAction check)
- 0x100288820 MusicNowPlayingLyricsViewController::viewDidLayoutSubviews (layout math with lazy-global constants)
- 0x10029d3b4 MusicNowPlayingLyricsViewController::initWithNibName:bundle: (full field zeroing, state/observer defaults)
- 0x100288700 MusicNowPlayingLyricsViewController::viewDidDisappear: (lyrics Task cancel)
