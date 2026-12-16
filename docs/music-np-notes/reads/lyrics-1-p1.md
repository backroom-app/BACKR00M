# lyrics-1-p1 notes (Music.app iOS 27.0.1, Ghidra decompile)

Source: /home/user/ghidra-out/batches/small/lyrics-1-p1.c (2101 lines, fully read). About 80 functions. Notes below are what the decompiled code shows. Anything not directly visible is marked "inferred". Stack-check, retain/release, and SoftwareBreakpoint noise is omitted. Source-location integers passed to assertion helpers are noted only where they identify a file and line.

## 0x100281d48 MusicNowPlayingLyricsViewController::nowPlaying
- Trivial getter: returns `self + nowPlaying` (object).

## 0x100281d58 MusicNowPlayingLyricsViewController::setNowPlaying:
- Does: stores the argument into `nowPlaying`, then calls FUN_100281dd0(0) (purpose unknown).
- Fields r/w: w `nowPlaying` (strong object).
- Calls out: FUN_100281dd0 (arg 0). Retain/release around the store (ignored).
- Values: none.
- Unsure: what FUN_100281dd0 does (probably a refresh or observer hook, inferred).

## 0x10028390c MusicNowPlayingLyricsViewController::containerSize
- Trivial getter: returns CGSize from `containerSize`.

## 0x100283920 MusicNowPlayingLyricsViewController::setContainerSize:
- Does: stores a CGSize into `containerSize` (width at +0, height at +8), then calls FUN_100283978.
- Fields r/w: w `containerSize` (CGSize).
- Calls out: FUN_100283978 (inferred: layout or refresh after size change).
- Values: none.

## 0x100283dcc MusicNowPlayingLyricsViewController::dealloc
- Does: gets the shared ICEnvironmentMonitor, unregisters an observer, then calls `[super dealloc]`.
- Fields r/w: none directly.
- Calls out: objc_stub::sharedMonitor (on ICEnvironmentMonitor class), objc_stub::unregisterObserver:, FUN_100296cc0(0) (super class getter, inferred), _objc_msgSendSuper2 "dealloc".
- Values: none.
- Unsure: the decompiler passes the ICEnvironmentMonitor class symbol (`PTR__OBJC_CLASS___ICEnvironmentMonitor`) as the second argument to unregisterObserver: and as the super receiver. The observer is probably `self`, and the class pointer is a variable-merge artifact. Not verified.

## 0x100283e48 MusicNowPlayingLyricsViewController::.cxx_destruct
- Does: tears down the ivars in order (Swift value and object cleanup).
- Fields r/w: releases `delegate`, `lyricsCompositingFilter` (via FUN_1000f5e60 with two metadata/witness args), `state` (via FUN_100284034), `currentLyricsTask` (via FUN_100284044), `backgroundObserver`, `didActivateObserver`, `presentationObserver`, `dismissalObserver`, `optionsObserver`, `lyrics`, `activityIndicatorStartTask`, `vocalCommandsFilter`, and `lyricsVisibilityStart` (via FUN_1000f5e60).
- Calls out: FUN_1000b93a0, FUN_1000f5e60, FUN_100284034, FUN_100284044, _swift_release_x8.
- Values: none.

## 0x1002884d8 MusicNowPlayingLyricsViewController::viewDidLoad
- Does: forwards to FUN_100284084 (the view-loaded setup).
- Calls out: FUN_100284084.

## 0x1002886ac MusicNowPlayingLyricsViewController::viewDidAppear:
- Does: forwards the animated flag to FUN_100288520.
- Calls out: FUN_100288520(animated, self).

## 0x1002887cc MusicNowPlayingLyricsViewController::viewDidDisappear:
- Does: forwards the animated flag to FUN_100288700.
- Calls out: FUN_100288700(animated, self).

## 0x100289180 MusicNowPlayingLyricsViewController::viewDidLayoutSubviews
- Does: forwards to FUN_100288820.
- Calls out: FUN_100288820.

## 0x1002892b4 MusicNowPlayingLyricsViewController::viewLayoutMarginsDidChange
- Does: forwards to FUN_1002891c8 (margins-change handler).
- Calls out: FUN_1002891c8.

## 0x10029d2ec MusicNowPlayingLyricsViewController::accessibilityVocalAttenuationToggleSlider
- Trivial getter: returns `vocalAttenuationToggleSlider` (object).

## 0x10029d370 MusicNowPlayingLyricsViewController::contentScrollView
- Does: returns the result of FUN_10029d2fc(self), which is an object (inferred: the scroll view for the lyrics content).
- Calls out: FUN_10029d2fc, _objc_autoreleaseReturnValue.
- Values: none.

## 0x10029d698 MusicNowPlayingLyricsViewController::initWithNibName:bundle:
- Does: bridges the nib-name NSString to a Swift String (nil maps to empty), then calls FUN_10029d3b4 with the string and the bundle.
- Calls out: `_$sSS10FoundationE36_unconditionallyBridgeFromObjectiveC...` (String bridging), FUN_10029d3b4.
- Values: none.

## 0x10029d9b0 MusicNowPlayingLyricsViewController::initWithCoder:
- Does: calls FUN_10029d6f8(self). The coder argument is not used in the decompiled body.
- Calls out: FUN_10029d6f8.

## 0x10029e34c MusicNowPlayingLyricsViewController::environmentMonitorDidChangeNetworkReachability:
- Does: calls FUN_10029db60 with `self` passed as both arguments. The monitor argument (param_3) is not used in the body.
- Calls out: FUN_10029db60.
- Unsure: why `self` is passed twice (probably a decompile artifact or an implicit receiver-and-self parameter). Name suggests a reachability-change handler (from the name).

## 0x10029e528 MusicNowPlayingLyricsViewController::animationControllerForPresentedController:presentingController:sourceController:
- Does: returns the result of FUN_10029f17c(self), an object. The other arguments are not used in the decompiled body.
- Calls out: FUN_10029f17c, _objc_autoreleaseReturnValue.
- Unsure: that the returned object is a view-controller animator (inferred from the selector name).

## 0x10032bea4 _TtC5Music26StaticLyricsViewController::initWithCoder:
- Does: calls FUN_10033489c(self).
- Calls out: FUN_10033489c.

## 0x10032f990 _TtC5Music26StaticLyricsViewController::viewDidLoad
- Does: forwards to FUN_10032becc.
- Calls out: FUN_10032becc.

## 0x10032f9d8 _TtC5Music26StaticLyricsViewController::viewDidAppear:
- Does: calls `[super viewDidAppear:animated]`, then sets `isVisible` to 1.
- Fields r/w: w `isVisible` (byte, value 1). The write goes through the pointer returned by FUN_1003314a4(0), which the decompiler treats as the receiver. This is probably `self`.
- Calls out: FUN_1003314a4(0) (super class, inferred), _objc_msgSendSuper2 "viewDidAppear:".
- Values: isVisible = 1.

## 0x10032fa4c _TtC5Music26StaticLyricsViewController::viewDidDisappear:
- Does: calls `[super viewDidDisappear:animated]`, then FUN_100330454(), then sets `isVisible` to 0.
- Fields r/w: w `isVisible` (byte, value 0). Same receiver caveat as viewDidAppear.
- Calls out: FUN_1003314a4(0), FUN_100330454, _objc_msgSendSuper2 "viewDidDisappear:".
- Values: isVisible = 0.

## 0x1003312e0 _TtC5Music26StaticLyricsViewController::initWithNibName:bundle:
- Does: unavailable initializer. Reports an unimplemented initializer fatal error for "Music.StaticLyricsViewController", "init(nibName:bundle:)". Does not return.
- Calls out: __swift_stdlib_reportUnimplementedInitializer.

## 0x10033134c _TtC5Music26StaticLyricsViewController::.cxx_destruct
- Does: tears down ivars.
- Fields r/w: releases the bridge-object string in `playActivityFeature` (+8), destroys `song` (MusicKit.Song metadata via __s8MusicKit4SongVMa), destroys `lyricsVisibilityStart` (FUN_1000f5e60), releases `backgroundObserver`, `foregroundObserver`, `presentationObserver`, `dismissalObserver`, and destroys `___lazy_storage___actionMetricsReportingContext` (FUN_1000f5e60).
- Calls out: _swift_bridgeObjectRelease, _$s8MusicKit4SongVMa, FUN_1000f5e60, _swift_release_x8.

## 0x10043e920 MusicLyricsBackgroundView::initWithFrame:
- Does: forwards the CGRect (origin x/y, size w/h) to FUN_10043e3b0.
- Calls out: FUN_10043e3b0.

## 0x10043e944 MusicLyricsBackgroundView::initWithCoder:
- Does: calls FUN_10043f9cc().
- Calls out: FUN_10043f9cc.

## 0x10043f168 MusicLyricsBackgroundView::didMoveToWindow
- Does: calls FUN_10043f054(). This is the window-attach handler (inferred from the name).
- Calls out: FUN_10043f054. The file's header for the DeviceCapabilities getter (0x100ccf930) lists FUN_10043f054 as a caller, so FUN_10043f054 reads the high-frame-rate lyrics flag (from header, not from this body).
- Calls out: FUN_10043f054.

## 0x10043f82c MusicLyricsBackgroundView::.cxx_destruct
- Does: tears down ivars.
- Fields r/w: releases `playerPathSubscription` (swift_release with 0 arg), then releases `resetDurationTask` (swift_release).
- Calls out: _swift_release_x8, _swift_release.

## 0x10073a99c MusicNowPlayingLyricsTranslationButton::accessibilityTranslationEnabled
- Trivial getter: returns the byte `accessibilityTranslationEnabled` as bool.

## 0x10073a9ac MusicNowPlayingLyricsTranslationButton::setAccessibilityTranslationEnabled:
- Trivial setter: stores the bool as one byte in `accessibilityTranslationEnabled`.

## 0x10073a9bc MusicNowPlayingLyricsTranslationButton::accessibilityTransliterationEnabled
- Trivial getter: returns the byte `accessibilityTransliterationEnabled` as bool.

## 0x10073a9cc MusicNowPlayingLyricsTranslationButton::setAccessibilityTransliterationEnabled:
- Trivial setter: stores the bool as one byte in `accessibilityTransliterationEnabled`.

## 0x10073b030 MusicNowPlayingLyricsTranslationButton::init
- Does: calls FUN_10073a9dc() (designated init, inferred).
- Calls out: FUN_10073a9dc.

## 0x10073b054 MusicNowPlayingLyricsTranslationButton::initWithCoder:
- Does: calls FUN_10073b9b8(self).
- Calls out: FUN_10073b9b8.

## 0x10073b07c MusicNowPlayingLyricsTranslationButton::layoutSubviews
- Does: calls `[super layoutSubviews]`, then sets the layer's corner radius to half the height of `containerView`'s frame, which makes the button fully rounded.
- Fields r/w: reads `___lazy_storage___containerView` (frame). Sets the layer's cornerRadius.
- Calls out: FUN_10073b5a8 (super class), _objc_msgSendSuper2 "layoutSubviews", FUN_10073a858 (returns the layer owner, inferred), objc_stub::layer, objc_stub::frame, _CGRectGetHeight, objc_stub::setCornerRadius:.
- Values: cornerRadius = height * 0.5.

## 0x10073b118 MusicNowPlayingLyricsTranslationButton::contextMenuInteraction:configurationForMenuAtLocation:
- Does: forwards the touch point (x, y) and the interaction to FUN_10073bb04, returns the resulting configuration object.
- Calls out: FUN_10073bb04, _objc_autoreleaseReturnValue.

## 0x10073b174 MusicNowPlayingLyricsTranslationButton::contextMenuInteraction:willDisplayMenuForConfiguration:animator:
- Does: calls FUN_10073b19c.
- Calls out: FUN_10073b19c.

## 0x10073b188 MusicNowPlayingLyricsTranslationButton::contextMenuInteraction:willEndForConfiguration:animator:
- Does: calls FUN_10073b19c (same function as willDisplay).
- Calls out: FUN_10073b19c.

## 0x10073b454 MusicNowPlayingLyricsTranslationButton::initWithFrame:
- Does: unavailable initializer. Reports an unimplemented initializer fatal error for "Music.NowPlayingLyricsTranslationButton", "init(frame:)". Does not return.
- Calls out: __swift_stdlib_reportUnimplementedInitializer.

## 0x10073b4b8 MusicNowPlayingLyricsTranslationButton::.cxx_destruct
- Does: tears down ivars.
- Fields r/w: releases the bridge-object `availableOptions`, then FUN_10002d600 on the four closure properties `translationToggleBlock`, `transliterationToggleBlock`, `menuOpenedBlock`, and `menuClosedBlock` (each closure is (fn, context) pair).
- Calls out: _swift_bridgeObjectRelease, FUN_10002d600 (x4).

## 0x10092c018 _TtC5Music33StaticLyricsContentViewController::viewDidLoad
- Does: forwards to FUN_10092bdd0.
- Calls out: FUN_10092bdd0.

## 0x10092c18c _TtC5Music33StaticLyricsContentViewController::viewDidLayoutSubviews
- Does: forwards to FUN_10092c060.
- Calls out: FUN_10092c060.

## 0x10092c1d4 _TtC5Music33StaticLyricsContentViewController::viewLayoutMarginsDidChange
- Does: calls `[super viewLayoutMarginsDidChange]` (super class from FUN_10092d514(0)), then FUN_10092ce40().
- Calls out: FUN_10092d514, _objc_msgSendSuper2, FUN_10092ce40.

## 0x10092d1e8 _TtC5Music33StaticLyricsContentViewController::initWithNibName:bundle:
- Does: same bridging pattern as MusicNowPlayingLyricsViewController initWithNibName:bundle: (nil becomes empty string). Calls FUN_10092d02c with the string and the bundle.
- Calls out: `_$sSS10FoundationE36_unconditionallyBridgeFromObjectiveC...`, FUN_10092d02c.

## 0x10092d3d8 _TtC5Music33StaticLyricsContentViewController::initWithCoder:
- Does: calls FUN_10092d248(self).
- Calls out: FUN_10092d248.

## 0x10092d438 _TtC5Music33StaticLyricsContentViewController::.cxx_destruct
- Does: tears down ivars.
- Fields r/w: releases the bridge-object string `lyricsText` (+8), releases `lyrics`, destroys `translation` (FUN_1000f5e60), releases the bridge-object string `songIdentifier` (+8).
- Calls out: _swift_bridgeObjectRelease, _swift_release_x8, FUN_1000f5e60.

## 0x100bf4f8c MusicCore ModelObjectBackedStoreItemMetadata::hasTimeSyncedLyrics (Swift `_$s9MusicCore34ModelObjectBackedStoreItemMetadataC19hasTimeSyncedLyricsSbvg`)
- Does: returns a Bool (`local_41`, initialized 0) set from a callback. It builds a Swift closure context that captures `local_41` and an ObjC stack block (invoke thunk FUN_10004d6ec, body via FUN_100bf5198 closure). It then passes the block to `objc_stub::FUN_101022cc0` on the `MPModelObject` class and returns `local_41`. The callback presumably sets the flag if the item has time-synced lyrics (inferred).
- Fields r/w: none on self.
- Calls out: _swift_allocObject (x2), __Block_copy, __Block_release, objc_stub::FUN_101022cc0, _swift_isEscapingClosureAtFileLocation (assertion check on the escaping closure), _swift_retain_x22, _swift_release_x19/22/24, PTR__OBJC_CLASS___MPModelObject, FUN_100bf5198 (closure body, not in this file).
- Values: block flags field = 0x42000000 (ObjC block descriptor flags, not UI).
- Unsure: the exact query inside FUN_101022cc0 and what the callback reads.

## 0x100c090d8 MusicCore MPCPlayerResponseTracklist::playingItemSupportsTimeSyncedLyrics (Swift `_$sSo26MPCPlayerResponseTracklistC9MusicCoreE35playingItemSupportsTimeSyncedLyricsSbvg`)
- Does: returns true if the currently playing item looks like it supports time-synced lyrics. It returns false when there is no playing item, when `duration` is nil, when the item's radio station `type` is 4 or its `subtype` is 1. Otherwise it returns true. The radio-station branch uses the section's metadata object (IndexPath built from the tracklist section index).
- Fields r/w: none written. Reads through the item, section and metadata objects.
- Calls out: objc_stub::playingItem, objc_stub::duration (Optional tag byte; value 1 treated as nil, inferred), objc_stub::FUN_101023240 and FUN_1010208e0 (tracklist and data-source accessors, inferred), __s10Foundation9IndexPathV36_unconditionallyBridgeFromObjectiveC... (IndexPath bridging), IndexPath.section getter, objc_stub::sectionAtIndex:, objc_stub::metadataObject, objc_stub::innermostModelObject, _swift_dynamicCastObjCClass to MPModelRadioStation, objc_stub::type, objc_stub::subtype, IndexPath metadata calls (FUN_10xxxx-style, via function-pointer table), __chkstk_darwin.
- Values: radio-station `type == 4` returns false; `subtype == 1` returns false.
- Unsure: meaning of radio-station type 4 and subtype 1. The `duration`-nil check is the Optional tag reading.

## 0x100ccf930 MusicCore DeviceCapabilities.supportsHighFrameRateLyricsBackground (unsafeMutableAddressor)
- Does: lazily initializes the static storage for `supportsHighFrameRateLyricsBackground` (swift_once), then returns its address.
- Calls out: _swift_once with FUN_100ccf824 (initializer).

## 0x100ccf980 MusicCore DeviceCapabilities.supportsHighFrameRateLyricsBackground (getter)
- Trivial getter: calls the once-wrapper FUN_100086fc4 with the once token, storage, and FUN_100ccf824 initializer.
- Unsure: what the flag enables. Name suggests a high frame-rate lyrics background (from name).

## 0x100e68518 LyricsX SyncedLyricsLineLayer.Glyph.GlyphLayer::initWithCoder:
- Does: sets `currentAnimators` to the empty array storage, then fails with a Swift fatal error ("Fatal error", LyricsX/Glyph.swift line 19, column 92). Initwithcoder is unsupported.
- Fields r/w: w `currentAnimators`.
- Calls out: __ss17_assertionFailure...

## 0x100e69540 LyricsX SyncedLyricsLineLayer.Glyph.GlyphLayer::.cxx_destruct
- Does: releases `currentAnimators` (bridge object).
- Calls out: _swift_bridgeObjectRelease.

## 0x100e6c604 LyricsX SyncedLyricsLineLayer.Line.LineLayer::initWithLayer:
- Does: retains the layer AnyObject, bridges it to Swift Any, releases, then calls FUN_100e6c408.
- Calls out: _swift_unknownObjectRetain/Release, __ss018_bridgeAnyObjectToB0..., FUN_100e6c408.

## 0x100e6c654 LyricsX SyncedLyricsLineLayer.Line.LineLayer::initWithCoder:
- Does: sets `backgroundColorLayer` and `gradientLayer` to nil, then fails with a Swift fatal error ("LyricsX/Line.swift" line 18, column 428). Unsupported.
- Fields r/w: w `backgroundColorLayer`, w `gradientLayer` (both 0).
- Calls out: __ss17_assertionFailure...

## 0x100e6c7d8 LyricsX SyncedLyricsLineLayer.Line.LineLayer::layoutSublayers
- Does: calls FUN_100e6c6c8().
- Calls out: FUN_100e6c6c8.

## 0x100e6c820 LyricsX SyncedLyricsLineLayer.Line.LineLayer::init
- Unavailable init. Reports an unimplemented initializer for "LyricsX.LineLayer", "init()". Does not return.

## 0x100e6c8a0 LyricsX SyncedLyricsLineLayer.Line.LineLayer::.cxx_destruct
- Does: destroys `specs` via FUN_100e6cbb8.
- Calls out: FUN_100e6cbb8, _objc_release_x8.

## 0x100e6f78c LyricsX SyncedLyricsLineLayer.SBS_TextContentLayer.TextLayer::initWithLayer:
- Does: same bridging pattern as LineLayer.initWithLayer:, then calls FUN_100e6f180.
- Calls out: FUN_100e6f180, __ss018_bridgeAnyObjectToB0..., _swift_unknownObject Retain/Release.

## 0x100e6f7dc LyricsX SyncedLyricsLineLayer.SBS_TextContentLayer.TextLayer::initWithCoder:
- Does: calls FUN_100e88670(self).
- Calls out: FUN_100e88670.

## 0x100e6fc04 LyricsX SyncedLyricsLineLayer.SBS_TextContentLayer.TextLayer::layoutSublayers
- Does: calls FUN_100e6fae0().
- Calls out: FUN_100e6fae0.

## 0x100e83838 LyricsX SyncedLyricsLineLayer.SBS_TextContentLayer.TextLayer::init
- Unavailable init. Reports an unimplemented initializer for "LyricsX.TextLayer", "init()". Does not return.

## 0x100e83a5c LyricsX SyncedLyricsLineLayer.SBS_TextContentLayer.TextLayer::.cxx_destruct
- Does: tears down the text layer's ivars.
- Fields r/w: releases bridge strings `text` (+8), `words`, `transliteratedText` (+8), `transliteratedWords`, `translatedText` (+8). Destroys `language`, `translationLanguage`, `transliterationLanguage` (FUN_1000f5e60, language-enum metadata DAT_101467ee0/DAT_101153cd0). Calls FUN_100e6cbb8 on `specs`. Releases `currentAnimators`, `capabilities`, `adjustedText` (+8). Calls FUN_100e83f90 on `pendingTranslationUpdate` (five words). Releases `textKitManager` (swift_release with 0 arg) and `textContainer`. Calls FUN_100e83fa0 on `textLayoutDiffMetadata` (12 words). Releases `lineBreakAdjustmentCountMap`.
- Calls out: _swift_bridgeObjectRelease, FUN_1000f5e60, FUN_100e6cbb8, FUN_100e83f90, FUN_100e83fa0, _swift_release_x8.

## 0x100e8a49c LyricsX SyncedLyricsLineLayer.Syllable.SyllableContainerLayer::initWithLayer:
- Does: same bridging pattern, then calls FUN_100e8a320.
- Calls out: FUN_100e8a320.

## 0x100e8a4ec LyricsX SyncedLyricsLineLayer.Syllable.SyllableContainerLayer::initWithCoder:
- Does: fails with a Swift fatal error ("LyricsX/Syllable.swift" line 22, column 135). Unsupported.

## 0x100e8a548 LyricsX SyncedLyricsLineLayer.Syllable.SyllableContainerLayer::init
- Unavailable init. Reports an unimplemented initializer for "LyricsX.SyllableContainerLayer", "init()". Does not return.

## 0x100e8a5a0 LyricsX SyncedLyricsLineLayer.Syllable.SyllableContainerLayer::.cxx_destruct
- Does: empty (returns immediately). No ivars to tear down.

## 0x100e8a968 LyricsX SyncedLyricsLineLayer.Syllable.SyllableLayer::initWithCoder:
- Does: fails with a Swift fatal error ("LyricsX/Syllable.swift" line 22, column 186). Unsupported.

## 0x100e8b1cc LyricsX SyncedLyricsLineLayer.TextContainer.TextContainerLayer::init
- Does: calls `[super init]` with super class from `_swift_getObjectType`.
- Calls out: _objc_msgSendSuper2 "init", _swift_getObjectType.

## 0x100e8b20c LyricsX SyncedLyricsLineLayer.TextContainer.TextContainerLayer::initWithLayer:
- Does: bridges the layer to Swift Any and back to ObjC, then calls `[super initWithLayer:]`, then releases the temporaries via FUN_100008748.
- Calls out: FUN_10000ab18, FUN_100008748, __ss27_bridgeAnythingToObjectiveC..., _objc_msgSendSuper2 "initWithLayer:", _swift_getObjectType.

## 0x100e8b2ac LyricsX SyncedLyricsLineLayer.TextContainer.TextContainerLayer::initWithCoder:
- Does: calls `[super initWithCoder:]`.
- Calls out: _objc_msgSendSuper2 "initWithCoder:", _swift_getObjectType.

## 0x100e8df34 LyricsX SyncedLyricsLineLayer.Word.WordLayer::init
- Does: calls `[super init]`.
- Calls out: _objc_msgSendSuper2 "init", _swift_getObjectType.

## 0x100e8df74 LyricsX SyncedLyricsLineLayer.Word.WordLayer::initWithLayer:
- Does: same pattern as TextContainerLayer.initWithLayer:, using `[super initWithLayer:]` and FUN_100008748 cleanup.
- Calls out: FUN_10000ab18, FUN_100008748, _objc_msgSendSuper2 "initWithLayer:".

## 0x100e8e014 LyricsX SyncedLyricsLineLayer.Word.WordLayer::initWithCoder:
- Does: calls `[super initWithCoder:]`.
- Calls out: _objc_msgSendSuper2 "initWithCoder:".

## 0x100e9dab0 LyricsX SyncedLyricsLineLayer::initWithLayer:
- Does: bridges the layer to Swift Any and calls FUN_100e9d5c4.
- Calls out: FUN_100e9d5c4, __ss018_bridgeAnyObjectToB0..., _swift_unknownObjectRetain/Release.

## 0x100e9db00 LyricsX SyncedLyricsLineLayer::initWithCoder:
- Does: calls FUN_100ea48bc(self).
- Calls out: FUN_100ea48bc.

## 0x100e9dc48 LyricsX SyncedLyricsLineLayer::layoutSublayers
- Does: calls FUN_100e9db28().
- Calls out: FUN_100e9db28.

## 0x100ea3b68 LyricsX SyncedLyricsLineLayer::init
- Unavailable init. Reports an unimplemented initializer for "LyricsX.SyncedLyricsLineLayer", "init()". Does not return.

## 0x100ea3c84 LyricsX SyncedLyricsLineLayer::.cxx_destruct
- Does: tears down ivars.
- Fields r/w: destroys `specs` (FUN_100e6cbb8), releases `line` (FUN_100008748), destroys `transliteratedLine` and `translatedLine` (FUN_1000f5e60 with string/optional metadata).
- Calls out: FUN_100e6cbb8, FUN_100008748, FUN_1000f5e60, _objc_release.

## 0x100ea3f90 LyricsX SyncedLyricsLineAccessibilityElement::init
- Unavailable init. Reports an unimplemented initializer for "LyricsX.SyncedLyricsLineAccessibilityElement", "init()". Does not return.

## 0x100ea4010 LyricsX SyncedLyricsLineAccessibilityElement::.cxx_destruct
- Does: tears down ivars.
- Fields r/w: releases the bridge string `label` (+8), weak-destroys `containerLayer` (swift_unknownObjectWeakDestroy), releases `frameProvider` (+8).
- Calls out: _swift_bridgeObjectRelease, _swift_unknownObjectWeakDestroy, _swift_release.

## 0x100ee1fd4 LyricsX SyncedLyricsLineView::isHighlighted
- Does: returns `[super isHighlighted]`, with the super class from FUN_100ee29d4.
- Calls out: FUN_100ee29d4, _objc_msgSendSuper2 "isHighlighted".

## Summary

Classes covered (about 80 functions):
- Music.MusicNowPlayingLyricsViewController (nowPlaying, containerSize, dealloc, view lifecycle, network reachability, animation controller).
- Music.StaticLyricsViewController and Music.StaticLyricsContentViewController (view lifecycle, unavailable initWithNibName:bundle:, ivar teardown, isVisible flag).
- Music.MusicNowPlayingLyricsTranslationButton (accessibility flags, rounded corners, context-menu delegate forwarding, ivar teardown).
- Music.MusicLyricsBackgroundView (initWithFrame:, didMoveToWindow, ivar teardown).
- MusicCore: ModelObjectBackedStoreItemMetadata.hasTimeSyncedLyrics, MPCPlayerResponseTracklist.playingItemSupportsTimeSyncedLyrics, DeviceCapabilities.supportsHighFrameRateLyricsBackground.
- LyricsX.SyncedLyricsLineLayer family (GlyphLayer, LineLayer, TextLayer, SyllableContainerLayer, SyllableLayer, TextContainerLayer, WordLayer, SyncedLyricsLineLayer, SyncedLyricsLineAccessibilityElement, SyncedLyricsLineView). Mostly init, initWithCoder, and destructor stubs.

Flows seen:
- Lyrics VC lifecycle: viewDidLoad, viewDidAppear, viewDidDisappear set isVisible (1 on appear, 0 on disappear). Layout and margin-change hooks forward to helper functions.
- Time-synced lyrics gating: MPCPlayerResponseTracklist.playingItemSupportsTimeSyncedLyrics checks the playing item's duration and radio station type/subtype. ModelObjectBackedStoreItemMetadata.hasTimeSyncedLyrics queries MPModelObject via a block callback (inferred).
- Translation button: layoutSubviews rounds the corners to half of the container height (cornerRadius = height * 0.5). Context-menu delegate methods forward to shared helpers.
- Teardown: dealloc unregisters from ICEnvironmentMonitor; many .cxx_destruct functions release Swift ivars.
- Lyrics layer classes are unsupported for initWithCoder (Swift fatal errors) and for plain init (unimplemented-initializer reports).

Most important addresses:
1. 0x10032f9d8 (StaticLyricsViewController::viewDidAppear: sets isVisible = 1)
2. 0x10032fa4c (StaticLyricsViewController::viewDidDisappear: sets isVisible = 0, calls FUN_100330454)
3. 0x10073b07c (TranslationButton::layoutSubviews, cornerRadius = height * 0.5)
4. 0x100c090d8 (playingItemSupportsTimeSyncedLyrics, MusicCore gating logic)
5. 0x100bf4f8c (hasTimeSyncedLyrics, block-based MPModelObject query)
6. 0x100283dcc (MusicNowPlayingLyricsViewController::dealloc, observer teardown)
