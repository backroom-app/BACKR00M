# miniplayer

Source: /home/user/ghidra-out/batches/miniplayer.c (8138 lines, 122 functions). Notes are written in file order; CarPlay (MCD*, CPUI*, Car*) functions are skipped.

## 0x10003a8dc BottomPlayerViewController::viewWillLayoutSubviews
- Does: calls super, fetches `self.view`, reads its `bounds`, resets a flag to 0, then calls FUN_1002a39e0 with a local 4-word rect+flag struct.
- Fields: none directly.
- Calls out: _objc_msgSendSuper2 (viewWillLayoutSubviews), objc_stub::view, objc_stub::bounds, FUN_1002a39e0.
- Values: none.
- Unsure: the local struct passed to FUN_1002a39e0 is built from `bounds` (inferred).

## 0x10003ba18 BottomPlayerViewController::viewDidLayoutSubviews
- Does: thin wrapper that calls FUN_10003a98c (the real layout pass). The rest is stack-check noise.
- Calls out: FUN_10003a98c.

## 0x10005a038 BottomPlayerViewController::artworkView (getter)
- Does: returns the `artworkView` field.
- Fields: r artworkView.

## 0x10005de9c BottomPlayerViewController::loadView
- Does: calls FUN_1002a5e1c(0) first, then allocates an instance of the class from metadata (`_swift_getObjCClassFromMetadata` + `_objc_allocWithZone`), calls `init`, and sets it as `self.view`.
- Calls out: FUN_1002a5e1c, objc_stub::init, objc_stub::setView:.
- Values: none.
- Unsure: which class is allocated (the RouteButtonWorkaround-style container, inferred from the nested `loadView` closure symbols `...loadViewFT_T_L_4View` in this file).

## 0x10005df10 BottomPlayerViewController::viewDidLoad
- Does: thin wrapper that calls FUN_100033904.
- Calls out: FUN_100033904.

## 0x100060a28 BottomPlayerViewController::accessibilityUpdateMetadata
- Does: empty (returns).

## 0x10006cf90 BottomPlayerViewController::setArtworkView:
- Does: stores the argument into `artworkView` (plain setter, no release logic shown beyond ARC).
- Fields: w artworkView.

## 0x100074180 BottomPlayerViewController::viewDidAppear:
- Does: thin wrapper that calls FUN_1000741d4 with the Bool argument.
- Calls out: FUN_1000741d4.

## 0x1002a170c BottomPlayerViewController::init
- Does: returns the result of FUN_1002a10b0 (designated init body).
- Calls out: FUN_1002a10b0.

## 0x1002a1730 BottomPlayerViewController::initWithCoder:
- Does: returns the result of FUN_1002a6118 (coder init body).
- Calls out: FUN_1002a6118.

## 0x1002a38a0 BottomPlayerViewController::viewWillDisappear:
- Does: calls super, then gets FUN_10003d63c() (returns an object), and via vtable slot 0xe8 and slot 0x100 on objects it calls a method on that object and on `nowPlayingItemStackView` (field read at `___lazy_storage___nowPlayingItemStackView`) setting a byte at offset 0x18 to 0 (looks like a "isActive/isHidden" flag cleared), then calls the returned accessor with 0.
- Fields: r ___lazy_storage___nowPlayingItemStackView.
- Calls out: _objc_msgSendSuper2 (viewWillDisappear:), FUN_10003d63c.
- Values: the 0 value is the only constant.
- Unsure: exact semantics of the vtable calls (Swift class vtable offsets 0xe8, 0x100; inferred as a pause/teardown on the stack view when the mini player disappears).

## 0x1002a3d04 _$s2os6LoggerV9MusicCoreE10NowPlayingO0C0E12bottomPlayerACvau (logger accessor, unsafeMutableAddressor)
- Does: lazily initializes an os.Logger static for `MusicCore.NowPlaying.bottomPlayer` (swift_once + FUN_100005f84).
- Calls out: _swift_once (FUN_1002a5ad4 initializer), FUN_100005f84, __s2os6LoggerVMa.

## 0x1002a3d68 BottomPlayerViewController::gestureRecognizer:shouldReceiveTouch:
- Does: returns false (0) when the touch's view is a `UIButton`; returns true when the view is nil or not a UIButton.
- Calls out: objc_stub::view, _swift_dynamicCastObjCClass (UIButton class).
- Values: none. Effect: the mini player's gesture (likely the open-Now-Playing gesture) ignores touches that begin on buttons (inferred).

## 0x1002a3dcc BottomPlayerViewController::gestureRecognizer:shouldRecognizeSimultaneouslyWithGestureRecognizer:
- Does: returns true unconditionally.

## 0x1002a3dd4 RouteButtonWorkaround::gestureRecognizerShouldBegin:
- Does: returns true unless the gesture recognizer is a `UITapGestureRecognizer` (returns `cast == nil`). So taps are rejected, other recognizers begin.
- Calls out: _swift_dynamicCastObjCClass (UITapGestureRecognizer).
- Unsure: purpose (inferred: lets a tap go to the route button rather than the pan/gesture on the bar).

## 0x1002a3e14 RouteButtonWorkaround::initWithFrame:
- Does: forwards frame (origin x/y, size w/h) to FUN_1002a5cb4.
- Calls out: FUN_1002a5cb4.

## 0x1002a3e2c RouteButtonWorkaround::initWithCoder:
- Does: returns FUN_1002a5d48().
- Calls out: FUN_1002a5d48.

## 0x1002a3e5c BottomPlayerViewController::routeLabel (getter)
- Does: returns `routeLabel`.
- Fields: r routeLabel.

## 0x1002a3e6c BottomPlayerViewController::setRouteLabel:
- Does: stores `routeLabel`.
- Fields: w routeLabel.

## 0x1002a3eb4 BottomPlayerViewController::skipButton (getter)
- Does: returns `skipButton`.
- Fields: r skipButton.

## 0x1002a3ec4 BottomPlayerViewController::setSkipButton:
- Does: stores `skipButton`.
- Fields: w skipButton.

## 0x1002a3f0c BottomPlayerViewController::playPauseButton (getter)
- Does: returns `playPauseButton`.
- Fields: r playPauseButton.

## 0x1002a3f1c BottomPlayerViewController::setPlayPauseButton:
- Does: stores `playPauseButton`.
- Fields: w playPauseButton.

## 0x1002a3f64 BottomPlayerViewController::reverseButton (getter)
- Does: returns `reverseButton`.
- Fields: r reverseButton.

## 0x1002a3f74 BottomPlayerViewController::setReverseButton:
- Does: stores `reverseButton`.
- Fields: w reverseButton.

## 0x1002a3fbc BottomPlayerViewController::sharedListeningParticipantsLabel (getter)
- Does: returns `sharedListeningParticipantsLabel`.
- Fields: r sharedListeningParticipantsLabel.

## 0x1002a3fcc BottomPlayerViewController::setSharedListeningParticipantsLabel:
- Does: stores `sharedListeningParticipantsLabel`.
- Fields: w sharedListeningParticipantsLabel.

## 0x1002a46f8 BottomPlayerViewController::accessibilityNowPlayingResponse (getter)
- Does: returns the `nowPlaying` field (the accessibility response target is the nowPlaying object).
- Fields: r nowPlaying.

## 0x1002a4708 BottomPlayerViewController::initWithNibName:bundle:
- Does: reports unimplemented initializer (`__swift_stdlib_reportUnimplementedInitializer`, "Music.BottomPlayerViewController", "init(nibName:bundle:)"). Does not return.

## 0x1002a473c BottomPlayerViewController::.cxx_destruct
- Does: releases stored properties: playActivityFeature (bridge), prefersActionSliderAlternativeDidChangeObserver, invertColorsStatusDidChangeObserver, motionRestrictionsObserver, videoArtworksObserver, motionArtworkManager, sharePlayTogetherParticipantsSubscription, glissandoDataSource, playerSubscriptions (bridge), transportControlsController, reverseButtonConfiguration/playPauseButtonConfiguration/skipButtonConfiguration (bridge at +0x10), cancellables (bridge), dragDropController.
- Fields: r (release) the listed fields above.

## 0x1002a4cf8 BottomPlayerViewController::interaction:didChangeWithContext:
- Does: retains the context argument, passes it to FUN_1002a6798, then releases it. Context-menu/interaction callback (inferred: UIInteraction context change).
- Calls out: FUN_1002a6798.

## 0x1002a553c BottomPlayerViewController::videoOutputShouldAutomaticallyDismissAtPictureInPictureStart:
- Does: returns false (0). PiP does not auto-dismiss the mini player.

## 0x1002a5910 BottomPlayerViewController::contextMenuInteraction:willPerformPreviewActionForMenuWithConfiguration:animator:
- Does: retains the animator, calls FUN_1002a7014(animator), releases it. Preview-commit handler (inferred: the context-menu preview tap path that opens Now Playing).
- Calls out: FUN_1002a7014.
- Unsure: whether FUN_1002a7014 presents Now Playing; read in the next batch notes.

## 0x1002a5a60 BottomPlayerViewController::contextMenuInteraction:configurationForMenuAtLocation:
- Does: calls FUN_1002a7148(x, y, interaction) and returns its result (a UIContextMenuConfiguration, inferred).
- Calls out: FUN_1002a7148.
- Values: none.

## 0x1002a5b40 _$s2os6LoggerV9MusicCoreE10NowPlayingO0C0E12bottomPlayerACvgZ (logger getter)
- Does: returns the os.Logger for the bottomPlayer category (swift_once + FUN_100005f84, then a witness call).
- Calls out: _swift_once (FUN_1002a5ad4), FUN_100005f84.

## 0x1002a5c28 _TtCFC5Music...loadViewFT_T_L_4View::systemLayoutSizeFittingSize:
- Does: calls `sizeThatFits:` on self via objc_msgSend and returns the width with the height unchanged (passes the input height through).
- Calls out: objc_msgSend (sizeThatFits:).

## 0x1002a5c2c _TtCFC5Music...loadViewFT_T_L_4View::systemLayoutSizeFittingSize:withHorizontalFittingPriority:verticalFittingPriority:
- Does: same as above; priorities are ignored.
- Calls out: objc_msgSend (sizeThatFits:).

## 0x1002a5c30 _TtCFC5Music...loadViewFT_T_L_4View::sizeThatFits:
- Does: computes the fitting size for the nested container view. Width = input width minus 2 * `HIO.SizeClass.margin`, clamped to [400, 690]. Height = input height clamped to a max of 64.
- Calls out: __s11MusicCoreUI2HIO9SizeClassO...cfC (SizeClass init), __s11MusicCoreUI2HIO9SizeClassO6margin...vg (margin getter).
- Values: min width 400.0, max width 690.0, max height 64.0. The margin value is not in this file (read from MusicCoreUI at runtime).
- Note: 400 is applied as a floor (`max(400, w - 2*margin)`), then `min(..., 690)`.

## 0x1002a5c98 _TtCFC5Music...loadViewFT_T_L_4View::initWithFrame:
- Does: forwards the frame to FUN_1002a5cb4 along with self/_cmd, a 0 argument and FUN_1002a5e1c (loadView init helper).
- Calls out: FUN_1002a5cb4, FUN_1002a5e1c.

## 0x1002a5d2c _TtCFC5Music...loadViewFT_T_L_4View::initWithCoder:
- Does: returns FUN_1002a5d48().
- Calls out: FUN_1002a5d48.

## 0x100d09b18 _$s11MusicCoreUI2HIO12BottomPlayerO8OrnamentO17overlappingHeight...vau (lazy accessor)
- Does: swift_once initializer for `HIO.BottomPlayer.Ornament.overlappingHeight` (static CGFloat).
- Calls out: _swift_once (FUN_100d09af4).

## 0x100d09b68 _$s11MusicCoreUI2HIO12BottomPlayerO8OrnamentO17overlappingHeight...vgZ (getter)
- Does: forces the initializer for `Ornament.overlappingHeight` (FUN_100d073fc), value not shown here.
- Values: the constant is set in FUN_100d09af4 (not in this file; unknown).

## 0x100d09bf0 _$s11MusicCoreUI2HIO12BottomPlayerO8OrnamentO6offset...vau (lazy accessor)
- Does: swift_once initializer for `HIO.BottomPlayer.Ornament.offset` (CGPoint).
- Calls out: _swift_once (FUN_100d09b8c).

## 0x100d09c40 _$s11MusicCoreUI2HIO12BottomPlayerO8OrnamentO6offset...vgZ (getter)
- Does: returns the CGPoint `Ornament.offset` (value from FUN_100d09b8c, not in this file).

## 0x100d09c94 _$s11MusicCoreUI2HIO12BottomPlayerO4size15dynamicTypeSize...FZ (static size(dynamicTypeSize:))
- Does: returns a Double (the CGFloat `size` for a dynamic type size). Checks the DynamicTypeSize against a threshold via `SwiftUI.DynamicTypeSize` comparison (`geo` symbol `<`/`>=`, inferred); if the input is non-nil and at or above the accessibility1 threshold, the result is 924.0, otherwise 784.0. If the input is nil, the result is 784.0.
- Values: 924.0 (accessibility size), 784.0 (default).
- Unsure: which parameter is the return (width/height) and the exact comparison direction (inferred from `DynamicTypeSize.accessibility1` symbol name).

## 0x100d09e04 _$s11MusicCoreUI2HIO12BottomPlayerO13buttonSpacing...vau (lazy accessor)
- Does: swift_once initializer for `HIO.BottomPlayer.buttonSpacing` (CGFloat). Value in FUN_100d09de0, not in this file.

## 0x100d09e54 _$s11MusicCoreUI2HIO12BottomPlayerO13buttonSpacing...vgZ (getter)
- Does: forces the initializer FUN_100d09de0 and returns `buttonSpacing`.

## 0x100d09e9c _$s11MusicCoreUI2HIO12BottomPlayerO24contentHorizontalPadding...vau (lazy accessor)
- Does: swift_once initializer for `HIO.BottomPlayer.contentHorizontalPadding` (CGFloat). Value in FUN_100d09e78, not in this file.

## 0x100d09eec _$s11MusicCoreUI2HIO12BottomPlayerO24contentHorizontalPadding...vgZ (getter)
- Does: forces the initializer and returns `contentHorizontalPadding`.

## 0x100d0a480 _$s11MusicCoreUI2HIO12BottomPlayerOMa (metadata accessor)
- Does: returns the type metadata for `HIO.BottomPlayer`. Trivial.

## 0x100d0a490 _$s11MusicCoreUI2HIO12BottomPlayerO8OrnamentOMa (metadata accessor)
- Does: returns the type metadata for `HIO.BottomPlayer.Ornament`. Trivial.

## 0x1002a39e0 FUN_1002a39e0
- Does: copies a 4-word rect plus a flag byte into `lastKnownViewBounds`. If the flag is 1 in both old and new, or the flag matches and the old/new width and height are equal (NaN-aware), it returns early. Otherwise it calls FUN_10005e764, FUN_100033484 and FUN_100072284 (layout update).
- Called by: viewWillLayoutSubviews.
- Fields: r/w lastKnownViewBounds.
- Calls out: FUN_10005e764, FUN_100033484, FUN_100072284.
- Unsure: what the three callees do (inferred: relayout of the bar and its contents when bounds change).

## 0x10003a98c FUN_10003a98c (main layout pass, called by viewDidLayoutSubviews)
- Does: calls super viewDidLayoutSubviews, then lays out the bar's content row by row (inferred from geometry). Reads `contentMode` (a byte, compared against 1, 2 and 3, i.e. size tiers) and `effectiveUserInterfaceLayoutDirection` (1 is treated as right-to-left, inferred). Layout steps:
  1. Leading transport buttons, in order: shuffleButton, reverseButton, playPauseButton, skipButton, repeatButton, plus routeButton (an MPRouteButton; sized by `sizeThatFits:`) when the MediaRemoteON flag is on. Each is a square centered vertically (`centeringAlong` axis 2) at x advancing by a spacing value. Non-route buttons are 32.0 pt (contentMode <= 1) or 36.0 pt (contentMode >= 2). Spacing between shown buttons is 12.0 (contentMode <= 1) or 8.0 (contentMode >= 2). Hidden (alpha 0) buttons are skipped.
  2. Trailing buttons from queueButton, lyricsButton, contextMenuButton (filtered to non-nil and alpha > 0), each placed from the trailing edge at MaxX - 42.0 (contentMode <= 2) or MaxX - 48.0 (contentMode >= 3), with size 42.0 or 48.0 wide. Positions step by 42 or 48 (48 when the button is a HitMyRectButton check passes, otherwise 42; inferred).
  3. Artwork: `artworkFrame` is set to x = leading inset (or trailing edge minus a computed offset in RTL), y = top offset + MinY, width = height = a square side `dVar30` (the content height minus the vertical insets). `artworkView` is given that frame only when its superview is `view` (or both are nil).
  4. Labels: routeLabel (MPRouteLabel) and sharedListeningParticipantsLabel are measured with `sizeThatFits:` and placed with an 8.0-pt inset from the leading or trailing edge (sharedListeningParticipantsLabel), then routeLabel uses the gap value below. A static spacing value comes from a lazily initialized global (DAT_1014d2768, value not in this file).
  5. Stack: the `nowPlayingItemStackView` (via FUN_10003d63c) gets its frame set from the computed rect (origin from the label block, size from the content height).
- Fields: r contentMode, shuffleButton, reverseButton, playPauseButton, skipButton, repeatButton, routeButton, queueButton, lyricsButton, contextMenuButton, routeLabel, sharedListeningParticipantsLabel, artworkView, ___lazy_storage___nowPlayingItemStackView; w artworkFrame.
- Calls out: objc_stub::view, effectiveUserInterfaceLayoutDirection, bounds, directionalLayoutMargins, displayScale, traitCollection, intrinsicContentSize, sizeThatFits:, setFrame:, alpha, isHidden, frame, superview; MediaCoreUI CGRect helpers (`centeringAlong:in:`, `centeringAlong:bounds:scale:`, `applyingLayoutDirection:in:bounds:`, `inset:by:for:`, NSDirectionalEdgeInsets `vertical`); CoreGraphics CGRectGetMinX/MaxX/MinY/Height/Width; MediaCoreUI HitMyRectButton type check; MusicUtilities `Int.seconds` (value 10 for contentMode >= 2, otherwise 2.0 for the label gap); FUN_10003d63c; FUN_1002a3a64; FUN_100007c4cc/FUN_1009a2a90 (array element access).
- Values: button sizes 32.0 / 36.0 (center buttons), 42.0 / 48.0 (trailing buttons); spacing 12.0 / 8.0; top inset 6.0 (contentMode <= 2) or 1.0 (>2); bottom/extra inset 2.0 (contentMode <= 2) or 0.0 (>2); label edge inset 8.0; label gap 2.0 or 10.0 (`Int.seconds(10)`, contentMode >= 2; the variable name is inferred). Center button alignment is axis 2 (vertical, inferred).
- Unsure: exact meaning of contentMode tiers (inferred: 0/1/2/3 are compact/regular/accessibility sizes); which trailing button is first; `DAT_1014d2768`, `FUN_10003d63c`, and `FUN_1002a3a64` values are in other batches. Left-hand vs right-hand branches are inferred from `effectiveUserInterfaceLayoutDirection == 1`.

## 0x1002a5e1c FUN_1002a5e1c
- Does: returns a metatype/class reference (0x1013f74a8) used as the class for loadView's `init`.
- Calls out: _objc_opt_self.

## 0x100033904 FUN_100033904 (body of viewDidLoad)
- Does: calls super viewDidLoad, then sets up the whole bar:
  1. If the FeatureFlags `MediaRemoteON` flag is enabled: creates MPMediaControls (w mediaControls); creates a route button (w routeButton, class via FUN_1002a5c04, a RouteButtonWorkaround-style subclass, inferred); sets its accessory image to `UIImage.systemImageNamed("airplayaudio")`; hides its route label (setRouteLabelHidden:1); sets tintColor from a lazy global (FUN_1005c46c8); sets hitRectInsets to -20.0 on all four sides; attaches UIControl handlers (touchDown via event 1 with FUN_1002a7ebc, event 0x80 via FUN_1002a7ec4, event 0x40 via FUN_1002a7ecc); adds it as a subview of `view`.
  2. Sets `view.directionalLayoutMargins`: `setViewRespectsSystemMinimumLayoutMargins:false`, `setInsetsLayoutMarginsFromSafeArea:false`, and `layer.setShadowPathIsBounds:true`.
  3. Builds an observable model (0xa8-byte object) that holds the view and dragDropController (w dragDropController, callback FUN_1002a7d44). Calls FUN_10002d600, FUN_10005f36c, FUN_10005fa00 (setup, inferred).
  4. Adds a UILongPressGestureRecognizer (w playbackCancellationGesture): numberOfTouchesRequired = 2, minimumPressDuration = 2.0 (0x4000000000000000), handler FUN_1002a1988, delegate = self, added to `view`.
  5. Creates an MPRouteLabel (w routeLabel), font from a lazy global (FUN_1002a0ef8), textColor = UIColor.labelColor, added to `view`.
  6. Adds the `nowPlayingItemStackView` (via FUN_10003d63c) as a subview of `view`, sets its accessibility identifier to "Bottom Player" (string literal, inferred identifier), and sets an accessibility flag from `preferredContentSizeCategory.isAccessibilityCategory`.
  7. Shuffle button (r shuffleButton): clipsToBounds true; pointer style from `UIPointerStyle.capsule` (MusicCoreUI); colors: defaultColor = secondaryLabelColor, selectedColor = tintColor, selectedBackgroundColor = clearColor, dimmedBackgroundColor = clearColor (all on `NowPlayingShuffleButton` class globals); hitRectInsets from UIEdgeInsetsZero; touchUpInside (0x40) handler FUN_1002a1d8c; added to `view`.
  8. Repeat button (r repeatButton): same colors pattern on `NowPlayingRepeatButton`; touchUp (0x40) handler FUN_1002a1f7c; added to `view`.
  9. Reverse button (w reverseButton): `UIButton.buttonWithType:0` cast to NowPlayingTransportButton; wantsHighlightIndicator = false; highlightIndicatorView hidden; clipsToBounds; tint = same tint global as above; highlightIndicatorWidth = 32.0 and its width constraint constant = 32.0; control handlers 0x40 (FUN_1002a7d4c), 0x1000000 PrimaryActionTriggered (FUN_1002a7d54), 0x2000000 MenuActionTriggered (FUN_1002a7d80); hitRectInsets from UIEdgeInsetsZero; contentCompressionResistancePriority(0x443c0000 = 752.0) on the horizontal axis; _setTouchInsets zero; added to `view`.
  10. Play/pause button (w playPauseButton): same as reverse, width 32.0, touchUp handler FUN_1002a7dac.
  11. Skip button (w skipButton): same as reverse, width 32.0; handlers FUN_1002a7db4 (0x40), FUN_1002a7dbc (PrimaryAction), FUN_1002a7de8 (MenuAction).
  12. Wires Combine subscriptions: `receive(on: DispatchQueue.main)` sinks FUN_10005de08, FUN_100060330, FUN_100060338 (playback/state publishers), stored in `playerSubscriptions` (AnyCancellable store). Also `$isMotionDisabled` from `NowPlayingArtworkRestrictionsMonitor.shared`, and `GroupActivitiesManager` `$isLoading` / `$participantsCount` (SharePlay, inferred).
  13. transportControlsController: sets its callback (FUN_10005dbf0) and a retained context.
  14. Registers a trait-change handler for `UITraitTabAccessoryEnvironment` on `view` (registerForTraitChanges with FUN_10005e70c); stores the environment into `lastSpecifiedTabAccessoryEnvironment` when it is >1 (inferred: tab accessory placement, e.g. inline vs. floating).
- Fields: r/w mediaControls, routeButton, routeLabel, shuffleButton, repeatButton, reverseButton, playPauseButton, skipButton, playbackCancellationGesture, dragDropController, playerSubscriptions, transportControlsController, lastSpecifiedTabAccessoryEnvironment, ___lazy_storage___nowPlayingItemStackView, contentMode.
- Calls out: UIKit (UIButton buttonWithType, UILongPressGestureRecognizer init/setNumberOfTouchesRequired/setMinimumPressDuration/addGestureRecognizer/setDelegate, MPRouteLabel init, MPMediaControls init, UIColor labelColor/secondaryLabelColor/tintColor/clearColor, UIImage systemImageNamed, UIPointerStyle capsule, registerForTraitChanges, UIContentSizeCategory isAccessibilityCategory); Combine (receive(on:), sink, AnyCancellable store); MediaCoreUI (NowPlayingArtworkRestrictionsMonitor, HitMyRectButton); MusicCore (GroupActivitiesManager, AccessibilityIdentifier.bottomPlayerView); MusicUtilities ControlEventHandling `on:handler:` (UIControl events), gesture `addHandler`; FUN_1002a1988, FUN_1002a1d8c, FUN_1002a1f7c, FUN_1002a7d44 (callbacks), FUN_10005e94c, FUN_10005ed24, FUN_10003a008, FUN_10003a02c, FUN_10003a394, FUN_10003a3b8, FUN_10003949c, FUN_1000394d8, FUN_10005ae8c, FUN_1002a0ef8, FUN_1005c46c8, FUN_1002a5c04.
- Values: 32.0 (transport button size and highlight width), 2.0 (long-press minimum duration is 2.0), 2 (numberOfTouchesRequired), -20.0 (route button hitRectInsets), 752.0 (content compression priority), UIControl event masks: 0x40 TouchUpInside, 0x80 TouchUpOutside, 0x1 TouchDown, 0x1000000 PrimaryActionTriggered, 0x2000000 MenuActionTriggered.
- Unsure: which Combine publishers feed the three sinks (their symbols are in the batch but not decoded); whether the MediaRemoteON branch is always taken in production (the flag value is set elsewhere).
- Remainder of the body (after step 14):
  15. Trait observers: registerForTraitChanges for HorizontalSizeClass + PreferredContentSizeCategory (handler FUN_1002a7e14), UIUserInterfaceStyle (on the view controller, handler FUN_1002a6064), and PreferredContentSizeCategory again (handler FUN_1002a6088).
  16. Combine sinks on `GroupActivitiesManager` (`$participantsCount` sink FUN_1002a7e1c; `$isLoading` via receive(on: main) into the store).
  17. `MotionArtworkManager.allowNowPlayingTallMotionArtwork` is set from `accessibilityContrast` (false when contrast == 1) and otherwise from `!UIAccessibilityIsInvertColorsEnabled()` (inferred gating for tall motion artwork). FUN_1002cb5cc runs after.
  18. Observers: `invertColorsStatusDidChangeObserver` (NotificationObserver, handler FUN_1002a7e64) and `prefersActionSliderAlternativeDidChangeObserver` (handler FUN_1002a7e6c).
  19. `NowPlayingConfiguration.insert` with a range (args 2 and 12, inferred), then the `_currentNowPlayingMotionData` Published sink (receive(on: main)).
  20. Sinks: `videoArtworksObserver` (FUN_1002a7eac), `NowPlayingArtworkRestrictionsMonitor.shared.$isMotionDisabled` (receive(on: main), then a sink into FUN_1002a7eb4 stored as `motionRestrictionsObserver`).
  21. Sets `view.accessibilityIdentifier` from `MusicCore.AccessibilityIdentifier.bottomPlayerView`; FUN_1002a324c, FUN_10006052c and FUN_1002a3368 run last (not expanded here).
- Values in this function: 0x443c0000 = 752.0 (compression priority, horizontal axis); 0x4000000000000000 = 2.0 (press duration).

## 0x1000741d4 FUN_1000741d4 (body of viewDidAppear:)
- Does: calls super viewDidAppear with the flag, then sets a flag byte to 1 on the object returned by FUN_10003d63c (likely the nowPlayingItemStackView's title object) via vtable slots 0xe8 and 0x100 (same pattern as viewWillDisappear, with 1 instead of 0; inferred: "appear" / "start" of title marquee), then calls `window` and FUN_10007b65c with the window.
- Fields: r ___lazy_storage___nowPlayingItemStackView.
- Calls out: _objc_msgSendSuper2 (viewDidAppear:), FUN_10003d63c, objc_stub::view, objc_stub::window, FUN_10007b65c.
- Values: the 1 flag, 0 in the vtable calls (not a constant of the UI itself).

## 0x10002d600 FUN_10002d600
- Does: releases a retained object if non-nil (`_swift_release`). Trivial helper.

## 0x1000f5e60 FUN_1000f5e60
- Does: lazily gets a Swift metadata (FUN_100005760) and calls its destroy/release witness on the given value. Trivial helper.

## 0x1002a10b0 FUN_1002a10b0 (designated init body, called by init)
- Does: sets every stored property of the controller to its initial value, then calls super `initWithNibName:bundle:` (nil, nil) and sets up the view and playback model:
  - artworkView = nil; artworkFrame = zero rect; nowPlaying = nil.
  - playActivityFeature = `MusicUI.Metrics.FeatureName.miniPlayer` raw string value (named case).
  - autoMixTransitionInformation = nil; observers = nil (prefersActionSlider..., invertColors..., motionRestrictions, videoArtworks).
  - motionArtworkManager = a new `MotionArtworkManager` (FUN_1002cc2a8).
  - nowPlayingPath, sharePlayTogetherParticipantsSubscription, sharePlayTogetherSession = nil.
  - lastKnownViewBounds = zero rect with flag 1.
  - glissandoDataSource = a new data source object (FUN_10098fc20; strings "Now Playing" / "queue" / "Gliss" data, inferred).
  - routeButton, mediaControls, nowPlayingItemStackView, routeLabel, skipButton, playPauseButton, reverseButton, sharedListeningParticipantsLabel = nil; playerSubscriptions = empty set.
  - shuffleButton and repeatButton = `UIButton.buttonWithType:0` (after FUN_10003a008 / FUN_10003a394 class/color setup).
  - playbackCancellationGesture = nil; transportControlsController = a new controller (FUN_10068e1b4, 0x68-byte object).
  - reverseButtonConfiguration, playPauseButtonConfiguration, skipButtonConfiguration = zeroed.
  - contextMenuButton, lyricsButton, queueButton, trailingButtonsStackView, dragDropController = nil; cancellables = empty set; isPreviewing = false; isSharedListeningLoading = false.
  - sharedListeningParticipantsCount = 3.
  - lastSpecifiedTabAccessoryEnvironment = nil with flag 1.
  - contentMode = 1 (default size tier; Values tier 1 is the default used in the layout pass).
  - springLoadedInteraction = nil.
  - Then `view.layer.setAllowsGroupBlending:false`, and a PlayActivityData default is appended with feature (FUN_10004f5f0/FUN_10004d9c4 bookkeeping) and traitOverrides set (`UIMutableTraits.playActivityData`).
- Fields: w almost all stored fields listed above; w contentMode = 1.
- Calls out: UIKit (UIButton buttonWithType, UIViewController traitOverrides, UITraitOverrides), MusicUI.Metrics.FeatureName, MusicCore PlayActivityData (defaultValue, appending), MusicCore.Player.NowPlayingConfiguration.insert, FUN_10003a008, FUN_10003a394, FUN_1002d178c, FUN_1002cc2a8, FUN_10068e1b4, FUN_10098fc20, FUN_10004f5f0, FUN_10004d9c4.
- Values: sharedListeningParticipantsCount = 3; contentMode default = 1.
- Unsure: the exact default-value contents of `PlayActivityData` and the glissando data source.

## 0x1002a6118 FUN_1002a6118 (body of initWithCoder:)
- Does: same field initialization as FUN_1002a10b0, then calls `_assertionFailure` with "Fatal error" at "Music/BottomPlayerViewController.swift" line 38 (0x26). So `init?(coder:)` traps: the controller is not storyboard/NIB-constructible.
- Values: contentMode = 1; sharedListeningParticipantsCount = 3.

## 0x10003d63c FUN_10003d63c (lazy getter for nowPlayingItemStackView)
- Does: returns `___lazy_storage___nowPlayingItemStackView`, creating a `MusicCore.NowPlaying.TrackTitleStackView` on first access with two `Label.Attributes` (title and subtitle, font from lazy globals, color `UIColor.labelColor`, isHidden false, `Marquee(isEnabled: true, contentGap, fadeInsets)`).
- Fields: r/w ___lazy_storage___nowPlayingItemStackView.
- Values: marquee args 0x4040000000000000 (32.0), 0x4020000000000000 (8.0), 0x4044000000000000 (40.0), and 0 for the others; reading these as the marquee fade insets and content gap is inferred (contentGap 40.0, fade insets top 32.0 / bottom 8.0 inferred from NSDirectionalEdgeInsets argument order).
- Calls out: UIColor labelColor, MusicCore TrackTitleStackView init, Label.Attributes init, Marquee init, _swift_once (FUN_1002a0d90, DAT_10142da80 / DAT_10142da88 lazy globals).

## 0x1002a5cb4 FUN_1002a5cb4 (super initWithFrame: helper)
- Does: calls super `initWithFrame:` with the given rect, using the class metadata passed in (used by RouteButtonWorkaround and the loadView container).

## 0x1002a5d48 FUN_1002a5d48 (super initWithCoder: helper)
- Does: calls super `initWithCoder:`.

## 0x1002a6798 FUN_1002a6798 (interaction state to background color)
- Does: switches on `objc_stub::state(...)` (a UIInteraction/UIGestureRecognizer-like state, inferred). State 0: nothing. State 1: `view.backgroundColor = DAT_1014d2760` (a lazy UIColor; FUN_1002a0f60). State 2: adds a CABasicAnimation on `backgroundColor` (key "blink"-style name, from the string literal), from clearColor, duration 0.1 (0x3fb999999999999a), timing and repeat settings via FUN_1010267a0, FUN_10102aa40 (argument 0x40000000 = 2.0, inferred), FUN_10102a9e0, to `view.layer`. States 3 and other values: `view.backgroundColor = clearColor`.
- Fields: r view.
- Values: duration 0.1 s; background color state 1 uses a lazy global color; state 2 animation is 0.1 s with the repeat/autoreverse values above (inferred).
- Unsure: what the interaction is (inferred: drag-drop or context-menu highlight of the bar).

## 0x1002a7014 FUN_1002a7014 (contextMenu preview action commit)
- Does: called from contextMenuInteraction:willPerformPreviewActionForMenuWithConfiguration:animator:. Gets a shared object via FUN_1002a5574. If that object is nil it calls FUN_1000f5e60 and `objc_stub::FUN_10102a300(animator, 0)` (completes the animator without an action, inferred). Otherwise it copies a playback context (FUN_100068cb4, FUN_10000803c), allocates a closure context capturing self, builds a stack block (`__NSConcreteStackBlock`, FUN_1002a7c8c as invoke, FUN_10005604c as copy/dispose) and passes it to `objc_stub::FUN_101016b00(animator, block)` (adds a completion block to the animator, inferred to run the "open the full Now Playing" action on commit).
- Calls out: FUN_1002a5574, FUN_100068cb4, FUN_10000803c, FUN_100008748, FUN_1002a7c8c, FUN_10005604c, FUN_1000f5e60, objc_stub::FUN_101016b00, objc_stub::FUN_10102a300, __Block_copy/__Block_release.
- Unsure: which view the block opens (inferred: the Now Playing screen). The commit-block target is not decoded here; check FUN_1002a7c8c in the next batch.

## 0x1002a7148 FUN_1002a7148 (contextMenu configuration builder)
- Does: builds the context-menu configuration for a long press at a point. Hit-tests the view at the point (objc_stub::FUN_10101d0a0 on `view`); if the hit view is a FUN_10003949c class instance it returns nil (no menu on that subview). Otherwise it reads `nowPlaying` -> `tracklist` -> `playingItem` -> `metadataObject` -> `innermostModelObject`, wraps it in a MusicKit GenericItem, and if available builds a `PlaybackContext` (controller, intent, playActivityData, issuer). Then it builds a UIMenu with `ActionMenuBuilder.uiMenu(excluding:includeUnsupported:)` and creates a UIContextMenuConfiguration whose action provider returns the menu (block FUN_1002a7b98) and whose preview provider returns the underlying item (`TrackMetadata.underlyingItem`, FUN_100909758) through FUN_1010192a0.
- Fields: r view, nowPlaying.
- Calls out: objc_stub::view, FUN_10101d0a0, FUN_10003949c, objc_stub::tracklist, playingItem, metadataObject, innermostModelObject, MusicKit GenericItem init, MusicCore ActionMenuBuilder.uiMenu, MusicCore.Actions.PlaybackContext init, MusicCore.Player CommandIssuerIdentity, FUN_1001c7fdc (item state observers), FUN_100112ac4, FUN_1002a7b98, FUN_100909710, FUN_100909758, UIContextMenuConfiguration.
- Values: none beyond the object type names.
- Unsure: exact preview content; treated as inferred.

## 0x10006c40c margin getter (`HIO.SizeClass.margin`)
- Does: returns a CGFloat from a static table indexed by the size-class enum case (`DAT_101144550 + case*8`). Values are not in this file.

## 0x100005760 FUN_100005760 (lazy Swift metadata accessor)
- Does: caches `_swift_getTypeByMangledNameInContext2` results. Trivial helper.

## 0x100005e48 FUN_100005e48 (lazy ObjC class accessor)
- Does: caches `_swift_getObjCClassMetadata` for an ObjC class. Trivial helper.

## 0x100d073fc FUN_100d073fc (lazy static-once helper)
- Does: runs `_swift_once` if the once-token is not -1, then returns the stored static value. Trivial helper.

## 0x100d0a174 FUN_100d0a174 (witness table cache)
- Does: caches the SwiftUI DynamicTypeSize witness table. Trivial helper.

## 0x100033484 FUN_100033484 (per-layout control update, called by FUN_1002a39e0)
- Does: if `contentMode < 2`, sets alpha 0 on shuffleButton and repeatButton. Otherwise (contentMode >= 2): if `nowPlaying` and its `tracklist` exist, updates shuffleButton's `shuffleType` and repeatButton's `repeatType` from the tracklist (triggering FUN_10003a02c / FUN_10003a3b8 on change), sets shuffleButton and repeatButton alpha to 1.0 if the view width (CGRectGetWidth of bounds) is greater than 594.0, else 0, and enables each button only when `shuffleCommand` / `repeatCommand` is non-nil.
- Fields: r contentMode, shuffleButton, repeatButton, nowPlaying, view, routeButton.
- Calls out: objc_stub::setAlpha:, shuffleType, repeatType, shuffleCommand, repeatCommand, setEnabled:, tracklist, bounds, CGRectGetWidth, FUN_1000394d8, FUN_10003a02c, FUN_10003a3b8, FeatureFlags MediaRemoteON.
- Values: width threshold 594.0 (alpha 1.0 above it, 0.0 at or below); alpha 1.0 (0x3ff0000000000000).
- Remainder: if the MediaRemoteON flag is on and routeButton has no superview, adds routeButton to `view`. Returns 0.

## 0x100072284 FUN_100072284 (trailing control buttons: queue, lyrics, context menu)
- Does: updates alpha of the three trailing controls and creates them lazily when needed.
  - queueButton alpha = 1.0 if `view.bounds.width >= 640.0`, else 0.0.
  - lyricsButton alpha = 1.0 if `view.bounds.width >= 640.0`, else 0.0.
  - contextMenuButton alpha = 1.0 if contentMode >= 2, else 0.0 (only if the button exists).
  - If contentMode > 1 and contextMenuButton is nil: creates a `UIButton` with `Configuration.plain()`, baseForegroundColor = labelColor, image SF Symbol "ellipsis", preferredSymbolConfigurationForImage = `UIImage.SymbolConfiguration(font: preferredFont(forTextStyle: .body, weight: .semibold), scale: 3)`, `contextMenuInteractionEnabled = true`, `showsMenuAsPrimaryAction = true`, pointer style capsule, `allowsGroupBlending = false`, a lazy `UIMenu` (childrenProvider FUN_1002a7c98, `setShowsMenuFromSource(false)`), added to `view`.
  - If lyricsButton is nil: creates a `HitMyRectButton` with config plain, labelColor, image "quote.bubble", touchUpInside handler FUN_1002a7ca0, pointer capsule, allowsGroupBlending false, added to `view`.
  - If queueButton is nil: same with image "list.bullet", touchUpInside handler FUN_1002a7cc8, added to `view`.
- Fields: r view, contentMode, queueButton, lyricsButton, contextMenuButton; w queueButton, lyricsButton, contextMenuButton (on creation).
- Calls out: UIButton.Configuration (plain, baseForegroundColor, image, preferredSymbolConfigurationForImage, configuration setter), UIImageSymbolConfiguration configurationWithFont:scale:, UIFont preferredFont(forTextStyle:weight:) (MediaCoreUI), UIImage systemImageNamed:, UIMenu lazy(title:image:options:cached:childrenProvider:) (MusicCoreUI), UIPointerStyle capsule (MusicCoreUI), ControlEventHandling `on:handler:`, setContextMenuInteractionEnabled:, setShowsMenuAsPrimaryAction:, setMenu:, setShowsMenuFromSource:, setAllowsGroupBlending:, addSubview:, HitMyRectButton metadata.
- Values: width threshold 640.0 (alpha 1 at or above, 0 below); scale 3 for the symbol config; font weight semibold, text style body; controls use touchUpInside (event mask 0x40).
- Unsure: which handlers FUN_1002a7c98 / FUN_1002a7ca0 / FUN_1002a7cc8 do (not decoded here; likely the context-menu children, and the lyrics and queue actions). The three symbol names are read from the string literals (quote.bubble, list.bullet, ellipsis).

## 0x10005e764 FUN_10005e764 (recompute contentMode tier, called by FUN_1002a39e0)
- Does: sets `contentMode` (byte) from the view's trait collection and bounds, then if it changed calls FUN_1002a324c (re-layout and margins).
  - Tier 1 by default (compact).
  - When FUN_10005ea00 (content-size tier enum) == 3: contentMode = 1 if horizontalSizeClass > 1, else 0 (the only place 0 is written).
  - When the tier is 2, horizontalSizeClass == 2 (and not 0 or 1): contentMode = 3 if the scaled body value and the bounds value straddle the 64.0 threshold as the code shows (see below), else 2.
  - The scaled value is `UIFontMetrics(forTextStyle: .body).scaledValue(for: 64.0)` (0x4050000000000000 = 64.0) compared with an in-register bounds value.
- Fields: r view, traitCollection; w contentMode.
- Calls out: objc_stub::bounds, traitCollection, preferredContentSizeCategory, horizontalSizeClass, UIFontMetrics initForTextStyle:, scaledValueForValue:, FUN_10005ea00, FUN_1002a324c.
- Values: 64.0 threshold; tiers 1, 2, 3 (inferred: 1 compact, 2 large, 3 accessibility or wide).
- Unsure: the second comparison's bounds source (in_d3) is not labeled in this file.

## 0x10007c4cc FUN_10007c4cc (array element getter, UIView)
- Does: thin wrapper that calls FUN_100030f60 with the UIView class. Trivial.

## 0x1000394d8 FUN_1000394d8 (FeatureFlags witness-table cache)
- Does: caches the witness table for `Feature.MediaRemoteON`. Trivial.

## 0x100d9c90c _$s11MusicCoreUI15HitMyRectButtonCMa (metadata accessor)
- Does: returns class metadata for MusicCoreUI.HitMyRectButton. Trivial.

## 0x1009a2a90 FUN_1009a2a90 (array element accessor, HitMyRectButton)
- Does: thin wrapper around FUN_1009a2d70 with HitMyRectButton metadata. Trivial.

## 0x100039864 _$sSi14MusicUtilitiesE7secondsSdvg (Int.seconds getter)
- Does: returns the integer argument as a Double. Used for the 10-second value in the layout pass. Trivial.

## 0x1002a3a64 FUN_1002a3a64 (in-place array reverse)
- Does: reverses the Swift array pointed to by the argument in place (swaps elements from both ends, copy-on-write via `isUniquelyReferenced`). Used on the trailing button array before its layout in FUN_10003a98c (inferred: so the trailing buttons are placed in the opposite order).
- Calls out: FUN_10007c4cc, `_swift_isUniquelyReferenced_nonNull_bridgeObject`, thunk_FUN_10085ba78 (copy).
- Unsure: the caller's array contents (inferred).

## 0x10002d2cc _$s12FeatureFlags...isEnabledSbvg (FeatureFlags.isEnabled getter)
- Does: looks up a feature flag (`FeatureFlags` key `MusicUtilities.Feature.MediaRemoteON` passed in as `param_1`) and returns its Bool. Trivial.

## 0x100027454 FUN_100027454 (lazy witness table cache for Combine publishers)
- Does: caches a witness table for a Combine Publisher type. Trivial.

## 0x100c8f444 _$s9MusicCore22GroupActivitiesManagerC10$isLoading... (getter)
- Does: returns the `$isLoading` Published publisher for GroupActivitiesManager (FUN_10002cbd0). Trivial.

## 0x100c8e594 _$s9MusicCore22GroupActivitiesManagerC18$participantsCount... (getter)
- Does: returns the `$participantsCount` Published publisher for GroupActivitiesManager (FUN_10002cbd0). Trivial.

## 0x1002a324c FUN_1002a324c (apply tier-dependent layout settings)
- Does: calls FUN_10003c808 and FUN_10005866c (not expanded), then FUN_100072284 (trailing controls), FUN_100033484 (shuffle/repeat/route alpha and enablement), then:
  - `view.maximumContentSizeCategory` = `UIContentSizeCategory.extraExtraExtraLarge` when contentMode <= 2, otherwise `UIContentSizeCategory.accessibilityMedium`.
  - `view.directionalLayoutMargins`: top and bottom = 3.0 when contentMode <= 2 or 8.0 when contentMode >= 3; leading and trailing = 14.0 when contentMode <= 2 or 16.0 when contentMode >= 3.
  - `view.setNeedsLayout()`.
- Fields: r contentMode, view; (writes the view's layout properties).
- Values: margins 3.0 / 8.0 (vertical) and 14.0 / 16.0 (horizontal); max content size category tiers as above.

## 0x100cbc088 _$s9MusicCore23AccessibilityIdentifierV16bottomPlayerView (static getter)
- Does: lazily returns the `MusicCore.AccessibilityIdentifier.bottomPlayerView` string set (accessibility identifier used in viewDidLoad).

## 0x1002a5c04 FUN_1002a5c04 (class metatype getter)
- Does: returns the class reference used for the route-button subclass (RouteButtonWorkaround). Trivial.

## 0x10005f36c FUN_10005f36c (drag and drop interaction setup)
- Does: creates the drag interaction. If the drag controller at +0x88 is nil, it creates one (FUN_10005f5c0, then `init`), else reuses it. Sets three closures on its drag delegate: dragItemsProvider (FUN_100321f0c, capturing the item source FUN_100033874 inputs), onDragSessionWillBegin (FUN_100321f14, weak self), onDragSessionDidEnd (FUN_100321f44, weak self). Then creates a `UIDragInteraction(delegate:)` and attaches it via FUN_10005f894. The drag source is the mini player's now-playing item (inferred from the dragItemsProvider closure).
- Calls out: UIDragInteraction initWithDelegate:, FUN_10005f5c0, FUN_100033874, FUN_10005f894, FUN_100321f0c, FUN_100321f14, FUN_100321f44, FUN_10002d600.
- Values: none.
- Unsure: what the dragged payload is (inferred: current track).

## 0x10005ed24 FUN_10005ed24 (class getter)
- Does: returns a class reference (trivial).

## 0x100036860 FUN_100036860 (compositing filter on button images)
- Does: sets `layer.compositingFilter` on the image views of shuffleButton, repeatButton, queueButton, lyricsButton and contextMenuButton. Filter is `kCAFilterPlusL` (plusLighter) when `traitCollection.userInterfaceStyle == 2` (dark, inferred), otherwise `kCAFilterPlusD` (plusDarker).
- Fields: r shuffleButton, repeatButton, queueButton, lyricsButton, contextMenuButton, traitCollection.
- Calls out: objc_stub::imageView, layer, setCompositingFilter:, traitCollection, userInterfaceStyle, CoreAnimation filter name strings.
- Values: compositing filter names kCAFilterPlusL / kCAFilterPlusD; userInterfaceStyle 2 selects PlusL (inferred dark mode).

## 0x100e3e4a8 ControlEventHandling `on:handler:` (MusicUtilities helper)
- Does: wraps a Swift closure as a UIAction and adds it with `addAction:forControlEvents:` on the control. Used throughout viewDidLoad and FUN_100072284 for the touch handlers. Trivial helper; the event mask is passed by the caller.

## 0x1002cb5cc FUN_1002cb5cc (motion artwork frame list, called by FUN_100033904 and FUN_10007b65c)
- Does: when `MotionArtworkManager.allowNowPlayingTallMotionArtwork` is not 1, builds a 2-element array of `EditorialVideoArtworkFlavor` (motionDetailSquare) and returns it through a Combine Published keypath. When it is 1 and a window exists (`window` weak field), it lays out two artwork frames (tall and square, using the window `frame` and FUN_10025a19c, with a spacing from a metadata int at +0x30) and publishes a 4-element array (tall and square per slot) through the same keypath.
- Fields: r allowNowPlayingTallMotionArtwork, window (weak); Published keypath write.
- Calls out: EditorialVideoArtworkFlavor motionDetailTall / motionDetailSquare getters, FUN_10025a19c, FUN_1002d3184, _swift_getKeyPath, Combine Published init, objc_stub::frame.
- Values: array capacity counts 2 and 4; spacing from metadata (value not in this file).
- Unsure: exact layout meaning (inferred: tall/square motion artwork frames for the bar's artwork slot).

## 0x1002a3368 FUN_1002a3368 (attach artwork view into the bar; called from viewDidLoad)
- Does: if `artworkView` exists, sets it into the artwork holder's data via the protocol witness (FUN_10003926c, FUN_10006052c, FUN_1002a6f04 conformance), removes the old `artworkView` from its superview, adds the passed-in artwork content view as a subview of `view`, then sets NowPlayingContentView flags (deferArtworkUpdates cleared; mode bits). If the mode bits indicate a default state, and the device is not iPad or the feature flag `FUN_1000288a0` is on, removes `squareMotionContainerView` from its superview and unhides `artworkView`. Ends with FUN_100054204(0, 1).
- Calls out: objc_stub::artworkView, removeFromSuperview, addSubview:, setHidden:, setNeedsLayout, traitCollection, userInterfaceIdiom, FeatureFlags (FUN_1000288a0), FUN_10004716c, FUN_100054204, FUN_10003926c, FUN_10006052c.
- Unsure: the NowPlayingContentView mode bit meanings (inferred). This is the hookup that puts Now Playing artwork content into the mini player's artwork slot.

## 0x10006011c UIGestureRecognizerHandling `addHandler` (MusicUtilities helper)
- Does: creates a GestureRecognizerHandler for a gesture, stores it in an associated object array on the gesture (objc_getAssociatedObject / objc_setAssociatedObject), and returns it. Used for the playback-cancellation long press in viewDidLoad. Trivial helper.

## 0x100d045cc UIPointerStyle `capsule(in:)` (MusicCoreUI)
- Does: returns a pointer style whose shape provider (FUN_100d067a0) is a capsule over the button, closing over the button. Trivial helper; no constants here.

## 0x10005fa00 FUN_10005fa00 (drop interaction setup)
- Does: mirrors FUN_10005f36c for drops. Creates (or reuses at +0x98) the drag-drop controller, then sets drop delegate closures: canHandleSession (thunk FUN_10031d6a0), onDropSessionDidUpdate (FUN_100321d58), onDropSessionDidExitOrEnd (FUN_100321d64), onPerformDrop (FUN_100321dac). Creates a `UIDropInteraction(delegate:)` and attaches it via FUN_10005ff60.
- Calls out: UIDropInteraction initWithDelegate:, FUN_10005fdf4, FUN_100033874, FUN_10005ff60, FUN_10031d6a0, FUN_100321d58, FUN_100321d64, FUN_100321dac.
- Unsure: what a drop on the bar does (inferred: adds to queue or plays the dropped item).

## 0x10002d750 FUN_10002d750 (Dispatch queue scheduler witness cache)
- Does: caches the Combine scheduler witness table for `DispatchQueue.main`. Trivial.

## 0x10004d5c8 UIAccessibilityIdentification `musicAccessibilityIdentifier` setter
- Does: sets `accessibilityIdentifier` from an optional `MusicCore.AccessibilityIdentifier` string (nil clears it). Trivial.

## 0x10006052c FUN_10006052c (protocol conformance getter)
- Does: thin wrapper around FUN_1000057d4 for a protocol descriptor. Trivial.

## 0x10000ef70 NotificationObserver `init(name:object:dispatchOnMainThread:usesLocalCenter:handler:)` (MusicUtilities)
- Does: stores the notification name, a weak object, the dispatch-on-main flag, the chosen center (`MusicDistributedNotificationCenter.default` when the local flag is 0, `NSNotificationCenter.defaultCenter` when 1), and the handler; then calls `addObserver:selector:name:object:` on that center.
- Values: the flags (1, 1) are passed by callers in viewDidLoad (dispatchOnMainThread true, usesLocalCenter true).

## 0x10005ae8c FUN_10005ae8c (route label and route button update)
- Does: pushes the current route (`nowPlayingPath.route`) into the route button (when MediaRemoteON is on) and into routeLabel. Visibility rules:
  - No route: routeLabel hidden.
  - Route text non-empty: routeLabel visible unless the route is a device route that is not AirPlaying (then hidden); if the content size category is not accessibility-size, shows the label only when `sharePlayTogetherSession` is active and `sharedListeningParticipantsCount > 0` (inferred gating for the SharePlay label).
  - Otherwise hidden.
  Then calls FUN_10005a884 and FUN_10005866c (layout refresh, not expanded).
- Fields: r nowPlayingPath, routeButton, routeLabel, sharePlayTogetherSession, sharedListeningParticipantsCount, traitCollection.
- Calls out: objc_stub::route, setRoute:, setHidden:, text, isDeviceRoute, isAirPlayingToDevice, preferredContentSizeCategory, isAccessibilityCategory, FUN_1000394d8, FeatureFlags MediaRemoteON.
- Values: participant count threshold 0 (`> 0`).

## 0x10007b65c FUN_10007b65c (window change handler, called from FUN_1000741d4)
- Does: when the view's window changes (compares `MotionArtworkManager.window` weak field with the new window), updates the weak field, calls FUN_1002cb5cc (motion artwork frames) and FUN_1002ce700, clears the old `windowSceneDidUpdateEffectiveGeometryObserver`, and if the new window has a windowScene installs a NotificationObserver for the scene's effective-geometry-update notification (handler FUN_1002d3328, on the main thread, local center).
- Calls out: objc_stub::windowScene, NotificationObserver init, FUN_1002cb5cc, FUN_1002ce700, FUN_100042830 (once-initializer).

## 0x10007093c _$s9MusicCore16PlayActivityDataV12defaultValue (static getter)
- Does: lazily returns `PlayActivityData.defaultValue` (initializer FUN_100b396b8). Trivial.

## 0x1002cc2a8 FUN_1002cc2a8 (MotionArtworkManager init; remainder below)
- Does: allocates the `MotionArtworkManager` object's storage; sets up an `os.Logger` (log object, `os_log_type` default), a Published `initialValue` plus `projectedValue`, Combine pipelines (`Publishers.CombineLatest`, `Publishers.Map`, `removeDuplicates`, `sink`, `store(in:)`), and calls FUN_1002cb5cc (motion frames) and FUN_1002d255c / FUN_1002d3330 / FUN_100618788 (not expanded). Sets `window` as a weak reference (`_swift_weakInit`).
- Calls out: Combine operators (CombineLatest, map, removeDuplicates, sink), os_log, FUN_1000608a8, FUN_1000efc3c, FUN_1000f0e28, FUN_1002d255c, FUN_1002d3330, FUN_100618788, NotificationObserver init.
- Unsure: see the remainder below.

Remainder of FUN_1002cc2a8 (now read):
- Initializes Published properties on MotionArtworkManager (each with `initialValue`, and a `projectedValue` publisher): `_currentNowPlayingMotionData` (empty optional), `_availableNowPlayingMotionData` (FUN_1000efc3c), `_supportedNowPlayingArtworkFlavors` (empty array), `_motionDataClients` (empty set), `_activeNowPlayingInfoCenterFlavors` (FUN_1002d255c), `_isInForeground` (Bool false), `cachedMotionData` (FUN_1000f0e28 empty array).
- `allowNowPlayingTallMotionArtwork` = false; `metadataService` = a `MotionArtworkMetadataService` (FUN_1000608a8, FUN_100618788 with args 2 and 12, inferred: concurrency/queue sizes).
- `window` = nil (weak); `cancellables` = empty set; didActivate, didEnterBackground, windowSceneDidUpdateEffectiveGeometry and nowPlayingInfoCenterMotionDataObservationTask = nil.
- Combine wiring (all `receive(on: main)` unless noted): removeDuplicates on the queue-metadata publisher; a CombineLatest of several Published values (4-way and 3-way variants) mapped to a flavor array, sunk into FUN_1000600e0; a map (FUN_1002cda9c) plus removeDuplicates for `_isInForeground`; a CombineLatest-3 sink into FUN_1002d33d8 (mapped through FUN_1002d33d0); a `map` (FUN_1002ce264) and removeDuplicates for the Bool flags. Each sink is stored in `cancellables`.
- Observers: didActivate (NotificationObserver, handler FUN_1002d3410) and didEnterBackground (handler FUN_1002d3430), both on the main thread with the local center. Then FUN_1002cb5cc runs again.
- Logging: `os_log` default type with the message "Initial activeNowPlayingInfoCenterFlavors: %s" (the flavor array's description), using the logger for `MusicCore.NowPlaying.motion` (FUN_100005f84).
- Values: `allowNowPlayingTallMotionArtwork` starts false; the `initialValue` of each Published is a literal in the code (empty or false). Constants: CombineLatest counts 2/3/4 are structural.

## 0x10004f5f0 FUN_10004f5f0 (PlayActivityData retain helper)
- Does: if the string-like value's tag is below 0xf, calls FUN_1000554e8 (a retain). Trivial helper.

## 0x10004d9c4 FUN_10004d9c4 (PlayActivityData release helper)
- Does: the matching release helper (FUN_100057d58) with the same tag check. Trivial.

## 0x1002d178c FUN_1002d178c (singleton class metadata cache)
- Does: caches `_swift_getSingletonMetadata` for the MotionArtworkManager class (or similar singleton, inferred). Trivial.

## 0x100070b38 PlayActivityData.appending(_:recommendation:) (MusicCore helper)
- Does: returns a new PlayActivityData with a feature appended to its feature array (copy-on-write, `isUniquelyReferenced`, then append). Used in the init default value. Trivial helper; no UI values.

## 0x100070d90 UIMutableTraits.playActivityData setter (MusicCore)
- Does: stores a PlayActivityData into the trait overrides for the view controller (FUN_100070e44 gets the trait definition). Trivial.

## 0x100068cb4 FUN_100068cb4 (copy 40-byte struct)
- Does: copies a 5-word value (playback context / action struct) from one buffer to another. Trivial helper.

## 0x10000803c FUN_10000803c (copy and retain helper)
- Does: copies a 40-byte struct and calls its value-witness copy. Trivial helper.

## 0x1002a5574 FUN_1002a5574 (playback context for the item under the context-menu location)
- Does: returns a `PlaybackContext` value (out parameter) for the current item when there is a window and windowScene. It reads `nowPlaying` -> `tracklist` -> `playingItem` -> `metadataObject` -> `innermostModelObject`; if it is an `MPModelSong` with an album, it gets the view's section index path via `sectionAtIndex` and builds a PlaybackContext with FUN_1004ba320 (album, song, section metadata). Otherwise it returns an empty context.
- Calls out: objc_stub::view, window, windowScene, nowPlaying, tracklist, playingItem, metadataObject, innermostModelObject, album, sectionAtIndex:, FUN_1004ba320, IndexPath section getter.
- Values: none.

## 0x1001c7fdc FUN_1001c7fdc (playback-item context and action menu, called from FUN_1002a7148)
- Does: builds the playback-item context for a context menu: reads the tracklist's playingGenericItem (MPCPlayerResponseTracklist), wraps it in a MusicKit GenericItem, and sets up a MetricsEvent.Page, PlaybackIntentDescriptor, ActionMenuBuilder `id`/`debugDescription`, PresentationSource(viewController:position:), MetricsReportingContext, and a Player.CommandIssuer identity (`combining`). Also reads GroupActivitiesManager `participantsCount` and `hasJoined`, and `UITraitCollection` / `playActivityData` through UITraitEnvironment.
- Calls out (selection): MusicKit GenericItem inner utilities, MusicCore.Actions.PlaybackContext init, MusicCore.MetricsReportingController.shared, PresentationSource init, GroupActivitiesManager.participantsCount/hasJoined, UIApplication.sharedApplication (objc_stub::sharedApplication), traitCollection, FUN_100063000, FUN_100112964, FUN_100112a20, FUN_100112a70, FUN_100112ac4, FUN_100112b48, FUN_100112ba0, FUN_100114864, FUN_100194c70, FUN_1001c9570, FUN_1001ceaf4, FUN_1001cfb90, FUN_1001cfc00, FUN_1001d101c, FUN_100304bec, FUN_1004c80d8, FUN_100858788, FUN_100930f74.
- Full body (read in the final chunk): builds an array of up to N action items (each a `PlaybackContext` plus `CommandIssuerIdentity`), then for each it creates a UIMenu via `ActionMenuBuilder.uiMenu(excluding:includeUnsupported:)` (FUN_1002a7148's path) or a `UIContextMenuConfiguration` action group, wraps the results in heap closures (FUN_1001ce6a0 captures self, the controller and metrics context), and writes the final `UIMenu` / configuration pair into the out-parameter (the caller FUN_1002a7148 returns it). Unsure: exact menu composition (inferred: play, add to queue, go to album/artist, share).

## helpers called from 0x1001c7fdc
- `PlaybackContext` metadata accessor (0x100a90194), `PlaybackIntentDescriptor.Type` metadata (0x100c28c48): trivial metadata accessors.
- `UITraitEnvironment.playActivityData` getter (0x100b39dc0): reads the trait collection's PlayActivityData (FUN_100070e44). Trivial.
- FUN_10002b6f8 (0x10002b6f8): releases a String. Trivial.
- `ActionMenuBuilder.uiMenu(excluding:includeUnsupported:)` (0x100a7be14): builds a flat list of UIMenu elements from ActionMenu elements, skipping excluded types and nil results, then returns a `UIMenu(title:image:preferredImageVisibility:...children:)`. The menu's title and image come from `MenuType.title` / `MenuType.image`. Inline vs. nested is set by the element count (1 child inline, else 2 = `.displayInline`/nested, inferred from the `children` option). Unsure: exact option values.
- `PlaybackContext.init(controller:intent:playActivityData:issuer:)` (0x100a8ff14): stores the controller, intent descriptor, PlayActivityData feature name (setPlayActivityFeatureName:) and recommendation data (setPlayActivityRecommendationData:) on the context, then releases its inputs. Trivial for UI purposes.

## 0x10069a36c FUN_10069a36c (array wrapper)
- Does: calls FUN_10069b290 with a closure (FUN_100859000). Trivial helper.

## 0x10007ec2c _$s9MusicCore12MetricsEventV4PageVMa (metadata accessor)
- Does: returns the metadata for `MusicCore.MetricsEvent.Page`. Trivial.

---

## Summary

How the mini player is built and installed:
- The class is `Music.BottomPlayerViewController` (a UIViewController subclass). `init` (0x1002a170c -> FUN_1002a10b0) sets every stored property to its default and creates `motionArtworkManager`, `transportControlsController` and a PlayActivityData with feature `MusicUI.Metrics.FeatureName.miniPlayer`. `initWithCoder:` (FUN_1002a6118) and `initWithNibName:bundle:` (0x1002a4708) trap. So it is code-only.
- `loadView` (0x10005de9c) creates the root view: an instance of a private subclass (`..loadViewFT_T_L_4View`, class from FUN_1002a5e1c) with `init`. Its `sizeThatFits:` (0x1002a5c30) returns width clamped to [400, 690] (after subtracting `HIO.SizeClass.margin` on both sides) and height capped at 64.
- `viewDidLoad` (FUN_100033904) builds all controls: MPMediaControls and a route button (MediaRemoteON flag), MPRouteLabel, shuffle/repeat (NowPlayingShuffleButton / NowPlayingRepeatButton), reverse/playPause/skip (NowPlayingTransportButton, 32 pt highlight indicator), the nowPlayingItemStackView (TrackTitleStackView), drag and drop interactions, a 2-finger 2-second long-press (playbackCancellationGesture), and Combine subscriptions (main queue). It also sets the accessibility identifier "Bottom Player" on the view.
- The bar's layout happens in `viewWillLayoutSubviews` -> FUN_1002a39e0 (bounds change) and `viewDidLayoutSubviews` -> FUN_10003a98c (main pass). The main pass is driven by `contentMode` (tiers 0-3 from FUN_10005e764 using horizontal size class and content size category).
- Installation (adding it above the tab bar) is not in this batch. Inferred: the tab accessory is wired via the `UITraitTabAccessoryEnvironment` trait (registered in viewDidLoad) and `lastSpecifiedTabAccessoryEnvironment`, which indicates a UITabAccessory-style placement.

How tapping/swiping it opens Now Playing:
- Gestures: `gestureRecognizer:shouldReceiveTouch:` (0x1002a3d68) rejects touches on UIButton subviews. `RouteButtonWorkaround.gestureRecognizerShouldBegin:` (0x1002a3dd4) blocks tap recognizers on the route button. A UILongPressGestureRecognizer (2 touches, 2.0 s, handler FUN_1002a1988) is the main gesture. The button handlers (touchUpInside, primary action, menu action) are attached in viewDidLoad and handled in FUN_1002a1d8c, FUN_1002a1f7c, FUN_1002a7d4c and siblings, which are not decoded in this batch.
- Context menu: `contextMenuInteraction:configurationForMenuAtLocation:` (0x1002a5a60 -> FUN_1002a7148) builds a UIContextMenuConfiguration for the current item (actions from ActionMenuBuilder, preview from the item). `willPerformPreviewActionForMenuWithConfiguration:animator:` (0x1002a5910 -> FUN_1002a7014) runs the commit closure on the animator (the preview tap). The commit presentation itself (the Now Playing transition API) is in FUN_1002a7c8c, not in this batch, so the exact presentation API is not confirmed here.
- Drag and drop: UIDragInteraction and UIDropInteraction are set up in FUN_10005f36c / FUN_10005fa00.
- No direct `present`/`pushViewController`/`UIViewControllerTransitioningDelegate` call appears in this batch; the Now Playing open path must be read from the handlers listed above.

Functions that matter most:
1. 0x10003a98c FUN_10003a98c: the full layout pass (buttons, trailing buttons, artwork frame, labels, stack).
2. 0x100033904 FUN_100033904: viewDidLoad body (all controls, gestures, Combine wiring).
3. 0x1002a10b0 FUN_1002a10b0: designated init and default state (contentMode 1, sharedListeningParticipantsCount 3, motion artwork manager).
4. 0x1002a7148: context-menu configuration builder (preview and actions).
5. 0x1002a7014: context-menu preview commit closure.
6. 0x100072284 FUN_100072284: trailing controls (queue, lyrics, context menu) with 640 pt width gating and symbol names.
7. 0x10005e764 FUN_10005e764: contentMode tier computation (64.0 threshold).
8. 0x1002a324c FUN_1002a324c: tier-dependent margins (3/8 vertical, 14/16 horizontal) and max content size category.
9. 0x100033484 FUN_100033484: shuffle/repeat alpha (width > 594.0) and enablement.
10. 0x10003d63c FUN_10003d63c: lazy TrackTitleStackView (nowPlayingItemStackView) with Marquee attributes.
11. 0x1002cc2a8 FUN_1002cc2a8: MotionArtworkManager init (Published state and Combine pipelines).

Key constants (all from this file):
- Layout: button 32.0 pt (contentMode <= 1) / 36.0 pt (>= 2); trailing buttons 42.0 / 48.0 pt; spacing 12.0 / 8.0; top inset 6.0 / 1.0; bottom 2.0 / 0.0; label edge 8.0; artwork square side from content height.
- Thresholds: 64.0 (content size tier), 594.0 (shuffle/repeat visibility), 640.0 (queue/lyrics visibility), 400.0 / 690.0 / 64.0 (sizeThatFits clamps), -20.0 (route hit rect insets), 752.0 (horizontal compression priority), 2.0 s (long-press), 0.1 s (background blink animation).
- Margins: 3.0 / 8.0 vertical, 14.0 / 16.0 horizontal (contentMode tier).
- Symbols: "airplayaudio", "ellipsis", "quote.bubble", "list.bullet"; compositing filters kCAFilterPlusL / PlusD by user interface style.
- Unknown here (lazy globals, not in this batch): DAT_1014d2768 (label gap), HIO.BottomPlayer.Ornament / buttonSpacing / contentHorizontalPadding values, the margin table, and the Marquee/font globals.

Unsure overall: which Now Playing presentation API the tap uses (not in this batch); the meaning of contentMode tier names; the tab accessory install point.
