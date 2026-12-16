# npvc-1

Source: /home/user/ghidra-out/batches/npvc-1.c (107 functions, read in full). Classes: NowPlayingContentView, NowPlayingViewController (with nested CustomMarginView and TimeLabel), NowPlayingArtworkView. Calls into CarPlay (MCD*/CPUI*/Car*) were not present in this batch. Ghidra names are used as-is; `FUN_` names are unnamed Music.app functions. Hex doubles are decoded to decimals where the decode is unambiguous.

## 0x100036e48 NowPlayingContentView::traitCollectionDidChange:
- Does: Forwards the trait-change call to FUN_100039ca4.
- Fields: none.
- Calls out: FUN_100039ca4.
- Values: none.
- Unsure: none.

## 0x1000452b0 NowPlayingContentView::layoutSubviews
- Does: Forwards to FUN_1000452f8 (the real layout worker).
- Fields: none.
- Calls out: FUN_1000452f8.
- Values: none.

## 0x10005f84c NowPlayingContentView::didMoveToWindow
- Does: Forwards to FUN_10005fc9c.
- Fields: none.
- Calls out: FUN_10005fc9c.

## 0x100061210 NowPlayingContentView::initWithFrame:
- Does: Forwards to FUN_100060bc4 (designated init body).
- Calls out: FUN_100060bc4.

## 0x1006a7604 NowPlayingViewController::initWithCoder:
- Does: Forwards to FUN_1006c6848.
- Calls out: FUN_1006c6848.

## 0x1006a771c NowPlayingViewController::dealloc
- Does: Forwards to FUN_1006a762c.
- Calls out: FUN_1006a762c.

## 0x1006a7744 NowPlayingViewController::_cxx_destruct
- Does: Releases the stored properties of the controller (ivar teardown).
- Fields: r playActivityFeature, animationData, artworkViewMask, morphingMotionArtwork, motionArtworkManager, videoArtworksObserver, motionKeyframeObserver, observedMotionData, currentMotionData, previousMotionVideoArtwork, invertColorsStatusDidChangeObserver, morphingMotionLayoutGuideDynamicConstraints, morphingMotionLayoutGuideFullScreenConstraints, morphingMotionContainerViewConstraints, viewTransitionCompletions, nowPlayingRequestingID, mode, availableMotionData, availableMotionDataObserver, nowPlayingSubscription, windowEventNotificationObserver, backgroundObserver, didActivateObserver, screenTraitCollectionObserver, dismissalObserver, artworkCachingReference.
- Calls out: _swift_release/_swift_bridgeObjectRelease, FUN_1000f5e60, FUN_1001cf940.

## 0x1006aee78 NowPlayingViewController::viewDidLoad
- Does: Forwards to FUN_1006a7a28 (viewDidLoad body).
- Calls out: FUN_1006a7a28.

## 0x1006af0bc NowPlayingViewController::viewWillAppear:
- Does: Forwards the animated flag to FUN_1006aeec0.
- Calls out: FUN_1006aeec0.

## 0x1006af110 NowPlayingViewController::contentScrollView
- Does: Returns the scroll view for the current `mode` case (case 0 -> FUN_101019f20 on the stored object, case 1 -> same after retaining payload, otherwise nil).
- Fields: r mode.
- Calls out: FUN_1001cf898, objc_stub::FUN_101019f20.

## 0x1006af6e8 NowPlayingViewController::viewIsAppearing:
- Does: Forwards to FUN_1006af1c8.
- Calls out: FUN_1006af1c8.

## 0x1006b00e4 NowPlayingViewController::viewDidAppear:
- Does: Forwards to FUN_1006af73c.
- Calls out: FUN_1006af73c.

## 0x1006b0920 NowPlayingViewController::viewWillDisappear:
- Does: Forwards to FUN_1006b0138.
- Calls out: FUN_1006b0138.

## 0x1006b0b84 NowPlayingViewController::viewDidDisappear:
- Does: Forwards to FUN_1006b0974.
- Calls out: FUN_1006b0974.

## 0x1006b1e0c NowPlayingViewController::viewDidLayoutSubviews
- Does: Forwards to FUN_1006b0bd8.
- Calls out: FUN_1006b0bd8.

## 0x1006b2414 NowPlayingViewController::viewWillTransitionToSize:withTransitionCoordinator:
- Does: Forwards size and coordinator to FUN_1006b1e54.
- Calls out: FUN_1006b1e54.

## 0x1006b2494 NowPlayingViewController::preferredStatusBarStyle
- Does: Returns the status bar style from the trait collection's userInterfaceStyle.
- Values: returns 1 when userInterfaceStyle == 2, otherwise 3.
- Unsure: The enum mapping is inferred. 2 is treated as dark, and 1 and 3 as UIStatusBarStyleLightContent and UIStatusBarStyleDarkContent.
- Calls out: objc_stub::traitCollection, objc_stub::userInterfaceStyle.

## 0x1006b2654 NowPlayingViewController::traitCollectionDidChange:
- Does: Forwards to FUN_1006b24ec.
- Calls out: FUN_1006b24ec.

## 0x1006b8068 NowPlayingViewController::handleTimeGesture
- Does: Forwards to FUN_1006b7f70.
- Calls out: FUN_1006b7f70.

## 0x1006b80b0 NowPlayingViewController::initWithNibName:bundle:
- Does: Unimplemented-initializer trap. Reports "Music.NowPlayingViewController" init(nibName:bundle:) as unimplemented.
- Calls out: __swift_stdlib_reportUnimplementedInitializer.

## 0x1006b8124 CustomMarginView::layoutMargins
- Does: Returns UIEdgeInsets computed by FUN_1006b825c with the closure FUN_1006b813c.
- Unsure: The closure body is not in this batch, so the inset values are not resolved.
- Calls out: FUN_1006b825c.

## 0x1006b8238 CustomMarginView::setLayoutMargins:
- Does: Calls super setLayoutMargins: via FUN_1006b8370.
- Calls out: FUN_1006b8370.

## 0x1006b8244 CustomMarginView::directionalLayoutMargins
- Does: Returns NSDirectionalEdgeInsets via FUN_1006b825c with the closure FUN_1006b82c0.
- Unsure: Closure body not in batch; values unresolved.
- Calls out: FUN_1006b825c.

## 0x1006b8364 CustomMarginView::setDirectionalLayoutMargins:
- Does: Calls super setDirectionalLayoutMargins: via FUN_1006b8370.
- Calls out: FUN_1006b8370.

## 0x1006b83e0 CustomMarginView::initWithFrame:
- Does: Clears the four margin overrides (leading, trailing, top, bottom) to nil with their flag byte set to 1, then calls super initWithFrame:.
- Fields: w overrideLeadingMargin, overrideTrailingMargin, overrideTopMargin, overrideBottomMargin (value 0, flag 1).
- Calls out: FUN_1006c04e4, _objc_msgSendSuper2.

## 0x1006b8560 CustomMarginView::initWithCoder:
- Does: Forwards to FUN_1006b84a4.
- Calls out: FUN_1006b84a4.

## 0x1006c0508 NowPlayingViewController::environmentMonitorDidChangeThermalLevel:
- Does: Forwards to FUN_1006c7cdc.
- Calls out: FUN_1006c7cdc.

## 0x1006f4278 NowPlayingArtworkView::init
- Does: Forwards to FUN_1006f2e48.
- Calls out: FUN_1006f2e48.

## 0x1006f429c NowPlayingArtworkView::initWithCoder:
- Does: Forwards to FUN_1006f84bc.
- Calls out: FUN_1006f84bc.

## 0x1006f4460 NowPlayingArtworkView::bounds
- Does: Returns super bounds.
- Calls out: _objc_msgSendSuper2.

## 0x1006f44a0 NowPlayingArtworkView::setBounds:
- Does: Calls super setBounds:, then sets the effects-invalidated flag when the bounds changed.
- Fields: w effectsInvalidated (set to 1 when changed).
- Calls out: _CGRectEqualToRect, _objc_msgSendSuper2.
- Unsure: The compare operands are not clearly recovered. Inferred to compare new bounds with the pre-call value.

## 0x1006f6ecc NowPlayingArtworkView::layoutSubviews
- Does: Forwards to FUN_1006f4598.
- Calls out: FUN_1006f4598.

## 0x1006f71c8 NowPlayingArtworkView::initWithFrame:
- Does: Unimplemented-initializer trap ("Music.NowPlayingArtworkView", init(frame:)).
- Calls out: __swift_stdlib_reportUnimplementedInitializer.

## 0x1006f71f8 NowPlayingArtworkView::_cxx_destruct
- Does: Releases the stored closures and observers.
- Fields: r accessibilityBinding, availableMotionData, onActiveStateChanged (closure), nextLayoutAnimation, content (closure), pendingTallKeyframeObserver, pendingSquareKeyframeObserver.
- Calls out: FUN_10002d600, FUN_1000f5e60, FUN_1006f7f2c, _swift_release_x8.

## 0x100774d78 NowPlayingContentView::initWithCoder:
- Does: Forwards to FUN_100777ce4.
- Calls out: FUN_100777ce4.

## 0x100774da0 NowPlayingContentView::_shouldAnimatePropertyWithKey:
- Does: Returns true when super returns true, or when the key has the prefix "shadow".
- Calls out: _objc_msgSendSuper2, Swift String hasPrefix.
- Values: prefix "shadow" (6 chars).

## 0x1007752a4 NowPlayingContentView::accessibilityPlayerVideoLayer
- Does: Forwards to FUN_1007752e8.
- Calls out: FUN_1007752e8.

## 0x1007753c4 NowPlayingContentView::_cxx_destruct
- Does: Releases stored properties.
- Fields: r videoContext, artworkDidChangeHandler (closure), artworkCachingReference, layoutHandler (closure), updateConfigurationTask, squareMotionContainer, squareMotionState, motionData.
- Calls out: FUN_10002d600, FUN_1000f5e60, _swift_release_x8.

## 0x10077e25c NowPlayingViewController::TimeLabel::initWithFrame:
- Does: Forwards to FUN_10077de18.
- Calls out: FUN_10077de18.

## 0x10077e280 NowPlayingViewController::TimeLabel::initWithCoder:
- Does: Clears displayLink and lazy dateFormatter storage, then traps with a Swift fatal error at Music/NowPlaying+Animation.swift line 32.
- Fields: w displayLink (nil), ___lazy_storage___dateFormatter (nil).
- Calls out: _$ss17_assertionFailure...

## 0x10077e328 NowPlayingViewController::TimeLabel::_cxx_destruct
- Does: Releases stored properties (no body beyond release).
- Calls out: _objc_release, _objc_release_x8.

## 0x100039ca4 FUN_100039ca4 (called by NowPlayingContentView::traitCollectionDidChange:)
- Does: Calls super traitCollectionDidChange:. If the userInterfaceStyle and a second trait value both match the previous trait collection, it returns. Otherwise it calls setNeedsLayout and pushes FUN_10006c420's value into squareMotionState through a Combine published key path.
- Fields: r squareMotionState.
- Calls out: FUN_100039dfc, FUN_100039e50, FUN_10006c420, _$s7Combine9Published..., _swift_getKeyPath, objc_stub::setNeedsLayout, objc_stub::traitCollection, objc_stub::userInterfaceStyle.
- Unsure: The second trait compared is not identified.

## 0x1000452f8 FUN_1000452f8 (NowPlayingContentView::layoutSubviews worker)
- Does: The main layout pass of the Now Playing artwork/video region. It calls super, runs layoutHandler, records the window size, and positions the artwork view and the video layer. It applies a motion-background and square-motion branch, sets the artwork shadow path, and logs video readiness.
- Fields: r videoContext, mode (16-bit, top 2 bits select case), windowSize, lastSeenBounds, pauseArtworkUpdates, artworkView, containerView, morphingMotionSnapshot, nowPlayingShouldShowMotionBackground, squareMotionState, squareMotionContainerView, motionData, layoutHandler. w windowSize (x, y, and nil flag), lastSeenBounds.
- Calls out: FUN_100005760, FUN_100005e48, FUN_100005f84, FUN_100012840, FUN_1000288a0, FUN_10002d600, FUN_100033874, FUN_1000469ac, FUN_100046b80, FUN_10004716c, FUN_100049454, FUN_100049fbc, FUN_10004a2ac, FUN_10006c420, FUN_100039... (UIBezierPath, MediaCoreUI CGRect helpers: aspectFit, centeringAlong, roundValue), _UIRectIntegralWithScale, _CGRectInset, _CGAffineTransformMakeScale, _os_log_impl, objc_stub::setShadowPath:, objc_stub::setHidden:, objc_stub::setFrame:, objc_stub::setClipsToBounds:, objc_stub::bezierPathWithRoundedRect:cornerRadius:, FeatureFlags isEnabled(key 13).
- Values:
  - Shadow path corner radius 6.0 (UIBezierPath roundedRect cornerRadius).
  - Case mode>>14 == 1 (square motion): corner-like value 10.0 (stored as local_1d0), 0.0 (local_1c8), CGAffineTransform scale from FUN_10006c420 (both axes).
  - Video insets: CGRectInset with dx = (w ratio) * -10.0 and dy = (h ratio) * -10.0.
  - UIEdgeInsets value 12.0 (0x4028000000000000) used in the default mode branch.
  - Video readiness log format: "NowPlayingContentView VideoContext=%{public}s, .mode=%{public}s => videoReady=%{bool,public}d".
- Unsure: Exact meaning of the two inset ratios and of FUN_100046b80 (it returns param + in_d5). Several CGRect helper return values are not recovered.

## 0x10005fc9c FUN_10005fc9c (didMoveToWindow worker)
- Does: If the view has a window, compares the cached windowSize with the current window bounds and updates windowSize (and its nil flag) when they differ.
- Fields: r/w windowSize (x, y, nil flag).
- Calls out: objc_stub::window, objc_stub::bounds.
- Values: none.

## 0x100060bc4 FUN_100060bc4 (NowPlayingContentView init body)
- Does: Initializes NowPlayingContentView stored state, creates the artwork view (MusicCoreUI.Artwork.View), containerView, squareMotionState, and the square-motion container. It adds containerView and artworkView as subviews, pins containerView to all four edges of self, and sets the image-did-change handler.
- Fields: w mode (raw 1), videoContext (nil), artworkDidChangeHandler, artworkCachingReference, layoutHandler, pauseArtworkUpdates (false), updateConfigurationTask, _internalCatalog, artworkView, containerView, lastSeenBounds (zero), squareMotionSnapshot, squareMotionKeyframeView, motionAnimationDuration, isBeingDonated (false), windowSize (zero, nil flag 1), squareMotionContainer, squareMotionContainerView, squareMotionState, isSquareMotionSizeTransitioning (false), nowPlayingShouldShowMotionBackground (false), motionData, needsSquareMotionUpdate (false), freezeSquareMotion (false), morphingMotionSnapshot, playerPath, deferArtworkUpdates (false), accessibilityIdentifier, invertColors-related.
- Calls out: __s11MusicCoreUI7ArtworkVACycfC, __s11MusicCoreUI7ArtworkV4ViewC13configurationAeC_tcfc, UIView::init, FUN_100067c0c, FUN_100060a2c, FUN_10004716c, _swift_allocObject, _swift_unknownObjectWeakInit, objc_stub::addSubview:, objc_stub::topAnchor, bottomAnchor, leftAnchor, rightAnchor, constraintEqualToAnchor:, NSLayoutConstraint::activateConstraints:, objc_stub::setUserInteractionEnabled:, objc_stub::setClipsToBounds:, objc_stub::setAllowsGroupOpacity:, objc_stub::setAllowsGroupBlending:, _$s7Combine... (sink on squareMotionState).
- Values:
  - motionAnimationDuration = 0.15 s (0x3fc3333333333333).
  - Four edge constraints (top, bottom, left, right) to self, constant 0, activated as one array.
  - artworkView clipsToBounds = true. Layer allowsGroupOpacity = false, allowsGroupBlending = false.
  - containerView is set to autolayout (no autoresizing).
- Unsure: The constraint-array count of 4 is read from the stored header.

## 0x1006c6848 FUN_1006c6848 (NowPlayingViewController init body)
- Does: Sets the default state for the NowPlayingViewController stored properties, then ends in a Swift assertion ("Music/NowPlayingViewController.swift", line 36). Read as the body of init(coder:), which is effectively unimplemented.
- Fields: w initialArtworkImage, nowPlaying, controlsViewController, playActivityFeature (set from FeatureName.nowPlaying rawValue), animationData, isAnimatingDismissal (false), artworkViewMask, shouldShowSmartTransition (false), isInTransition (false), needsUpdateArtworkTransitionData (false), artworkTransitionData (two bytes 0x00, 0x02), didReceiveDonatedArtwork (false), outgoingArtwork, morphingMotionArtworkContainer, morphingMotionArtwork (empty), morphingMotionLayoutGuide (new UILayoutGuide), motionArtworkManager, videoArtworksObserver, motionKeyframeObserver, observedMotionData, currentMotionData, previousMotionVideoArtwork, previousMotionBackgroundDataWasReady (false), invertColorsStatusDidChangeObserver, shouldShowMotionBackground (false), morphingMotionLayoutGuideDynamicConstraints, morphingMotionLayoutGuideFullScreenConstraints, morphingMotionContainerViewConstraints, viewSupportsMotionBackground (true), didViewAppear (false), isViewTransitioning (false), viewTransitionCompletions, didAppearOnce (false), mode (zeroed, default 0x8000000000000000 in word 3), layoutType (0), finalSize (zero, nil flag 1), playingItem, ___lazy_storage___backgroundView, ___lazy_storage___animatedBackgroundViewContainer, ___lazy_storage___animatedBackgroundView, containerView, availableMotionData, availableMotionDataObserver, nowPlayingSubscription, windowEventNotificationObserver, shouldIgnoreFullscreenTimer (false), lyricsFullScreenTimer, presentLyricsTimer, backgroundObserver, didActivateObserver, screenTraitCollectionObserver, dismissalObserver, artworkCachingReference (new Reference), previousFrame (zero), timeLabel.
- Calls out: __s7MusicUI0A7MetricsO11FeatureNameO8rawValueSSvg, FUN_1000efc3c, FUN_1006c0470, __s11MusicCoreUI7ArtworkV7CachingV9ReferenceCMa, __s16MusicKitInternal12VideoArtworkVMa, _objc_allocWithZone, objc_stub::init, __ss17_assertionFailure...
- Unsure: Whether this body is ever reached at runtime (it sits behind init(coder:)).

## 0x1006a762c FUN_1006a762c (NowPlayingViewController dealloc body)
- Does: Gets the shared ICEnvironmentMonitor, unregisters the controller as an observer, then calls super dealloc.
- Calls out: objc_stub::sharedMonitor, objc_stub::unregisterObserver:, _objc_msgSendSuper2, _swift_once.
- Unsure: The thermal/monitor call at DAT_10143fd90+0x68 is not identified.

## 0x1001cf940 FUN_1001cf940 (release helper for the mode enum payload)
- Does: Releases the bridge object payload for the `mode` enum (case 0 releases one payload word and a second; case 1 releases the first word).
- Calls out: _swift_bridgeObjectRelease.

## 0x1006a7a28 FUN_1006a7a28 (NowPlayingViewController viewDidLoad body)
- Does: Builds the controller's view hierarchy. It subscribes to the Now Playing state publisher, sets clipsToBounds, adds the lazy background view, creates the MusicNowPlayingControlsViewController (controlsViewController), and adds it as a child. It also adds the animated background container, the containerView, the volume/time/scrubbing handlers, the morphing artwork view, notification observers, and a two-finger triple-tap gesture for internal installs. It also contains the lyrics-on-by-default bag/defaults migration.
- Fields: w nowPlayingSubscription, controlsViewController, containerView, animatedBackgroundView, backgroundObserver, didActivateObserver, dismissalObserver, screenTraitCollectionObserver, invertColorsStatusDidChangeObserver, playingItem, nowPlaying, morphingMotionArtworkContainer, shouldShowMotionBackground, needsUpdateArtworkTransitionData. r finalSize, mode, morphingMotionLayoutGuide, artworkCachingReference.
- Calls out: FUN_1006a984c (lazy background view), FUN_101026780 (autoresizing), FUN_1001c9ffc, FUN_10069d53c, FUN_1006c8054 / FUN_1006c805c / FUN_1006c8064 / FUN_1006c8094 (handler closures), FUN_1006c804c (sink), FUN_1006c806c, FUN_1006c8074, FUN_1006c807c, FUN_1006c8084, FUN_1006c808c (observer closures), FUN_1006c4780 (trait-change handler), FUN_1006a4858, FUN_10069ca20, FUN_100629748, FUN_1002fa7e0, FUN_1006aafc8, FUN_1001be738, FUN_1001bf054, FUN_1001bec88, FUN_1006ab080, FUN_1006ad080, FUN_1006a1d30, FUN_100198444, FUN_1006aeab4, FUN_10069e5e4, FUN_1006a3314, FUN_101016cc0, FUN_101029b00, _UITapGestureRecognizer init, Combine receive(on:) / sink, MusicUtilities.NotificationObserver init.
- Values:
  - Feature flag id 13 (FeatureFlags isEnabled) gates the splaweArtworkView onActiveStateChanged hookup and the morphing layout path.
  - Tap gesture: UITapGestureRecognizer with numberOfTapsRequired 3 (FUN_101029b00 arg) and numberOfTouchesRequired 2, added to the view. Internal-install only (DeviceCapabilities.isInternalInstall).
  - Background view autoresizing mask 0x12 (flexible width and height, inferred).
  - Constraint array of 8 pinning animatedBackgroundView to the controls view (leading, trailing, top, bottom edges).
  - Bag key length 0x19 for lyrics-related bag value; defaults key for lyrics on by default.
- Unsure: Exact gesture target (addTarget:action:) not recovered. The tap gesture being the handleTimeGesture action is inferred. The 8-constraint count is read from an array header.

## 0x1006aeec0 FUN_1006aeec0 (viewWillAppear body)
- Does: Calls super viewWillAppear:. If the controller is not presented by a special VC, and currentMotionData is set and the view bounds are unchanged, it does nothing. Otherwise it calls FUN_1006a28bc to refresh motion state. Then it runs two one-time singletons.
- Fields: r currentMotionData, controlsViewController (via view), mode.
- Calls out: FUN_100049454, FUN_10005b814, FUN_10025ac18, FUN_100631b8c, FUN_1006a28bc, FUN_10098168c, _swift_dynamicCastClass, _swift_once, objc_stub::view, objc_stub::bounds.
- Values: none.

## 0x1001cf898 FUN_1001cf898 (retain helper for the mode enum payload)
- Does: Retains the bridge object payload for `mode`. Mirror of FUN_1001cf940.
- Calls out: _swift_bridgeObjectRetain.

## 0x1006af1c8 FUN_1006af1c8 (viewIsAppearing body)
- Does: Calls super viewIsAppearing:. Runs FUN_1006a28bc once when the view has not yet appeared. Then it builds two arrays of four layout constraints tying morphingMotionLayoutGuide to the view (the dynamic set and the full-screen set). Then it calls FUN_1006a31f0.
- Fields: r controlsViewController, morphingMotionLayoutGuide, morphingMotionLayoutGuideDynamicConstraints, morphingMotionLayoutGuideFullScreenConstraints, didViewAppear.
- Calls out: FUN_101018960 (topAnchor), FUN_101018980 (leadingAnchor), FUN_101030340 (trailingAnchor), FUN_10101cfe0 (bottomAnchor), objc_stub::constraintEqualToAnchor:, FUN_10101a9c0 (activateConstraints), FUN_1006a31f0.
- Values: constraint array count 4 (inferred from the header, top, leading, trailing, bottom).
- Unsure: The mapping of the four anchor helpers to top/leading/trailing/bottom is inferred from anchor naming order.

## 0x1006af73c FUN_1006af73c (viewDidAppear body)
- Does: Logs "View did appear", sets didAppearOnce, re-lays the controls view and container when not already final, sets artwork caching reference and setNeedsLayout, registers the window event observer, sets the Backdrop audio analyzer when high-frame-rate lyrics background is supported, marks didViewAppear, and donates a Siri "open Now Playing" action.
- Fields: w didAppearOnce, didViewAppear. r finalSize (flag at +0x10), controlsViewController, containerView, artworkCachingReference, windowEventNotificationObserver.
- Calls out: _objc_msgSendSuper2, FUN_100005f84 (logger), FUN_10069ca20, FUN_10069dcec, FUN_10069efe0, FUN_10069f494, FUN_1006c803c (artwork handler), FUN_1006c8044 (window observer), _$s9MusicCore...supportsHighFrameRateLyricsBackground, _$s11MediaCoreUI8Backdrop...analyzer setter, _$s28_MusicKitInternal_AppIntents... (SiriActionDonator.donate, OpenDestinationSiriAction nowPlaying), FUN_100008748, FUN_10004716c, objc_stub::setFrame:, objc_stub::FUN_101026780, objc_stub::setNeedsLayout, objc_stub::window.
- Values:
  - FUN_10069dcec argument 0x4010000000000000 = 4.0 (meaning unresolved).
  - log string "View did appear", "Backdrop: Setting audioAnalyzer".
  - autoresizing 0x12 applied to controls view and container.
- Unsure: Meaning of the 4.0 argument.

## 0x1006b0138 FUN_1006b0138 (viewWillDisappear body)
- Does: Calls super viewWillDisappear:. Logs "View will disappear". Clears the Backdrop audio analyzer, animates alongside the transition coordinator with a completion block, removes the playing item from the GroupActivities suggestion provider, and calls thunk_FUN_1008b9200.
- Fields: r transitionCoordinator (via objc_stub), backgroundView.
- Calls out: objc_stub::transitionCoordinator, objc_stub::animateAlongsideTransition:completion:, __Block_copy, __Block_release, _swift_allocObject, FUN_1006c8034 (block body), FUN_100420708 (completion thunk), FUN_10069ca20, GroupActivitiesManager.SuggestionProvider.removePlayingItem, thunk_FUN_1008b9200, _os_log_impl.
- Values: log string "View will disappear".

## 0x1006b0974 FUN_1006b0974 (viewDidDisappear body)
- Does: Calls super viewDidDisappear:, sets didViewAppear to false, sets UIApplication idle timer disabled to false, and logs "[NowPlayingViewController] viewDidDisappear isIdleTimerDisabled: false".
- Fields: w didViewAppear (false).
- Calls out: objc_stub::sharedApplication, FUN_1010287e0 (setIdleTimerDisabled:), _os_log_impl.
- Values: idle timer disabled = false.

## 0x1006b0bd8 FUN_1006b0bd8 (viewDidLayoutSubviews body)
- Does: The controller layout pass. Returns early if the view frame did not change (compares previousFrame). Otherwise it recomputes layoutType from the view size, reruns motion-artwork updates, and updates lyrics and controls frames based on mode. Then it stores the new frame into previousFrame.
- Fields: r/w layoutType (enum 0 to 3), previousFrame, isAnimatingDismissal, motionArtworkManager, currentMotionData, mode, controlsViewController, didViewAppear, shouldShowMotionBackground, containerView, morphingMotionArtworkContainer, squareMotionContainerView, artworkView, containerSize (lyrics), syncedLyricsViewController.
- Calls out: FUN_1002cb5cc, FUN_1002cf088, FUN_1006b18c0 (view width), FUN_10069da24, FUN_10069e5e4, FUN_1006b2948, FUN_1006a28bc, FUN_1006a0e1c, FUN_1006a26b4, FUN_1006b5290, FUN_1006c55bc, FUN_100283978, FUN_1002cb5cc, FUN_100112ac4, FUN_1001cf898, FUN_1001cf940, FUN_1006b19a8, FUN_1006c55bc, FUN_10069f494, _CGRectEqualToRect, _CGRectGetHeight, objc_stub::FUN_101020dc0, objc_stub::removeFromSuperview, objc_stub::setHidden:, objc_stub::traitCollection, objc_stub::userInterfaceIdiom, FeatureFlags isEnabled(13).
- Values:
  - layoutType breakpoints: width threshold 852.0 and 600.0, ratio threshold 2.0 and 1.25, height threshold 669.0 and 1000.0. Result values 0, 1, 2, 3 (stored into layoutType).
  - Lyrics frame height = container height minus contentLayoutGuide height (lyrics view then gets height via a setter).
- Unsure: Which of width and height maps to which threshold in the ratio branch. Inferred from the variable names used.

## 0x1006b1e54 FUN_1006b1e54 (viewWillTransitionToSize body)
- Does: Calls super viewWillTransitionToSize:. If the controls artwork view exists, it updates it, and if a motion background is present and conditions match, calls FUN_1007714c8. Then it creates a UIViewPropertyAnimator with the curve/duration from the constant set, sets isViewTransitioning = true, and calls animateAlongsideTransition with a completion block.
- Fields: w isViewTransitioning (true). r controlsViewController, currentMotionData, shouldShowMotionBackground, mode.
- Calls out: objc_stub::FUN_10102f460, objc_stub::FUN_10101e1a0 (UIViewPropertyAnimator init), objc_stub::animateAlongsideTransition:completion:, FUN_1006c8000 / FUN_1006c8008 / FUN_1006c8010 (blocks), FUN_10025ac18, FUN_1007714c8, __Block_copy, __Block_release, _swift_allocObject, _swift_unknownObjectWeakInit.
- Values: animator built with extraout_d0 (the duration register is not recovered) and curve 3 (UIViewAnimationCurve.linear, inferred), completion via FUN_10005604c.
- Unsure: Duration value not recovered in this function.

## 0x1006b24ec FUN_1006b24ec (traitCollectionDidChange body)
- Does: Calls super. Compares the trait collection and the preferredContentSizeCategory with the previous ones. Returns when the category did not change, otherwise it calls FUN_10069e5e4 with didAppearOnce.
- Fields: r didAppearOnce.
- Calls out: objc_stub::FUN_10101cd60, objc_stub::preferredContentSizeCategory, objc_stub::traitCollection, FUN_10069e5e4, Swift String compare.
- Unsure: Exact guard logic reads awkwardly in the decompile.

## 0x1006b7f70 FUN_1006b7f70 (handleTimeGesture body)
- Does: Only for internal installs. Toggles a boolean user default (key length 0x18), then calls FUN_1006aeab4 to refresh state.
- Calls out: DeviceCapabilities.isInternalInstall, objc_stub::standardUserDefaults, objc_stub::boolForKey:, objc_stub::FUN_101026a60 (setBool), FUN_1006aeab4.
- Values: writes (!current) as the new value.

## 0x1006b825c FUN_1006b825c (layout-margin closure helper)
- Does: Calls the closure passed in with the first argument and returns 0.
- Calls out: the closure pointer (FUN_1006b813c / FUN_1006b82c0).

## 0x1006b8370 FUN_1006b8370 (super setLayoutMargins helper)
- Does: Calls super on the selector table entry with the four inset values.
- Calls out: FUN_1006c04e4, _objc_msgSendSuper2.

## 0x1006c04e4 FUN_1006c04e4 (CustomMarginView class getter)
- Does: Returns the ObjC class pointer for the super class of CustomMarginView.
- Values: none.

## 0x1006b84a4 FUN_1006b84a4 (CustomMarginView initWithCoder body)
- Does: Clears the four margin overrides to nil with flags set to 1, then calls super initWithCoder:.
- Fields: w overrideLeadingMargin, overrideTrailingMargin, overrideTopMargin, overrideBottomMargin.
- Calls out: FUN_1006c04e4, _objc_msgSendSuper2.

## 0x1006c7cdc FUN_1006c7cdc (environmentMonitorDidChangeThermalLevel body)
- Does: Dispatches an async block to the main queue (QoS unspecified) that is built from a work-item flag set, and releases the block afterward.
- Calls out: FUN_100027454, __Block_copy, __Block_release, OS_dispatch_queue.main, OS_dispatch_queue.async(group:qos:flags:execute:), Dispatch SchedulerOptions.
- Unsure: The block body (FUN_1006c7fcc) is not in this batch, so the thermal reaction is not recovered.

## 0x1006f2e48 FUN_1006f2e48 (NowPlayingArtworkView init body)
- Does: Sets NowPlayingArtworkView defaults, calls super initWithFrame:(0,0,0,0), disables user interaction, registers for accessibility-contrast trait changes, creates notification triggers for reduce-motion and invert-colors status, and creates the accessibility Whitetail binding.
- Fields: w accessibilityBinding, state (0, flag 0), availableMotionData (empty), onActiveStateChanged (nil), isActive (false), artworkFrame (zero), artworkAvailableArea (zero), nextLayoutAnimation (default), lastPushedRegion (zero, flag 1), effectsInvalidated (false), content (nil), pendingTallKeyframeObserver, pendingSquareKeyframeObserver, fullBleedArtwork (nil), artworkScale.
- Calls out: FUN_1000efc3c, __s11MediaCoreUI37NowPlayingCustomArtworkBackgroundViewC9AnimationVMa, __sSi14MusicUtilitiesE7secondsSdvg, _objc_msgSendSuper2, objc_stub::setUserInteractionEnabled:, registerForTraitChanges (FUN_1006f7948), MusicSwiftCollections._HashTable init, NotificationTrigger (UIAccessibilityReduceMotionStatusDidChangeNotification, UIAccessibilityInvertColorsStatusDidChangeNotification), Whitetail.Binding init (FUN_1006f864c).
- Values: artworkScale = Int.seconds(1) = 1.0 s (MusicUtilities seconds extension).

## 0x1006f84bc FUN_1006f84bc (NowPlayingArtworkView initWithCoder body)
- Does: Same defaults as FUN_1006f2e48, then a Swift fatal error at Music/NowPlayingArtworkView.swift line 33.
- Calls out: _$ss17_assertionFailure...

## 0x1006f4598 FUN_1006f4598 (NowPlayingArtworkView layoutSubviews worker)
- Does: Calls super, then lays out the artwork background region. It clears the full-bleed background view when there is no content, otherwise it computes the artwork box from artworkAvailableArea, centers it, and updates the NowPlayingCustomArtworkBackgroundView (creating it if missing, setting its static video URL, and calling update(effectConfiguration:layoutRegion:animation:)). It stores the last pushed region and the effects-invalidated flag.
- Fields: r content, fullBleedArtwork, artworkAvailableArea, artworkScale, state, nextLayoutAnimation, lastPushedRegion, effectsInvalidated, accessibility. w fullBleedArtwork, lastPushedRegion, effectsInvalidated, nextLayoutAnimation.
- Calls out: FUN_1006f7eec, FUN_1006f53e0, FUN_1006f7e84, FUN_1006f7f2c (indirectly), FUN_100112ac4, FUN_1000f5e60, _CGRectGetWidth, _CGRectGetHeight, _CGRectGetMinX, _CGRectGetMinY, _CGRectGetMaxY, _CGRectOffset, _CGRectEqualToRect, objc_stub::addSubview:, objc_stub::removeFromSuperview, objc_stub::setFrame:, objc_stub::setUserInteractionEnabled:, objc_stub::FUN_101026780, objc_stub::displayScale, objc_stub::traitCollection, __s11MediaCoreUI37NowPlayingCustomArtworkBackgroundViewC6update19effectConfiguration12layoutRegion9animation, setStaticVideoURL:maximumMotionSize:, MusicKitInternal.VideoArtwork.url, os_log (clearing background view, creating background view, keyframe missing, falling back to blank image).
- Values:
  - Artwork box height = min(available height / 0.45754, available width * 4 / 3). The 0.45754 constant and 4/3 ratio are read from the code.
  - Vertical offset factor: height * -0.3764599999999999 (about -0.37646), clamped at 0. Second factor: height * 0.166 (rounding threshold).
  - Maximum motion size = height * artworkScale (1.0 seconds default).
  - Autoresizing 0x12 on the new background view.
- Unsure: Exact meanings of 0.45754, -0.37646 and 0.166 (likely keyframe aspect and offset, inferred). The "state != 1" branch caps the height by the view bounds height.

## 0x100777ce4 FUN_100777ce4 (NowPlayingContentView initWithCoder body)
- Does: Same defaults as FUN_100060bc4 (mode raw 1, nil handlers, artwork view, containerView, squareMotionState), then a Swift fatal error at Music/NowPlayingContentView.swift line 33.
- Calls out: __s11MusicCoreUI7ArtworkV4ViewC13configurationAeC_tcfc, FUN_100067c0c, FUN_100060a2c, _$ss17_assertionFailure...
- Unsure: Whether this trap path is reached at runtime.

## 0x1007752e8 FUN_1007752e8 (accessibilityPlayerVideoLayer body)
- Does: Returns the AVPlayerLayer from videoContext's player view (playerViewController.view.layer), or nil.
- Calls out: objc_stub::playerViewController, objc_stub::view, objc_stub::layer, _swift_dynamicCastObjCClass (AVPlayerLayer).

## 0x10077de18 FUN_10077de18 (TimeLabel initWithFrame body)
- Does: Sets up the TimeLabel label: calls super initWithFrame:, sets a background color, sets the font, creates a UIUpdateLink with a block that drives the label, sets the link's preferred frame-rate range, and enables the link.
- Fields: w displayLink (UIUpdateLink), ___lazy_storage___dateFormatter (nil).
- Calls out: FUN_10077e374, objc_stub::setBackgroundColor:, objc_stub::setFont:, objc_stub::FUN_10101cae0 (UIColor), objc_stub::FUN_101021a20 (UIFont), objc_stub::FUN_10102f920 (UIUpdateLink), objc_stub::setPreferredFrameRateRange:, objc_stub::FUN_10102ab80, objc_stub::setEnabled:, CAFrameRateRange init, __Block_copy, FUN_10077e1e4 (block body), FUN_100780f40.
- Values:
  - Font size 17.0 pt, weight UIFontWeightRegular (0x4031000000000000 = 17.0).
  - CAFrameRateRange: minimum 80.0 Hz (0x42a00000), maximum 120.0 Hz (0x42f00000), preferred 120.0 Hz.
- Unsure: Background color identity not recovered (UIColor class constant only).

## 0x10006c420 FUN_10006c420 (trait value getter)
- Does: Reads a trait value from the view's traitCollection through the witness table and returns it.
- Calls out: objc_stub::traitCollection, FUN_100039dfc, FUN_100039e50, UITraitCollection subscript.

## 0x100039dfc FUN_100039dfc (witness table getter)
- Does: Lazily caches the UITraitCollection trait witness table.
- Calls out: _swift_getWitnessTable.

## 0x100039e50 FUN_100039e50 (witness table getter)
- Does: Lazily caches a second UITraitCollection witness table.
- Calls out: _swift_getWitnessTable.

## 0x1000466e0 _$s11MusicCoreUI7ArtworkV4ViewC12sizeThatFits...
- Does: Returns the fitting size of the artwork view for a proposed size. If a typed configuration exists it applies the artwork's aspect-fit rule twice; otherwise it calls fittingImageSize.
- Calls out: FUN_100046790, FUN_100041cb4 (fittingImageSize), _swift_beginAccess.

## 0x10004a2ac FUN_10004a2ac (cvw destroy helper)
- Does: Destroys a value-witness (copy) helper and returns its parameter.
- Calls out: _swift_cvw_destroy.

## 0x100049454 FUN_100049454 (optional helper)
- Does: Returns the stored value when the flag byte is -1 (present), otherwise returns 0.
- Values: none.

## 0x100049ea0 _$s11MusicCoreUI7ArtworkV4ViewC24shouldDisplayPlaceholderSbvg
- Does: True when imageView has no image and artworkCatalog is set, or when the typed configuration is nil.
- Calls out: objc_stub::image, objc_stub::artworkCatalog, _swift_beginAccess.

## 0x1000469ac FUN_1000469ac (shadow preset selector)
- Does: Builds the Shadow for the view from a 16-bit mode value (top 2 bits pick the preset). Each preset takes a color (black, or a style-dependent value), an opacity-like value, a radius-like value, and an offset-like value.
- Fields: r mode (16-bit).
- Calls out: UIColor.blackColor, _$s11MusicCoreUI6ShadowV5color6radius6offset6spread..., objc_stub::blackColor, objc_stub::userInterfaceStyle, _swift_once.
- Values (decoded):
  - Default preset (case 0, no flag): values from DAT_10111aa60 with dark-style switch (+8 offset when userInterfaceStyle == 2) and radius-like 15.0 and offset-like 15.0.
  - Preset with flag bit set in case 0x8000: opacity-like 0.18 (0x3fc70a3d70a3d70a), radius-like 15.0 and offset-like 15.0.
  - Case 1 (square motion) with flag bit 0 clear: opacity-like 0.45 (0x3fdccccccccccccd), radius-like 24.0, offset-like 12.0? (0x4038=24.0 and 0x4028=12.0 ordering per code), and 4.0 (0x4010) for the other branch.
  - Case 1 flag bit 1 set: opacity-like 0.12 (0x3fbeb851eb851eb8), radius-like 8.0 (0x4020), offset-like 4.0 (0x4010).
- Unsure: Exact field order of the Shadow init (color, radius, offset, spread) is inferred from the symbol name. The grouping of opacity/radius/offset per branch is partly inferred.

## 0x10004716c FUN_10004716c (artwork corner radius and curve)
- Does: Updates the artwork view's corner configuration: sets a fixed corner radius from the horizontal size class, applies it to the artwork view's typedConfiguration, the video view's cornerConfiguration, and the square-motion keyframe view, sets clipsToBounds on containerView when the mode flags match, and applies the radius and continuous corner curve to the layer when a morphing snapshot exists.
- Fields: r mode, containerView, squareMotionKeyframeView, morphingMotionSnapshot, nowPlayingShouldShowMotionBackground, videoContext.
- Calls out: __s5UIKit14UICornerRadiusV5fixedyACSdFZ, __s5UIKit21UICornerConfigurationV7corners6radiusAcA0B6RadiusV_tFZ, __s11MusicCoreUI7ArtworkV4withy..., __sSo6UIViewC5UIKitE19cornerConfigurationAC08UICornerD0Vvs, objc_stub::horizontalSizeClass, objc_stub::setClipsToBounds:, objc_stub::setCornerRadius:, objc_stub::setCornerCurve:, kCACornerCurveContinuous, FUN_10069c590.
- Values:
  - Mode top 2 bits == 0: radius 7.0 when horizontal size class == 2 (regular), otherwise 5.5 (compact).
  - Mode top 2 bits == 1: radius 10.0, except 0 when the flag combination matches and FUN_10069c590 returns false.
  - Other top 2 bits: radius 10.0 only when mode == 0x8000, otherwise 0.
  - Curve: kCACornerCurveContinuous.
- Unsure: FUN_10069c590 predicate not identified.

## 0x1000288a0 FUN_1000288a0 (witness table getter)
- Does: Lazily caches the MusicUtilities.Feature witness table.
- Calls out: _swift_getWitnessTable.

## 0x100012840 FUN_100012840 (string interpolation helper)
- Does: Appends a Swift String piece to a string buffer (used by the os_log message builder).
- Calls out: FUN_10000d9d0, FUN_10000e7cc, _swift_bridgeObjectRetain.

## 0x100046b70 _$sSo12UIEdgeInsetsV14MusicUtilitiesE5value...
- Does: No-op initializer stub.

## 0x10004a174 _$sSo6UIViewC14MusicUtilitiesE6shadowAbCE6ShadowVvs
- Does: Shadow setter. Calls FUN_10004a048 then FUN_10004a2f8 with the shadow value.
- Calls out: FUN_10004a048, FUN_10004a2f8.

## 0x100049fbc FUN_100049fbc (value copy helper)
- Does: Copies a value through _swift_cvw_initWithCopy and returns the destination.

## 0x100041cb4 _$s11MusicCoreUI7ArtworkV4ViewC16fittingImageSize2inSo6CGSizeVAI_tF
- Does: Returns the image size fitted to the requested size: it uses the image's size when present, or the catalog's original size, and keeps the aspect ratio if it matches within 0.1 units.
- Calls out: objc_stub::image, objc_stub::size, objc_stub::artworkCatalog, MPArtworkCatalog originalSize, CGSize aspectRatio, ApproximatelyEquatable.
- Values: aspect tolerance 0.1.

## 0x100060a2c FUN_100060a2c (class metadata accessor)
- Does: Calls FUN_1000057d4 with the NowPlayingContentView class descriptor. Metadata accessor only.

## 0x100062358 _$s11MusicCoreUI7ArtworkV4ViewC13configurationAeC_tcfc
- Does: Artwork.View initializer. Creates the imageView, sets it up, adds it as a subview, and runs decoration/placeholder setup.
- Fields: w imageDidChangeHandler, _laidBounds, imageView, placeholderKind (nil), typedConfiguration.
- Calls out: UIImageView.init, objc_stub::setContentMode:, objc_stub::setMinificationFilter:, objc_stub::setMagnificationFilter:, objc_stub::setClipsToBounds:, objc_stub::setAccessibilityIgnoresInvertColors:, objc_stub::setAccessibilityIdentifier:, objc_stub::addSubview:, objc_stub::layer, FUN_100048cac, FUN_100042ad8, FUN_100049620, FUN_10004509c.
- Values:
  - Outer view contentMode 4 (UIViewContentMode.center).
  - imageView contentMode 2 (UIViewContentMode.scaleAspectFill).
  - Layer minification and magnification filter kCAFilterTrilinear.
  - imageView clipsToBounds true and accessibilityIgnoresInvertColors true.

## 0x100043854 _$s11MusicCoreUI7ArtworkVMa
- Does: Metadata accessor (FUN_1000057d4). Metadata only.

## 0x100067c0c FUN_100067c0c (squareMotionState init)
- Does: Creates the initial state for the square-motion publisher: `_isExpanded` = true, `_isPlaying` = true, `_shrinkFactor` = 1.0.
- Fields: w _isExpanded (true), _isPlaying (true), _shrinkFactor (1.0).
- Calls out: FUN_100005760, Combine.Published.init(initialValue:).
- Values: _shrinkFactor = 1.0 (0x3ff0000000000000).

## 0x100061eb4 _$s11MusicCoreUI7ArtworkVACycfC (Artwork default init)
- Does: Initializes an Artwork struct with zeroed fields, a black decoration color (UIColor.blackColor), an empty UICornerConfiguration, and a flag set to 1.
- Calls out: UIColor::blackColor, objc_stub::blackColor, __s5UIKit21UICornerConfigurationVMa.
- Values: decoration color black, flag = 1.

## 0x100067e18 _$sSo6UIViewC14MusicUtilitiesE13forAutolayoutABXDvg
- Does: Sets translatesAutoresizingMaskIntoConstraints = NO and returns the view.
- Calls out: objc_stub::setTranslatesAutoresizingMaskIntoConstraints:.

## 0x10006221c _$s11MusicCoreUI7ArtworkV4ViewCMa
- Does: Metadata accessor for Artwork.View (FUN_1000057d4). Metadata only.

## 0x1006c0470 FUN_1006c0470 (class metadata accessor)
- Does: Calls FUN_1000057d4 with the struct descriptor. Metadata only.

## 0x1006a4858 FUN_1006a4858 (animatedBackgroundViewContainer getter)
- Does: Lazily creates the animated background container UIView (autolayout) and stores it.
- Calls out: _objc_allocWithZone, objc_stub::init, FUN_100067e18.

## 0x10069e5e4 FUN_10069e5e4 (background, style and animation update)
- Does: The main "apply background state" routine. It reads the Lyrics background renderer, pauses/unpauses it, sets overrideUserInterfaceStyle on the controller and on the animated background view, sets the background color, recomputes layoutType (same thresholds as FUN_1006b0bd8), and either animates the background alpha through a UIViewPropertyAnimator or sets it directly. It applies trait overrides (horizontal size class compact) to each child view controller, and starts an animation at the end when requested.
- Fields: w layoutType, animatedBackgroundView alpha, overrideUserInterfaceStyle, isPaused (lyrics background), morphingMotionArtworkContainer state shrinkFactor. r mode, controlsViewController, morphingMotionArtworkContainer, shouldShowMotionBackground, childViewControllers.
- Calls out: objc_stub::FUN_101029e40, FUN_101027e40, objc_stub::accessibilityContrast, objc_stub::setOverrideUserInterfaceStyle:, objc_stub::systemBackgroundColor, objc_stub::resolvedColorWithTraitCollection:, objc_stub::setAlpha:, objc_stub::startAnimation, objc_stub::childViewControllers, objc_stub::window, objc_stub::screen, objc_stub::FUN_101015200, objc_stub::FUN_10102f3c0, objc_stub::FUN_101016b00, objc_stub::FUN_10101e180 (UIViewPropertyAnimator), objc_stub::FUN_101029980, FUN_1006c7a4c, FUN_1006c7a2c, FUN_1006c7a1c (blocks), FUN_1006c55bc, Observation.withMutation, FUN_1006b5f64, FUN_1006b18c0, FUN_1006b2948, FUN_10069ca20, FUN_1006a984c, FUN_1002833fc, _$s5UIKit15UIMutableTraits..., __sSo6UIViewC5UIKitE11_background...
- Values:
  - Animator timing: duration 0.3 s with cubic-bezier control points (0.42, 0) and (0.58, 1.0). The constants 0x3fd3333333333333 (0.3), 0x3fdae147ae147ae1 (0.42), 0 and 0x3fe28f5c28f5c28f (0.58), 0x3ff0000000000000 (1.0) are passed in that order, which matches a cubic ease-in-out curve (inferred).
  - Alpha: 0.0 when the animated flag bit is set, else 1.0 (direct set path). Target alpha 1.0 when the bit is clear, else 0.0 in the animated path.
  - Morphing shrinkFactor target: 0.95 (0x3fee666666666666) when layoutType == 1 (inferred), else 0.73 (0x3fe75c28f5c28f5c).
  - overrideUserInterfaceStyle = 2 (dark) when accessibilityContrast != 1, else 0. Enum meanings inferred.
  - layoutType breakpoints as in FUN_1006b0bd8.
- Unsure: Several helpers (FUN_1002833fc, FUN_1006b5f64, FUN_1006c55bc) are not in this batch. The trait-override key and the UIMutableTraits setter selectors are not recovered.

## 0x100198444 FUN_100198444 (motion background gating)
- Does: Decides whether the motion (video) background should be shown. It needs the feature flag (id 13), a non-empty availableMotionData, the video-artwork check, not isAnimatingDismissal, the splaweArtworkView flag, and no reduce motion, no invert colors, and not high accessibility contrast. Returns the artwork state byte.
- Fields: r availableMotionData, isAnimatingDismissal, splaweArtworkView, state (+2 of NowPlayingArtworkView).
- Calls out: FUN_1000288a0, FUN_1005bdf38, _$s12FeatureFlags...isEnabled, _$s16MusicKitInternal27EditorialVideoArtworkFlavorV16motionDetailTall..., _UIAccessibilityIsInvertColorsEnabled, _UIAccessibilityIsReduceMotionEnabled, objc_stub::accessibilityContrast, objc_stub::traitCollection.
- Values: feature flag id 13. Returns 0 for reduce motion, invert colors, or accessibility contrast == 1.

## 0x100013068 _$sSo14NSUserDefaultsC14MusicUtilitiesEyypSgxcSYRzSy8RawValueRpzluig (NSUserDefaults helper)
- Does: Generic RawRepresentable getter for a NSUserDefaults key (calls the raw value and then the typed getter).
- Calls out: _swift_getAssociatedTypeWitness, _$sSY8rawValue..., _$sSo14NSUserDefaultsC14MusicUtilitiesEyypSgxcSyRzluig.

## 0x10069ca20 FUN_10069ca20 (animatedBackgroundView getter)
- Does: Lazily creates the animated background view (autolayout UIView) and stores it.
- Calls out: FUN_10043f8a8, _swift_getObjCClassFromMetadata, _objc_allocWithZone, objc_stub::init, FUN_100067e18.

## 0x100006028 _$s9MusicCore11BagProviderC6sharedACvau
- Does: Lazily returns the BagProvider.shared singleton (once guard).
- Calls out: _swift_once.

## 0x10004049c _$s9MusicCore11BagProviderC3bagSo8ICURLBagCSgvg
- Does: Returns the current ICURLBag via an UnfairLock-protected read.
- Calls out: MusicUtilities.UnfairLock.locked.

## 0x100b7bd20 _$sSo14NSUserDefaultsC9MusicCoreE10mobileiPodABSgvau
- Does: Lazily returns the mobileiPod defaults accessor (once guard).
- Calls out: _swift_once.

## 0x1006a1d30 FUN_1006a1d30 (motion keyframe observer setup)
- Does: Observes currentMotionData. When it is nil it clears the motion observers and observedMotionData. When it is set and changed, it subscribes to the motion data keyframe publisher (receive on main queue), stores the subscription in motionKeyframeObserver and observedMotionData, and calls FUN_1006a28bc when needed.
- Fields: r currentMotionData, controlsViewController. w motionKeyframeObserver, observedMotionData.
- Calls out: _swift_getKeyPath, _swift_beginAccess, _swift_endAccess, Combine.Published.projectedValue, Combine receive(on:) / sink, FUN_1006c5868 (sink closure), FUN_1006a28bc, FUN_100027454, FUN_10002d750, OS_dispatch_queue.main.
- Values: none.
- Unsure: Keyframe-data property name is inferred from `_keyframeData`.

## 0x1002a7cf0 FUN_1002a7cf0 (witness table getter)
- Does: Lazily caches the NSUserDefaults witness table.

## 0x1006c1378 FUN_1006c1378 (class metadata accessor)
- Does: Calls FUN_1000057d4 with the MorphingMotionArtworkState class descriptor. Metadata only.

## Summary

Classes covered: NowPlayingContentView (layout, video/artwork region, square motion, init), NowPlayingViewController (lifecycle, layout, trait changes, background/animation, motion gating, nested CustomMarginView and TimeLabel), NowPlayingArtworkView (layout, background/keyframe artwork, accessibility bindings), plus MusicCoreUI.Artwork.View and Artwork defaults (through FUN_ helpers).

Main flows seen:
- Open: viewWillAppear (FUN_1006aeec0) -> viewIsAppearing (FUN_1006af1c8, morphing layout guide constraints) -> viewDidAppear (FUN_1006af73c, Backdrop analyzer, Siri donation).
- Close: viewWillDisappear (FUN_1006b0138) animates alongside the transition coordinator; viewDidDisappear (FUN_1006b0974) turns the idle timer back on.
- Transition and size: viewWillTransitionToSize (FUN_1006b1e54) builds a 0.3 s cubic-bezier UIViewPropertyAnimator and sets isViewTransitioning.
- Layout: viewDidLayoutSubviews (FUN_1006b0bd8) classifies layoutType (0 to 3) by size thresholds 852/600/669/1000 and aspect ratios 1.25/2.0; NowPlayingContentView layout (FUN_1000452f8) aspect-fits the video layer and sets the shadow path; NowPlayingArtworkView layout (FUN_1006f4598) sizes the artwork box as min(height/0.45754, width*4/3).
- Background and style: FUN_10069e5e4 sets overrideUserInterfaceStyle, the background color, the lyrics renderer pause state, and the animated background alpha (0.3 s animator).
- Artwork and shadow: artwork corner radius 7.0/5.5/10.0 (FUN_10004716c); shadow presets (FUN_1000469ac) with radii 8/15/24 and opacities 0.12/0.18/0.45.
- Motion background gating: FUN_100198444 (feature flag 13, reduce motion, invert colors, accessibility contrast).
- TimeLabel: 17 pt regular font, UIUpdateLink with CAFrameRateRange 80/120/120 Hz (FUN_10077de18).

Top functions for reproducing the Now Playing look and motion:
1. 0x1000452f8 (NowPlayingContentView layout worker: video aspect-fit, artwork frame, shadow path, motion background)
2. 0x1006f4598 (NowPlayingArtworkView layout worker: artwork box sizing 4:3 cap and 0.45754 height rule, offset -0.37646, background view update)
3. 0x10069e5e4 (background, style and 0.3 s cubic-bezier animator, alpha, morphing shrink 0.73/0.95)
4. 0x1006b0bd8 (viewDidLayoutSubviews: layoutType classification with 852/600/669/1000 breakpoints)
5. 0x1006b1e54 (viewWillTransitionToSize: animator with coordinator)
6. 0x1006af73c (viewDidAppear: Backdrop analyzer, Siri donation, layout entry)
7. 0x1006b0138 (viewWillDisappear: animate alongside transition, remove playing item)
8. 0x10004716c (artwork corner radius 7.0/5.5/10.0 and continuous curve)
9. 0x1000469ac (shadow presets: radii 8/15/24, opacities 0.12/0.18/0.45)
10. 0x100060bc4 (NowPlayingContentView init: 0.15 s motionAnimationDuration, four edge constraints, artwork view setup)

Limits: Several helper bodies called from these functions (for example FUN_1006c7fcc, FUN_1006c8034, FUN_1007714c8, FUN_1006a28bc, FUN_1002833fc) are outside this batch, so their effects are described only from the call site.
