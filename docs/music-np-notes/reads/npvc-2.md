# npvc-2

Source: /home/user/ghidra-out/batches/npvc-2.c (6809 lines, 38 functions). Read in full. CarPlay (MCD*/CPUI*/Car*): none present in this batch, nothing skipped.

Decoding notes used below: 0x3fd0000000000000 = 0.25, 0x3fd3333333333333 = 0.3, 0x3fc3333333333333 = 0.15, 0x3fe3333333333333 = 0.6, 0x3fd999999999999a = 0.4, 0x3feccccccccccccd = 0.9, 0x4010cccccccccccd = 4.2, 0x4008000000000000 = 3.0, 0x4043000000000000 = 38.0, 0x4050000000000000 = 64.0, 0x4050400000000000 = 65.0, 0x4020000000000000 = 8.0, 0x3ff0000000000000 = 1.0.

## 0x1001a857c MusicNowPlayingControlsViewController::(playing item update, FUN_1001a857c)
- Does: Handles a playing-item change on the controls VC. It compares the old and new item identifiers, and when they differ it logs "Switched to playing item", clears reaction effects, and refreshes the audio-trait button, sing indicator, time control enable state, and the video/player view. It also sets the playing-item navigation style and the queue/lyrics button selection state. Class inferred from field names.
- Fields: r nowPlaying, reactionEffectInteraction, playingItemAudioTraitButton, singIndicatorView, timeControl, autoMixTransitionInformation, playingItemNavigationStyle, presentingVideo, videoOutput, artworkView (via NowPlayingContentView), lyricsButton, queueButton. w videoOutput (cleared), autoMixTransitionInformation (via FUN_10005bb60), presentingVideo (cleared).
- Calls out: UIView animate(withTimingFunction:duration:delay:options:completion:) and animate(withSpringTimingParameters:delay:options:animations:completion:) through MusicUtilities wrappers; os_log "Switched to playing item=%{public}s"; objc setHidden:, setEnabled:, setShowsPlaybackControls:, layoutIfNeeded, playerViewController, windowScene. Music.app: FUN_1001ab39c, FUN_1001ad730, FUN_1001ad888, FUN_1001af068, FUN_1001bb318, FUN_1001bb828, FUN_1001bc4b4, FUN_1001bdd20, FUN_1001be738, FUN_1001bec88, FUN_1001bf054, FUN_1001bf7bc, FUN_1001bfed8, FUN_1001c05b8, FUN_1001c079c, FUN_1001c0c58, FUN_1001c110c, FUN_1001c14c8, FUN_1001d115c, FUN_1001d1000, FUN_1001d108c, FUN_1001d111c, FUN_1001d1128, FUN_1001d1154, FUN_1001d101c, FUN_1001cf... (none), FUN_1000f5e60, FUN_10005bb60, FUN_1000288a0, FUN_100308238, FUN_1003d5784, FUN_100478dec, FUN_10068d634, FUN_100768884, FUN_1000f5e60.
- Values:
  - UIView animate with timing curve, duration 0.25 s, delay 0 (0x3fd0000000000000), used for the audio-trait button alpha fade (alpha 0 path) and sing-indicator path, both in the "alpha == 0" and "else" branches.
  - Alpha tests: audio-trait button alpha == 0.0 chooses the fade-in path; alpha 0.0 also set on artwork view in the non-motion path, 1.0 (0x3ff0000000000000) on artworkView.
  - Layout-type to value lookup 0x80506040309 >> ((playingItem nav state & 7) << 3): byte table {0x09, 0x03, 0x04, 0x06, 0x05, 0x08} indexed by the enum case (inferred: a style-to-enum mapping).
  - Time-control slider fraction = elapsed / duration; uses FUN_10034d7ec for elapsed, FUN_1001cf940-style helpers for timing.
  - Layout index 9 is the default case (no style) in both lookups.
- Unsure: the exact enum case names behind the 0x80506040309 mapping; the spring parameters held in DAT_1014d2e38 (animate with spring object, not decoded); whether the first animate (line 342) is the audio-trait button or the sing indicator.

## 0x100cbbedc AccessibilityIdentifier.nowPlayingView getter
- Does: One-line lazy-once accessor returning the static AccessibilityIdentifier.nowPlayingView string.
- Fields: none.
- Calls out: _swift_once.
- Values: none.
- Unsure: none.

## 0x1006ad080 NowPlayingViewController::presentLyrics (FUN_1006ad080)
- Does: Presents or reverses the synced-lyrics page. It asks MusicKit whether ShowLyricsAction is supported for the current song; when reduce motion is on it fades instead of animating. Otherwise it creates a MusicNowPlayingLyricsViewController as a child VC, pins it with constraints to the view, and animates it in (or reverses it), setting the layout constants per layoutType. It logs "presentLyrics reversing" or "presentLyrics not reversing".
- Fields: r mode (NowPlayingViewController::mode payload), playingItem, controlsViewController, animationData, layoutType, timeControl, artworkView, nowPlaying, artworkCachingReference (via LyricsVC), previousMotionBackgroundDataWasReady. w animationData (through queue), layoutType not written.
- Calls out: UIView animate(withSpringTimingParameters...) and animate(withTimingFunction:...) via MusicUtilities; objc FUN_10102f500 (animate duration, view, options, block) and FUN_101022cc0; NSLayoutConstraint activateConstraints:, topAnchor/leadingAnchor/trailingAnchor/bottomAnchor constraintEqualToAnchor:; addChildViewController:, didMoveToParentViewController:; UIAccessibilityIsReduceMotionEnabled; os_log. Music.app: FUN_100005760, FUN_100005e48, FUN_100005f84, FUN_100008748, FUN_100012840, FUN_1000f5e60, FUN_1001b4994, FUN_1001b4fe0, FUN_1001c110c, FUN_1001cf940, FUN_100281dd0, FUN_1002832e4, FUN_1002833fc, FUN_100283978, FUN_100289448, FUN_100296cc0, FUN_10069a140, FUN_10069fd10, FUN_1006b26c0, FUN_1006b5f64, FUN_1006b85bc, FUN_1006b9ed8, FUN_1006c04e4, FUN_1006c35bc, FUN_1006c3838, FUN_1006c5678, FUN_1006c56b0, FUN_10077e670, FUN_10077eab4, FUN_10085891c, FUN_1006aeab4-adjacent helpers, FUN_10034d7ec, FUN_10069f... (none).
- Values:
  - Reduce-motion fade: animate duration 0.3 (0x3fd3333333333333), options 0x500000 (unsure what this bitmask is).
  - Lyrics fade-in: animate timing 0.25 (0x3fd0000000000000), delay 0.
  - Content top constraint 65.0 (0x4050400000000000) when layoutType == 1, else 0; leading/trailing magnitude 8.0 when layoutType >= 3, else 0 (layout constant dVar50).
  - Queue/lyrics leading margin override 38.0 (0x4043000000000000) when layoutType != 1.
  - Lyrics layout flag = (layoutType > 2).
  - Layout-type byte table 0x4010301 >> ((layoutType & 3) << 3) gives {1, 3, 1, 4}; used for the ShowLyrics layout selection (inferred).
  - Presentation duration 0.25 for queue-style slide, 0.3 for reduce-motion fade.
  - Timer/alpha: alpha 1.0 when mode == 0 on the CustomMarginView, 0 otherwise (inferred from alpha branch).
- Unsure: whether the lyrics VC uses a spring (the animate-spring call at line 470-ish is for the singing indicator, not the lyrics VC); the bitmask 0x500000; some FUN_ calls are unnamed in this batch.

## 0x10002e290 NSUserDefaults.MusicUtilities setter trampoline (__sSo14NSUserDefaultsC14MusicUtilitiesEyypSgxcSYRzSy8RawValueRpzluis)
- Does: Thin trampoline that forwards the RawRepresentable setter for a NSUserDefaults key to a shared implementation.
- Fields: none. Calls out: FUN_100021fd8. Values: none. Unsure: none.

## 0x100629748 FUN_100629748 (bool preference reader)
- Does: Reads a Bool preference keyed by a string. It first checks an in-memory dictionary cache (DAT_10143d6b0); on a miss it falls back to NSUbiquitousKeyValueStore.boolForKey.
- Fields: none (globals only).
- Calls out: NSUbiquitousKeyValueStore class via objc_stub::FUN_10101ac20, boolForKey:; FUN_10000c67c, FUN_100629870; _swift_beginAccess/_swift_endAccess.
- Values: none.
- Unsure: what the key is; the caller is FUN_1006a7a28 (not in this batch).

## 0x10069d53c FUN_10069d53c (motion-background mode selector)
- Does: Decides which motion-background mode the artwork should use and passes the result (bit flags) to FUN_1006a0d84. It checks reduce motion, invert colors, accessibility contrast (high contrast disables motion), the feature flag, and the editorial video artwork flavor's motionDetailTall / motionDetailSquare. If the view is not loaded it sets needsUpdateArtworkTransitionData and returns.
- Fields: r shouldShowMotionBackground, controlsViewController, motionArtworkManager, currentMotionData, needsUpdateArtworkTransitionData (set), isViewLoaded checks, state (PlayerTimeControl / NowPlayingArtworkView state byte +2). w needsUpdateArtworkTransitionData.
- Calls out: UIAccessibilityIsReduceMotionEnabled, UIAccessibilityIsInvertColorsEnabled, traitCollection.accessibilityContrast; Combine @Published key paths (currentMotionData/metadataService); FeatureFlags isEnabled. Music.app: FUN_1000288a0, FUN_100198444, FUN_1002cbbb4, FUN_1002cbd48, FUN_1006a0910, FUN_1006a0d84, FUN_100049454, FUN_10025ac18 (not here: lives in this batch as FUN_10025ac18).
- Values: flag output bits 0x10000 (motion on), 0x100 (square/tall variant), 1/2/3 (state bits from shouldShowMotionBackground): 1 when not shouldShow, 3 when shouldShow and motion data ready, 2 for other show paths (inferred).
- Unsure: meanings of the 1/2/3 and 0x100 flags; how contrast value 1 maps to the high-contrast case.

## 0x1006a3314 FUN_1006a3314 (motion-artwork show/hide animation)
- Does: Animates the motion-background artwork in or out, driven by a duration (param_1). It can swap the previous and current motion video-artwork pair, sets the artwork alpha, sets needsLayout, and starts a SwiftUI withAnimation(easeInOut) with a delay, then a UIView animate block. Returns 1 when it started an animation.
- Fields: r shouldShowMotionBackground, controlsViewController, morphingMotionArtwork, morphingMotionArtworkContainer, currentMotionData, previousMotionVideoArtwork, viewSupportsMotionBackground, artworkTransitionData. w shouldShowMotionBackground, viewSupportsMotionBackground, nowPlayingShouldShowMotionBackground.
- Calls out: SwiftUI withAnimation(_:completionCriteria:_:), Animation.easeInOut(duration:), Animation.delay(_:); UnitCurve; UIView setAlpha:, setNeedsLayout, traitCollection, animate(withDuration:...). Music.app: FUN_1006a21f4 (not here), FUN_10069f494, FUN_1006a4090, FUN_1006a0910, FUN_1006a0e1c, FUN_1006a31f0, FUN_1006a4944, FUN_1006a4ae4, FUN_1006c0470, FUN_1006c55bc, FUN_1006c560c, FUN_1006c87cc, FUN_1006c1378, FUN_1006c5624, FUN_1006c5650, FUN_100770b58, FUN_100773738, FUN_100112ac4, FUN_1000f5e60.
- Values:
  - easeInOut duration = param_1 * 0.7.
  - delay = param_1 * 0.3 when viewSupportsMotionBackground is clear, else 0.
  - Corner style: MusicCoreUI Corner.large passed to the artwork layer.
  - Artwork alpha 1.0 (0x3ff0000000000000) or 0.0 depending on the artworkTransitionData bits (0x200 path sets freezeSquareMotion = 0).
  - Morphing state corner values: uses Corner.large, and an animation completion of removed.
  - Motion frame equality via CGRect comparison for the artwork container.
- Unsure: exact meaning of artworkTransitionData bit packing; whether returned 1 means "animation started" or "completion pending" (inferred).

## 0x100c090ac MPCPlayerResponseItem.isLiveContent getter
- Does: One-line getter that reads duration and returns its isLiveContent flag.
- Fields: none. Calls out: objc_stub::duration. Values: none. Unsure: none.

## 0x1006a984c FUN_1006a984c (backgroundView lazy getter)
- Does: Lazily creates and caches a plain UIView as the NowPlayingViewController backgroundView.
- Fields: r/w ___lazy_storage___backgroundView.
- Calls out: UIView alloc, init. Values: none. Unsure: none.

## 0x1006aafc8 FUN_1006aafc8 (playback-mode preference reader)
- Does: Reads an integer NSUserDefaults value through the MusicUtilities key. It returns 2 when the value is 2, 1 when the value is 1, and 0 otherwise (and 0 when the value is absent).
- Fields: none. Calls out: FUN_1002a7cf0, FUN_100008ed8, NSUserDefaults getter via MusicUtilities subscript, _swift_dynamicCast.
- Values: returned enum 0, 1, 2.
- Unsure: which setting the key controls (the caller uses it as the layout/presentation mode).

## 0x1002fa7e0 FUN_1002fa7e0 (tracklist single-item check)
- Does: Returns 1 when the tracklist has exactly one item in its list (FUN_10102f4a0 == 1) and the item from FUN_10102f0a0 is not flagged by FUN_10101fba0; otherwise 0. Used to decide whether a single-track UI state applies.
- Fields: none. Calls out: objc_stub::tracklist, FUN_10102f4a0, FUN_10102f0a0, FUN_10101fba0, _swift_unknownObjectRelease.
- Values: returns 0/1 (uint).
- Unsure: the exact meaning of the flag checked by FUN_10101fba0.

## 0x1006ab080 NowPlayingViewController::presentQueue (FUN_1006ab080)
- Does: Presents or reverses the Up Next queue (NowPlayingQueueViewController). It creates the queue VC as a child, pins it with constraints, adds two BackdropViews with gradient masks (types 2 and 1), and sets the queue's bottomContentInset. It logs "presentQueue reversing" or "presentQueue not reversing", and handles reduce motion with a fade. It also sets the queue button selected and the lyrics button deselected.
- Fields: r mode, layoutType, animationData, controlsViewController, nowPlaying, artworkCachingReference, backdropView, queueButton, lyricsButton, contentView, isEnabled (BackdropView). w animationData, bottomContentInset (via queue), layout-dependent flags, cachingReference (queue prefetch controller).
- Calls out: UIView animate(withSpringTimingParameters:...) and animate(withTimingFunction:...) through MusicUtilities; objc FUN_10102f500 (animate), FUN_101019820/FUN_101019860 (NSLayoutAnchor helpers), activateConstraints:, addSubview:, setAllowsGroupOpacity:, setAllowsGroupBlending:, setClipsToBounds:, layer; UIAccessibilityIsReduceMotionEnabled; NSUserDefaults standardUserDefaults. Music.app: FUN_1002d3678, FUN_1002dc178 (queue VC factory), FUN_1002fbefc, FUN_1002fa454, FUN_100482468, FUN_100482a50, FUN_100482d88, FUN_10048284c, FUN_1006b19a8, FUN_1006b26c0, FUN_1006b85bc, FUN_1006b9ed8, FUN_1006c3838, FUN_1006c5678, FUN_1006c56b0, FUN_1006c35bc, FUN_1006c573c, FUN_1006c5730, FUN_1006c3d8c, FUN_10069fd10, FUN_10077e670, FUN_10077eab4, FUN_10085891c, FUN_10069a140, FUN_1001cf940, FUN_1001b4204, FUN_1001b4fe0, FUN_1001be738, FUN_1001bec88, FUN_1001bf054, FUN_1006aafc8, FUN_1006c04e4.
- Values:
  - Layout-wide test: wide case when (width >= 852 && height <= 600 && width/height >= 2.0) OR (width/height < 1.25 OR height < 669). Otherwise the narrow case.
  - Narrow (else) branch edge insets: top 0, leading 8.0 (0x4020000000000000), bottom 0, trailing 42.0. Wide branch: all zero (NSDirectionalEdgeInsetsZero).
  - Queue bottomContentInset 64.0 (0x4050000000000000).
  - Queue leading margin 38.0 (0x4043000000000000) when layoutType != 1, else 0.
  - Top constant 65.0 (0x4050400000000000) when layoutType == 1, else 0 (via FUN_1006b9ed8).
  - Animation duration 0.25 (0x3fd0000000000000) for the timing-function animate; reduce-motion path passes duration 0x33 as a denormal (effectively 0 s) with options 0x500000 (inferred: instant swap).
  - Backdrop gradientMaskType set to 2 then 1.
  - Button selected states: queueButton.setSelected(1), lyricsButton.setSelected(0).
- Unsure: the exact duration of the reduce-motion 0x33 value (denormal, inferred 0 s); meaning of options 0x500000; spring parameters in DAT_1014d2e38/DAT_1014d2e30 (not decoded).

## 0x1006aeab4 FUN_1006aeab4 (internal timeLabel overlay)
- Does: On internal-install builds with a debug user default set, it adds a UILabel "timeLabel" to the view, pins it with two constraints, and stores it in timeLabel. Otherwise it removes timeLabel if present.
- Fields: r/w timeLabel. r view.
- Calls out: DeviceCapabilities.isInternalInstall, NSUserDefaults boolForKey:, UIView forAutolayout, addSubview:, removeFromSuperview, NSLayoutConstraint activateConstraints:, topAnchor. Music.app: FUN_10077e374, FUN_101018960, FUN_101025340.
- Values: constant array size 5 and 2 (Swift array header, not layout values).
- Unsure: that the debug key string is a debug time overlay (inferred from name timeLabel).

## 0x100d1ff2c MusicCoreUI.Corner.large getter
- Does: One-line lazy-once accessor returning Corner.large. Used for the morphing artwork corner radius. Values: none. Unsure: the numeric radius is not in this function.

## 0x10025ac18 FUN_10025ac18 (motion aspect-ratio classifier)
- Does: Decides which editorial motion-detail flavor (square or tall) fits given a width and height, returning true when motion art is usable. Ratio = height/width.
- Fields: none. Calls out: EditorialVideoArtworkFlavor motionDetailSquare/motionDetailTall, Combine key paths, FUN_100049454, FUN_10025e39c.
- Values: ratio <= 1.75: if height <= 1000 and ratio < 1.4 -> false; if height > 1000 and ratio < 1.3 -> false; otherwise square. ratio > 2.2 -> false; otherwise tall.
- Unsure: which thresholds are device-specific (not verified beyond these constants).

## 0x100631b8c FUN_100631b8c (tooltip renewal)
- Does: Logs "Renewed tooltip presentation for NowPlaying" and resets a tooltip presentation state via FUN_10017328c and FUN_10062ea00.
- Fields: r/w (offset 0x80 of self, tooltip state).
- Calls out: FUN_10017328c, FUN_10062ea00, os_log.
- Values: none. Unsure: what FUN_10062ea00 does.

## 0x1006a28bc FUN_1006a28bc (motion background transition controller)
- Does: Central motion-artwork transition. It bails if the controls VC is missing or the queue/lyrics is up, calls FUN_1006a3314 to animate, and updates previous and current motion video artwork (Swift Optional diffing with VideoArtwork). It sets the artwork's freezeSquareMotion from artworkTransitionData, resets the square motion keyframe and snapshot views, and then FUN_1006a4ae4 and FUN_1006b5290 / FUN_1006b3ec4 for the square-artwork path. Returns a Bool (0 on success).
- Fields: r shouldShowMotionBackground, currentMotionData, previousMotionVideoArtwork, controlsViewController, mode, artworkTransitionData, morphing containers. w motionData (artworkView), freezeSquareMotion, motionData, squareMotionKeyframeView/squareMotionSnapshot cleared.
- Calls out: Combine key paths; objc removeFromSuperview; UIView bounds; FUN_100773738, FUN_100770b58; FeatureFlags.isEnabled.
- Values: artworkTransitionData == 0x200 short-circuits freezeSquareMotion to 0; otherwise freezeSquareMotion == (byte == 1). Mode checks: mode case 1 and 2 only.
- Unsure: bit encoding of artworkTransitionData; FUN_1006a4944/FUN_1006a4ae4 contents (not in this batch).

## 0x10005b814 NowPlayingViewController singleton metadata accessor
- Does: One-line lazy singleton metadata getter. Values: none. Unsure: none.

## 0x10098168c FUN_10098168c
- Does: Trampoline to FUN_1009812f4 with a fixed witness table. Values: none. Unsure: none.

## 0x1006a31f0 FUN_1006a31f0 (morphing layout-guide constraint swap)
- Does: Activates the morphing layout-guide constraints. It picks the dynamic set when shouldShowMotionBackground is set and the full-screen set otherwise, deactivates the first set, activates the other, then setNeedsLayout on the view.
- Fields: r shouldShowMotionBackground, morphingMotionLayoutGuideDynamicConstraints, morphingMotionLayoutGuideFullScreenConstraints.
- Calls out: NSLayoutConstraint deactivate/activate (FUN_10101a9c0 and activateConstraints:), setNeedsLayout.
- Values: none.
- Unsure: which constraint set is "full screen" vs "dynamic" by name (inferred from the branch).

## 0x10069efe0 FUN_10069efe0 (next-artwork prefetch request)
- Does: Requests the artwork image for the next item in the queue at a given fitting size. It looks up the current index, fetches the next item's metadata, sets fittingSize (param_3, param_4), destination scale from traitCollection.displayScale, and cache identifier from the default identifier. It then calls requestImage with a completion. If the artwork view has no currentImage it returns early.
- Fields: r controlsViewController, artworkView, nowPlaying, artworkCachingReference.
- Calls out: MPArtworkCatalog setFittingSize:, setDestinationScale:, setCacheIdentifier:forCacheReference:, requestImage; itemAtIndexPath:; metadataObject; traitCollection.displayScale. Music.app: FUN_1010208e0, FUN_10101ca60, FUN_10101d720, FUN_101023240, FUN_1002d... (none), FUN_1006aafc8 (not here).
- Values: none directly; size inputs are the arguments.
- Unsure: which artwork (next or previous) the caller expects.

## 0x10069dcec FUN_10069dcec (lyrics full-screen auto-hide timer)
- Does: Starts or cancels the full-screen lyrics auto-hide NSTimer. It returns early when layoutType is 3, when the controls VC shows a route picker or SharePlay management, or when lyrics are not in state 1. Otherwise it calls FUN_10029eff0 and schedules an NSTimer through FUN_101025440, guarded by a defaults flag and shouldIgnoreFullscreenTimer.
- Fields: r layoutType, mode (synced-lyrics VC), lyricsFullScreenTimer, controlsViewController (isPresentingRoutePicker, isPresentingSharePlayTogetherSessionManagement), shouldIgnoreFullscreenTimer. w lyricsFullScreenTimer.
- Calls out: NSTimer scheduledTimer via FUN_101025440 with a Swift closure block; NSUserDefaults standardUserDefaults; FUN_1001cf898, FUN_1001cf940, FUN_100198e4c-style helpers.
- Values: layoutType == 3 exits early. The timer interval is passed in the caller's argument (not decoded here).
- Unsure: the timer interval (passed as register argument); the state byte semantics.

## 0x10069f494 FUN_10069f494 (backdrop animation pause/resume)
- Does: Pauses or resumes the backdrop (Metal lyrics background) animation. It pauses when the window scene is not foreground-active (activationState == 2 means foreground), when motion art is showing, or when vocals are active or thermal pressure is high. Otherwise it resumes. Logs each case.
- Fields: r view, window, controlsViewController, nowPlaying, morphingMotionArtworkContainer, state. w MusicLyricsBackgroundView.isPaused.
- Calls out: UIWindowScene.activationState; MPCVocalsControlCommand.isTrulyActive; ICEnvironmentMonitor.sharedMonitor thermal pressure comparison; objc FUN_101029e40 and FUN_101027e40 (Metal view pause). Music.app: FUN_10069ca20, FUN_101030220, FUN_10101a780, FUN_1006a0e1c.
- Values: thermal comparison constant 0x14 (decimal 20, unsure of enum meaning). activationState == 2 means foreground-active.
- Unsure: the thermal threshold enum name.

## 0x10002aba4 FUN_10002aba4 (Swift box helper)
- Does: Allocates a Swift box for an enum/struct payload when it is indirect. Values: none. Unsure: none.

## 0x100463148 GroupActivitiesManager.SuggestionProvider.removePlayingItemSuggestion
- Does: Logs "[Suggestion] Removing playing item suggestion" and clears the playingItemSuggestion field. Not NP UI; one-line summary only. Values: none.

## 0x1006a0e1c FUN_1006a0e1c (morphing container visibility check)
- Does: Returns true when the morphing motion artwork container has a superview, and the morphing view has alpha exactly 1.0 and is not hidden.
- Fields: r morphingMotionArtworkContainer.
- Calls out: superview, alpha, isHidden. Values: alpha 1.0. Unsure: none.

## 0x10069da24 FUN_10069da24 (artwork transition cancel)
- Does: Cancels any in-flight artwork transition. It logs "Cancelling artwork transition", removes outgoingArtwork from its superview, clears artworkViewMask, calls FUN_100984e34 and FUN_1001c28a4 and FUN_100198e4c(0), and removes a Core Animation key from the morphing container's layer.
- Fields: r/w outgoingArtwork, artworkViewMask, morphingMotionArtworkContainer, controlsViewController.
- Calls out: UIView removeFromSuperview; CALayer removeAnimationForKey:; os_log.
- Values: none.
- Unsure: the animation key string (0xd000000000000021, unresolved).

## 0x1006b19a8 FUN_1006b19a8 (queue layout constants)
- Does: Recomputes the queue's bottom content inset and the queue's constraint constants (edge spacing, grabber-relative inset) from the window safe-area, grabberView frame, layoutType and screen size.
- Fields: r layoutType, controlsViewController.grabberView, isBeingDismissed; w queue bottomContentInset (+64.0 added to the computed value).
- Calls out: UIWindow safeAreaInsets; CGRect maxY; FUN_1002d3678, FUN_1002dc178, FUN_10101c3e0, FUN_10101f9e0, FUN_1009a25d8; NSLayoutConstraint setConstant:.
- Values:
  - Int.seconds(16) and Int.seconds(5) used as the max and min vertical slack (MusicUtilities seconds extension; the values are the raw numbers).
  - bottomContentInset = computed + 64.0.
  - layoutType table at DAT_101115438 supplies a per-layout offset.
  - layoutType < 2: edge insets zero, dVar18 = 16.0.
  - layoutType == 2: leading/trailing 4.0 and 16.0.
  - other layouts: 8.0, 28.0, 42.0 (edge constants).
  - Constraint constant for tag 3 is 16.0 (or -slack if not layout 3); tag 6 uses 42.0 or -12, tag 5 uses -dVar12.
- Unsure: which constraint tag numbers mean which edges (inferred from the switch order); the table at DAT_101115438 values.

## 0x1006c55bc FUN_1006c55bc (lazy witness table)
- Does: One-line lazy getter that stores a swift witness table in a global if it is not set yet. Values: none.

## 0x1006b18c0 FUN_1006b18c0 (safe frame query)
- Does: If finalSize or didAppearOnce is set, reads the view's window and frame and returns 0 (otherwise returns the input). Used to decide if the size is stable.
- Fields: r finalSize, didAppearOnce, view, window.
- Calls out: isBeingDismissed, FUN_10101f9e0, frame. Values: returns 0. Unsure: none.

## 0x1006a26b4 FUN_1006a26b4 (previous motion artwork capture)
- Does: Captures the previous motion video artwork (or nil when param_5 is zero), stores it in previousMotionVideoArtwork, and sets previousMotionBackgroundDataWasReady from FUN_10025ac18(bounds).
- Fields: r motionData.videoArtwork; w previousMotionVideoArtwork, previousMotionBackgroundDataWasReady.
- Calls out: VideoArtwork witness, Optional assignment helpers FUN_100194c70, FUN_1006a1d30; bounds.
- Values: none beyond the aspect check in FUN_10025ac18.
- Unsure: none.

## 0x1002cf088 FUN_1002cf088 (MotionArtworkManager Combine subscriptions)
- Does: Wires Combine @Published observers between MotionArtworkManager.metadataService and the motion data publishers, and sets up derived motion state (FUN_1002cdad0, FUN_1002d2ec4, FUN_1007868c0).
- Fields: r/w metadataService (MotionArtworkManager).
- Calls out: Combine Published enclosingInstance key paths; FUN_1002cdad0, FUN_1002d2ec4, FUN_1007868c0.
- Values: none. Unsure: the publisher payload types.

## 0x1006b2948 FUN_1006b2948 (layout-type change handler)
- Does: Applies a new layoutType (param_1) to the controls VC and queue/lyrics layouts. It returns early when unchanged. It sets the lyrics layout flag, updates the queue's leading margin, and sets constraint constants on the queue's item constraints (tags 3, 5, 6). For mode 0 it uses FUN_1006b19a8 or FUN_1006b2d8c; for mode 1 FUN_1006b2fd8 or FUN_1006b324c.
- Fields: r/w layoutType, currentLayoutType (controls VC), mode, controlsViewController, layout (lyrics VC), overrideLeadingMargin (CustomMarginView).
- Calls out: NSUserDefaults standardUserDefaults; FUN_1001bb080, FUN_1001cf898, FUN_1001cf940, FUN_1002832e4, FUN_10069e350, FUN_1006aafc8, FUN_1006b2d8c, FUN_1006b2fd8, FUN_1006b324c, FUN_1009a25d8; NSLayoutConstraint setConstant:; objc_stub::view, window, windowScene, activationState.
- Values:
  - Early exit when layoutType == new value.
  - Lyrics layout flag = layoutType > 2.
  - Leading margin override 38.0 when layoutType != 1, else 0.
  - Vertical constant: 65.0 when layoutType == 1, else 0.0; leading constant 8.0 when layoutType >= 3, else 0.0; constants applied as +dVar23 for tag 6, -dVar23 for tag 5, and dVar21 (65 or 0) for tag 3.
  - Foreground activationState == 2 returns 0 without updating.
- Unsure: meaning of tag numbers 3/5/6 (inferred: top/leading/trailing anchors); the mode numeric values.

## 0x1006b5290 FUN_1006b5290 (square artwork show/hide)
- Does: Shows or hides the square (non-motion) artwork. With param&1 clear it applies setAlpha/performWithoutAnimation. With param&1 set it runs a smart transition (if shouldShowSmartTransition is set) or animates with duration 0.15 s (and a deprecated 3.0 path that the flag test makes unreachable). When showing, it sets both alphas to 1.0, pins the artwork to the artworkLayoutGuide, and creates an artworkViewMask. Logs "Showing square artwork".
- Fields: r controlsViewController (artworkView, artworkLayoutGuide, shouldShowMotionBackground), morphingMotionArtworkContainer, shouldShowSmartTransition, artworkTransitionData; w artworkViewMask, alpha on artworkView.
- Calls out: objc animateWithDuration:animations:, performWithoutAnimation:, setAlpha:, setFrame:, setTranslatesAutoresizingMaskIntoConstraints:; MusicUtilities constrain(to:padding:); FUN_1006a4858, FUN_100985790, FUN_1009850a4, FUN_10002d600, FUN_10034dcc0.
- Values:
  - Animate duration 0.15 (0x3fc3333333333333) on the default path.
  - Alpha 1.0 (0x3ff0000000000000) on the artwork and its content view.
  - Layout guide padding 0.
  - Smart-transition alternative uses FUN_10034dcc0 (no duration constant here).
- Unsure: the 3.0 constant path (dead branch in this build as far as the code shows); FUN_10034dcc0 duration.

## 0x1007714c8 FUN_1007714c8 (square motion state transition)
- Does: Sets NowPlayingContentView.isSquareMotionSizeTransitioning = 1, runs one of four branches (FUN_100772bd4/FUN_100772d98 or FUN_100772808/FUN_100772938) depending on the passed state and whether the device is iPad (userInterfaceIdiom == 1) with a feature flag, then sets squareMotionContainerView alpha 0 and squareMotionKeyframeView alpha 1.0.
- Fields: r/w isSquareMotionSizeTransitioning, squareMotionState, squareMotionContainerView, squareMotionKeyframeView.
- Calls out: Combine Published key paths; traitCollection.userInterfaceIdiom; FeatureFlags.isEnabled.
- Values: alpha 0 on the container, alpha 1.0 (0x3ff0000000000000) on the keyframe view.
- Unsure: the four state branch functions (not in batch).

## 0x1006f7e84 FUN_1006f7e84 (witness helper)
- Does: One-line helper that calls a witness method on a value and returns the second parameter. Values: none.

## 0x1006f53e0 FUN_1006f53e0 (artwork background effect configuration)
- Does: Builds the NowPlayingCustomArtworkBackgroundEffectConfiguration (blur, scrim, replica) for the artwork background from the view bounds and artworkAvailableArea. It computes edge insets and blur/scrim lengths along each edge (top, bottom, left, right), shrinks the scrim when the artwork is square, and sets the replica min scale.
- Fields: r state (NowPlayingArtworkView state byte), artworkAvailableArea, bounds. None written.
- Calls out: MediaCoreUI NowPlayingCustomArtworkBackgroundEffectConfiguration Blur/Scrim/Replica/Edge initializers; SwiftUI UnitCurve (easeIn, easeInOut, inverse, value(at:)); SwiftUI Color.black, Color.opacity; CGRect Min/Max X/Y, Width, Height; objc_msgSendSuper2 (bounds); MusicUtilities seconds(8).
- Values:
  - Scrim color opacity: 0.6 (0x3fe3333333333333) when state byte[1] - 3 <= 1 (state in {3, 4}), else 0.4 (0x3fd999999999999a). (inferred from branch)
  - Replica min scale 4.2 (0x4010cccccccccccd).
  - Blur intensity max 0.9 (0x3feccccccccccccd).
  - Intensity curve value(at:) at 0.15 (0x3fc3333333333333).
  - Blur length when width <= height: Int.seconds(8) = 8.0 (the same as one pixel-length unit); otherwise DAT_1014d3650 * width.
  - Midpoint / thirds / quarter factors: (a + b) * 0.5, (c + d) / 3.0, (x * 3 + y) * 0.25 used for the edge lengths.
  - Blur uses 4 * base for the top/bottom step (local_2c0 = base * 4.0).
- Unsure: DAT_1014d3650 value (not decoded); scrim color type/enum mapping (state branches 0/1/2 and the 0xff sentinel).

## 0x10077e374 FUN_10077e374 (fixed object accessor)
- Does: One-line function returning a fixed class/object pointer (0x1014021a0). Values: none.

## Summary

Classes covered (by field names and Swift symbol prefixes): MusicNowPlayingControlsViewController, NowPlayingViewController (plus its CustomMarginView, lyrics VC, queue VC, and BackdropView wiring), NowPlayingContentView, NowPlayingArtworkView, MusicLyricsBackgroundView, MotionArtworkManager, MorphingMotionArtworkContainer/State, PlayerTimeControl, MPCPlayerResponseItem, GroupActivitiesManager.SuggestionProvider, and a few MusicCoreUI/MusicKit helpers.

Main flows seen:
- Playing-item change (FUN_1001a857c): swaps item identifiers and refreshes the audio-trait button, sing indicator, time slider, and player view with 0.25 s fades.
- Lyrics open/close (FUN_1006ad080): child VC, constraints, 0.25 s slide or 0.3 s reduce-motion fade; layout constants 65/8/38.
- Queue open/close (FUN_1006ab080): child VC, two BackdropViews, bottom inset 64, narrow vs wide inset table, 0.25 s animate with a near-zero reduce-motion path.
- Motion artwork (FUN_10069d53c, FUN_1006a3314, FUN_1006a28bc, FUN_1006b5290): choose the motion mode, cross-fade with easeInOut (duration * 0.7, delay * 0.3), or show square artwork at 0.15 s.
- Backdrop pause/resume (FUN_10069f494): pause when not foreground-active, showing motion art, vocals active, or thermal pressure; resume otherwise.
- Layout (FUN_1006b2948, FUN_1006b19a8): layoutType change updates constraint constants, queue inset and leading margin 38.
- Artwork background (FUN_1006f53e0): blur, scrim (opacity 0.6 or 0.4), replica min scale 4.2, intensity 0.9.

Top 8 functions for the Now Playing look and motion:
1. 0x1006ab080 (presentQueue): wide vs narrow insets, bottom inset 64, 0.25 s animate.
2. 0x1006ad080 (presentLyrics): layout constants 65 / 8, 38 margin, 0.25 s and 0.3 s reduce-motion paths.
3. 0x1006a3314 (motion artwork cross-fade): easeInOut duration * 0.7 and delay * 0.3, Corner.large.
4. 0x1006b5290 (square artwork show/hide): 0.15 s animate, alpha 1.0, artworkLayoutGuide pinning.
5. 0x1006f53e0 (artwork background effect): blur/scrim/replica constants 0.9, 0.6/0.4, 4.2.
6. 0x10069d53c (motion mode selector): accessibility and feature-flag gates for motion.
7. 0x1006b2948 (layout type change): 65/8/38 constants and constraint tags.
8. 0x1001a857c (playing item change): 0.25 s fades for audio-trait and sing indicator, time slider.

Inferred items are labeled inline. Unresolved: DAT_1014d2e38/DAT_1014d2e30 spring parameters, DAT_1014d3650, DAT_101115438 table values, the options bitmask 0x500000, and the thermal threshold enum (0x14).
