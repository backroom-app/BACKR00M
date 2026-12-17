# controls-1

Source: /home/user/ghidra-out/batches/controls-1.c (7512 lines, read in full, 164 function blocks).

Scope notes:
- Classes come from two modules. `_TtC5Music...` names (NowPlayingTransportButton, NowPlayingShuffleButton, NowPlayingRepeatButton, NowPlayingAttributionView, NowPlayingRouteSharePlayTogetherControl, MusicNowPlayingControlsViewController) are Music module. The `$s9MusicCore10NowPlayingO0aB2UIE...` symbols (NowPlayingTrackTitleStackView, its Label/Attributes/Marquee/Action types, the Gliss transition code) are MusicCoreUI module code. Its error strings name it `MusicCoreUI.TrackTitleStackView`. Both are reported here because both are in this batch.
- No CarPlay symbols (MCD*, CPUI*, Car*) appear in this batch.
- Many thin wrappers call `FUN_` bodies that are not in this batch. Those are listed with the FUN_ name and marked "body not in batch".
- No spring, duration, delay or curve constants appear in this batch. Open/close timing lives in other batches.

Layout of Label.Attributes as used by this batch (inferred from the offsets read and written, not from type metadata):
- word0 (+0x00) font, word1 (+0x08) color, word2 (+0x10) isHidden byte,
- word3 (+0x18) marquee.isEnabled byte, word4 (+0x20) marquee.contentGap Double, word5..8 (+0x28..+0x40) marquee.fadeInsets (4 Doubles; order inferred top, leading, bottom, trailing),
- word9..11 (+0x48..+0x58) action (Optional; tag 1 = nil).

---

## 0x1000331c8 _TtC5Music25NowPlayingTransportButton::setEnabled:
- Does: calls super setEnabled:, compares isEnabled before and after, and calls FUN_10041cd00 (tint refresh) only if the value changed.
- Fields: none.
- Calls out: _objc_msgSendSuper2 (setEnabled:, isEnabled), FUN_10003949c (superclass ref), FUN_10041cd00.
- Values: none.

## 0x1000394c0 _TtC5Music25NowPlayingTransportButton::isHighlighted
- Does: forwards to FUN_100033764 (superclass isHighlighted).

## 0x1000394cc _TtC5Music25NowPlayingTransportButton::isEnabled
- Does: forwards to FUN_100033764 (superclass isEnabled).

## 0x100039888 _TtC5Music25NowPlayingTransportButton::intrinsicContentSize
- Does: returns the super intrinsic size with each dimension raised to at least the highlightIndicatorWidth stored value.
- Fields: r highlightIndicatorWidth (Double).
- Calls out: _objc_msgSendSuper2 (intrinsicContentSize), FUN_10003949c.
- Values: no literals; the floor is the ivar.

## 0x100039fb0 _TtC5Music23NowPlayingShuffleButton::tintColorDidChange
- Does: calls super tintColorDidChange, then FUN_10003a02c (refresh selected state, tint and glow).
- Calls out: FUN_10003a008, FUN_10003a02c, _objc_msgSendSuper2.

## 0x10003a2e4 _TtC5Music25NowPlayingTransportButton::tintColorDidChange
- Does: calls super tintColorDidChange, then FUN_10041cd00 (tint refresh).
- Calls out: FUN_10003949c, FUN_10041cd00, _objc_msgSendSuper2.

## 0x10003a33c _TtC5Music22NowPlayingRepeatButton::tintColorDidChange
- Does: calls super tintColorDidChange, then FUN_10003a3b8 (refresh selected state, image, tint and glow).
- Calls out: FUN_10003a394, FUN_10003a3b8, _objc_msgSendSuper2.

## 0x10003ba60 _$s9MusicCore10NowPlayingO0aB2UIE19TrackTitleStackViewCMa (metadata accessor)
- Does: metadata accessor for TrackTitleStackView. Calls FUN_1000057d4 with DAT_101463110.

## 0x10003d7ec NowPlayingTrackTitleStackView::layoutSubviews (thunk)
- Does: calls the Swift layoutSubviews body (0x10003db28). The trap check is pointer-auth only.

## 0x10003db28 TrackTitleStackView.layoutSubviews (Swift body)
- Does: calls super layoutSubviews, then measures the title and subtitle labels one at a time and stacks them. Each label's height is its measured height plus the label's vertical lineOutsets, then adjusted by ascender and descender. The title is skipped when titleAttributes is hidden, and the subtitle when subtitleAttributes is hidden. The stack is then centered in the bounds (width from bounds, height from the two label heights). If `transition` is non-nil the frames go through the transition callback (vtable +0x1a8 on the transition object, then FUN_100dad18c). Otherwise they go through FUN_10003ef40 (label placement). It finishes with FUN_100040630 (fading gradient).
- Fields: r titleAttributes, subtitleAttributes (both via swift_beginAccess), transition, ___lazy_storage___titleLabel, ___lazy_storage___subtitleLabel, containerView (via FUN_10003edfc). Label.view, Label.lineOutsets, Label.text are read through the label objects.
- Calls out: FUN_10003ba80, FUN_10003d834 (title label), FUN_10003ec20 (subtitle label), FUN_10003eb94, FUN_10003edfc, FUN_10003ef40, FUN_100040630, FUN_100dad18c, FUN_100db5494, FUN_1006f7eec, FUN_1006f7f2c, _CGRectGetHeight, _CGRectGetWidth, UIEdgeInsets.vertical (MediaCoreUI), CGRect.centeringAlong(axis:in:), CGRect.applyingLayoutDirection(in:bounds:), objc intrinsicContentSize, sizeThatFits:, ascender, descender, bounds, setFrame:.
- Values: isHidden is compared as byte == 1 (title) and bit 0 (subtitle). 1.79769313486232e+308 (CGFloat greatest finite magnitude) is the unbounded-height sentinel for sizeThatFits. 0.0 is the empty-height floor. centeringAlong axis argument is 2.
- Unsure: the meaning of axis 2 (inferred UIAxis vertical); the sign convention of ascender and descender adjustments (the code does `+ascender` when positive and `-descender` when the sum is positive, taken literally); what the transition callback at vtable +0x1a8 returns.

## 0x100046d8c _TtC5Music25NowPlayingTransportButton::layoutSubviews (thunk)
- Does: calls FUN_100046dd4 (body below).

## 0x10005a094 TrackTitleStackView.subtitleAttributes modify accessor
- Does: begins access on subtitleAttributes and returns the address for in-place mutation.

## 0x10005fd8c TrackTitleStackView.titleAttributes modify accessor
- Does: begins access on titleAttributes and returns the address for in-place mutation.

## 0x100199818 MusicNowPlayingControlsViewController::init
- Does: calls FUN_100198f48 (designated init body, below).

## 0x10019983c MusicNowPlayingControlsViewController::initWithCoder:
- Does: calls FUN_1001cec88. That body builds the same fields and then ends in a fatal-error path, so this init traps (see FUN_1001cec88).

## 0x100199928 MusicNowPlayingControlsViewController::dealloc
- Does: after swift_once on a cached class, calls a function through the vtable at +0x68 of DAT_101427798, then calls super dealloc.
- Calls out: FUN_1001c9ffc (superclass ref), _objc_msgSendSuper2, _swift_once.
- Unsure: the target of the vtable +0x68 call.

## 0x1001999f4 MusicNowPlayingControlsViewController::.cxx_destruct
- Does: releases the stored ivars. Those are delegate (weak), availableMotionData, presentationObserver, musicHapticsToken, specs, frozenViews, artworkViewMask, favoritingUpdate, reactionController, leftButtonConfiguration, playPauseStopButtonConfiguration, rightButtonConfiguration, lyricsButtonStateImages, sharePlayTogetherParticipantsSubscription, playerSubscriptions, artworkDidChangeHandler, contentView (weak), animationData, bindings, playingItemNavigationStyle, transportControlsController, playingItemAudioTraitWatchdog, routeChangedNotificationSubscription, videoOutput, glissandoDataSource.
- Calls out: FUN_10002d600, FUN_1000b93a0, FUN_1000f5e60, FUN_100199ee8, swift release helpers.

## 0x10019a04c MusicNowPlayingControlsViewController::loadView
- Does: calls FUN_100199f7c (body below).

## 0x1001a1c94 MusicNowPlayingControlsViewController::viewDidLoad
- Does: calls FUN_10019a094. Body not in batch.

## 0x1001a201c MusicNowPlayingControlsViewController::viewWillAppear:
- Does: calls FUN_1001a1f68(animated). Body not in batch.

## 0x1001a2070 MusicNowPlayingControlsViewController::viewDidAppear:
- Does: calls super viewDidAppear:(animated), then FUN_1001aa710. Body not in batch.
- Calls out: FUN_1001c9ffc, _objc_msgSendSuper2.

## 0x1001a2320 MusicNowPlayingControlsViewController::didMoveToInterfaceContext:
- Does: calls FUN_1001a20d8. Body not in batch.

## 0x1001a2440 MusicNowPlayingControlsViewController::viewWillDisappear:
- Does: calls FUN_1001a238c(animated). Body not in batch.

## 0x1001a2558 MusicNowPlayingControlsViewController::viewDidDisappear:
- Does: calls FUN_1001a2494(animated). Body not in batch.

## 0x1001a8290 MusicNowPlayingControlsViewController::viewDidLayoutSubviews
- Does: calls FUN_1001a6930. Body not in batch.

## 0x1001a8440 MusicNowPlayingControlsViewController::traitCollectionDidChange:
- Does: calls FUN_1001a82d8(previousTraitCollection). Body not in batch.

## 0x1001ad48c MusicNowPlayingControlsViewController::dismissButton
- Does: returns the dismissButton ivar.

## 0x1001ad49c MusicNowPlayingControlsViewController::setDismissButton:
- Does: stores the dismissButton ivar (strong).

## 0x1001aefdc MusicNowPlayingControlsViewController::updatePlayingItemAudioTraitButton
- Does: calls FUN_1001adf3c. Body not in batch.

## 0x1001af024 MusicNowPlayingControlsViewController::contextButton
- Does: returns the result of FUN_1001af068. Body not in batch.

## 0x1001af820 MusicNowPlayingControlsViewController::favoriteButton
- Does: returns the result of FUN_1001af864. Body not in batch.

## 0x1001b287c MusicNowPlayingControlsViewController::reactionButton
- Does: returns the reactionButton ivar.

## 0x1001b288c MusicNowPlayingControlsViewController::setReactionButton:
- Does: stores the reactionButton ivar (strong).

## 0x1001b3654 MusicNowPlayingControlsViewController::leftButton
- Does: returns the leftButton ivar.

## 0x1001b3664 MusicNowPlayingControlsViewController::setLeftButton:
- Does: stores the leftButton ivar (strong).

## 0x1001b36ac MusicNowPlayingControlsViewController::playPauseStopButton
- Does: returns the playPauseStopButton ivar.

## 0x1001b36bc MusicNowPlayingControlsViewController::setPlayPauseStopButton:
- Does: stores the playPauseStopButton ivar (strong).

## 0x1001b3704 MusicNowPlayingControlsViewController::rightButton
- Does: returns the rightButton ivar.

## 0x1001b3714 MusicNowPlayingControlsViewController::setRightButton:
- Does: stores the rightButton ivar (strong).

## 0x1001b375c MusicNowPlayingControlsViewController::routeLabel
- Does: returns the routeLabel ivar.

## 0x1001b376c MusicNowPlayingControlsViewController::setRouteLabel:
- Does: stores the routeLabel ivar (strong).

## 0x1001b7c70 MusicNowPlayingControlsViewController::setControlsHidden:animated:
- Does: calls FUN_1001b7cd0(hidden, animated, 0, self). Body not in batch.
- Values: third argument is the literal 0.

## 0x1001ba9e4 MusicNowPlayingControlsViewController::gestureRecognizerShouldBegin:
- Does: returns bit 0 of FUN_1001ba8b4(self). Body not in batch.

## 0x1001c6bf0 MusicNowPlayingControlsViewController::accessibilityLyricsButton
- Does: returns the lyricsButton ivar.

## 0x1001c6c00 MusicNowPlayingControlsViewController::accessibilityQueueButton
- Does: returns the queueButton ivar.

## 0x1001c6c10 MusicNowPlayingControlsViewController::accessibilityPlayingItemAudioTraitButton
- Does: returns the playingItemAudioTraitButton ivar.

## 0x1001c6c20 MusicNowPlayingControlsViewController::accessibilityNowPlayingResponse
- Does: returns the nowPlaying ivar.

## 0x1001c6c30 MusicNowPlayingControlsViewController::initWithNibName:bundle:
- Does: calls __swift_stdlib_reportUnimplementedInitializer("Music.NowPlayingControlsViewController", "init(nibName:bundle:)") and traps. This initializer is unavailable.

## 0x1001c6d68 MusicNowPlayingControlsViewController::videoOutput:willBeginFullScreenPresentationWithAnimationCoordinator:
- Does: retains the two arguments, calls FUN_1001c6c64(videoOutput, coordinator), then releases. Body not in batch.

## 0x1001c6fd8 MusicNowPlayingControlsViewController::videoOutput:willEndFullScreenPresentationWithAnimationCoordinator:
- Does: allocates a 0x20-byte context object that captures self and the video output. It builds a stack block with invoke FUN_1001cf83c and copy/dispose FUN_100420708, then calls coordinator animateAlongsideTransition:completion: with that block. The animation itself is in FUN_1001cf83c, which is not in this batch.
- Calls out: _swift_allocObject, __Block_copy, __Block_release, _swift_unknownObjectRetain/Release, objc animateAlongsideTransition:completion:.
- Values: block flags word 0x42000000, not decoded.

## 0x1001c70e8 MusicNowPlayingControlsViewController::videoOutputShouldAutomaticallyDismissAtPictureInPictureStart:
- Does: returns false.

## 0x1001c727c MusicNowPlayingControlsViewController::environmentMonitorDidChangeNetworkReachability:
- Does: calls FUN_1001cf4e8. Body not in batch.

## 0x1001c7af8 MusicNowPlayingControlsViewController::adaptivePresentationStyleForPresentationController:traitCollection:
- Does: returns -1 (0xffffffffffffffff).
- Unsure: inferred to be UIModalPresentationNone.

## 0x10041c758 _TtC5Music25NowPlayingTransportButton::initWithFrame:
- Does: calls FUN_10041c310(frame). Body not in batch.

## 0x10041c77c _TtC5Music25NowPlayingTransportButton::initWithCoder:
- Does: calls FUN_10041cf38. Body not in batch.

## 0x10041c7b0 _TtC5Music25NowPlayingTransportButton::setHighlighted:
- Does: calls super setHighlighted:, then FUN_10041c814. Body not in batch.

## 0x10041cc80 _TtC5Music25NowPlayingTransportButton::setImage:forState:
- Does: calls super setImage:forState:, then FUN_10041cd00 (tint refresh).

## 0x10041ce4c _TtC5Music25NowPlayingTransportButton::.cxx_destruct
- Does: calls FUN_10041cff8 with the packageDefinition ivar's 12 fields (the last one is a byte flag). Releases them.

## 0x100484830 _TtC5Music25NowPlayingAttributionView::initWithFrame:
- Does: calls FUN_10048467c(frame). Body not in batch.

## 0x100484854 _TtC5Music25NowPlayingAttributionView::sizeThatFits:
- Does: computes a fitting size. It subtracts two lazily initialized inset constants from the passed height, measures a child view with sizeThatFits: at width minus a third constant, then returns width as (constant + constant + child width + constant) and returns the passed height unchanged.
- Calls out: FUN_100484560 (child view), objc sizeThatFits:, _swift_once with FUN_1004840c8, FUN_1004840ec, FUN_100484110.
- Values: DAT_1014369f8 (used as a top/bottom pad, applied twice), DAT_101436a08, DAT_101436a18. Their values are not in this batch.
- Unsure: values of the three constants.

## 0x100484984 _TtC5Music25NowPlayingAttributionView::initWithCoder:
- Does: calls FUN_1004850c4. Body not in batch.

## 0x100484c3c _TtC5Music25NowPlayingAttributionView::layoutSubviews
- Does: calls FUN_1004849b8. Body not in batch.

## 0x100484ea0 _TtC5Music25NowPlayingAttributionView::.cxx_destruct
- Does: releases displayName (bridged string) and artworkCachingReference.

## 0x10048d508 _TtC5Music39NowPlayingRouteSharePlayTogetherControl::intrinsicContentSize
- Does: depends on the `style` enum. If its flag byte is not 1, returns UIViewNoIntrinsicMetric. If the payload is nil, returns routeButton's intrinsicContentSize. Otherwise returns a fixed size.
- Fields: r style (flag byte at +8, payload word at +0), routeButton.
- Values: fixed size width 97.0, height 32.0 (0x4058400000000000 and 0x4040000000000000 as written in the code).
- Calls out: objc intrinsicContentSize.

## 0x10048e710 _TtC5Music39NowPlayingRouteSharePlayTogetherControl::initWithFrame:
- Does: calls FUN_10048d71c(frame). Body not in batch.

## 0x10048e7c0 _TtC5Music39NowPlayingRouteSharePlayTogetherControl::layoutSubviews
- Does: calls FUN_10048e734. Body not in batch.

## 0x10048e808 _TtC5Music39NowPlayingRouteSharePlayTogetherControl::hitRect
- Does: returns a CGRect derived from bounds and routeButton's frame, via FUN_100046b80 (body not in batch).
- Calls out: objc bounds, FUN_10101d080 on routeButton.

## 0x10048e8b4 _TtC5Music39NowPlayingRouteSharePlayTogetherControl::hitTest:withEvent:
- Does: when style flag is 1 and payload is nil (routeButton case) and the view does not ignore touch events, it asks FUN_101023420 whether the point hits the route button. If it does, it returns nil. Otherwise it calls super hitTest:withEvent:.
- Calls out: _UIViewIgnoresTouchEvents, objc_stub FUN_101023420, FUN_10048efdc, _objc_msgSendSuper2.

## 0x10048e9bc _TtC5Music39NowPlayingRouteSharePlayTogetherControl::pointInside:withEvent:
- Does: in the routeButton case returns CGRectContainsPoint of the rect from objc_stub FUN_10101d060. Otherwise calls super pointInside:withEvent:.

## 0x10048ee70 _TtC5Music39NowPlayingRouteSharePlayTogetherControl::sizeThatFits:
- Does: width comes from FUN_10048ed48(width, self). Height is returned unchanged.

## 0x10048eec4 _TtC5Music39NowPlayingRouteSharePlayTogetherControl::initWithCoder:
- Does: calls FUN_10048f010. Body not in batch.

## 0x10048ef20 _TtC5Music39NowPlayingRouteSharePlayTogetherControl::.cxx_destruct
- Does: releases inactiveStyleConstraints, activeStyleConstraints and routeOnlyStyleConstraints (bridged arrays).

## 0x100787744 _TtC5Music23NowPlayingShuffleButton::initWithFrame:
- Does: calls FUN_1007874e4(frame). Body not in batch.

## 0x100787768 _TtC5Music23NowPlayingShuffleButton::initWithCoder:
- Does: calls FUN_1007878d0. Body not in batch.

## 0x10078779c _TtC5Music23NowPlayingShuffleButton::accessibilityShuffleType
- Does: returns the shuffleType ivar (Int).

## 0x100787840 _TtC5Music23NowPlayingShuffleButton::.cxx_destruct
- Does: trap check only; no ivar release shown.

## 0x100933990 _TtC5Music22NowPlayingRepeatButton::initWithFrame:
- Does: calls FUN_100933710(frame). Body not in batch.

## 0x1009339b4 _TtC5Music22NowPlayingRepeatButton::initWithCoder:
- Does: calls FUN_100933b1c. Body not in batch.

## 0x1009339e8 _TtC5Music22NowPlayingRepeatButton::accessibilityRepeatType
- Does: returns the repeatType ivar (Int).

## 0x100933a8c _TtC5Music22NowPlayingRepeatButton::.cxx_destruct
- Does: trap check only.

## 0x100c57b08 MusicCoreUI TrackTitleStackView.Label.Attributes.color getter
- Does: returns the color word (+0x08).

## 0x100ce5ef4 TrackTitleStackView.metadata default initializer (vpfi)
- Does: gets the default TrackMetadata and passes it to FUN_10005470c.
- Calls out: a static TrackMetadata default accessor (name suffix suggests an empty default; inferred), FUN_10005470c (body not in batch).

## 0x100ce5f2c TrackTitleStackView.titleAttributes default initializer (vpfi)
- Does: builds the default title Label.Attributes. Font is UIFont.preferredFont(forTextStyle:) with the subheadline style, color is UIColor.labelColor, isHidden is false, marquee is disabled, action is nil.
- Calls out: objc UIFont preferredFont(forTextStyle:) (PTR__UIFontTextStyleSubheadline), objc labelColor, NSDirectionalEdgeInsetsZero (copied into words 5..8), FUN_10003ba80, FUN_10003eb94.
- Values: word4 (contentGap) = 32.0 (0x4040000000000000). word3 (marquee.isEnabled) = 0. word5..8 = NSDirectionalEdgeInsetsZero. word9 = 1 (nil action tag). word2 (isHidden) = 0.
- Unsure: word4 is inferred to be contentGap because the Marquee layout is inferred.

## 0x100ce6020 TrackTitleStackView.subtitleAttributes default initializer (vpfi)
- Does: builds the default subtitle Label.Attributes. Font is UIFont.preferredFont(forTextStyle:) with the footnote style, color is UIColor.secondaryLabelColor.
- Values: same defaults as the title (word4 = 32.0, marquee disabled, zero insets, nil action).
- Calls out: PTR__UIFontTextStyleFootnote, objc secondaryLabelColor, FUN_10003ba80, FUN_10003eb94.

## 0x100ce6114 TrackTitleStackView.Label.Attributes.action default (vpfi)
- Does: returns the Optional action nil tag (1).

## 0x100ce6124 TrackTitleStackView.Label.text default (vpfi)
- Does: calls FUN_100ce6940 with the TrackMetadata.StringKind metatype. Body not in batch.

## 0x100ce8544 TrackTitleStackView.Label.lineOutsets default (vpfi)
- Does: returns UIEdgeInsetsZero.

## 0x100dac6d8 TrackTitleStackView.init() (Swift body)
- Does: initializes all stored properties, then calls super initWithFrame:(0,0,0,0) and sets up the two labels' views.
- Fields: w metadata (default), debugIdentifier (nil), titleAttributes (defaults, font subheadline, labelColor), subtitleAttributes (defaults, font footnote, secondaryLabelColor), lazy-storage ivars containerView, titleLabel, subtitleLabel, fadingGradientLayer, transition (all nil).
- Calls out: FUN_100db4270, FUN_100db3e78 (Label create), objc_msgSendSuper2 (initWithFrame:), FUN_10003d834, FUN_10003ec20, FUN_10003ba80, FUN_10003eb94, FUN_101016c00 (view set-up, body not in batch), UIFont preferredFont, labelColor, secondaryLabelColor.
- Values: as in the two default initializers above.

## 0x100dac9a0 NowPlayingTrackTitleStackView::init
- Does: calls the Swift init body (0x100dac6d8).

## 0x100dac9c4 TrackTitleStackView.init(titleAttributes:subtitleAttributes:) allocating
- Does: allocates the object, calls FUN_100db3e78 (designated init), then releases both argument copies.

## 0x100daca20 TrackTitleStackView.init(titleAttributes:subtitleAttributes:) designated
- Does: calls FUN_100db3e78, then releases both argument copies.

## 0x100daca68 NowPlayingTrackTitleStackView::initWithCoder:
- Does: calls FUN_100db4338. Body not in batch.

## 0x100daca90 TrackTitleStackView.setMetadata(_:)
- Does: copies the incoming TrackMetadata into self.metadata (FUN_100db4214, under swift_beginAccess). Then it writes the title and subtitle text. Title text is read from the metadata string-kind field at offset 0x18 and subtitle from offset 0x1c, and each is written into the matching label's Label.text (FUN_100db42d0), with FUN_100db1b64 and FUN_1000f5e60 for the copies.
- Fields: w metadata, w label.text (via the titleLabel and subtitleLabel objects). r the TrackMetadata field offsets.
- Calls out: FUN_100005760, FUN_10003d834, FUN_10003ec20, FUN_100112ac4, FUN_100db42d0, FUN_100db4270, FUN_100db1b64, FUN_1000f5e60, FUN_1000f5e60, _swift_beginAccess, _swift_endAccess, objc_stub::setNeedsLayout (not on this path).
- Values: none literal.

## 0x100dacd68 TrackTitleStackView.metadata getter
- Does: returns a copy of metadata (FUN_100db4270, under swift_beginAccess).

## 0x100dacdd8 TrackTitleStackView.debugIdentifier getter
- Does: returns the debugIdentifier String? (retain).

## 0x100dace30 TrackTitleStackView.debugIdentifier setter
- Does: stores debugIdentifier and releases the old string.

## 0x100dace90 TrackTitleStackView.debugIdentifier modify accessor
- Does: begins access and returns the end accessor.

## 0x100dacef4 MusicCoreUI TrackTitleStackView.Label.Attributes.Marquee init(isEnabled:contentGap:fadeInsets:)
- Does: stores isEnabled as a byte at +0, contentGap at +8, and four fadeInsets Doubles at +0x10 through +0x28.

## 0x100dacf08 MusicCoreUI TrackTitleStackView.Label.Attributes init(font:color:isHidden:marquee:action:)
- Does: stores font (+0x00), color (+0x08), isHidden (+0x10), the marquee struct (+0x18 through +0x40), and action (+0x48 through +0x58). Each store goes through FUN_10003ba80 and FUN_10003eb94.

## 0x100dacfe0 TrackTitleStackView.titleAttributes getter
- Does: calls FUN_100dad018 (copy-out). Body not in batch.

## 0x100dacfec TrackTitleStackView.titleAttributes setter
- Does: calls FUN_100dad0cc(new, self, FUN_10005c8ac). Body not in batch.

## 0x100dad00c TrackTitleStackView.subtitleAttributes getter
- Does: calls FUN_100dad018. Body not in batch.

## 0x100dad0ac TrackTitleStackView.subtitleAttributes setter
- Does: calls FUN_100dad0cc(new, self, FUN_100057dd4). Body not in batch.

## 0x100dadf44 NowPlayingTrackTitleStackView::intrinsicContentSize (thunk)
- Does: calls the Swift intrinsicContentSize getter (0x100dadf88).

## 0x100dadf88 TrackTitleStackView.intrinsicContentSize getter (Swift body)
- Does: for each of title and subtitle, unless hidden: the label's height is its sizeThatFits: height, or its intrinsicContentSize when the bounds height is zero or the sentinel. Returns the larger of the two.
- Fields: r titleAttributes, subtitleAttributes (isHidden byte at +0x10).
- Calls out: FUN_10003d834, FUN_10003ec20, FUN_10003f5ec, FUN_10003fde0, _CGRectGetHeight, objc intrinsicContentSize, sizeThatFits:.
- Values: 1.79769313486232e+308 sentinel as above.
- Unsure: the returned value lands in the CGSize width slot in this decompile (d0), and the height slot is unset (in_d1). This may be a decompiler artifact.

## 0x100dae1c8 TrackTitleStackView.sizeThatFits(_:) (MusicCoreUI thunk)
- Does: calls objc intrinsicContentSize.

## 0x100dae1d0 NowPlayingTrackTitleStackView::sizeThatFits: (thunk)
- Does: sends intrinsicContentSize to self and ignores the size argument.

## 0x100dae668 TrackTitleStackView.transitionContext(to:direction:)
- Does: builds the transition context for a change of metadata. It compares the current and destination metadata (TrackMetadata ==) and the StringKind enums. It creates new Label objects with FUN_100db3bb8 for the title and subtitle when their text changes, and returns two words (the context pointer and a second value).
- Fields: r/w metadata, titleAttributes, subtitleAttributes, transition, the label lazy storage.
- Calls out: FUN_10003d834, FUN_10003ec20, FUN_100db3bb8, FUN_100db4270, FUN_100db53dc, FUN_100db543c, FUN_100112ac4, FUN_1000f5e60, FUN_1006f7f2c, TrackMetadata ==, StringKind derived ==, swift allocation.
- Unsure: the exact return semantics, and which branch is the common one.

## 0x100dae66c TrackTitleStackView.transitionWillBegin(_:)
- Does: stores the transition, sets containerView.clipsToBounds to (transition != nil), calls setNeedsLayout, then calls the transition's vtable +0x1a8 on the gliss coordinator.
- Fields: w transition, containerView. r titleAttributes, subtitleAttributes, transition.
- Calls out: FUN_10003edfc, objc setClipsToBounds:, objc setNeedsLayout, FUN_100db5494, FUN_1006f7eec, FUN_1006f7f2c, swift retain/release helpers.
- Values: none literal.

## 0x100dae8e0 TrackTitleStackView.transitionDidEnd(_:)
- Does: the largest body in the batch. It reads the destination and current metadata, rebuilds title and subtitle label objects, and sets their views to alpha 1.0 when the text is non-nil. On the path where the transition is cleared, it sets transition to nil and sets containerView.clipsToBounds to false. It then calls setNeedsLayout and runs the layout and label placement helpers.
- Fields: w transition (cleared to nil on one path), w ___lazy_storage___titleLabel, ___lazy_storage___subtitleLabel, metadata. r titleAttributes, subtitleAttributes.
- Calls out: objc setAlpha:, setClipsToBounds:, setNeedsLayout, FUN_100dae1d4, FUN_100dae380 (not in batch), FUN_100db0504, FUN_100db1b64, FUN_100db4270, FUN_100db42d0, FUN_100db53dc, FUN_100db543c, FUN_100db5494, FUN_10003ec20, FUN_10003d834, FUN_10005916c, swift retain/release helpers, UUID accessor.
- Values: setAlpha:1.0 (0x3ff0000000000000) on the title and subtitle label views.
- Unsure: which path is usual at run time.

## 0x100db06d4 TrackTitleStackView.adopt(_:from:)
- Does: stores the incoming metadata into self.metadata (FUN_100db4214). If from is nil, it writes the title and subtitle text (same offsets as setMetadata) and calls setNeedsLayout. Otherwise it does nothing more.
- Calls out: FUN_100005760, FUN_10003d834, FUN_10003ec20, FUN_100112ac4, FUN_100db42d0, FUN_100db1b64, FUN_1000f5e60, objc setNeedsLayout.

## 0x100db0ae0 NowPlayingTrackTitleStackView::accessibilityTitleLabelText
- Does: calls FUN_100db0b28(self, FUN_100db0af8). Body not in batch.

## 0x100db0b10 NowPlayingTrackTitleStackView::accessibilitySubtitleLabelText
- Does: calls FUN_100db0b28(self, FUN_100db0ba8). Body not in batch.

## 0x100db0ebc NowPlayingTrackTitleStackView::initWithFrame:
- Does: calls __swift_stdlib_reportUnimplementedInitializer("MusicCoreUI.TrackTitleStackView", "init(frame:)") and traps. Unavailable initializer.

## 0x100db0eec TrackTitleStackView deinit
- Does: calls the metadata accessor and then objc dealloc on super.

## 0x100db0f24 NowPlayingTrackTitleStackView::.cxx_destruct
- Does: releases metadata (FUN_100db543c), the debugIdentifier string, both attribute structs (FUN_10003fde0 on font, color and action), the lazy-storage titleLabel and subtitleLabel, and transition.

## 0x100db1074 TrackTitleStackView.transitionWillBegin thunk
- Does: calls the Swift transitionWillBegin body (0x100dae66c).

## 0x100db1078 TrackTitleStackView.transitionDidEnd thunk
- Does: calls the Swift transitionDidEnd body (0x100dae8e0).

## 0x100db107c TrackTitleStackView.adopt thunk
- Does: calls the Swift adopt body (0x100db06d4).

## 0x100db1080 Label.Attributes.marquee getter
- Does: copies the Marquee struct out (isEnabled, contentGap, fadeInsets) from the Attributes object.

## 0x100db10a0 Label.Attributes.action getter
- Does: copies the Optional Action out (words 9..11) and retains it (FUN_10003f5ec).

## 0x100db10e8 Label.Attributes.action setter
- Does: releases the old action (FUN_10003fde0) and stores the new one.

## 0x100db112c Label.Attributes.Marquee.fadeInsets getter
- Does: reads an 8-byte value at Marquee +0x10 (word 2 of Marquee).
- Unsure: the full 4-Double NSDirectionalEdgeInsets value is not fully captured in this decompile.

## 0x100db1138 Label.Attributes.Marquee.fadeInsets setter
- Does: stores four words at Marquee +0x10 through +0x28.

## 0x100db1144 Label.Attributes.Marquee __derived_struct_equals
- Does: compares isEnabled, contentGap and the four fadeInsets Doubles. NaN values are never equal.

## 0x100db11f0 Label.Attributes.Action init(primary:menu:disabledColor:)
- Does: returns its two arguments (primary UIAction, menu UIMenu) as the Action value.
- Unsure: the disabledColor argument is not used in the body shown.

## 0x100db1224 Label.Attributes.Action.menu getter
- Does: returns the menu word.

## 0x100db124c Label.Attributes.Action __derived_struct_equals
- Does: compares primary (UIAction), menu (UIMenu), and disabledColor (UIColor) by NSObject ==, with nil handling.

## 0x100db126c Label.Attributes.update(_:)
- Does: calls the closure argument.

## 0x100db129c Label.Attributes __derived_struct_equals
- Does: compares font and color by NSObject ==, then isHidden, then the marquee words and contentGap (4 + 1 Doubles, with a NEON min reduction), then the action (tag 1 for nil, else FUN_100db35ac).

## 0x100db3048 MusicCoreUI TrackTitleStackView.Label deinit (Cfd)
- Does: releases the label's attribute action (FUN_10003fde0) and the text (FUN_1000f5e60).

## 0x100db30dc MusicCoreUI TrackTitleStackView.Label deallocating deinit (CfD)
- Does: same releases as the Cfd body, then swift_deallocClassInstance on the content view kind.

## 0x100db55fc TrackTitleStackView.TransitionContext metadata accessor
- Does: returns metadata 0x10136a540.

## 0x100db5614 TrackTitleStackView.Label metadata accessor
- Does: calls FUN_1000057d4 with DAT_101463148.

## 0x100db570c Label.Attributes metadata accessor
- Does: returns metadata 0x10136a5c0.

## 0x100db57c0 Label.Attributes.Marquee metadata accessor
- Does: returns metadata 0x10136a650.

## 0x100db57d0 Label.Attributes.Action metadata accessor
- Does: returns metadata 0x10136a6d8.

## 0x1010029b0 MusicCoreUI TrackTitleStackView.init(frame:)
- Does: calls __swift_stdlib_reportUnimplementedInitializer("MusicCoreUI.TrackTitleStackView", "init(frame:)") and traps.

---

## 0x10003949c FUN_10003949c (helper, level 1)
- Does: returns the class reference for NowPlayingTransportButton (0x1013fa6e0), inferred from its callers.

## 0x10041cd00 FUN_10041cd00 (transport button tint refresh)
- Does: sets the imageView tint color. If the button is disabled, the tint is the button's tintColor at alpha 0.5. It also sets a state flag from !isEnabled (FUN_10102c160), and when packageView is set it calls the view's vtable +0xd8 with the tint.
- Calls out: objc isEnabled, tintColor, colorWithAlphaComponent:, imageView, setTintColor:, FUN_10102c160.
- Values: disabled alpha 0.5 (0x3fe0000000000000).

## 0x100033764 FUN_100033764 (superclass trampoline)
- Does: calls objc_msgSendSuper2 with the selector stored at the given pointer (used by isEnabled and isHighlighted).

## 0x10003a008 FUN_10003a008 (class reference)
- Does: returns the class reference for NowPlayingShuffleButton (0x101402290), inferred from callers.

## 0x10003a02c FUN_10003a02c (shuffle button state and glow)
- Does: fatal-errors if shuffleType is greater than 2. Otherwise it sets selected when bit (shuffleType) of the constant 6 is set, which means types 1 and 2 are selected and type 0 is not. Tint is selectedColor when selected, else defaultColor. When selected and isGlowEnabled, shadowOpacity is 0.4 if the trait condition holds, else 0. Shadow color is white, shadowOffset (0, 0), shadowRadius 6.0.
- Fields: r shuffleType, selectedColor, defaultColor, isGlowEnabled.
- Calls out: objc setSelected:, isSelected, setTintColor:, traitCollection, UIColor.whiteColor, CGColor, layer, setShadowColor:, setShadowOpacity:, setShadowOffset:, setShadowRadius:, FUN_10003a688 (trait helper), swift string/assertion helpers.
- Values: shadowOpacity 0.4 (float 0x3ecccccd); shadowRadius 6.0 (0x4018000000000000); shadowOffset (0, 0); shadowColor white; shadowOpacity 0 otherwise.
- Unsure: what the trait condition checks (DAT_10131a360 value comparison; inferred dark appearance).

## 0x10003a3b8 FUN_10003a3b8 (repeat button state, image and glow)
- Does: fatal-errors if repeatType is greater than 2 (NowPlayingRepeatButton.swift). Otherwise sets selected as in the shuffle body (constant 6), sets the image from FUN_10003a6dc(repeatType) for state 0, tint is selectedColor when selected else defaultColor, and shadow state as in the shuffle body. Glow opacity is only non-zero when selected and isGlowEnabled.
- Fields: r repeatType, selectedColor, defaultColor, isGlowEnabled.
- Calls out: objc setSelected:, setImage:forState:, isSelected, setTintColor:, traitCollection, UIColor.whiteColor, layer, setShadowColor:, setShadowOpacity:, setShadowOffset:, setShadowRadius:, FUN_10003a688, FUN_10003a6dc, FUN_1000f3da4.
- Values: same as shuffle (0.4 / 6.0 / (0,0) / white), with 0 otherwise.
- Unsure: same trait condition as shuffle.

## 0x10003a394 FUN_10003a394 (class reference)
- Does: returns the class reference for NowPlayingRepeatButton (0x101405fc0), inferred from callers.

## 0x1000057d4 FUN_1000057d4 (singleton metadata helper)
- Does: if the cache word is zero, calls swift_getSingletonMetadata.

## 0x100db5494 FUN_100db5494 (witness table helper)
- Does: if the cache word is zero, gets metadata (0xff) and calls swift_getWitnessTable, then stores the result.

## 0x1006f7f2c FUN_1006f7f2c (release helper)
- Does: if param is nonzero, releases it and then releases param_2.

## 0x10003ef40 FUN_10003ef40 (label placement helper)
- Does: places the title and subtitle labels in the container. For each label it computes its frame from the rect and the label's lineOutsets, using heights from sizeThatFits: (or intrinsicContentSize when the height is zero or the sentinel). Heights are stacked, the block is centered vertically (centeringAlong axis 2) and laid out with applyingLayoutDirection. The result is converted with convertRect:toCoordinateSpace: into the container's coordinates, then set as untransformedFrame. Each label view is added to containerView only if its superview is not already the container. Sentinel 1.79769313486232e+308 is used. Layout values are read from the attribute structs (isHidden at +0x10).
- Fields: r titleAttributes, subtitleAttributes, containerView (lazy), label views.
- Calls out: objc sizeThatFits:, intrinsicContentSize, convertRect:toCoordinateSpace:, superview, addSubview:, untransformedFrame setter (MusicUtilities), CGRect.centeringAlong, applyingLayoutDirection, offset(by:), CGRectGetMinY, CGRectGetMaxY, CGRectGetHeight, CGRectGetWidth, UIEdgeInsets.vertical.
- Unsure: the exact axis meaning of the centering call (inferred vertical).

## 0x10003ba80 FUN_10003ba80 (copy helper)
- Does: calls swift value witness initWithCopy.

## 0x100dad18c FUN_100dad18c (transition frame application)
- Does: gets the gliss transition outputs for the origin and destination rects (GlissTransition.outputs(in:origin:destination:)), applies them to title and subtitle label views (setAlpha: with a value passed in by the caller, FUN_10102c3c0 for frames), and places each label via FUN_10003ef40.
- Calls out: FUN_10003ef40, FUN_1006f7eec, FUN_1006f7f2c, FUN_100db5494, FUN_100db5a1c, FUN_100db5a74, objc bounds, setAlpha:, FUN_10102c3c0.
- Unsure: the alpha value comes from the caller (no literal here).

## 0x10003d834 FUN_10003d834 (lazy title label getter)
- Does: returns the lazily created title Label, creating it once from titleAttributes and metadata.title (FUN_100db3bb8), and stores it in ___lazy_storage___titleLabel.
- Fields: r/w ___lazy_storage___titleLabel, titleAttributes, metadata.
- Calls out: FUN_100005760, FUN_10003ba80, FUN_10003eb94, FUN_100db3bb8, FUN_100db4270, swift_allocObject, swift_beginAccess.

## 0x1006f7eec FUN_1006f7eec (retain helper)
- Does: if param is nonzero, calls swift_retain.

## 0x10003edfc FUN_10003edfc (lazy containerView getter)
- Does: creates the containerView once: UIView(frame: bounds), backgroundColor clearColor, added as a subview of self, and stored in containerView.
- Fields: r/w containerView.
- Calls out: objc bounds, UIView initWithFrame:, setBackgroundColor:, UIColor.clearColor, addSubview:.

## 0x10003ec20 FUN_10003ec20 (lazy subtitle label getter)
- Does: returns the lazily created subtitle Label, creating it once from subtitleAttributes and metadata.subtitle (offset 0x1c), and stores it in ___lazy_storage___subtitleLabel.
- Fields: r/w ___lazy_storage___subtitleLabel, subtitleAttributes, metadata.
- Calls out: FUN_100005760, FUN_10003ba80, FUN_10003eb94, FUN_100112ac4, FUN_100db3bb8, swift_allocObject.

## 0x10003eb94 FUN_10003eb94 (destroy helper)
- Does: calls swift value witness destroy.

## 0x100040630 FUN_100040630 (fading gradient mask)
- Does: when transition is non-nil, creates or updates fadingGradientLayer (a CAGradientLayer). With CA actions disabled, it sets colors [black, clear, clear, black] (CGColors), locations [0.0, f, 1 - f, 1.0] where f = min(titleAttributes word6, subtitleAttributes word6) / bounds.width, startPoint (0, 0.5), endPoint (1, 0.5), bounds and position (mid-x, mid-y), and compositingFilter kCAFilterDestOut. When transition is nil it removes the layer and clears the stored reference.
- Fields: r/w fadingGradientLayer, transition, titleAttributes, subtitleAttributes (word6 = offset 0x30).
- Calls out: CATransaction disableActions/setDisableActions:, CAGradientLayer init, UIColor.blackColor, clearColor, CGColor, setColors:, setCompositingFilter:, NSNumber initWithDouble:, setLocations:, setStartPoint:, setEndPoint:, setBounds:, setPosition:, removeFromSuperlayer, FUN_100db0960 (gradient config, body not in batch).
- Values: startPoint (0, 0.5) (0x3fe0000000000000 for y); endPoint (1.0, 0.5); locations 0.0 and 1.0 literal; compositingFilter kCAFilterDestOut.
- Unsure: word6 is inferred to be fadeInsets leading (offset 0x30). The locations use f and 1-f.

## 0x100046dd4 _TtC5Music25NowPlayingTransportButton::layoutSubviews body
- Does: calls super layoutSubviews. Sets the imageView's untransformed frame to imageRectForContentRect(contentRectForBounds(bounds)). Then sets highlightIndicatorView.layer.cornerRadius to the indicator's bounds width times 0.5.
- Fields: r highlightIndicatorView, imageView (via objc_stub).
- Values: cornerRadius = width * 0.5 (0x3fe0000000000000).

## 0x100198f48 MusicNowPlayingControlsViewController designated init body
- Does: initializes every stored property to nil, zero or a default, then calls super initWithNibName:bundle:, then calls a function through vtable +0x60 of DAT_101427798.
- Fields: w delegate (weak), nowPlaying (nil), allowsMotion (false), isAnimatingDismissal (false), availableMotionData (empty array), artworkTransitionData (word 0x200, byte 0), artworkView, presentationObserver, musicHapticsToken (nil), hapticsState = 3, specs (copy of 0x1a0-byte static table), pendingLayoutFrames (0x3a0 bytes from FUN_1001d1304), frozenViews (empty set), specsUpdateRequiresLayout = true, grabberView, mainContainerView (PassthroughView), shouldUseCollapsedModeInCompactExtended = false, dismissButton, timeControl, shouldShowSmartTransition = false, artworkViewMask, outgoingArtwork, splaweArtworkView, backdropView, artworkContainer, smartTransitionIndicatorView, playingItemAudioTraitButton (nil), _playingItemAudioTrait = 9, contextSystemButton, favoriteSystemButton (nil), favoritingUpdate, reactionButton, reactionController (nil), autoMixTransitionInformation, attributionView (NowPlayingAttributionView), titlesStackView (nil), shuffleButton (buttonWithType: 0), repeatButton (buttonWithType: 0), leftButton, playPauseStopButton, rightButton (nil with zeroed configuration), volumeSlider (nil), routeSharePlayTogetherControl, routeLabel, lyricsButton, queueButton (nil), bottomButtonsConfiguration, lyricsButtonStateImages, singIndicatorView (nil), sharePlayTogetherParticipantsSubscription, contentLayoutGuide, contentLayoutGuidePlaceholderView, artworkLayoutGuide, artworkLayoutGuidePlaceholderView, queueModeBadgeView, queueModeBadgeMaskLayer, playerSubscriptions (empty), musicHapticsManager (MAMusicHapticsManager), nowPlayingShouldShowMotionBackground (false), deferArtworkModeUpdates (false), artworkDidChangeHandler (nil), isPresentingRoutePicker (false), isPresentingSharePlayTogetherSessionManagement (false), needsTopViewsUpdate (false), contentView (weak nil), artworkTopOffset (nil), animationData (nil), areControlsHidden (false), sessionWaitTimer, goToMenu (nil), mode (0), currentLayoutType (0), bindings (empty), previousArtworkFrame and previousBounds (zero), artworkTapGestureRecognizer, videoPinchGestureRecognizer (nil), playingItemNavigationStyle (nil, 0xff), transportControlsController (new object, 0x68 bytes, all nil), mediaControls, leaveSessionButton (nil), didAnimateReactionOnce (false), reactionEffectInteraction, playingItemAudioTraitWatchdog (nil), routeChangedNotificationSubscription, nowPlayingPath, sharePlayTogetherSession (nil), needsSharePlayTogetherTooltipPresentation (false), presentingVideo (false), videoOutput (nil), glissandoDataSource (a 0x38-byte object with name "Swipe Gesture" and neighboringItems inserted through Player.NowPlayingConfiguration.insert), glissCoordinator (nil).
- Calls out: objc_allocWithZone, init, buttonWithType:, UILayoutGuide init, FUN_1001d03f0, FUN_1001d1304, FUN_1005c42fc (once), FUN_1006f72c4, FUN_100482d88, FUN_10048284c, FUN_100484f30, FUN_10048efdc, FUN_10068e1b4, FUN_1001ca2b8, FUN_10098fc20, FUN_1001c9ffc, FUN_10003a008, FUN_10003a394, FUN_10102cf00 (MAMusicHapticsManager), memcpy, memmove, swift_once, swift_allocObject.
- Values: specs and pendingLayoutFrames sizes 0x1a0 and 0x3a0 bytes. hapticsState 3. artworkTransitionData word 0x200. _playingItemAudioTrait 9. buttonWithType: argument 0 (UIButton.ButtonType.custom, inferred). Glissando string "Swipe Gesture".
- Unsure: target of the vtable +0x60 call on DAT_101427798; the types of the many lazily typed ivars (FUN_1006f72c4, FUN_1001ca2b8 etc.) which are not in this batch.

## 0x1001cec88 MusicNowPlayingControlsViewController initWithCoder body
- Does: performs the same field initialization as FUN_100198f48, then ends with a fatal error: assertionFailure at "Music/NowPlayingControlsViewController.swift" line 166. The message is a 37-byte string, most likely "init(coder:) has not been implemented" (inferred). This coder init always traps.

## 0x1001c9ffc FUN_1001c9ffc (superclass ref helper)
- Does: calls FUN_1000057d4 with DAT_1014272d0 and TargetClassDescriptor_101181f0c (UIViewController superclass, inferred).

## 0x1000b93a0 FUN_1000b93a0 (weak destroy helper)
- Does: calls swift_unknownObjectWeakDestroy on its argument.

## 0x100199ee8 FUN_100199ee8 (destroy helper)
- Does: calls swift value witness destroy.

## 0x100199f7c MusicNowPlayingControlsViewController::loadView body
- Does: creates a TintColorObservingView (Music module class) and sets its tintColorDidChangeCallback to FUN_1001d187c with a weak-self context box. Then it sets the controller's view to that observing view.
- Fields: w tintColorDidChangeCallback (on the view), view.
- Calls out: _$s5Music22TintColorObservingViewCMa, swift_allocObject, swift_unknownObjectWeakInit, swift_beginAccess, FUN_10002d600, objc setView:.

---

## Summary

Classes covered (Music module): NowPlayingTransportButton, NowPlayingShuffleButton, NowPlayingRepeatButton, NowPlayingAttributionView, NowPlayingRouteSharePlayTogetherControl, MusicNowPlayingControlsViewController (lifecycle, button accessors, loadView, gesture and video delegate methods).

Classes covered (MusicCoreUI module): NowPlayingTrackTitleStackView (title and subtitle stack), its Label (with Attributes, Marquee, Action), and the transition methods for Gliss.

Main flows:
- Title and artist layout: TrackTitleStackView holds two Label objects, titleAttributes (subheadline, labelColor) and subtitleAttributes (footnote, secondaryLabelColor). Its layoutSubviews measures each label (honouring isHidden, lineOutsets and ascender/descender), stacks title over subtitle and centers the stack in its bounds. Label views live in a clear containerView.
- Buttons: transport buttons get a disabled tint at alpha 0.5 (FUN_10041cd00). Shuffle and repeat buttons derive selection from a 2-bit enum (types 1 and 2 are selected), set tint to selectedColor or defaultColor, and add a white glow (opacity 0.4, radius 6.0) when selected and glow is enabled and the trait condition holds. Transport buttons round the highlight indicator to half its width.
- Volume: volumeSlider is set to nil in both inits; no volume-specific code is in this batch.
- Scrubber hookups: no scrubber code is in this batch. The only gesture-related functions are gestureRecognizerShouldBegin: (body not in batch) and the swipe-gesture data source (glissandoDataSource) created in the controller init.
- Artwork: artworkView, artworkContainer, artworkLayoutGuide, splaweArtworkView and artworkTransitionData are created in the init. Their drawing is not in this batch.
- Open and close animation: this batch has no spring or duration constants. Transition flow is: transitionWillBegin sets transition and clipsToBounds, layout calls the gliss transition for frames, a fading gradient (destOut mask, black-clear-clear-black colors) is applied when transition is non-nil, and transitionDidEnd restores alpha 1.0 and clears transition.

Top functions for reproducing the look and motion:
1. 0x10003db28 TrackTitleStackView.layoutSubviews: label stacking, centering and transition hookup.
2. 0x100dac6d8 TrackTitleStackView.init(): default fonts, colors and Attributes values.
3. 0x100ce5f2c and 0x100ce6020: title and subtitle attribute defaults (subheadline/labelColor, footnote/secondaryLabelColor, contentGap 32.0, zero insets).
4. 0x100040630 FUN_100040630: fading gradient mask (colors, locations, kCAFilterDestOut, startPoint/endPoint).
5. 0x10003ef40 FUN_10003ef40: label frame placement and container coordinate conversion.
6. 0x100dae66c transitionWillBegin and 0x100dae8e0 transitionDidEnd: transition lifecycle, alpha 1.0, clipsToBounds.
7. 0x100daca90 setMetadata and 0x100db06d4 adopt: how title and subtitle text is written.
8. 0x10003a02c FUN_10003a02c and 0x10003a3b8 FUN_10003a3b8: shuffle and repeat selection, tint and glow (0.4 opacity, 6.0 radius).
9. 0x10041cd00 FUN_10041cd00: disabled tint at alpha 0.5.
10. 0x100198f48 FUN_100198f48: controller init defaults (specs table size 0x1a0, pending frames 0x3a0, hapticsState 3, buttons with buttonWithType:0).

Unsure overall:
- Many FUN_ helpers called from the important functions are not in this batch (FUN_100dad18c detail, FUN_100db0504, FUN_100dae1d4, FUN_100dae380, FUN_10003a688, FUN_10003a6dc, FUN_100db0960, FUN_1001b7cd0, FUN_1001a1f68 and others). Their behavior is inferred only.
- The Attributes and Marquee field offsets are inferred from reads and writes, not from type metadata.
- The trait condition used for glow opacity (DAT_10131a360) is not identified.
