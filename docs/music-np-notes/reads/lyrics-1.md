# lyrics-1

## 0x100281d48 MusicNowPlayingLyricsViewController::nowPlaying
- Does: getter, returns nowPlaying (r).

## 0x100281d58 MusicNowPlayingLyricsViewController::setNowPlaying:
- Does: stores the new nowPlaying object, then calls FUN_100281dd0 to refresh lyrics state for it.
- Fields: nowPlaying (w).
- Calls out: FUN_100281dd0.
- Values: none.
- Unsure: none (rest is retain/release).

## 0x10028390c MusicNowPlayingLyricsViewController::containerSize
- Does: getter, returns the CGSize containerSize (r).

## 0x100283920 MusicNowPlayingLyricsViewController::setContainerSize:
- Does: stores width and height into containerSize (w), then calls FUN_100283978 to push the new size to the synced lyrics controller.
- Fields: containerSize (w).
- Calls out: FUN_100283978.
- Values: none.
- Unsure: none.

## 0x100283dcc MusicNowPlayingLyricsViewController::dealloc
- Does: unregisters from ICEnvironmentMonitor.sharedMonitor, then calls super dealloc.
- Fields: none.
- Calls out: objc_stub::sharedMonitor, objc_stub::unregisterObserver:, FUN_100296cc0 (class metadata), _objc_msgSendSuper2.
- Values: none.
- Unsure: none.

## 0x100283e48 MusicNowPlayingLyricsViewController::.cxx_destruct
- Does: releases the stored members (ivar teardown).
- Fields (released): delegate, lyricsCompositingFilter, state, currentLyricsTask, backgroundObserver, didActivateObserver, presentationObserver, dismissalObserver, optionsObserver, lyrics, activityIndicatorStartTask, vocalCommandsFilter, lyricsVisibilityStart.
- Calls out: FUN_1000b93a0, FUN_1000f5e60, FUN_100284034, FUN_100284044, _swift_release_x8.
- Values: none.
- Unsure: none.

## 0x1002884d8 MusicNowPlayingLyricsViewController::viewDidLoad
- Does: thunk; calls FUN_100284084, which does the real view setup.
- Calls out: FUN_100284084.

## 0x1002886ac MusicNowPlayingLyricsViewController::viewDidAppear:
- Does: thunk; calls FUN_100288520(animated).
- Calls out: FUN_100288520.

## 0x1002887cc MusicNowPlayingLyricsViewController::viewDidDisappear:
- Does: thunk; calls FUN_100288700(animated).
- Calls out: FUN_100288700.

## 0x100289180 MusicNowPlayingLyricsViewController::viewDidLayoutSubviews
- Does: thunk; calls FUN_100288820 (frame layout).
- Calls out: FUN_100288820.

## 0x1002892b4 MusicNowPlayingLyricsViewController::viewLayoutMarginsDidChange
- Does: thunk; calls FUN_1002891c8.
- Calls out: FUN_1002891c8.

## 0x10029d2ec MusicNowPlayingLyricsViewController::accessibilityVocalAttenuationToggleSlider
- Does: getter, returns vocalAttenuationToggleSlider (r).

## 0x10029d370 MusicNowPlayingLyricsViewController::contentScrollView
- Does: thunk; returns the scroll view for the current lyrics content via FUN_10029d2fc.
- Calls out: FUN_10029d2fc.

## 0x10029d698 MusicNowPlayingLyricsViewController::initWithNibName:bundle:
- Does: converts the nib name String to NSString (or nil) and calls FUN_10029d3b4 (the real init).
- Calls out: FUN_10029d3b4, _$sSS10FoundationE36_unconditionallyBridgeFromObjectiveC.
- Values: none.
- Unsure: none.

## 0x10029d9b0 MusicNowPlayingLyricsViewController::initWithCoder:
- Does: thunk; calls FUN_10029d6f8 (coder init).
- Calls out: FUN_10029d6f8.

## 0x10029e34c MusicNowPlayingLyricsViewController::environmentMonitorDidChangeNetworkReachability:
- Does: thunk; calls FUN_10029db60 (lyric fetch decision) with self.
- Calls out: FUN_10029db60.

## 0x10029e528 MusicNowPlayingLyricsViewController::animationControllerForPresentedController:presentingController:sourceController:
- Does: thunk; returns a new animation controller from FUN_10029f17c.
- Calls out: FUN_10029f17c.
- Unsure: which transition this serves (inferred: Now Playing sharing/stamp transition).

## 0x10032bea4 _TtC5Music26StaticLyricsViewController::initWithCoder:
- Does: thunk; calls FUN_10033489c.
- Calls out: FUN_10033489c.

## 0x10032f990 _TtC5Music26StaticLyricsViewController::viewDidLoad
- Does: thunk; calls FUN_10032becc (static lyrics setup).
- Calls out: FUN_10032becc.

## 0x10032f9d8 _TtC5Music26StaticLyricsViewController::viewDidAppear:
- Does: calls super viewDidAppear:, then sets isVisible = 1.
- Fields: isVisible (w).
- Calls out: FUN_1003314a4, _objc_msgSendSuper2.

## 0x10032fa4c _TtC5Music26StaticLyricsViewController::viewDidDisappear:
- Does: calls super viewDidDisappear:, then FUN_100330454 (reports the visible duration), then isVisible = 0.
- Fields: isVisible (w).
- Calls out: FUN_100330454, FUN_1003314a4, _objc_msgSendSuper2.

## 0x1003312e0 _TtC5Music26StaticLyricsViewController::initWithNibName:bundle:
- Does: unimplemented-initializer trap (fatal).
- Calls out: __swift_stdlib_reportUnimplementedInitializer.

## 0x10033134c _TtC5Music26StaticLyricsViewController::.cxx_destruct
- Does: releases stored members.
- Fields (released): playActivityFeature (bridge string), song (MusicKit.Song), lyricsVisibilityStart, backgroundObserver, foregroundObserver, presentationObserver, dismissalObserver, ___lazy_storage___actionMetricsReportingContext.
- Calls out: _swift_bridgeObjectRelease, _swift_release_x8, FUN_1000f5e60.

## 0x10043e920 MusicLyricsBackgroundView::initWithFrame:
- Does: thunk; calls FUN_10043e3b0 (init body).
- Calls out: FUN_10043e3b0.

## 0x10043e944 MusicLyricsBackgroundView::initWithCoder:
- Does: thunk; calls FUN_10043f9cc (coder path; fatal).
- Calls out: FUN_10043f9cc.

## 0x10043f168 MusicLyricsBackgroundView::didMoveToWindow
- Does: thunk; calls FUN_10043f054 (frame rate update).
- Calls out: FUN_10043f054.

## 0x10043f82c MusicLyricsBackgroundView::.cxx_destruct
- Does: releases playerPathSubscription and resetDurationTask.
- Calls out: _swift_release_x8, _swift_release.

## 0x10073a99c MusicNowPlayingLyricsTranslationButton::accessibilityTranslationEnabled
- Does: getter, returns the accessibilityTranslationEnabled Bool (r).

## 0x10073a9ac MusicNowPlayingLyricsTranslationButton::setAccessibilityTranslationEnabled:
- Does: setter for accessibilityTranslationEnabled (w).

## 0x10073a9bc MusicNowPlayingLyricsTranslationButton::accessibilityTransliterationEnabled
- Does: getter, returns the accessibilityTransliterationEnabled Bool (r).

## 0x10073a9cc MusicNowPlayingLyricsTranslationButton::setAccessibilityTransliterationEnabled:
- Does: setter for accessibilityTransliterationEnabled (w).

## 0x10073b030 MusicNowPlayingLyricsTranslationButton::init
- Does: thunk; calls FUN_10073a9dc (init body).
- Calls out: FUN_10073a9dc.

## 0x10073b054 MusicNowPlayingLyricsTranslationButton::initWithCoder:
- Does: thunk; calls FUN_10073b9b8 (coder path; fatal).
- Calls out: FUN_10073b9b8.

## 0x10073b07c MusicNowPlayingLyricsTranslationButton::layoutSubviews
- Does: calls super layoutSubviews, then sets the layer's cornerRadius of the container view to half of its height.
- Fields: ___lazy_storage___containerView (r).
- Calls out: FUN_10073a858 (lazy containerView getter), FUN_10073b5a8, _CGRectGetHeight, objc_stub::frame, objc_stub::layer, objc_stub::setCornerRadius:.
- Values: cornerRadius = height * 0.5 (pill / circle).
- Unsure: none.

## 0x10073b118 MusicNowPlayingLyricsTranslationButton::contextMenuInteraction:configurationForMenuAtLocation:
- Does: thunk; returns the UIContextMenuConfiguration from FUN_10073bb04.
- Calls out: FUN_10073bb04.

## 0x10073b174 MusicNowPlayingLyricsTranslationButton::contextMenuInteraction:willDisplayMenuForConfiguration:animator:
- Does: thunk; calls FUN_10073b19c (menu-opened handling).
- Calls out: FUN_10073b19c.

## 0x10073b188 MusicNowPlayingLyricsTranslationButton::contextMenuInteraction:willEndForConfiguration:animator:
- Does: thunk; calls FUN_10073b19c (menu-closed handling).
- Calls out: FUN_10073b19c.

## 0x10073b454 MusicNowPlayingLyricsTranslationButton::initWithFrame:
- Does: unimplemented-initializer trap (fatal).
- Calls out: __swift_stdlib_reportUnimplementedInitializer.

## 0x10073b4b8 MusicNowPlayingLyricsTranslationButton::.cxx_destruct
- Does: releases availableOptions and the four toggle/menu closures.
- Fields (released): availableOptions, translationToggleBlock, transliterationToggleBlock, menuOpenedBlock, menuClosedBlock.
- Calls out: FUN_10002d600, _swift_bridgeObjectRelease, _objc_release.

## 0x10092c018 _TtC5Music33StaticLyricsContentViewController::viewDidLoad
- Does: thunk; calls FUN_10092bdd0.
- Calls out: FUN_10092bdd0.

## 0x10092c18c _TtC5Music33StaticLyricsContentViewController::viewDidLayoutSubviews
- Does: thunk; calls FUN_10092c060.
- Calls out: FUN_10092c060.

## 0x10092c1d4 _TtC5Music33StaticLyricsContentViewController::viewLayoutMarginsDidChange
- Does: calls super, then FUN_10092ce40 (re-applies margins and the report-concern button layout).
- Calls out: FUN_10092ce40, FUN_10092d514, _objc_msgSendSuper2.

## 0x10092d1e8 _TtC5Music33StaticLyricsContentViewController::initWithNibName:bundle:
- Does: converts nib name, calls FUN_10092d02c (init body).
- Calls out: FUN_10092d02c.

## 0x10092d3d8 _TtC5Music33StaticLyricsContentViewController::initWithCoder:
- Does: thunk; calls FUN_10092d248.
- Calls out: FUN_10092d248.

## 0x10092d438 _TtC5Music33StaticLyricsContentViewController::.cxx_destruct
- Does: releases lyricsText, lyrics, translation, songIdentifier.
- Calls out: _swift_bridgeObjectRelease, _swift_release_x8, FUN_1000f5e60.

## 0x100bf4f8c ModelObjectBackedStoreItemMetadata.hasTimeSyncedLyrics (getter)
- Does: returns a Bool by running a block through objc_stub::FUN_101022cc0 on MPModelObject (captured Bool local_41, default 0).
- Calls out: __Block_copy, __Block_release, _swift_allocObject, _swift_isEscapingClosureAtFileLocation, objc_stub::FUN_101022cc0.
- Values: default false.
- Unsure: what the block evaluates; the closure body FUN_100bf5198 is outside this batch.

## 0x100c090d8 MPCPlayerResponseTracklist.playingItemSupportsTimeSyncedLyrics (getter)
- Does: returns Bool. False when there is no playing item, when the duration is nil, or when the item's section model is an MPModelRadioStation with type 4 or subtype 1; otherwise true.
- Calls out: objc_stub::playingItem, objc_stub::duration, objc_stub::FUN_101023240, objc_stub::FUN_1010208e0, objc_stub::sectionAtIndex:, objc_stub::metadataObject, objc_stub::innermostModelObject, objc_stub::type, objc_stub::subtype, _swift_dynamicCastObjCClass (to MPModelRadioStation).
- Values: radio type == 4 means false; subtype == 1 means false.
- Unsure: the exact meaning of the duration check (inferred: nil duration means no time sync).

## 0x100ccf930 DeviceCapabilities.supportsHighFrameRateLyricsBackground (unsafeMutableAddressor)
- Does: lazy global address; runs _swift_once on first use.
- Calls out: _swift_once, FUN_100ccf824.

## 0x100ccf980 DeviceCapabilities.supportsHighFrameRateLyricsBackground (getter)
- Does: getter; runs the once-initializer via FUN_100086fc4 and returns the Bool.
- Calls out: FUN_100086fc4.

## 0x100e68518 SyncedLyricsLineLayer.Glyph.GlyphLayer::initWithCoder:
- Does: sets currentAnimators to the empty array, then fatal error (Glyph.swift line 19).
- Calls out: _$ss17_assertionFailure.

## 0x100e69540 SyncedLyricsLineLayer.Glyph.GlyphLayer::.cxx_destruct
- Does: releases currentAnimators.

## 0x100e6c604 SyncedLyricsLineLayer.Line.LineLayer::initWithLayer:
- Does: thunk; bridges the Any-object to Swift and calls FUN_100e6c408.
- Calls out: FUN_100e6c408, _swift_unknownObjectRetain/Release.

## 0x100e6c654 SyncedLyricsLineLayer.Line.LineLayer::initWithCoder:
- Does: clears backgroundColorLayer and gradientLayer, then fatal error (Line.swift line 18).
- Calls out: _$ss17_assertionFailure.

## 0x100e6c7d8 SyncedLyricsLineLayer.Line.LineLayer::layoutSublayers
- Does: thunk; calls FUN_100e6c6c8.
- Calls out: FUN_100e6c6c8.

## 0x100e6c820 SyncedLyricsLineLayer.Line.LineLayer::init
- Does: unimplemented-initializer trap.

## 0x100e6c8a0 SyncedLyricsLineLayer.Line.LineLayer::.cxx_destruct
- Does: destroys specs via FUN_100e6cbb8 and releases a field.
- Calls out: FUN_100e6cbb8, _objc_release_x8.

## 0x100e6f78c SBS_TextContentLayer.TextLayer::initWithLayer:
- Does: thunk; bridges the Any-object and calls FUN_100e6f180.
- Calls out: FUN_100e6f180.

## 0x100e6f7dc SBS_TextContentLayer.TextLayer::initWithCoder:
- Does: thunk; calls FUN_100e88670 (coder path, fatal).
- Calls out: FUN_100e88670.

## 0x100e6fc04 SBS_TextContentLayer.TextLayer::layoutSublayers
- Does: thunk; calls FUN_100e6fae0.
- Calls out: FUN_100e6fae0.

## 0x100e83838 SBS_TextContentLayer.TextLayer::init
- Does: unimplemented-initializer trap.

## 0x100e83a5c SBS_TextContentLayer.TextLayer::.cxx_destruct
- Does: releases text, words, transliterated/translated text and words, language, translationLanguage, transliterationLanguage, specs, currentAnimators, capabilities, adjustedText, pendingTranslationUpdate, textKitManager, textContainer, textLayoutDiffMetadata, lineBreakAdjustmentCountMap.
- Calls out: FUN_1000f5e60, FUN_100e6cbb8, FUN_100e83f90, FUN_100e83fa0, _swift_bridgeObjectRelease, _swift_release_x8.

## 0x100e8a49c SyllableContainerLayer::initWithLayer:
- Does: thunk; bridges the Any-object and calls FUN_100e8a320.
- Calls out: FUN_100e8a320.

## 0x100e8a4ec SyllableContainerLayer::initWithCoder:
- Does: fatal error (Syllable.swift line 22, 0x87).
- Calls out: _$ss17_assertionFailure.

## 0x100e8a548 SyllableContainerLayer::init
- Does: unimplemented-initializer trap.

## 0x100e8a5a0 SyllableContainerLayer::.cxx_destruct
- Does: empty (no owned storage).

## 0x100e8a968 SyllableLayer::initWithCoder:
- Does: fatal error (Syllable.swift line 22, 0xba).

## 0x100e8b1cc TextContainerLayer::init
- Does: calls super init with the dynamic Swift type.
- Calls out: _objc_msgSendSuper2, _swift_getObjectType.

## 0x100e8b20c TextContainerLayer::initWithLayer:
- Does: bridges the Any-object and calls super initWithLayer:.
- Calls out: FUN_10000ab18, _$ss27_bridgeAnythingToObjectiveC, _objc_msgSendSuper2.

## 0x100e8b2ac TextContainerLayer::initWithCoder:
- Does: calls super initWithCoder:.
- Calls out: _objc_msgSendSuper2.

## 0x100e8df34 WordLayer::init
- Does: calls super init with the dynamic Swift type.
- Calls out: _objc_msgSendSuper2.

## 0x100e8df74 WordLayer::initWithLayer:
- Does: bridges the Any-object and calls super initWithLayer:.
- Calls out: FUN_10000ab18, _objc_msgSendSuper2.

## 0x100e8e014 WordLayer::initWithCoder:
- Does: calls super initWithCoder:.
- Calls out: _objc_msgSendSuper2.

## 0x100e9dab0 SyncedLyricsLineLayer::initWithLayer:
- Does: thunk; bridges the Any-object and calls FUN_100e9d5c4.
- Calls out: FUN_100e9d5c4.

## 0x100e9db00 SyncedLyricsLineLayer::initWithCoder:
- Does: thunk; calls FUN_100ea48bc.
- Calls out: FUN_100ea48bc.

## 0x100e9dc48 SyncedLyricsLineLayer::layoutSublayers
- Does: thunk; calls FUN_100e9db28.
- Calls out: FUN_100e9db28.

## 0x100ea3b68 SyncedLyricsLineLayer::init
- Does: unimplemented-initializer trap.

## 0x100ea3c84 SyncedLyricsLineLayer::.cxx_destruct
- Does: destroys specs, releases line, transliteratedLine, translatedLine.
- Calls out: FUN_100e6cbb8, FUN_100008748, FUN_1000f5e60, _objc_release_x8.

## 0x100ea3f90 SyncedLyricsLineAccessibilityElement::init
- Does: unimplemented-initializer trap.

## 0x100ea4010 SyncedLyricsLineAccessibilityElement::.cxx_destruct
- Does: releases label, weak containerLayer, frameProvider.
- Calls out: _swift_bridgeObjectRelease, _swift_unknownObjectWeakDestroy, _swift_release.

## 0x100ee1fd4 SyncedLyricsLineView::isHighlighted
- Does: calls super isHighlighted via FUN_100ee29d4 (metatype accessor).
- Calls out: FUN_100ee29d4, _objc_msgSendSuper2.

## 0x100ee2014 SyncedLyricsLineView::setHighlighted:
- Does: calls super setHighlighted:, copies the lineLayer's highlight state into the view's isHighlighted (w), and runs the highlight animation FUN_100e9cdac with the previous value.
- Fields: isHighlighted (r/w), lineLayer (r).
- Calls out: FUN_100e9cdac, FUN_100ee29d4, objc_stub::isHighlighted, _objc_msgSendSuper2.
- Values: none directly (see FUN_100e9cdac).
- Unsure: none.

## 0x100ee20b0 SyncedLyricsLineView::initWithCoder:
- Does: clears layoutAnimator, then fatal error (SyncedLyricsLineView_UIKit.swift line 40).
- Calls out: _$ss17_assertionFailure.

## 0x100ee24e0 SyncedLyricsLineView::layoutSubviews
- Does: thunk; calls FUN_100ee23e8.
- Calls out: FUN_100ee23e8.

## 0x100ee261c SyncedLyricsLineView::sizeThatFits:
- Does: returns CGSize with width kept and height from FUN_100ee2528.
- Calls out: FUN_100ee2528.

## 0x100ee2924 SyncedLyricsLineView::initWithFrame:
- Does: unimplemented-initializer trap.

## 0x100ee2988 SyncedLyricsLineView::.cxx_destruct
- Does: releases layoutAnimator.

## 0x100ee369c SyncedLyricsTimestampLabel::initWithFrame:
- Does: calls FUN_100ee2f6c (init body).
- Calls out: FUN_100ee2f6c.

## 0x100ee37dc SyncedLyricsTimestampLabel::layoutSubviews
- Does: thunk; calls FUN_100ee36c0.
- Calls out: FUN_100ee36c0.

## 0x100ee3824 SyncedLyricsTimestampLabel::initWithCoder:
- Does: calls FUN_100ee3bc0 (coder init).
- Calls out: FUN_100ee3bc0.

## 0x100ee3b20 SyncedLyricsTimestampLabel::.cxx_destruct
- Does: destroys the line field via FUN_100eccec4.
- Calls out: FUN_100eccec4, _objc_release_x8.

## 0x100ee47a4 SyncedLyricsViewController.ScrollView::canBecomeFocused
- Does: returns true.

## 0x100ee47ac SyncedLyricsViewController.ScrollView::touchesShouldBegin:withEvent:inContentView:
- Does: returns false when ignoreTaps is set; otherwise bridges the touch set and calls super touchesShouldBegin:withEvent:inContentView: (super class from FUN_100eeb7d0).
- Fields: ignoreTaps (r).
- Calls out: FUN_100005e48, FUN_100eeb7d0, FUN_100ef4b38, _$sSh10FoundationE19_bridgeToObjectiveC, _objc_msgSendSuper2.
- Values: none.
- Unsure: none.

## 0x100ee48bc SyncedLyricsViewController.ScrollView::initWithFrame:
- Does: clears ignoreTaps, calls super initWithFrame:.
- Fields: ignoreTaps (w).
- Calls out: FUN_100eeb7d0, _objc_msgSendSuper2.

## 0x100ee493c SyncedLyricsViewController.ScrollView::initWithCoder:
- Does: clears ignoreTaps, calls super initWithCoder:.
- Fields: ignoreTaps (w).
- Calls out: FUN_100eeb7d0, _objc_msgSendSuper2.

## 0x100ee8078 SyncedLyricsViewController::viewDidLoad
- Does: thunk; calls the Swift viewDidLoad body (mangled __s7LyricsX06SyncedLyricsViewController...viewDidLoadyyF, not in this batch).
- Calls out: __s7LyricsX06SyncedA14ViewControllerC11viewDidLoadyyF.

## 0x100ee8254 SyncedLyricsViewController::tapHandler:
- Does: calls FUN_100ee80c0 (Swift tap handler, body not in this batch).
- Calls out: FUN_100ee80c0.

## 0x100ee8514 SyncedLyricsViewController::menuHandler:
- Does: calls FUN_100ef3378 (menu handler, body not in this batch).
- Calls out: FUN_100ef3378.

## 0x100ee8d04 SyncedLyricsViewController::viewDidAppear:
- Does: thunk; calls the Swift viewDidAppear body (mangled __s7LyricsX...viewDidAppearyySbF).

## 0x100ee8d58 SyncedLyricsViewController::displayLinkFired
- Does: calls FUN_100ee6c10 then FUN_100ecff70 (per-frame update), then releases one retained value.
- Calls out: FUN_100ee6c10, FUN_100ecff70, _swift_release_x20.
- Values: none in this function (per-frame driver for the synced line state).
- Unsure: the body of FUN_100ecff70 is outside this batch.

## 0x100ee8fd0 SyncedLyricsViewController::viewDidDisappear:
- Does: thunk; calls the Swift viewDidDisappear body.

## 0x100ee92c0 SyncedLyricsViewController::viewDidLayoutSubviews
- Does: thunk; calls the Swift viewDidLayoutSubviews body.

## 0x100ee9428 SyncedLyricsViewController::viewLayoutMarginsDidChange
- Does: thunk; calls the Swift viewLayoutMarginsDidChange body.

## 0x100eeac50 SyncedLyricsViewController::shareGestureHandler:
- Does: if state == 1 and view is a SyncedLyricsLineView-class view, calls FUN_100eeace8 (share action).
- Fields: state (r).
- Calls out: objc_stub::state, objc_stub::view, FUN_100ee29d4, FUN_100eeace8, _swift_dynamicCastClass.
- Values: state compared to 1.
- Unsure: meaning of state == 1 (inferred: lyrics visible and ready).

## 0x100eeda98 SyncedLyricsViewController::didUpdateFocusInContext:withAnimationCoordinator:
- Does: thunk; calls the Swift focus-update body.

## 0x100eede68 SyncedLyricsViewController::initWithNibName:bundle:
- Does: converts nib name and calls the Swift init body.

## 0x100eee1f0 SyncedLyricsViewController::initWithCoder:
- Does: thunk; calls the Swift coder init body.

## 0x100eee270 SyncedLyricsViewController::.cxx_destruct
- Does: releases the controller's stored members.
- Fields (released): _specs, delegate, lyrics, timingProvider, shareHandler, currentTranslation, currentTransliteration, ___lazy_storage___manager, currentAnimators, lineUpdateAnimationData.
- Calls out: FUN_100e6cbb8, FUN_100008748 (delegate), FUN_1000f5e60, FUN_10002d600, FUN_10000fdc8, _swift_release_x8.

## 0x100ef0450 SyncedLyricsViewController::gestureRecognizer:shouldRecognizeSimultaneouslyWithGestureRecognizer:
- Does: thunk; returns the Swift result as a Bool.

## 0x100ef04bc SyncedLyricsViewController::gestureRecognizer:shouldReceiveTouch:
- Does: returns the Bool from FUN_100ef3798.
- Calls out: FUN_100ef3798.

## 0x100ef05dc SyncedLyricsViewController::gestureRecognizerShouldBegin:
- Does: thunk; returns the Swift Bool result.

## 0x100ef0644 SyncedLyricsViewController::scrollViewDidScroll:
- Does: returns early if timestampLabel is nil; otherwise calls FUN_100eeca10 (timestamp update while scrolling).
- Fields: timestampLabel (r).
- Calls out: FUN_100eeca10.
- Unsure: body of FUN_100eeca10 is outside this batch.

## 0x100ef06bc SyncedLyricsViewController::scrollViewWillBeginDragging:
- Does: calls FUN_100ef3900 (drag-start handling).
- Calls out: FUN_100ef3900.

## 0x100ef0720 SyncedLyricsViewController::scrollViewDidEndDragging:willDecelerate:
- Does: calls FUN_100ef3c20 (drag-end handling).
- Calls out: FUN_100ef3c20.

## 0x100ef0788 SyncedLyricsViewController::scrollViewWillEndDragging:withVelocity:targetContentOffset:
- Does: calls FUN_100ef3d58 with the velocity and target offset (snap-to-line logic inferred).
- Calls out: FUN_100ef3d58.
- Unsure: the snapping logic (inferred from the signature).

## 0x100f83a54 _$s11MusicJSCore21JSNowPlayingViewModelC10LyricsModeO8rawValueAESgSS_tcfC (LyricsMode init?(rawValue:))
- Does: maps a string to the LyricsMode case, or returns nil.
- Values: "none" -> 2; "loading" -> 3; "static" -> 4; "timeSynced" -> 0; the 18-character string at 0x800000010109ec10 -> 1; no match -> 5 (nil).
- Calls out: __ss27_stringCompareWithSmolCheck.
- Unsure: the 18-character string value (not readable in this batch).

## 0x100f83a58 _$s11MusicJSCore21JSNowPlayingViewModelC10LyricsModeO8rawValueSSvg (LyricsMode.rawValue getter)
- Does: returns the string for a case: 1 -> 18-character string; 2 -> "none"; 3 -> "loading"; 4 -> "static"; default -> "timeSynced".

## 0x100f84160 _$s11MusicJSCore21JSNowPlayingViewModelC10lyricsModeAC06LyricsH0OSgvs (lyricsMode setter)
- Does: calls FUN_100f841e8 with the field offset and FUN_100f842e4 (setter with change notification, inferred).
- Calls out: FUN_100f841e8, FUN_100f842e4.

## 0x100f8474c _$s11MusicJSCore21JSNowPlayingViewModelC10lyricsModeAC06LyricsH0OSgvg (lyricsMode getter)
- Does: reads lyricsMode under a Swift access (_swift_beginAccess).
- Fields: lyricsMode (r).

## 0x100f84794 _$s11MusicJSCore21JSNowPlayingViewModelC10lyricsModeAC06LyricsH0OSgvM (lyricsMode modify coroutine)
- Does: coroutine accessor for in-place modify of lyricsMode; allocates a coroutine frame and returns FUN_100f84818 as the continuation.
- Fields: lyricsMode (r/w).
- Calls out: _swift_coroFrameAlloc, _swift_beginAccess.

## 0x100f85ea8 _$s11MusicJSCore21JSNowPlayingViewModelC10LyricsModeOMa (LyricsMode metadata accessor)
- Does: returns the type metadata pointer for LyricsMode.

## 0x10100e17c _$s8MusicKit4SongV0aB8InternalE19hasTimeSyncedLyricsSbvg (Song.hasTimeSyncedLyrics getter)
- Does: indirect jump thunk to a function pointer; the target is not resolved in this batch.
- Unsure: target unknown.

## 0x100281dd0 FUN_100281dd0 (setNowPlaying body)
- Does: refreshes all lyric state for the current nowPlaying. If there is no nowPlaying or no playing item, it clears song and calls FUN_10028a69c, then returns. Otherwise it reads the vocal-command preparation option (a Task is spawned for it when enabled), updates song from the model's innermost MPModelSong, reads modelPlayEvent from the tracklist, checks whether the playing item supports time-synced lyrics, and then chooses between static and synced lyrics. Where the synced path applies it compares old and new lyrics/translation/transliteration (derived struct equality) and pushes them into the synced view controller (vtable slots +0x2b0 and +0x2b8). It also checks OptionsManager.shared (vtable +0xf8) and calls FUN_10029577c(5). Finally it calls setNeedsLayout and layoutIfNeeded on the view.
- Fields: nowPlaying (r), song (w), modelPlayEvent (w), syncedLyricsViewController (r), lyrics (r), view.
- Calls out: objc_stub::tracklist, objc_stub::playingItem, objc_stub::metadataObject, objc_stub::innermostModelObject, objc_stub::FUN_101030220, objc_stub::FUN_10101f7c0, objc_stub::setNeedsLayout, objc_stub::layoutIfNeeded, _swift_task_create, _$s7LyricsX0A14OptionsManagerC6shared, FUN_1002971f8, FUN_10029bde8, FUN_10028a69c, FUN_100290db8, FUN_10029577c, FUN_100112ac4, FUN_1000f5e60.
- Values: task priority flags 0x1c00 (inferred: TaskPriority encoding); OptionsManager option key 2 (value passed as 2), and 1 on the other path; FUN_10029577c(5) (5 is likely a state code, inferred).
- Unsure: what the vocal-command Task does (inferred: prepares vocal-attenuation commands); meaning of OptionsManager keys 1 and 2; the exact state code 5.

## 0x100283978 FUN_100283978 (containerSize propagation)
- Does: reads the current trait collection value. If it is < 3 it passes containerSize.height to the synced view (vtable +0x178) with 0; otherwise it passes 0. Then it calls FUN_100289448 to refresh layout.
- Fields: containerSize (r), syncedLyricsViewController (r).
- Calls out: objc_stub::traitCollection, FUN_100039dfc, FUN_100039e50, _$sSo17UITraitCollectionC5UIKitEy5ValueQzxmcAC0A10DefinitionRzSYAERQluig, FUN_100289448.
- Values: trait threshold < 3.
- Unsure: which trait (inferred: size class or idiom); the meaning of the 0 argument.

## 0x100296cc0 FUN_100296cc0 (singleton class metadata)
- Does: fetches the MusicNowPlayingLyricsViewController class metadata once (guarded by DAT_10142d600).
- Calls out: _swift_getSingletonMetadata.

## 0x100284044 FUN_100284044 (release optional task/pair)
- Does: if the first value is non-nil, releases it (swift release) and returns 0.
- Calls out: _swift_release.

## 0x100284034 FUN_100284034 (release error state)
- Does: if the flag byte is 0, calls _swift_errorRelease.
- Calls out: _swift_errorRelease.

## 0x100284084 FUN_100284084 (viewDidLoad body)
- Does: builds the whole Now Playing lyrics UI. Calls super viewDidLoad. Registers optionsObserver with OptionsManager.shared. Configures the view layer: setAllowsGroupBlending: NO, clipping and margin flags. Creates vocalAttenuationToggleSlider (FUN_100296d0c) and an activityIndicator (UIActivityIndicatorView). Creates container (UIView with frame of bounds), sets its compositingFilter from lyricsCompositingFilter. Creates SyncedLyricsViewController, sets its alpha to 0, and adds it to container. Creates staticLyricsTextView (accessibility id lyricsStaticView, alpha 0) and adds it. Creates the translation button (MusicNowPlayingLyricsTranslationButton), wires four closures (translationToggleBlock FUN_1002a0928, transliterationToggleBlock FUN_1002a0930, menuOpenedBlock FUN_1002a0938, menuClosedBlock FUN_1002a0940), and sets it hidden. Adds tapToRadarButton when DeviceCapabilities.isInternalInstall. Builds gradientMaskLayer (CAGradientLayer) and installs it as the mask of the container. Registers trait-change handlers, and registers four NotificationObserver instances (background FUN_1002a0948, didActivate FUN_1002a0950, presentation FUN_1002a0958, dismissal FUN_1002a0960). Registers self with ICEnvironmentMonitor.sharedMonitor.
- Fields: optionsObserver (w), vocalAttenuationToggleSlider (w), activityIndicator (w), container (w), syncedLyricsViewController (w), ___lazy_storage___staticLyricsTextView (w), translationButton (w), tapToRadarButton (w), gradientMaskLayer (w), backgroundObserver (w), didActivateObserver (w), presentationObserver (w), dismissalObserver (w), lyricsCompositingFilter (r), nowPlaying (r), state (r), isInternalInstall (device check).
- Calls out: objc_stub::setAllowsGroupBlending:, objc_stub::setViewRespectsSystemMinimumLayoutMargins:, objc_stub::setInsetsLayoutMarginsFromSafeArea:, objc_stub::setCompositingFilter:, objc_stub::setMaximumContentSizeCategory:, objc_stub::setAlpha:, objc_stub::setHidden:, objc_stub::addSubview:, objc_stub::addChildViewController:, objc_stub::didMoveToParentViewController:, objc_stub::registerObserver:, objc_stub::sharedMonitor, objc_stub::clearColor, objc_stub::whiteColor, objc_stub::setColors:, objc_stub::setFrame:, objc_stub::FUN_101029220 (layer mask, inferred), FUN_100296d0c, FUN_1002998b8, FUN_10029bde8, FUN_100289448, FUN_1002892fc, FUN_10073b5a8, FUN_10073a858 (translation button lazy init, via _objc_allocWithZone), _$s14MusicUtilities20NotificationObserverC4name6object20dispatchOnMainThread, _swift_allocObject, _swift_unknownObjectWeakInit, _swift_task_create (none here).
- Values: gradientMaskLayer colors = [UIColor.clearColor.cgColor, UIColor.whiteColor.cgColor, UIColor.whiteColor.cgColor, UIColor.clearColor.cgColor] (a clear-white-white-clear fade); the gradient bounds equal the container bounds; setMaximumContentSizeCategory: UIContentSizeCategory.large (the constant at PTR__UIContentSizeCategoryLarge); container setAllowsGroupBlending: NO (argument 0); setViewRespectsSystemMinimumLayoutMargins: NO; setInsetsLayoutMarginsFromSafeArea: NO; alpha 0 for synced view and static text view; translationButton hidden.
- Unsure: what FUN_101026ea0(0, DAT_1014d2da8), FUN_1010286c0(indicator, 1), FUN_10102a5c0(view, 1) set (style/flags, not resolved); whether the gradient is applied as a mask (inferred from the name gradientMaskLayer).

## 0x100288520 FUN_100288520 (viewDidAppear body)
- Does: calls super viewDidAppear:, records lyricsVisibilityStart as Date() (animated Optional, stored under access), sets didAppearOnce = 1, and if translationButton is not hidden calls OptionsManager.shared (vtable +0xe8) with 5.
- Fields: lyricsVisibilityStart (w), didAppearOnce (w), translationButton (r).
- Calls out: _$s10Foundation4DateVACycfC, _swift_beginAccess, _swift_endAccess, FUN_100194c70, objc_stub::isHidden, _$s7LyricsX0A14OptionsManagerC6shared.
- Values: argument 5 to the options call.
- Unsure: what option value 5 means.

## 0x100288700 FUN_100288700 (viewDidDisappear body)
- Does: calls super viewDidDisappear:, runs FUN_10029bf00 and FUN_10029c16c(song), cancels currentLyricsTask (Task.cancel), clears the task and releases the old pair.
- Fields: song (r), currentLyricsTask (w).
- Calls out: FUN_10029bf00, FUN_10029c16c, _$sScT6cancelyyF, FUN_100284044, _objc_msgSendSuper2.
- Values: none.

## 0x100288820 FUN_100288820 (viewDidLayoutSubviews body)
- Does: lays out subviews. Calls super. If container exists, sets its frame to the view bounds. Sets the static text view and synced controller view frames to the view bounds. Sets the activityIndicator size from sizeThatFits and centers it in the view (centeringAlong axes = 3, both). Sets vocalAttenuationToggleSlider frame using its intrinsic content size and layout margins. When the layout byte is not 1, the slider and translation button are placed in a row (using the margins and spacing constants); when it is 1, they are stacked. The translation button and tapToRadarButton are placed last.
- Fields: container (r), syncedLyricsViewController (r), ___lazy_storage___staticLyricsTextView (r), activityIndicator (r), vocalAttenuationToggleSlider (r), translationButton (r), tapToRadarButton (r), layout (r), nowPlaying (r), state (r).
- Calls out: objc_stub::bounds, objc_stub::setFrame:, objc_stub::sizeThatFits:, objc_stub::intrinsicContentSize, objc_stub::layoutMargins, objc_stub::frame, objc_stub::isHidden, objc_stub::tracklist, objc_stub::playingItem, objc_stub::FUN_101030220, __sSo21MPCPlayerResponseItemC5MusicE14hasStoreLyricsSbvg, _CGRectGetWidth, _CGRectGetHeight, _CGRectGetMaxY, _CGRectGetMinX, _CGRectGetMinY, __sSo6CGRectV11MediaCoreUIE14centeringAlong, FUN_10028a398, FUN_1002892fc, _swift_once.
- Values: spacing/size constants read from globals DAT_1014d2700, DAT_1014d2708, DAT_1014d2710, DAT_1014d2718 (values not resolved in this batch; initialised by FUN_100281cb8, FUN_100281cdc, FUN_100281d24, FUN_100281d00); the layout branch is keyed on layout == 1; centeringAlong axis value 3.
- Unsure: numeric spacing values; the exact stacking order; hasStoreLyrics check (inferred: shows the tap-to-radar / store lyrics control only when the item has store lyrics).

## 0x1002891c8 FUN_1002891c8 (viewLayoutMarginsDidChange body)
- Does: calls super; re-applies layout margins to the static text view and the synced controller's view (FUN_10102eda0, FUN_10102c080 with the margins).
- Calls out: FUN_1002892fc, FUN_100296cc0, objc_stub::layoutMargins, objc_stub::FUN_10102eda0, objc_stub::FUN_10102c080, _objc_msgSendSuper2.
- Values: none.

## 0x10029d2fc FUN_10029d2fc (contentScrollView body)
- Does: returns nil if state+8 != 1. Otherwise returns the static text view (FUN_1002892fc) when lyrics is nil, else the synced controller's scroll view (FUN_101019f20).
- Fields: state (r), lyrics (r), syncedLyricsViewController (r).
- Calls out: FUN_1002892fc, objc_stub::FUN_101019f20.
- Unsure: which view FUN_101019f20 returns (inferred: its scroll view).

## 0x10029d3b4 FUN_10029d3b4 (initWithNibName:bundle: body)
- Does: initializes all stored fields to zero or nil (nowPlaying, delegate weak, layout = 0, lyricsCompositingFilter, state, containerSize, artworkFrame, container, syncedLyricsViewController, staticLyricsTextView, activityIndicator, gradientMaskLayer, translationButton, areControlsHidden, currentLyricsTask, song, modelPlayEvent, didAppearOnce, backgroundObserver, isBackgrounded, didActivateObserver, presentationObserver, dismissalObserver, optionsObserver, lyrics, activityIndicatorStartTask, sharingTransitionView, vocalAttenuationToggleSlider). Creates vocalCommandsFilter = SequentialVocalCommandsFilter(playbackController: DAT_1014d28b0), tapToRadarButton = nil, reportingController = MPCLyricsReportingController(), visibleDuration = 0, lyricsVisibilityStart = nil. Then calls super initWithNibName:bundle:.
- Calls out: __s9MusicCore29SequentialVocalCommandsFilterC18playbackController, _objc_allocWithZone, objc_stub::init, _$s10Foundation4DateVMa, _objc_msgSendSuper2, _swift_once, _swift_unknownObjectWeakInit, _$sSS10FoundationE19_bridgeToObjectiveC.
- Values: none.
- Unsure: none.

## 0x10029d6f8 FUN_10029d6f8 (initWithCoder: body)
- Does: same field initialisation as FUN_10029d3b4, then calls super initWithCoder: (no nib name).
- Calls out: as FUN_10029d3b4, _objc_msgSendSuper2.

## 0x10029db60 FUN_10029db60 (environmentMonitor reachability; lyric fetch)
- Does: if song is set, checks objc_stub::FUN_1010203a0 on the monitor/controller and that state+8 is 0 and currentLyricsTask is nil. If so it converts the song to a MusicKit Song (LegacyModelObjectConvertible), checks whether the ShowLyrics library action is supported (MusicKit.Library.shared, supportedStatus(for:), isSupported), and if it is, spawns a Task (_swift_task_create) that fetches lyrics; the task is stored in currentLyricsTask with song as the key, and the old pair is released.
- Fields: song (r), state (r), currentLyricsTask (r/w).
- Calls out: objc_stub::FUN_1010203a0, _$s8MusicKit0A7LibraryC...ShowLyricsAction..., _$s8MusicKit0A7LibraryC6shared, _swift_task_create, FUN_100284044.
- Values: none literal.
- Unsure: the exact gating condition (inferred: fetch when network becomes reachable and lyrics are not yet loaded).

## 0x10029f17c FUN_10029f17c (animationController for presented controller)
- Does: allocates a LyricsSharingAnimationController, sets didPrepareAnimations = 0, creates stampAnimator as a UIViewPropertyAnimator (created with duration and timing from DAT_1014d2838, via FUN_100340970 once-init), stores sourceViewController as the presenting controller, then calls super init.
- Fields: didPrepareAnimations (w), stampAnimator (w), sourceViewController (w).
- Calls out: FUN_10045f8c4, FUN_10101e1c0, _swift_once, _objc_msgSendSuper2.
- Values: animator duration/timing not resolved (DAT_1014d2838).
- Unsure: animator timing.

## 0x10033489c FUN_10033489c (StaticLyricsViewController init body)
- Does: sets playActivityFeature = MusicUI.Metrics.FeatureName.nowPlaying rawValue (string "now_playing"), isInModal = 0, modelPlayEvent = nil, visibleDuration = 0, lyricsVisibilityStart = nil, isVisible = 0, observers nil, overflowMenuElement lazy nil, actionMetricsReportingContext = nil. Then ends with a fatal error (StaticLyricsViewController.swift line 38) on this init path.
- Fields: playActivityFeature (w), isInModal (w), modelPlayEvent (w), visibleDuration (w), lyricsVisibilityStart (w), isVisible (w), backgroundObserver, foregroundObserver, presentationObserver, dismissalObserver (w).
- Calls out: _$s7MusicUI0A7MetricsO11FeatureNameO8rawValueSSvg, _$s10Foundation4DateVMa, _$ss17_assertionFailure.
- Values: "now_playing" (feature name).
- Unsure: none.

## 0x10032becc FUN_10032becc (StaticLyricsViewController viewDidLoad body)
- Does: calls super viewDidLoad; sets the view background to systemBackgroundColor; creates a Task to load the lyrics for song (_swift_task_create); starts the activity indicator; hides the content view controller's view until loaded; adds the activity indicator, the static content view controller and the artwork/text stack with Auto Layout constraints (15 constraints in one array); registers four NotificationObservers (background, foreground, presentation, dismissal); fetches the song catalog ID; and reports a MetricsEvent.Page with search term "Lyrics" and the MetricsReportingController.shared event.
- Fields: song (r), contentViewController (r), activityIndicator (r), backgroundObserver (w), foregroundObserver (w), presentationObserver (w), dismissalObserver (w), isInModal (r), stackView (r), artworkImageView (r).
- Calls out: objc_stub::systemBackgroundColor, objc_stub::setBackgroundColor:, objc_stub::addSubview:, objc_stub::addChildViewController:, objc_stub::didMoveToParentViewController:, objc_stub::startAnimating, objc_stub::setHidden:, objc_stub::leadingAnchor, objc_stub::trailingAnchor, objc_stub::topAnchor, objc_stub::bottomAnchor, objc_stub::constraintEqualToAnchor:, objc_stub::activateConstraints:, objc_stub::displayScale, objc_stub::traitCollection, objc_stub::sharedApplication, objc_stub::setTranslatesAutoresizingMaskIntoConstraints:, FUN_100930f74, FUN_10036e818, _$s9MusicCore22GroupActivitiesManager (hasJoined, participantsCount), _$s9MusicCore26MetricsReportingController.shared, _$s9MusicCore12MetricsEventV4PageV..., _$s14MusicUtilities20NotificationObserver.
- Values: insets: 32.0 when isInModal, otherwise 20.0 (leading and trailing constants, sign flipped on trailing); 16.0 (0x4030000000000000) for a top/bottom constant; 60.0 (0x404e000000000000) for a width/height constant; 1.0 / displayScale for a hairline height; metrics page search term "Lyrics" (0x73636972794c); constraint array count 15.
- Unsure: which constraint each constant applies to (inferred from anchors); exact role of FUN_101019820 / FUN_101019860 (constraint helpers).

## 0x1003314a4 FUN_1003314a4 (singleton class metadata)
- Does: fetches StaticLyricsViewController class metadata once (DAT_101430040).
- Calls out: _swift_getSingletonMetadata.

## 0x100330454 FUN_100330454 (StaticLyricsViewController viewDidDisappear reporting body)
- Does: if visibleDuration > 0, sets visibleDuration = 0 and sends an MPCReportingLyricsViewEvent (catalog ID from song, song, duration, language code, page "now_playing") through the reporting controller. It then logs "Recorded Static PAF Event with id=%{public}s; duration=%{public}ss; song=%{public}s" via os_log (Logger.lyrics) when logging is enabled. Also releases the content lyrics and the pending task.
- Fields: visibleDuration (r/w), song (r), modelPlayEvent (r), contentViewController (r), lyricsVisibilityStart (r), translation (r/w via contentViewController).
- Calls out: __sSo27MPCReportingLyricsViewEventC35_MusicKitInternal_MediaPlaybackCoreEyAB0efG007CatalogB0VcfC, objc_stub::FUN_10102c940, objc_stub::FUN_101028d40, objc_stub::FUN_101027c20, objc_stub::FUN_101029720, objc_stub::FUN_101028140, objc_stub::FUN_101027be0, objc_stub::init (MPCLyricsReportingController), objc_stub::FUN_101024100, __s16MusicKitInternal13CatalogLyricsVMa, __s7LyricsX0A0C11TranslationV23__derived_struct_equals, __s2os6LoggerV7LyricsX, __os_log_impl, _os_log_type_enabled.
- Values: os_log format string (above); "now_playing" page string (0x79616c705f776f6e 0xeb00000000676e69); a second os_log check uses the default log type.
- Unsure: the meaning of FUN_101027c20(event, 0) and FUN_101027be0(event, flag) (unresolved).

## 0x10043e3b0 FUN_10043e3b0 (MusicLyricsBackgroundView init body)
- Does: zeros and nils the stored fields (metalView, gradient view lazy, renderer, playerPathSubscription, isPaused = 1, resetDurationTask, crossfadeDuration and defaultDuration as Float 0 with a trailing flag byte set to 1). Calls super initWithFrame:. Then sets up the renderer and metal view (FUN_10043f1b0, FUN_10043f8a8). Subscribes to the player path publisher via Combine (receive(on: DispatchQueue.main), sink) and stores the AnyCancellable as playerPathSubscription. Sets the gradient view frame to bounds, sets its alpha, and adds it as a subview.
- Fields: metalView (w), ___lazy_storage___gradientView (w), renderer (w), playerPathSubscription (w), isPaused (w), resetDurationTask (w), crossfadeDuration (w), defaultDuration (w).
- Calls out: FUN_10043e298, FUN_10043f1b0, FUN_10043f8a8, FUN_10043fa9c, FUN_10043fae4 (sink closure), _$s7Combine9PublisherPAAE7receive2on7options, _$s7Combine9PublisherPAAs5NeverO7FailureRtzrlE4sink12receiveValue, _$sSo17OS_dispatch_queueC8DispatchE4main, objc_stub::FUN_101026780, objc_stub::setAlpha:, objc_stub::addSubview:, objc_stub::setFrame:, objc_stub::bounds.
- Values: gradient view alpha = 0x3fd999999999999a = 0.4; FUN_101026780 argument 0x12 (= 18, meaning not resolved).
- Unsure: the exact roles of FUN_10043f1b0 and FUN_10043e298; the Float default values (zero with a set flag, inferred: Optional nil).

## 0x10043f9cc FUN_10043f9cc (MusicLyricsBackgroundView initWithCoder body)
- Does: same field zeroing as FUN_10043e3b0 (isPaused = 1, crossfadeDuration and defaultDuration flag bytes set), then a fatal error (LyricsBackgroundView.swift line 32).
- Calls out: _$ss17_assertionFailure.

## 0x10043f054 FUN_10043f054 (didMoveToWindow body: frame rate)
- Does: calls super didMoveToWindow, then if metalView exists, picks the preferred frame rate and sets it on the metal view (FUN_10102a360). When high-frame-rate lyrics background is supported: uses window.screen maximum frame rate (FUN_101021680), or 60 when there is no window. Otherwise it uses the PerformanceConcessions preferredFramesPerSecond (FUN_...Backdrop.PerformanceConcessions). Then caps the value: if the renderer is missing or not behind lyrics, values above 59 become 60; if behind lyrics, values above 119 become 120.
- Fields: metalView (r), renderer (r).
- Calls out: objc_stub::window, objc_stub::screen, objc_stub::FUN_101021680, objc_stub::FUN_10102a360, FUN_10043f8a8, _$s11MediaCoreUI8BackdropO17CompositeRendererC14isBehindLyrics, _$s11MediaCoreUI8BackdropO22PerformanceConcessions...preferredFramesPerSecond, _$s9MusicCore18DeviceCapabilitiesO37supportsHighFrameRateLyricsBackground.
- Values: no-window fallback 60 (0x3c); cap 59 -> 60 (not behind lyrics); cap 119 -> 120 (behind lyrics).
- Unsure: what FUN_101021680 returns (inferred: maximumFramesPerSecond).

## 0x10073a9dc FUN_10073a9dc (MusicNowPlayingLyricsTranslationButton init body)
- Does: sets availableOptions to the empty set and containerView lazy to nil. Creates iconView (UIImageView, forAutolayout) and sets menu nil, isOn false, all four toggle/menu closures nil, accessibility Bools false, and the specs struct from the current trait collection. Calls super initWithFrame:0 and sets maximumContentSizeCategory to UIContentSizeCategory.large. Builds the icon from the system image named "translate" using a UIImageSymbolConfiguration whose font is MediaCoreUI preferredFont(forTextStyle: body, weight: medium). Adds iconView into containerView's content and sets the accessibility id translationButton. Adds containerView (UIContextMenu-enabled, showsMenuAsPrimaryAction = true, accessibility trait button). Builds 6 Auto Layout constraints (icon to content view and container top/trailing/bottom/leading). Registers trait-change handler FUN_100739d74 (once).
- Fields: availableOptions (w), ___lazy_storage___containerView (w), iconView (w), menu (w), isOn (w), translationToggleBlock, transliterationToggleBlock, menuOpenedBlock, menuClosedBlock (w), accessibilityTranslationEnabled, accessibilityTransliterationEnabled (w), specs (w).
- Calls out: FUN_10073b7d0 (trait specs), FUN_10073b5a8, FUN_10073a858, objc_stub::init, objc_stub::setMaximumContentSizeCategory:, objc_stub::FUN_101029560, objc_stub::setImage:, objc_stub::_systemImageNamed:, objc_stub::FUN_101019240 (UIImageSymbolConfiguration), objc_stub::FUN_10102be00, objc_stub::setContextMenuInteractionEnabled:, objc_stub::setShowsMenuAsPrimaryAction:, objc_stub::FUN_101016660, objc_stub::FUN_101025b40 (accessibility trait), objc_stub::activateConstraints:, objc_stub::addSubview:, __sSo6UIFontC11MediaCoreUIE13preferredFont12forTextStyle6weight, __s9MusicCore23AccessibilityIdentifierV17translationButton, __sSo6UIViewC5UIKitE23registerForTraitChanges_7handler.
- Values: symbol name "translate"; font weight = UIFontWeightMedium, text style = UIFontTextStyleBody; constraint array count 6.
- Unsure: specs layout details; FUN_101016660 and FUN_101025b40 flags (UIAccessibilityTraitButton is used).

## 0x10073b9b8 FUN_10073b9b8 (translation button initWithCoder body)
- Does: same field setup as FUN_10073a9dc (no container or constraints beyond the iconView), then a fatal error (NowPlayingLyricsTranslationButton.swift line 45).
- Calls out: FUN_10073b7d0, __sSo6UIViewC14MusicUtilities..., _$ss17_assertionFailure.

## 0x10073b5a8 FUN_10073b5a8 (translation button metatype accessor)
- Does: returns the Swift metatype for MusicNowPlayingLyricsTranslationButton.
- Calls out: objc_opt_self.

## 0x10073a858 FUN_10073a858 (translation button containerView lazy getter)
- Does: returns ___lazy_storage___containerView; creates it with FUN_10073a8b8 if nil.
- Fields: ___lazy_storage___containerView (r/w).
- Calls out: FUN_10073a8b8.

## 0x10073bb04 FUN_10073bb04 (contextMenu configuration)
- Does: returns nil when menu is nil. Otherwise builds a UIContextMenuConfiguration whose action provider wraps the menu (a Swift closure from NowPlaying.TrackMetadata.underlyingItem, stored as a block), and sets preferredMenuElementOrder = 2.
- Fields: menu (r).
- Calls out: __Block_copy, __Block_release, _swift_allocObject, objc_stub::FUN_1010192a0, objc_stub::setPreferredMenuElementOrder:.
- Values: preferredMenuElementOrder = 2 (enum case not resolved, inferred: fixed order).
- Unsure: enum meaning of 2.

## 0x10073b19c FUN_10073b19c (menu will-display / will-end handler)
- Does: calls super for the context-menu delegate method, then reads a closure at the offset from in_x6 (menuOpenedBlock or menuClosedBlock) and calls it, releasing the context.
- Fields: menuOpenedBlock or menuClosedBlock (r).
- Calls out: FUN_100033874, FUN_10002d600, _swift_unknownObjectRetain/Release, _objc_msgSendSuper2.
- Values: none.
- Unsure: which closure is selected (inferred from the caller: will-display uses menuOpenedBlock, will-end uses menuClosedBlock).

## 0x10092bdd0 FUN_10092bdd0 (StaticLyricsContentViewController viewDidLoad body)
- Does: calls super viewDidLoad. Creates the SyncedLyricsViewController and copies the static Specs (memcpy 0x370 bytes from Specs.static) into it. Sets the controller's view clipsToBounds, stores it in lyricsViewController, adds it as a child (addChildViewController:), adds its view to the parent view, sets the text view background to clearColor, and configures the text view (showsHorizontalScrollIndicator = NO, translatesAutoresizingMaskIntoConstraints = NO), then adds the text view to the parent view.
- Fields: lyricsViewController (w), ___lazy_storage___textView (r).
- Calls out: FUN_1002a0880, FUN_10092c448, FUN_10092d514, _$s7LyricsX0A5SpecsV6static, _memcpy, objc_stub::FUN_101027dc0, objc_stub::FUN_101028fc0, objc_stub::FUN_10102b020, objc_stub::FUN_10102ed80, objc_stub::setClipsToBounds:, objc_stub::setBackgroundColor:, objc_stub::addChildViewController:, objc_stub::addSubview:.
- Values: Specs size 0x370 bytes (880).
- Unsure: the FUN_101027dc0 / FUN_10102b020 / FUN_101028fc0 flags.

## 0x10092c060 FUN_10092c060 (StaticLyricsContentViewController viewDidLayoutSubviews body)
- Does: calls super, then FUN_10092ce40 (margins), sets lyricsViewController's view frame to parent's bounds (if the controller exists), and sets the text view frame to the parent's bounds.
- Fields: lyricsViewController (r).
- Calls out: FUN_10092c448, FUN_10092ce40, FUN_10092d514, objc_stub::bounds, objc_stub::setFrame:, objc_stub::view.
- Values: none.

## 0x10092d514 FUN_10092d514 (singleton class metadata)
- Does: fetches StaticLyricsContentViewController class metadata once (DAT_10144d5a8).
- Calls out: _swift_getSingletonMetadata.

## 0x10092ce40 FUN_10092ce40 (StaticLyricsContentViewController layout of text and report button)
- Does: sets the text view frame using lyricsFont line metrics (FUN_101014f40), the margins (layoutMargins if contentMargins flag is set, else stored contentMargins), and the view hidden state. If the report-concern button is not hidden, the bottom offset is 0; otherwise 80. Then sets the report-concern button's frame (via the Swift method at vtable +0x1b0).
- Fields: lyricsFont (r), contentMargins (r), ___lazy_storage___reportConcernButton (r), lyricsViewController (r).
- Calls out: FUN_10092c448, FUN_10092c4b4, objc_stub::FUN_101014f40, objc_stub::FUN_10102c080, objc_stub::layoutMargins, objc_stub::isHidden, objc_stub::view.
- Values: 48.0 (the y/offset constant, minus an extra value), 80.0 (0x4054000000000000) when the report button is hidden, else 0.
- Unsure: the exact frame semantics of FUN_10102c080 arguments; the 80 vs 0 branch (inferred: space reserved for the report button).

## 0x10092d02c FUN_10092d02c (StaticLyricsContentViewController initWithNibName body)
- Does: nils lyricsText, lyrics, sets translation to the nil Translation (metadata), textColor = labelColor, shouldShowReportConcernButton = false, songIdentifier nil, contentMargins zero with flag 1, lyricsFont = preferredFont(forTextStyle: title3, weight: bold), and the lazy text view / lyricsViewController / reportConcernButton to nil. Then calls super initWithNibName:bundle:.
- Fields: lyricsText, lyrics, translation, textColor, shouldShowReportConcernButton, songIdentifier, contentMargins, lyricsFont, ___lazy_storage___textView, lyricsViewController, ___lazy_storage___reportConcernButton (all w).
- Calls out: FUN_100005e48, FUN_10092d514, _$s7LyricsX0A0C11TranslationVMa, _$sSo6UIFontC11MediaCoreUIE13preferredFont12forTextStyle6weight, objc_stub::labelColor, _objc_msgSendSuper2.
- Values: font: preferred title3 (UIFontTextStyleTitle3), weight bold (UIFontWeightBold).
- Unsure: none.

## 0x10092d248 FUN_10092d248 (StaticLyricsContentViewController initWithCoder body)
- Does: same field setup as FUN_10092d02c, then super initWithCoder:.
- Calls out: _objc_msgSendSuper2, objc_stub::labelColor, _$sSo6UIFontC11MediaCoreUIE13preferredFont12forTextStyle6weight.
- Values: title3 bold font.

## 0x100086fc4 FUN_100086fc4 (lazy once helper)
- Does: if the once token is -1 (done) returns the byte value; otherwise runs _swift_once and returns the byte.
- Calls out: _swift_once.

## 0x100e6c408 FUN_100e6c408 (LineLayer initWithLayer body)
- Does: resets backgroundColorLayer and gradientLayer to nil, copies the specs (0x370 bytes), direction, animationKind and kind from the source layer, then calls super initWithLayer: with the source layer.
- Fields: backgroundColorLayer (w), gradientLayer (w), specs (w), direction (w), animationKind (w), kind (w).
- Calls out: FUN_10000e7cc, FUN_10000ab18, FUN_100e6ca58, _memcpy, _memmove, _swift_dynamicCast, _objc_msgSendSuper2, _swift_unknownObjectRelease.
- Values: specs size 0x370.
- Unsure: none.

## 0x100e6c6c8 FUN_100e6c6c8 (LineLayer layoutSublayers body)
- Does: calls super layoutSublayers. If backgroundColorLayer exists, sets its frame to origin (-W, -H) with size (3W, 3H), where W and H are the layer's bounds width and height. If gradientLayer exists, sets outerPadding to (3W, 3H) and calls FUN_100ef6320 to update the gradient.
- Fields: backgroundColorLayer (r), gradientLayer (r), outerPadding (w, on the gradient).
- Calls out: objc_stub::frame, _CGRectGetWidth, _CGRectGetHeight, objc_stub::setFrame:, FUN_100ef6320, _swift_getObjectType, _objc_msgSendSuper2.
- Values: background frame = (-W, -H, 3W, 3H) (a 3x oversized area centred on the line); gradient padding also 3x.
- Unsure: what FUN_100ef6320 does.

## 0x100e6cbb8 FUN_100e6cbb8 (destroy specs)
- Does: calls _swift_cvw_destroy on the specs value and returns its argument.
- Calls out: _swift_cvw_destroy.

## 0x100e6f180 FUN_100e6f180 (TextLayer initWithLayer body)
- Does: initialises the transliteratedText, transliteratedWords, translatedText, language/translationLanguage/transliterationLanguage (nil), isScrolling = 1, isSelected = 0, progress = 0, currentAnimators = empty set, renderedDirection = 2, lastSizedWidth = 0, pendingTranslationUpdate tag 2, translationLabel, textKitManager, textContainer, textLayoutDiffMetadata, lineBreakAdjustmentCountMap = empty array. Then copies text, words, transliterated/translated text, language fields, specs, progress, words, kind, alignment, direction and capabilities from the source layer, and calls super initWithLayer:.
- Fields: text, adjustedText, words, transliteratedText, transliteratedWords, translatedText, language, translationLanguage, transliterationLanguage, isScrolling, isSelected, progress, currentAnimators, renderedDirection, lastSizedWidth, pendingTranslationUpdate, translationLabel, textKitManager, textContainer, textLayoutDiffMetadata, lineBreakAdjustmentCountMap, specs, kind, alignment, direction, capabilities (w/r).
- Calls out: FUN_100e6ca58, FUN_100e83c24, FUN_100e89a5c, FUN_100e6f180 (self), FUN_100112ac4, FUN_100eb9380, _swift_beginAccess/_swift_endAccess, _memcpy, _memmove, _swift_bridgeObjectRetain/Release, _objc_msgSendSuper2.
- Values: renderedDirection = 2; pendingTranslationUpdate tag = 2; specs size 0x370.
- Unsure: meaning of renderedDirection 2 and pendingTranslationUpdate tag 2.

## 0x100e88670 FUN_100e88670 (TextLayer initWithCoder body)
- Does: nils the transliterated/translated text, sets the three language fields to nil, isScrolling = 1, isSelected = 0, progress = 0, currentAnimators = empty set, renderedDirection = 2, lastSizedWidth = 0, pendingTranslationUpdate tag 2, nils textKitManager, textContainer, translationLabel, textLayoutDiffMetadata, sets lineBreakAdjustmentCountMap, then fatal error (LyricsTextLayer.swift line 29).
- Calls out: FUN_100eb9380, _$s10Foundation6LocaleV8LanguageVMa, _$ss17_assertionFailure.

## 0x100e6fae0 FUN_100e6fae0 (TextLayer layoutSublayers body)
- Does: calls super layoutSublayers, then reads bounds. If FUN_100e6f804 returns true (text needs newline stripping), it replaces every "\n" in adjustedText with "" and sets lastSizedWidth to the bounds width. Then calls FUN_100e761fc (text layout, with the strip flag), FUN_100e6fef4, and FUN_100e6e6c4(progress, 0) to apply the current progress.
- Fields: adjustedText (r/w), lastSizedWidth (w), progress (r).
- Calls out: FUN_100e83c24, FUN_100009028, FUN_100e6f804, FUN_100e761fc, FUN_100e6fef4, FUN_100e6e6c4, _$sSy10FoundationE20replacingOccurrences2of4with7options5range, _CGRectGetWidth, objc_stub::bounds.
- Values: newline character (10) replaced with empty string.
- Unsure: what FUN_100e6f804, FUN_100e761fc, FUN_100e6e6c4 do internally (not in this batch; FUN_100e6e6c4 applies progress, inferred).

## 0x100e83f90 FUN_100e83f90 (release helper)
- Does: if the argument is 2 returns; otherwise calls FUN_1004f8268 (release).

## 0x100e83fa0 FUN_100e83fa0 (release helper)
- Does: if the argument pointer is non-nil, releases several Swift objects and bridge strings.
- Calls out: _swift_release_x1, _swift_bridgeObjectRelease, _swift_release_x19/x20/x21.

## 0x100e8a320 FUN_100e8a320 (SyllableContainerLayer initWithLayer body)
- Does: copies syllableLayer from the source layer, then calls super initWithLayer:.
- Fields: syllableLayer (w).
- Calls out: FUN_10000e7cc, FUN_10000ab18, FUN_100e8aa9c, _$sSS6appendyySSF, _$ss15_print_unlocked, _$ss17_assertionFailure, _objc_msgSendSuper2, _swift_dynamicCast, _swift_unknownObjectRelease.
- Values: error text "LyricsX/Syllable.swift" line 22.
- Unsure: none.

## 0x10000ab18 FUN_10000ab18 (generic unbox helper)
- Does: if the type's flag bit is set, computes the boxed value address from the source pointer (generic value unboxing), otherwise returns the pointer unchanged.

## 0x100e9d5c4 FUN_100e9d5c4 (SyncedLyricsLineLayer initWithLayer body)
- Does: initialises the LineLayer state: containerLayer = CALayer(), contentLayer nil, backgroundLayer nil, blurRadius = 0, isLineFocused = false, brightnessFilter nil, previousBlurRadius = nil flag, isHighlighted = false, alignment = 0, isScrolling = 1, isSelected = 0. Then copies line (FUN_10000803c / FUN_100068cb4), transliteratedLine and translatedLine (via FUN_100112ac4 / FUN_100194c70 with access), specs (0x370 bytes), alignment, blurFilter. Calls super initWithLayer: with the source layer.
- Fields: containerLayer (w), contentLayer (w), backgroundLayer (w), blurRadius (w), isLineFocused (w), brightnessFilter (w), previousBlurRadius (w), isHighlighted (w), alignment (r/w), isScrolling (w), isSelected (w), line (w), transliteratedLine (w), translatedLine (w), specs (w), blurFilter (w).
- Calls out: FUN_100ef6068 (CALayer metatype), _objc_allocWithZone, objc_stub::init, FUN_100e6ca58, FUN_100ea3d68, FUN_10000803c, FUN_100068cb4, FUN_100112ac4, FUN_100194c70, _memcpy, _memmove, _swift_beginAccess, _swift_endAccess, _objc_msgSendSuper2.
- Values: specs 0x370 bytes.
- Unsure: none major.

## 0x100ea48bc FUN_100ea48bc (SyncedLyricsLineLayer initWithCoder body)
- Does: initialises the same fields as FUN_100e9d5c4 (containerLayer created, all optionals nil, blurRadius = 0, isHighlighted false), then fatal error (SyncedLyricsLineLayer.swift line 35).
- Calls out: FUN_100ef6068, _objc_allocWithZone, objc_stub::init, _$ss17_assertionFailure.

## 0x100e9db28 FUN_100e9db28 (SyncedLyricsLineLayer layoutSublayers body)
- Does: calls super layoutSublayers. Sets the containerLayer's untransformed frame to bounds. If contentLayer exists, sets its frame to bounds. If backgroundLayer exists, sets its frame to origin (-s, -s) with size (W + 2s, H + 2s), where s = specs value at +0x2a8 and W, H are the bounds width and height.
- Fields: containerLayer (r), contentLayer (r), backgroundLayer (r), specs (r, offset 0x2a8).
- Calls out: FUN_100ea3d68, __sSo7CALayerC14MusicUtilitiesE18untransformedFrame, objc_stub::bounds, _CGRectGetWidth, _CGRectGetHeight, _objc_msgSendSuper2.
- Values: background inset s = specs[+0x2a8] (value not resolved).
- Unsure: value of specs+0x2a8.

## 0x100ee29d4 FUN_100ee29d4 (SyncedLyricsLineView metatype accessor)
- Does: returns the Swift metatype (UIView subclass) for SyncedLyricsLineView.
- Calls out: _objc_opt_self.

## 0x100e9cdac FUN_100e9cdac (line highlight animation)
- Does: runs when the highlight state changes. Returns early if the state did not change. If backgroundLayer is nil, creates it: a CALayer with backgroundColor = specs+0x290, opacity 0, cornerCurve continuous, cornerRadius = specs+0x2a0, inserted into the container (FUN_10101f500). Then it saves the current blurRadius to previousBlurRadius (when highlighting) or restores previousBlurRadius (when unhighlighting), via FUN_100e9e274(value, animated 1). Then it builds two animations: (1) a keyframe group on backgroundLayer and containerLayer whose values depend on the new state; (2) a CASpringAnimation on containerLayer with mass, stiffness and damping from the table below. Both are attached to the layer animation storage (FUN_100e64234 / FUN_100e64968, _swift_isUniquelyReferenced) and the completion closures are FUN_100ea4100 and FUN_100ea4108.
- Fields: isHighlighted (r), backgroundLayer (r/w), containerLayer (r), blurRadius (r), previousBlurRadius (r/w), specs (r, offsets +0x290 and +0x2a0).
- Calls out: FUN_100e6686c, FUN_100e64234, FUN_100e64968, FUN_100e9e274, FUN_10101f500, FUN_100ef6068, FUN_100edc8c4, FUN_100ea4100, FUN_100ea4108, _swift_initStackObject, _swift_isUniquelyReferenced_nonNull_native, _swift_beginAccess, _swift_endAccess, objc_stub::setBackgroundColor:, objc_stub::setOpacity:, objc_stub::setCornerCurve:, objc_stub::setCornerRadius:, objc_stub::FUN_1010292a0, objc_stub::FUN_10102bba0, objc_stub::FUN_1010277a0, objc_stub::FUN_10102cbe0, objc_stub::init (CASpringAnimation).
- Values (highlighted = new state true): keyframe values [0, 0, 0.55, 1.0, 0.2] (fifth value 0.2 included); keyframe curve/byte = 5; blurRadius target = 0 (blur to zero on highlight); spring parameters: mass 1.0 (0x3ff0...), stiffness 322.0 (0x4074200000000000), damping 24.0 (0x4038000000000000).
  Values (not highlighted): keyframe values [0.25, 0.1, 0.25, 0.1, 0.3]; spring mass 2.0 (0x4000...), stiffness 300.0 (0x4072c00000000000), damping 50.0 (0x4049000000000000); blur restored to previousBlurRadius.
  Background layer: opacity starts at 0, cornerRadius = specs+0x2a0, cornerCurve = continuous.
- Unsure: the mapping of the spring fields to mass/stiffness/damping (inferred from the CASpringAnimation setter names FUN_1010292a0, FUN_10102bba0, FUN_1010277a0); what the five keyframe values animate (inferred: background opacity and container scale or position); meaning of keyframe curve byte 5; the second-animation target.

## 0x100ee23e8 FUN_100ee23e8 (SyncedLyricsLineView layoutSubviews body)
- Does: calls super layoutSubviews. Reads the view's bounds and compares lineLayer's untransformed frame to it; if different, sets lineLayer's untransformed frame to bounds and calls FUN_101020d60 (layer layout update, inferred).
- Fields: lineLayer (r/w).
- Calls out: FUN_100ee29d4, objc_stub::bounds, __sSo7CALayerC14MusicUtilitiesE18untransformedFrame (get and set), _CGRectEqualToRect, objc_stub::FUN_101020d60, _objc_msgSendSuper2.
- Values: none.
- Unsure: what FUN_101020d60 does.

## 0x100ee2528 FUN_100ee2528 (SyncedLyricsLineView sizeThatFits body)
- Does: reads isSelected from lineLayer via objc_stub::isSelected, then if the line layer's contentLayer is non-nil calls its vtable method at +0x68 with (width, height, isSelected), returns 0. Used to compute the line's preferred height.
- Fields: lineLayer (r), contentLayer (r).
- Calls out: objc_stub::isSelected, _swift_getObjectType.
- Values: none.
- Unsure: return value is ignored by callers here (result of the vtable call is not used in this batch); the vtable method is outside this batch.

## Summary

How lyric lines are laid out. Lines are SyncedLyricsLineView (UIView subclass) hosting a SyncedLyricsLineLayer. The line layer owns a containerLayer, an optional contentLayer (SyllableContainerLayer or TextLayer, which uses TextKit via textKitManager/textContainer, and is measured through the synced line view's sizeThatFits), and a backgroundLayer (a rounded rectangle using specs+0x290 colour and specs+0x2a0 corner radius). The line-level backgroundLayer is 3x the line size (LineLayer, FUN_100e6c6c8) and inset by specs+0x2a8 (SyncedLyricsLineLayer, FUN_100e9db28). Layout is driven from viewDidLayoutSubviews (FUN_100288820) and the synced view's margins (FUN_1002891c8).

How lines are highlighted, scrolled and animated. Highlight changes call FUN_100e9cdac. On highlight the blur radius is saved and driven to 0, the background glow fades in (opacity animated via a keyframe group with values [0, 0, 0.55, 1.0, 0.2]) and a CASpringAnimation on containerLayer runs (mass 1.0, stiffness 322, damping 24, inferred). On unhighlight the blur is restored and the spring uses mass 2.0, stiffness 300, damping 50. Text progress is applied with FUN_100e6e6c4(progress, 0) from TextLayer layoutSublayers (FUN_100e6fae0), and a per-line LineProgressGradientLayer (gradientLayer) is padded 3x. Per-word or per-syllable glow is inferred from the Word/Syllable layer classes and the progress value, but the drawing code for it is not in this batch. Scrolling is the ScrollView subclass of SyncedLyricsViewController (ignoreTaps gate, scrollViewDidScroll updates the timestamp label, drag and deceleration delegate methods call FUN_100ef3900/FUN_100ef3c20/FUN_100ef3d58, which are outside this batch).

How lyrics open and close inside Now Playing. MusicNowPlayingLyricsViewController builds its UI in viewDidLoad (FUN_100284084): a container view with a gradient mask (clear, white, white, clear), the SyncedLyricsViewController (alpha 0 until content loads), a static text view (alpha 0), a translation button (hidden), a vocal-attenuation slider and an activity indicator. viewDidAppear (FUN_100288520) stamps lyricsVisibilityStart and sets didAppearOnce. viewDidDisappear (FUN_100288700) cancels the current lyrics task. setNowPlaying (FUN_100281dd0) picks static vs synced lyrics for the playing item and pushes lyrics and translation into the synced controller. Network reachability (FUN_10029db60) can trigger a lyric fetch. StaticLyricsViewController (FUN_10032becc) is a separate modal-capable path that reports visible duration on disappear (FUN_100330454). A sharing transition uses LyricsSharingAnimationController (FUN_10029f17c, UIViewPropertyAnimator "stampAnimator").

Most important functions:
1. 0x100e9cdac FUN_100e9cdac (line highlight animation: blur, glow, spring)
2. 0x100ee2014 SyncedLyricsLineView::setHighlighted: (drives FUN_100e9cdac)
3. 0x100281dd0 FUN_100281dd0 (setNowPlaying body: lyric mode selection and push)
4. 0x100284084 FUN_100284084 (viewDidLoad body: full UI build, gradient mask, translation button, observers)
5. 0x100288820 FUN_100288820 (viewDidLayoutSubviews body: layout)
6. 0x100288520 FUN_100288520 (viewDidAppear body: visibility start)
7. 0x100288700 FUN_100288700 (viewDidDisappear body: cancel lyric task)
8. 0x10029db60 FUN_10029db60 (network reachability: lyric fetch gate)
9. 0x100e6c6c8 FUN_100e6c6c8 (LineLayer layoutSublayers: 3x background and gradient padding)
10. 0x100e6fae0 FUN_100e6fae0 (TextLayer layoutSublayers: text layout and progress)
