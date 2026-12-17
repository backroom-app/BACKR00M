# controls-2

Source: /home/user/ghidra-out/batches/controls-2.c (7549 lines, read in full). Decoded hex floats: 0x3ff0000000000000 = 1.0, 0x4072c00000000000 = 300.0, 0x4044000000000000 = 40.0, 0x447a0000 (float) = 1000.0, etc. Values marked "data" are loaded from a global (DAT_/PTR_) and are not readable here.

Ghidra's Swift `self` is `unaff_x20` throughout. Field names below are the Apple ivar names as they appear in `MusicNowPlayingControlsViewController::...`, `NowPlayingTrackTitleStackView::...`, `_TtC5Music...::...` offsets.

## 0x10019a094 FUN_10019a094 (called by MusicNowPlayingControlsViewController::viewDidLoad)
- Does: Builds and wires every control of the Now Playing controls view (grabber, dismiss, reaction, context menu, audio badge, shuffle, repeat, transport, lyrics, queue, route label, SharePlay control, time control, volume slider, artwork and backdrop views, layout guides), adds them to the main container, sets up layout constraints, and subscribes to Combine publishers and notifications.
- Fields r/w: grabberView, dismissButton, reactionButton, reactionEffectInteraction, reactionController, contextSystemButton (lazy), playingItemAudioTraitButton, shuffleButton, repeatButton, leftButton, rightButton, playPauseStopButton, lyricsButton, queueButton, routeLabel, routeSharePlayTogetherControl, timeControl, volumeSlider, queueModeBadgeView, artworkView, artworkLayoutGuide(+Placeholder), contentLayoutGuide(+Placeholder), backdropView, mainContainerView, attributionView, transportControlsController, artworkTapGestureRecognizer, videoPinchGestureRecognizer, bindings, playerSubscriptions, specs (r, +0xb0), currentLayoutType (r), mode (r), shouldUseCollapsedModeInCompactExtended (r), nowPlaying (r), presentationObserver (w), musicHapticsToken/Manager (via other fn), splaweArtworkView (r, name as written in the binary).
- Calls out:
  - UIKit: UIGrabber init; buttonWithType:; addAction:forControlEvents:; UIAction init (title decoded as "ClickEvent"); addInteraction:; setContextMenuInteractionEnabled:; setShowsMenuAsPrimaryAction:; UIImage systemImageNamed:; UIFont preferredFontForTextStyle:weight: (MediaCoreUI); UICornerConfiguration.capsule(maximumRadius:); UIView.cornerConfiguration setter; UITapGestureRecognizer; UIPinchGestureRecognizer; NSLayoutConstraint activateConstraints:; UIDevice userInterfaceIdiom; UIDeviceOrientationDidChangeNotification; UITraitOverrides/UIMutableTraits rendering mode; NSNotificationCenter publisher for MAMusicHaptics enabledStatusDidChange; MPMediaLibraryDidChangeNotification; AXPrefersActionSliderAlternativeDidChangeNotification; AXSettings observer block; ICEnvironmentMonitor registerObserver:.
  - Combine: AnyCancellable store(in:), Publisher.receive(on:options:), sink(receiveValue:), DispatchQueue.main.
  - MPButton (MediaPlayer): init, FUN_10101b720 + setHitRectInsets:; MPRouteLabel; MPRouteButton; MPButton for playPauseStop, lyrics, queue.
  - Music.app FUN_ calls: FUN_1001d1328 (grabber action), FUN_1001d1344/134c/1354/1380/13ac/13d8/1404/1430 (button action closures), FUN_10019e82c (shuffle action), FUN_10019eb48 (repeat action), FUN_1001af068 (contextSystemButton lazy getter), FUN_1001af864 (favoriteSystemButton lazy getter), FUN_1001adf3c not called here; FUN_1001b33e8 / FUN_1001b37b4 / FUN_1001b3830 (lyrics/queue image and state helpers), FUN_1001bb7bc (returns an object passed to FUN_101027ba0 with a block FUN_1001d14ac), FUN_1001bf054 / FUN_1001bec88 / FUN_1001beafc (badge/size helpers), FUN_1001c3058 (layout refresh), FUN_1001c9ffc (super/self prologue), FUN_1001ca320 (accessibility identifier helper), FUN_1001a26c8 (view accessor), FUN_1001a25ac (layout-frame computation), FUN_1005c4cb4 (layout specs), FUN_1008e527c (VolumeSlider setup), FUN_1003075c0 (PlayerTimeControl singleton metadata), FUN_100237840/FUN_10023793c/FUN_100238348/FUN_100239664/FUN_100230f40/FUN_1002398d4 (reaction controller setup), FUN_1003d... not here, FUN_10003949c / FUN_10003a008 / FUN_10003a02c (shuffle/repeat/transport helpers), FUN_10003a394 / FUN_10003a3b8 (repeat), FUN_10003a688 (witness table cache), FUN_1001ca5cc, FUN_100027454, FUN_10002749c (Combine chains), FUN_1001d14bc, FUN_1001d1464..1474 (MPRouteButton / SharePlay actions), FUN_1001d1524/1554/1564/156c (binding/notification blocks), FUN_1001d1404..1430 (audio/lyrics handlers), FUN_1001cac68 (presented VC observer), FUN_100198294 (bool arg = collapsed-mode state), FUN_100009860 (dispatch once), FUN_1001d101c (playingItemNavigationStyle binding), FUN_10062e090 not here.
- Values:
  - Grabber: setContentCompressionResistancePriority(1000.0 horizontal, axis 0) and again via FUN_101027200 with 1000.0. UIControlEventTouchUpInside (0x40) on grabber.
  - Context/Reaction: UIAction control event mask 0x4000 (UIControlEventMenuActionTriggered). Reaction interaction: max content size category set to UIContentSizeCategoryLarge (min) and ExtraLarge (max) on the reaction button. Compression priority 1000.0 on reaction button.
  - dismissButton: UIControlEvent 1 via FUN_101027fc0; accessibility identifier "dismissButton".
  - Audio trait (playingItemAudioTraitButton): tint = DAT_1014d2dc0 (data). Max content size ExtraExtraExtraLarge. Layer shadow color white, shadowOpacity 0, shadowRadius 0, shadowOffset (0,0), allowsGroupBlending 0. hitRectMinimumSize set to (0, 36.0) (0x4042000000000000 = 36.0).
  - shuffleButton and repeatButton: selectedColor = white, selectedBackgroundColor = view.tintColor, isGlowEnabled = true. Targets: control event 0x40 (touchUpInside) for shuffle (FUN_10019e82c) and repeat (FUN_10019eb48). Accessibility identifiers "shuffleButton" and "repeatButton".
  - leftButton: SF symbol "backward.fill", point size 68.0 (0x4051000000000000), weight code 5, tint DAT_1014d2db8 (data), hitRectInsets (top -25.0, left -30.0, bottom -25.0, right 0). Action events: 0x40, 0x1000000, 0x2000000 (handlers FUN_1001d1354, FUN_1001d1380, FUN_1001d13ac). Layer allowsGroupBlending 0. Identifier "leftButton".
  - rightButton: SF symbol "forward.fill", pointSize 68.0, weight 5, tint DAT_1014d2db8, hitRectInsets (top -25.0, left 0, bottom -25.0, right -30.0). Actions 0x40, 0x1000000, 0x2000000 (FUN_1001d13d8, FUN_1001d1404, FUN_1001d1430). Accessibility identifier "rightButton".
  - playPauseStopButton: MPButton, tint DAT_1014d2db8, hit rect insets set via FUN_10101b720 / setHitRectInsets: (values not recovered), layer allowsGroupBlending 0, FUN_1001d145c action, identifier string from 0xd000000000000013 literal.
  - timeControl: tint DAT_1014d2dc0 (data), selected by FUN_1001b7cd0 layout (see below); identifier "currentTime" style string built from 0x746e6f43656d6974 "timeControl"? (decoded as "timeControl" in the literal 0x746e6f43656d6974/0xeb000000006c6f72 = "timeControl" -- inferred).
  - lyricsButton: MPButton, FUN_10101b720 setup; accessibility identifier "lyricsButton"; hit rect insets 0; action FUN_1001d14b4 (control event 0x40).
  - queueButton: MPButton; SF symbol "list.bullet"; accessibility identifier "queueButton"; background clear (uses local_3b8 clear color); action FUN_1001d14bc (0x40).
  - queueModeBadgeView: UIImageView, background DAT_1014d2dc8 (data), contentMode 4 (UIViewContentModeCenter), layer.cornerRadius = specs+0xb0 * 0.5, hidden = true, accessibility identifier "queueModeBadgeView".
  - routeLabel: MPRouteLabel, font = preferredFont(textStyle caption1, weight semibold).
  - routeSharePlayTogetherControl: accessoryImage = systemImageNamed("airplayaudio") on the route label; routeButton: setRouteLabelHidden: true, font caption1 semibold, hitRectInsets (top -10.0, left -28.0, bottom -20.0, right -28.0); MPRouteButton actions with control masks 1, 0x80, 0x40 (FUN_1001d1464/146c/1474).
  - Artwork: artworkView created with initWithFrame:(0,0,0,0). backdropView.layer cast to CABackdropLayer; FUN_101026c80(layer, 1) sets a flag; backdropView hidden = true.
  - Layout guides: artworkLayoutGuide and contentLayoutGuide get identifiers; constraints (16 entries) pin placeholders to the content guide (top/bottom/leading/trailing edge equalities plus fixed constants 8 and 17 in the array count, values not recovered). Container edges pinned to the main container.
  - Layout padding: contentLayoutGuidePlaceholderView left/right equal 0.
  - Corner: UICornerConfiguration.capsule(maximumRadius: nil) applied to a button (identity of the receiver not fully recovered).
  - Badge sizes come from specs (0x1a0 bytes) and the 0x3a0-byte pendingLayoutFrames buffer.
  - Device check: if userInterfaceIdiom == 0 (phone), a Whitetail binding observes UIDeviceOrientationDidChangeNotification and FUN_1001d156c runs on change.
  - Binding on MPMediaLibraryDidChangeNotification and AXPrefersActionSliderAlternativeDidChangeNotification also installed.
  - Playing state: nowPlaying publisher drives FUN_1001d14dc/14ec and related sinks; MAMusicHaptics enabled-status notification observed.
- Unsure: The exact mapping of many 0x... literal string decodings (accessibility identifiers) is inferred from hex. Which button receives the capsule corner configuration is not confirmed. Enum weight code 5 (UIImage.SymbolWeight case) is not named here.

## 0x1001a1f68 FUN_1001a1f68 (called by MusicNowPlayingControlsViewController::viewWillAppear:)
- Does: Calls super viewWillAppear, then hides the grabber depending on whether a presenting view controller exists.
- Fields r: grabberView (nil check). Calls: presentedViewController, presentingViewController, setHidden:.
- Values: setHidden:(presentingVC == nil). Otherwise no constants.
- Unsure: What FUN_100198184 returns (a view or a view controller, inferred).

## 0x1001aa710 FUN_1001aa710 (called by MusicNowPlayingControlsViewController::viewDidAppear:)
- Does: On first appearance (flag didAnimateReactionOnce unset), if the now-playing tracklist's container is an MPModelPlaylist that has joined a collaboration, it starts an async Task (Swift concurrency) on the main actor.
- Fields r: didAnimateReactionOnce, nowPlaying.
- Calls out: objc tracklist accessor, MPModelPlaylist.hasJoinedCollaboration, _swift_task_create, Swift concurrency executor helpers.
- Values: task priority raw value 0x1c00 (inferred: TaskPriority user-initiated/default encoding).
- Unsure: What the task does (reaction animation, inferred from flag name).

## 0x1001a20d8 FUN_1001a20d8 (called by MusicNowPlayingControlsViewController::didMoveToInterfaceContext:)
- Does: After super, if nowPlaying has a tracklist and FUN_101023240 gives a non-nil item, builds an IndexPath, resolves view.window.windowScene, and stores the navigation style for the playing item.
- Fields r: nowPlaying, view; r/w: playingItemNavigationStyle.
- Calls out: FUN_1003d5784 (navigation style computation), FUN_1001d101c (binding write), FUN_1001bb318.
- Values: none.

## 0x1001a238c FUN_1001a238c (called by MusicNowPlayingControlsViewController::viewWillDisappear:)
- Does: Calls super and clears reactions on reactionEffectInteraction if present, then runs FUN_10062e090(1, 0).
- Fields r: reactionEffectInteraction.
- Calls out: ReactionEffectInteraction.clearReactions, FUN_10062e090 (see below).
- Values: arguments 1 and 0.

## 0x1001a2494 FUN_1001a2494 (called by MusicNowPlayingControlsViewController::viewDidDisappear:)
- Does: Calls super, and if there is no presented view controller it fetches a value from FUN_10077736c, then if musicHapticsToken is set it calls FUN_1010247a0 on musicHapticsManager.
- Fields r: musicHapticsToken, musicHapticsManager.
- Calls out: presentedViewController, FUN_10077736c, FUN_1010247a0.
- Values: none.

## 0x1001a6930 FUN_1001a6930 (called by MusicNowPlayingControlsViewController::viewDidLayoutSubviews)
- Does: Main layout pass. Recomputes layout specs from the bounds, safe area and trait collection (FUN_1005c4cb4), builds the frames for every control, and writes them with untransformedFrame setters (skipped for views currently listed in frozenViews). Writes artworkFrame and artworkAvailableArea on the artwork view.
- Fields r: specsUpdateRequiresLayout (read then cleared), currentLayoutType, mainContainerView, grabberView, dismissButton, reactionButton, timeControl, volumeSlider, lyricsButton, queueButton, queueModeBadgeView, routeLabel, playingItemAudioTraitButton, smartTransitionIndicatorView, singIndicatorView, playPauseStopButton, leftButton, rightButton, outgoingArtwork, artworkView, deferArtworkModeUpdates, splaweArtworkView, artworkLayoutGuidePlaceholderView, contentLayoutGuidePlaceholderView, delegate, frozenViews, pendingLayoutFrames (r/w 0x3a0 bytes), specs (0x1a0 bytes copied), shouldUseCollapsedModeInCompactExtended (r/w), dismissButton.
- Calls out: FUN_1001a25ac, FUN_1001a27a8, FUN_100199ee8 (layout apply), FUN_1001d03f0, FUN_1001d12e8 (frame compare), FUN_1001d1304, FUN_1001a84ec, FUN_1001b4204 (collapse-mode toggle), FUN_1006bdd14 (delegate notified), FUN_10041f850 (frozenViews membership), FUN_1001af068/FUN_1001af864 (lazy system buttons), FUN_1001b33e8, FUN_1001c3058, FUN_100198294, FUN_1000288a0 and FeatureFlags.isEnabled (flag 0xd, "Feature" key), FUN_10101a160 / FUN_101028e20 (artwork/view frame calls), CGRectEqualToRect, untransformedFrame setters.
- Values: no literal layout numbers in this function; all geometry comes from the layout structs (specs, pendingLayoutFrames). Corner radius for the audio trait and related views: UICornerConfiguration.capsule(maximumRadius nil).
- Unsure: Exact frame arithmetic per control (lives in FUN_1001d03f0 / FUN_1005c4cb4, not in this batch). The branch on FeatureFlags key 0xd is not named.

## 0x1001a82d8 FUN_1001a82d8 (called by MusicNowPlayingControlsViewController::traitCollectionDidChange:)
- Does: Calls super, then if the trait collection changed in a way that matters (interface idiom or the color/size-related trait compared via FUN_10003a688), calls FUN_1001be738 and FUN_1001c3058 to refresh.
- Fields r: traitCollection.
- Calls out: FUN_101020d80 (trait collection compare), FUN_1001beafc, FUN_1001be738, FUN_1001c3058.
- Values: local enum value 2 forces refresh.

## 0x1001adf3c FUN_1001adf3c (called by MusicNowPlayingControlsViewController::updatePlayingItemAudioTraitButton)
- Does: Configures the audio trait badge (playingItemAudioTraitButton) per audio state: Dolby Atmos-style plain badge, Spatial badge, Lossless bordered-tinted badge, or hidden. Sets accessibility identifiers, then sets user interaction and lays out.
- Fields r: playingItemAudioTraitButton. Calls set accessibility identifiers from MusicCore.AccessibilityIdentifier (nowPlayingAudioBadgeDolbyButton, nowPlayingAudioBadgeSpatialButton, nowPlayingAudioBadgeLosslessButton).
- Calls out: UIButton.Configuration plain / bordered tinted; UIBackgroundConfiguration.clear, cornerRadius, backgroundColor; UIImageSymbolConfiguration (configurationWithFont:scale:, preferredSymbolConfigurationForImage); UIFont preferredFont(caption1/caption2, medium/bold); AttributedString/AttributeContainer foreground color and font; FUN_1001ad730 (audio state), FUN_1001aec18 (symbol image for state), FUN_10101d5c0, FUN_1010193a0, FUN_10101d580, FUN_1001aedec (attributed title), FUN_1001d1240 / FUN_1001d1294 (font and color attributes), UIButton configuration setter, setUserInteractionEnabled:, layoutIfNeeded, setNeedsLayout.
- Values:
  - Plain path (state codes 3 and 4 per FUN_1001ad730): background clear; symbol config caption1 with extraExtraLarge; image tinted DAT_1014d2dc0.
  - Spatial path (state 8): plain config, symbol config caption2 scale 2, contentInsets zero, identifier Spatial.
  - Hidden (state 7 and 9): configuration set to nil.
  - Lossless path (all other states): bordered tinted config; symbol config caption2 bold scale 2; font caption1 medium; foreground color label (or secondary label, data); contentInsets (top 2.5, leading 7.0, bottom 2.5, trailing 7.0) (0x4004.. = 2.5, 0x401c.. = 7.0); imagePadding 4.0 (0x4010000000000000); background cornerRadius 5.0 (0x4014000000000000). Identifier Lossless.
  - User interaction enabled bitmask 0x66 over the state code (enabled for codes 1, 2, 5, 6).
- Unsure: The state-code enum names (FUN_1001ad730 result) are not recovered; state code to badge mapping is inferred from the switch. Tint color arguments DAT_1014d2dc0, DAT_10143a550 are data.

## 0x1001af068 FUN_1001af068 (called by FUN_10019a094, FUN_1001a6930, MusicNowPlayingControlsViewController::contextButton)
- Does: Lazily creates the context system button (___lazy_storage___contextSystemButton).
- Calls: FUN_1001bb848(lazy slot, FUN_1001af088).

## 0x1001af864 FUN_1001af864 (called by FUN_10019a094, FUN_1001a6930, MusicNowPlayingControlsViewController::favoriteButton)
- Does: Lazily creates the favorite system button (___lazy_storage___favoriteSystemButton).
- Calls: FUN_1001bb848(lazy slot, FUN_1001af884).

## 0x1001b7cd0 FUN_1001b7cd0 (called by MusicNowPlayingControlsViewController::setControlsHidden:animated:)
- Does: Shows or hides the controls. Guards on the current hidden state. Writes areControlsHidden. When hiding, it spawns an async Task on the main actor. Then it builds the list of control views and animates them with UIViewPropertyAnimator spring timing (or hides immediately under performWithoutAnimation when not animated). It also runs startAnimation on three animators.
- Fields r: areControlsHidden (r/w), currentLayoutType (r; value 3 returns early), routeLabel, queueModeBadgeView, lyricsButton, queueButton, routeSharePlayTogetherControl, shuffleButton, repeatButton, timeControl, playingItemAudioTraitButton, volumeSlider, leftButton, playPauseStopButton, rightButton, reactionButton, singIndicatorView, smartTransitionIndicatorView, mainContainerView.
- Calls out: UIViewPropertyAnimator(springTimingParameters:) (MusicUtilities), UISpringTimingParameters init (FUN_10101e6a0), UIView.frame.maxY (CGRectGetMaxY), objc_stub::performWithoutAnimation:, startAnimation, FUN_101016b00 (addCompletion), FUN_101025340, FUN_101020dc0, FUN_1001d0254 / FUN_1001d029c and FUN_1001d0144 / FUN_1001d0190 (per-view animation blocks), FUN_1001d01ec, FUN_10004d6ec, FUN_1001d0204, Swift task create.
- Values:
  - Spring A (animated show/hide default): UISpringTimingParameters(mass 1.0, stiffness 300.0, damping 40.0, initial velocity 0,0) (0x3ff0000000000000, 0x4072c00000000000, 0x4044000000000000). Inferred argument order mass, stiffness, damping.
  - Spring B (used when the hide flag is set, branch on local_12c & 1): (mass 1.0, stiffness 986.0, damping 62.0) (0x408ed00000000000 = 986.0, 0x404f000000000000 = 62.0).
  - Vertical offset for the non-layout-type branch: transform translation = mainContainer.maxY minus timeControl.frame.maxY.
  - Task priority raw value 0x1c00 (inferred).
- Unsure: Which of the two spring branches corresponds to show vs hide (inferred: hide uses B when flag set). The meaning of the currentLayoutType == 3 early return is not confirmed.

## 0x1001ba8b4 FUN_1001ba8b4 (called by MusicNowPlayingControlsViewController::gestureRecognizerShouldBegin:)
- Does: Gate for gesture recognition. For the artwork tap recognizer, it begins only if the touch location is inside the artwork rect. For other gestures (e.g. video pinch) it allows except when the gesture is the artwork tap recognizer.
- Fields r: artworkTapGestureRecognizer, videoPinchGestureRecognizer, artworkView (artworkView field of NowPlayingContentView).
- Calls out: locationInView:, bounds, CGRectContainsPoint, NSObject == (identity compare).
- Values: none.

## 0x1001c6c64 FUN_1001c6c64 (called by MusicNowPlayingControlsViewController::videoOutput:willBeginFullScreenPresentationWithAnimationCoordinator:)
- Does: Stores the video output, sets presentingVideo = true, and calls animateAlongsideTransition:completion: with a completion block.
- Fields w: videoOutput, presentingVideo; r: videoOutput.
- Calls out: animateAlongsideTransition:completion:.
- Values: none.

## 0x1001cf4e8 FUN_1001cf4e8 (called by MusicNowPlayingControlsViewController::environmentMonitorDidChangeNetworkReachability:)
- Does: Dispatches a work item to the main queue asynchronously (Dispatch QoS unspecified, flags empty) that runs FUN_1001cf7d8.
- Calls out: DispatchQueue.main.async(group:qos:flags:execute:), DispatchWorkItemFlags, DispatchQoS.unspecified.
- Values: none.

## 0x10003a688 FUN_10003a688 (called by many, incl. FUN_1001a82d8, FUN_1001adf3c, FUN_1007874e4, FUN_100933710)
- Does: Lazily caches a protocol witness table into DAT_101423af0.
- Trivial. One line only.

## 0x10062e090 FUN_10062e090 (called by FUN_1001a238c; also NowPlayingQueueViewController::viewWillDisappear:)
- Does: Drops a queue entry (logs "Dropping %{public}s from queue" and updates the queue store), or programmatically dismisses the presented view (logs "Programmatically dismissing %{public}s", calls dismissViewControllerAnimated:completion:) and runs the completion block stored in the queue.
- Fields r/w: queue storage at +0x10 and +0x70 (weak refs and bridged arrays).
- Calls out: Logger (os_log), dismissViewControllerAnimated:completion:, FUN_100909830, FUN_1004b1920, FUN_100114818, FUN_10062cf34, FUN_10062e714, FUN_100632f4c, FUN_100112ac4 (generic copy).
- Values: argument 1 (animated true) for the dismiss call.
- Unsure: Full queue semantics (only the logging and dismiss are clear).

## 0x1003075c0 FUN_1003075c0 (called by FUN_10019a094 and PlayerTimeControl accessors)
- Does: Lazily initializes the PlayerTimeControl singleton metadata (_swift_getSingletonMetadata). One line.

## 0x10041c310 FUN_10041c310 (called by NowPlayingTransportButton::initWithFrame:)
- Does: Initializes the transport button's package definition (zeroed), then builds the highlight indicator view: a UIView (background DAT_1014d2db8, alpha 0) that is scaled up on press, with a width constraint, and adds it as a subview.
- Fields w: packageView (0), packageDefinition (zeroed, 13 slots incl. a Bool), highlightIndicatorView, highlightIndicatorWidthConstraint, wantsHihglightIndicator (true, field name typo in binary), highlightIndicatorWidth (0x4046000000000000 = 44.0).
- Calls out: UIView init, setTranslatesAutoresizingMaskIntoConstraints:, setBackgroundColor:, setAlpha:, setTransform: (CGAffineTransformMakeScale), FUN_10101f540 (addSubview), FUN_101030340 (width anchor), FUN_101019860 (width constraint).
- Values:
  - highlightIndicatorView alpha 0.
  - transform scale 1.4 (0x3ff6666666666666 = 1.4) in both x and y.
  - highlightIndicatorWidth 44.0; width constraint constant 44.0.
  - Background color DAT_1014d2db8 (data).

## 0x10041cf38 FUN_10041cf38 (called by NowPlayingTransportButton::initWithCoder:)
- Does: Fatal-error stub (Swift assertionFailure "Fatal error" at NowPlayingTransportButton.swift line 0x25). Initializes the same fields as FUN_10041c310 first.
- Values: same field defaults (highlightIndicatorWidth 44.0, wantsHihglightIndicator true).

## 0x10041c814 FUN_10041c814 (called by NowPlayingTransportButton::setHighlighted:)
- Does: When the button's highlighted state changes, animates the highlight indicator through FUN_1010175c0 with two blocks. Not-highlighted path runs a fade with a longer duration, then a final animation runs for both states.
- Fields r: isHighlighted (objc_stub::isHighlighted).
- Calls out: FUN_1010175c0 (UIView.animate with duration, delay, options, completion), Block_copy, closures FUN_10041cee8 / FUN_10041cef0 / FUN_10041cf30.
- Values:
  - Duration 0x3fde147ae147ae14 = 0.47 s (not-highlighted branch).
  - Final duration 0x3fc999999999999a = 0.2 s.
  - Animation option/curve argument 2 (inferred UIViewAnimationCurve easeOut).
  - delay 0, options 0.
- Unsure: Exact sequencing between the 0.47 s and 0.2 s calls and which property each closure animates (inferred: alpha and transform scale 1.4 to 1.0).

## 0x10041cff8 FUN_10041cff8 (called by NowPlayingTransportButton::.cxx_destruct)
- Does: Releases a bridged-object field (bridgeObjectRelease) if non-nil.
- Trivial.

## 0x10048467c FUN_10048467c (called by NowPlayingAttributionView::initWithFrame:)
- Does: Initializes the attribution view: stored displayName (empty), artwork (nil), artworkCachingReference (new Artwork.Caching.Reference), lazy subviews (backgroundView, artworkView, displayNameLabel) nil. Adds three subviews (FUN_100484228 background, FUN_100484494 artwork, FUN_100484560 display name label) and sets an Artwork view configuration closure.
- Fields w: displayName (two slots), artwork, artworkCachingReference, ___lazy_storage___backgroundView, ___lazy_storage___artworkView, ___lazy_storage___displayNameLabel.
- Calls out: MusicCoreUI.Artwork.with(...), Artwork.View.typedConfiguration setter, objc_stub::addSubview:.
- Values: none.

## 0x100484560 FUN_100484560 (called by FUN_10048467c, FUN_1004849b8)
- Does: Lazily creates the display name label (FUN_1004845c0) and caches it in ___lazy_storage___displayNameLabel. One line plus cache.

## 0x1004850c4 FUN_1004850c4 (called by NowPlayingAttributionView::initWithCoder:)
- Does: Fatal-error stub (NowPlayingAttributionView.swift line 0x25) after initializing the same fields as FUN_10048467c.
- Trivial beyond that.

## 0x1004849b8 FUN_1004849b8 (called by NowPlayingAttributionView::layoutSubviews)
- Does: Lays out the attribution view. Background frame = bounds. Artwork subview is a square inset by DAT_1014369f8 on each side. The display-name label is sized to fit the remaining width, placed after the artwork plus a gap, and vertically centered. Applies a capsule corner configuration to the view.
- Fields r: artworkView, displayNameLabel (lazy), frame/bounds.
- Calls out: CGRectGetHeight, CGRectGetWidth, CGRectGetMaxX, objc_stub::sizeThatFits:, setFrame:, UICornerConfiguration.capsule(maximumRadius nil), cornerConfiguration setter.
- Values:
  - Artwork inset: DAT_1014369f8 (data, applied on all sides; height = height - 2 * inset).
  - Trailing gap: width minus artwork max-X minus DAT_101436a08 (data).
  - Label leading gap from artwork max-X: DAT_101436a18 (data).
  - Vertical centering: (height - labelHeight) * 0.5.
- Unsure: Exact data constants are not readable here.

## 0x10048d71c FUN_10048d71c (called by NowPlayingRouteSharePlayTogetherControl::initWithFrame:)
- Does: Builds the route/SharePlay control. Creates MPRouteButton (routeButton), UIButton (sharePlayTogetherButton), containerView (UIStackView, axis set to 0 = horizontal), routeButtonContainerView, sharePlayTogetherButtonContainerView, badgeView. Sets up three constraint sets (inactive, active, routeOnly) and the lastSeenBounds cache, then pins the views together.
- Fields r/w: routeButton, sharePlayTogetherButton, style (enum + Bool), isBadgeVisible, containerView, routeButtonContainerView, sharePlayTogetherButtonContainerView, badgeView, inactiveStyleConstraints, activeStyleConstraints, routeOnlyStyleConstraints, lastSeenBounds.
- Calls out: MPRouteButton init, UIButton init, UIStackView init, objc_stub::setAxis:, setClipsToBounds:, setAllowsGroupBlending:, setBackgroundColor:, setMaximumContentSizeCategory:, UICornerRadius.fixed(...), UICornerConfiguration.corners(radius:), UIView.cornerConfiguration setter, UIColor MusicCoreUI tint normal (badge background), UIButton addTarget (FUN_100005e48 / FUN_1001d1464 etc.), FUN_10048d074 (apply style), FUN_10048efdc (zero bounds), FUN_10069a110, FUN_10027db04, Array bridging, NSLayoutConstraint activateConstraints:.
- Values:
  - badgeView hidden = true; badgeView background = MusicCoreUI tint normal color (data).
  - containerView: axis 0 (horizontal); FUN_101027c40 (arrangedSubviews / distribution param 1); FUN_101025fe0; FUN_10102b960 (spacing/alpha) with 1.0; clipsToBounds true.
  - Corner radius: UICornerRadius.fixed(DAT_1014d2b90 * 0.5), applied to the badge/container via cornerConfiguration (DAT_1014d2b90 = data).
  - routeButton maximumContentSizeCategory UIContentSizeCategoryLarge.
  - Active style: sharePlayTogetherButton leading equal to routeButton leading? trailing offset DAT_1014d2b98 (leading) and -DAT_1014d2ba0 (trailing), data values.
  - Inactive style: sharePlay/route button equal-height constraint (multiplier implicit) between routeButtonContainerView and sharePlayTogetherButtonContainerView.
  - routeOnly style: routeButton edges pinned to routeButtonContainerView edges.
  - Border: styles index 0..? with style byte flag 1.
- Unsure: Which constraint constants are data versus literal; the enum for style cases not named.

## 0x10048e734 FUN_10048e734 (called by NowPlayingRouteSharePlayTogetherControl::layoutSubviews)
- Does: After super, if the bounds changed (CGRectEqualToRect vs lastSeenBounds), and the badge is visible calls FUN_10048ea90, then re-applies style (FUN_10048d074) and stores the new bounds in lastSeenBounds.
- Fields r: isBadgeVisible, lastSeenBounds (w), bounds.
- Trivial apart from the branch.

## 0x10048efdc FUN_10048efdc (called by many; returns constant)
- Does: Returns the type-metadata-ish constant 0x1013fbbf8 used as an empty lastSeenBounds / metadata reference. One line.

## 0x10048ed48 FUN_10048ed48 (called by NowPlayingRouteSharePlayTogetherControl::sizeThatFits:)
- Does: Sizes via routeButton when style is route-only (style.flag == 1 and style.value == 0), else sizes via sharePlayTogetherButton and asks FUN_10102db00 (containerView sizing) after two lazy constant initializers.
- Fields r: style, routeButton, sharePlayTogetherButton, containerView.
- Values: none literal (constants via DAT_101436db8 and DAT_101436dc0 data-once initializers).

## 0x10048f010 FUN_10048f010 (called by NowPlayingRouteSharePlayTogetherControl::initWithCoder:)
- Does: Fatal-error stub (NowPlayingRouteSharePlayTogetherControl.swift line 0x33) after initializing the same subviews and style defaults as FUN_10048d71c.
- Values: style defaults (style 0, flag 1), isBadgeVisible false.

## 0x100482d88 FUN_100482d88 (called by BackdropView::init and NowPlayingAutoPlayHeaderView::initWithCoder:)
- Does: Returns the metadata constant 0x1013fb930 for PassthroughView. One line.

## 0x10048284c FUN_10048284c (called by BackdropView::init paths)
- Does: Builds a BackdropView: gradientMaskType = 0, gradientLayer = nil, overlayView = PassthroughView, isEnabled = true. Calls super initWithFrame:(0,0,0,0), adds overlayView as subview, then sets the CABackdropLayer background: black CGColor when the interface idiom is 6 (vision-like idiom, inferred), otherwise a backdrop filter/group named "nowPlaying" (decoded from 0x6979616c50776f6e 0xea0000000000676e) via FUN_101028540.
- Fields w: gradientMaskType, gradientLayer, overlayView, isEnabled. Field r: overlayView.
- Calls out: objc_stub::traitCollection, userInterfaceIdiom, layer, CABackdropLayer cast, setBackgroundColor:, FUN_101028540.
- Values: idiom compare 6; string key "nowPlaying".
- Unsure: Whether idiom 6 is vision (inferred from the UIUserInterfaceIdiom raw values).

## 0x1007874e4 FUN_1007874e4 (called by NowPlayingShuffleButton::initWithFrame:)
- Does: Initializes the shuffle button: default fields cleared, SF symbol "shuffle" as the image for normal state, symbol configuration font (weight Bold, textStyle subheadline) at scale 2, control state settings, accessibility identifier "nowPlayingShuffleButton", and registers for trait changes (FUN_1007878ac).
- Fields w: shuffleType, defaultColor, selectedColor, selectedBackgroundColor, dimmedBackgroundColor, isGlowEnabled (false).
- Calls out: UIImage systemImageNamed:, setImage:forState:, UIFont preferredFont(forTextStyle:weight:), UIImageSymbolConfiguration(font:scale:), FUN_10102a460 (configuration), FUN_101025f00 (glow/enabled setter), UITraitChangeRegistration registerForTraitChanges (idiom trait via FUN_10003a688).
- Values: symbol scale 2 (inferred UIImage.SymbolScale.medium); font Bold, textStyle subheadline.

## 0x1007878d0 FUN_1007878d0 (called by NowPlayingShuffleButton::initWithCoder:)
- Does: Fatal-error stub (NowPlayingShuffleButton.swift line 0x23) after clearing the same fields.

## 0x100933710 FUN_100933710 (called by NowPlayingRepeatButton::initWithFrame:)
- Does: Initializes the repeat button: repeatType and color fields cleared, image from FUN_10003a6dc(repeatType), symbol configuration font Bold subheadline scale 2, layer cornerCurve continuous and cornerRadius 7.0, accessibility identifier "nowPlayingRepeatButton", trait change registration (FUN_100933af8).
- Fields w: repeatType, defaultColor, selectedColor, selectedBackgroundColor, dimmedBackgroundColor, isGlowEnabled (false).
- Calls out: FUN_10003a394 / FUN_10003a6dc (symbol for repeat type), UIImage systemImageNamed:, setImage:forState:, UIImageSymbolConfiguration, FUN_10102a460, FUN_101025f00, layer.setCornerCurve(kCACornerCurveContinuous), layer.setCornerRadius(7.0), registerForTraitChanges.
- Values: corner radius 7.0 (0x401c000000000000), continuous curve, font Bold subheadline, scale 2.

## 0x100933b1c FUN_100933b1c (called by NowPlayingRepeatButton::initWithCoder:)
- Does: Fatal-error stub (NowPlayingRepeatButton.swift line 0x22) after clearing fields.

## 0x100112ac4 FUN_100112ac4 (generic)
- Does: Generic Swift witness copy helper: copies a value of type param_3/param_4 from src to dst using the value witness. One line.

## 0x10005470c FUN_10005470c (accessor helper)
- Does: Copies a NowPlaying.TrackMetadata value (witness copy). One line.

## 0x100ce6940 FUN_100ce6940 (accessor helper)
- Does: Initializes an optional Label.text (StringKind) to nil via witness. One line.

## 0x100db4270 FUN_100db4270 (generic)
- Does: Generic witness copy helper used by the TrackTitleStackView metadata accessors. One line.

## 0x100db3e78 FUN_100db3e78 (called by NowPlayingTrackTitleStackView::init(titleAttributes:subtitleAttributes:) and its closure)
- Does: Builds the title and subtitle label attribute sets for NowPlayingTrackTitleStackView, sets default metadata, marquee/labels, and sends super initWithFrame:(0,0,0,0). Copies both attribute sets into the object fields, and hooks the two Label views (FUN_10003d834 title, FUN_10003ec20 subtitle) with objc_stub::FUN_101016c00 (add subview).
- Fields w: metadata (TrackMetadata default via FUN_100db4270), debugIdentifier (nil), titleAttributes, subtitleAttributes, ___lazy_storage___containerView, ___lazy_storage___titleLabel, ___lazy_storage___subtitleLabel, fadingGradientLayer (nil), transition (nil).
- Calls out: UIFont (FUN_101023660, preferred font for text style), UIColor.labelColor, UIColor.secondaryLabelColor, NSDirectionalEdgeInsetsZero, FUN_10003ba80 / FUN_10003eb94 (attribute value copy/destroy), FUN_10003fde0, FUN_10003f5ec.
- Values:
  - titleAttributes: font textStyle subheadline (UIFontTextStyle.subheadline), color labelColor, insets NSDirectionalEdgeInsetsZero, numeric attribute 32.0 (0x4040000000000000; attribute name not recovered, unsure), flag bytes 0 and 1.
  - subtitleAttributes: font textStyle footnote (UIFontTextStyle.footnote), color secondaryLabelColor, same 32.0 numeric and zero insets.
- Unsure: The meaning of the 32.0 numeric attribute (possibly a fixed size/width), and the exact struct layout.

## 0x100db4338 FUN_100db4338 (called by NowPlayingTrackTitleStackView::initWithCoder:)
- Does: Fatal-error stub (MusicCoreUI/NowPlayingTrackTitleStackView.swift line 0x2f) after building the same default attribute sets as FUN_100db3e78.
- Values: same as above.

## 0x100db4214 FUN_100db4214 (generic)
- Does: Generic witness-based copy of TrackMetadata into a destination. One line.

## 0x100db42d0 FUN_100db42d0 (generic)
- Does: Generic witness-based copy of a label text value. One line.

## 0x100db1b64 FUN_100db1b64 (called by setMetadata / transitionDidEnd / adopt paths of NowPlayingTrackTitleStackView)
- Does: Compares the current title and subtitle text (StringKind optionals) with the incoming metadata. If the text is unchanged, it returns; otherwise it updates text via FUN_100db1e08 and FUN_100db2a7c.
- Fields r: Label.text (title and subtitle label text slots).
- Calls out: TrackMetadata.StringKind equality (__derived_enum_equals), FUN_100db53dc / FUN_100db543c (copy/destroy), FUN_100db4270.
- Values: none.

## 0x100dad018 FUN_100dad018 (called by titleAttributes / subtitleAttributes getters)
- Does: Copies the titleAttributes (or subtitleAttributes) value out of the object into param_1 (witness copy). One line.

## 0x100dad0cc FUN_100dad0cc (called by titleAttributes / subtitleAttributes setters)
- Does: Writes new attributes into the object's field, then calls FUN_10003fde0 (release old) and the closure param_3 (invalidates the layout/label). One line.
- Fields w: titleAttributes or subtitleAttributes slot.

## 0x100db543c FUN_100db543c (generic)
- Does: Destroys a value of the given type (witness destroy). One line.

## 0x100db53dc FUN_100db53dc (generic)
- Does: Witness copy from a source to a destination for TrackMetadata.StringKind. One line.

## 0x10003f5ec FUN_10003f5ec (helper)
- Does: Returns param_2 unless param_1 == 1 (retain/release shim for an enum case). One line.

## 0x10003fde0 FUN_10003fde0 (helper)
- Does: Returns 1 for the sentinel value, otherwise 0 (release shim). One line.

## 0x10005916c FUN_10005916c (called by transitionWillBegin / transitionDidEnd of NowPlayingTrackTitleStackView)
- Does: Applies the marquee state to a label during a metadata transition. If the transition is in a given state, it compares the outgoing and incoming TrackMetadata and sets marquee enabled on the label view with a flag that depends on whether the text changed.
- Fields r: transition, NowPlayingTrackTitleStackView::transition (r), Label.view.
- Calls out: TrackMetadata equality (__derived ==), FUN_100db4270, FUN_100db53dc, FUN_100db543c, FUN_100112ac4, objc_stub::setMarqueeEnabled:withOptions: (options 1).
- Values: marquee options argument 1 (inferred: MarqueeView option "animate"/"restart"). Transition state value 2 gates the path.
- Unsure: Exact marquee option semantics.

## 0x100db0504 FUN_100db0504 (called by NowPlayingTrackTitleStackView transitionDidEnd)
- Does: Finds the Label view of the old label, compares with the MarqueeView, runs the transition animation closure (FUN_100dae514) if a transition is pending, and otherwise removes the view from its superview.
- Calls out: objc_stub::removeFromSuperview, FUN_1006f7f2c (completion), FUN_100dae514.
- Values: none.

## 0x100dae1d4 FUN_100dae1d4 (called by NowPlayingTrackTitleStackView transitionDidEnd)
- Does: Removes the title label from its superview, then copies the title attribute set into the animated label (with an interpolation from the old values in the transition), applies it through FUN_10005916c, and calls setNeedsLayout.
- Fields r/w: titleAttributes (r), ___lazy_storage___titleLabel (r), Label.view (r).
- Calls out: FUN_1000576ec (attribute apply), FUN_10003ba80 / FUN_10003eb94, FUN_101016c00 (add subview), setNeedsLayout.
- Values: none literal beyond the attribute copies.

## 0x100dae380 FUN_100dae380 (called by NowPlayingTrackTitleStackView transitionDidEnd)
- Does: Same as FUN_100dae1d4 but for the subtitle label, using subtitleAttributes and ___lazy_storage___subtitleLabel.
- Values: none literal.

## 0x100db0b28 FUN_100db0b28 (called by NowPlayingTrackTitleStackView::accessibilityTitleLabelText / accessibilitySubtitleLabelText)
- Does: Returns a bridged NSString from a Swift String produced by the given closure, or nil when the string is empty.
- Trivial.

## 0x1000f3db8 FUN_1000f3db8 (helper, level 2)
- Does: Calls FUN_10000fd54 with a static string/key. One line.

## 0x10003a6dc FUN_10003a6dc (called by FUN_10003a3b8, FUN_100933710)
- Does: Returns the SF symbol for a repeat mode: case 0 and case 2 produce "repeat"; case 1 produces "repeat.1"; any other value triggers an assertion failure at NowPlayingRepeatButton.swift line 0x7b.
- Values: case 1 = "repeat.1" (single-track repeat, inferred); cases 0 and 2 = "repeat" (inferred: off and all).

## 0x1000f3da4 FUN_1000f3da4 (helper)
- Does: Calls FUN_10000fd54 with a static key. One line.

## 0x1000401d4 __sSo6UIViewC14MusicUtilitiesE18untransformedFrameSo6CGRectVvs (UIView.untransformedFrame setter)
- Does: Sets the view's untransformed frame: computes center = (minX + width * anchorPoint.x, minY + height * anchorPoint.y), sets center, then sets bounds to the new size. Ignores the transform.
- Calls out: CGRectGetMinX/MinY/Width/Height, layer.anchorPoint, setCenter:, setBounds:.
- Values: none literal.

## 0x100e30c54 __sSo6UIViewC14MusicUtilitiesE18untransformedFrameSo6CGRectVvg (UIView.untransformedFrame getter)
- Does: Returns the untransformed frame from bounds and layer anchor point. One line of logic.
- Calls out: FUN_101018940, bounds, layer.anchorPoint, CGRectGetWidth/Height.

## 0x100db5a74 FUN_100db5a74 (helper, level 2)
- Does: Releases the captured transition state and runs FUN_1006f7f2c. One line.

## 0x100db5a1c FUN_100db5a1c (helper, level 2)
- Does: Retains the captured transition state. One line.

## Summary

Classes covered: MusicNowPlayingControlsViewController (viewDidLoad, viewWillAppear, viewDidAppear, didMoveToInterfaceContext, viewWillDisappear, viewDidDisappear, viewDidLayoutSubviews, traitCollectionDidChange, setControlsHidden:animated:, gestureRecognizerShouldBegin, videoOutput:willBeginFullScreenPresentation..., environment reachability); NowPlayingTransportButton; NowPlayingAttributionView; NowPlayingRouteSharePlayTogetherControl; NowPlayingShuffleButton; NowPlayingRepeatButton; NowPlaying.TrackTitleStackView (MusicCore and MusicCoreUI variants, including its Label and MarqueeView transitions); BackdropView and PassthroughView (MusicCoreUI); UIView untransformedFrame helpers.

Main flows:
- Layout: viewDidLayoutSubviews computes frames from layout specs (0x1a0 bytes) and a pending-frames buffer (0x3a0 bytes), and writes them through untransformedFrame setters, skipping views in frozenViews. The control order is: grabber, dismiss, audio trait badge, favorite/context buttons, time control, volume slider, lyrics, queue, reaction, route label and SharePlay control, artwork, title/subtitle, backdrop. The artwork corner radius is driven from specs+0xb0.
- Buttons: left and right transport buttons are SF symbols backward.fill and forward.fill at 68 pt, weight 5, with hit-rect insets of about -25 to -30 pt. Play/pause/stop, lyrics, and queue are MPButtons; queue uses list.bullet. Shuffle and repeat are symbol buttons (Bold subheadline, scale 2) with glow enabled; repeat has corner radius 7.0 and continuous curve. Repeat symbol: "repeat" or "repeat.1".
- Audio badge: plain (Dolby, Spatial) or bordered tinted (Lossless) configuration with insets 2.5/7.0, image padding 4.0, corner radius 5.0.
- Volume: VolumeSlider is created in viewDidLoad and included in the control list for show/hide; its own tuning is not in this batch.
- Scrubber: timeControl (PlayerTimeControl) is created and tinted; its internals are outside this batch.
- Artwork: artworkView (NowPlayingContentView/ artwork tap and pinch gestures, artwork tap gated by hit-test in FUN_1001ba8b4); artworkLayoutGuide pins to placeholder views.
- Open/close animation: setControlsHidden:animated: uses UIViewPropertyAnimator with UISpringTimingParameters (mass 1, stiffness 300, damping 40; alternate stiffness 986, damping 62 when hiding). Show/hide translates by mainContainer.maxY minus timeControl.maxY in the non-layout-type branch. Transport highlight: indicator scale 1.4, alpha 0, 0.47 s then 0.2 s animations.
- Reactions and haptics: ReactionEffectInteraction and reaction controller set up in viewDidLoad; musicHapticsToken released in viewDidDisappear.

Most important functions for reproducing the look and motion:
1. 0x10019a094 (FUN_10019a094): full control inventory, tints, font/size, symbol sizes and hit-rect insets for transport buttons.
2. 0x1001b7cd0 (FUN_1001b7cd0): show/hide springs and which controls move.
3. 0x1001a6930 (FUN_1001a6930): per-control frame application in viewDidLayoutSubviews.
4. 0x1001adf3c (FUN_1001adf3c): audio trait badge configuration and insets.
5. 0x10041c310 (FUN_10041c310): transport button highlight indicator (44 pt, scale 1.4, alpha 0).
6. 0x10041c814 (FUN_10041c814): transport highlight animation durations (0.47 s, 0.2 s).
7. 0x100933710 (FUN_100933710): repeat button symbol, scale 2, corner radius 7.0.
8. 0x1007874e4 (FUN_1007874e4): shuffle button symbol and glow setup.
9. 0x100db3e78 (FUN_100db3e78): title (subheadline, labelColor) and subtitle (footnote, secondaryLabelColor) attribute sets.
10. 0x10048d71c (FUN_10048d71c): route and SharePlay control construction, corner radius, constraint sets; 0x1004849b8 (FUN_1004849b8): attribution layout with inset and gaps.
