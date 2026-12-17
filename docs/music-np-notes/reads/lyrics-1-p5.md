# lyrics-1-p5 notes

Source: /home/user/ghidra-out/batches/small/lyrics-1-p5.c (1854 lines, 27 functions, all read).
Conventions: `unaff_x20` = self. Field names are the Swift symbol tails (`Class::field`). Float bit patterns converted to decimal. Anything not visible in the code is marked "inferred" or "Unsure". Retain/release, SoftwareBreakpoint and stack-check code ignored. No CarPlay (MCD*/CPUI*/Car*) functions in this file.

## 0x10073a858 MusicNowPlayingLyricsTranslationButton::containerView getter (name inferred from lazy-storage field)
- Trivial lazy getter: returns the cached `containerView`, creating it with FUN_10073a8b8 on first access and storing it back.

## 0x10073bb04 MusicNowPlayingLyricsTranslationButton::contextMenuInteraction:configurationForMenuAtLocation: (name from caller header)
- Does: returns a UIContextMenuConfiguration built from the button's stored `menu`; returns nil if `menu` is nil. Sets the preferred menu element order.
- Fields r: MusicNowPlayingLyricsTranslationButton::menu. w: none (only a closure context object is allocated, capturing menu at +0x10).
- Calls out: _swift_allocObject (0x18-byte context); __Block_copy / __Block_release (stack block, invoke = FUN_100909758); objc_stub::FUN_1010192a0 (UIContextMenuConfiguration factory; selector not recovered, inferred configurationWithIdentifier:previewProvider:actionProvider:); objc_stub::setPreferredMenuElementOrder:; _objc_opt_self (PTR__OBJC_CLASS___UIContextMenuConfiguration); _swift_retain_x19 / _swift_release_x19/x23.
- Values: setPreferredMenuElementOrder: 2 (UIMenuElementOrder raw value 2; enum case name inferred, not in code). Block flags word 0x42000000 (ObjC block descriptor flags; inferred).
- Unsure: a Swift symbol name (`__s9MusicCore10NowPlayingO13TrackMetadataV14underlyingItem...vg`) sits in a stack slot beside the block; probably a decompiler artifact, not a real capture. FUN_100909758 (menu builder) is not in this file.

## 0x10073b19c MusicNowPlayingLyricsTranslationButton::contextMenuInteraction:willDisplayMenuForConfiguration:animator: / willEndForConfiguration:animator: (shared forwarder; names from caller headers)
- Does: calls super with the same selector and arguments (selector taken from x5), then calls an optional closure stored on self (function pointer + context pair at a field offset read from *in_x6) and returns its result, or 0 if the closure is nil.
- Fields r: an optional closure pair on self at offset *in_x6 (field name not recovered). w: none.
- Calls out: FUN_10073b5a8 (super-class lookup, unnamed); _objc_msgSendSuper2; _swift_unknownObjectRetain / _swift_unknownObjectRelease; FUN_100033874 (retain-like around the closure call); FUN_10002d600 (post-call helper).
- Values: none.
- Unsure: which field holds the closure; what FUN_10002d600 returns (it is the function's return value).

## 0x10092bdd0 StaticLyricsContentViewController::viewDidLoad
- Does: calls super viewDidLoad; creates a SyncedLyricsViewController from a copy of the static specs struct; stores it in `lyricsViewController`; sets its view clipsToBounds, adds it as a child VC and as a subview of self.view. Then configures the lazy text view (clear background, no horizontal scroll indicator, a few setup calls) and adds it as a subview of self.view.
- Fields r: StaticLyricsContentViewController::lyricsViewController (read to check nil), LyricsX Specs static (via __s7LyricsX0A5SpecsV6staticACvau). w: StaticLyricsContentViewController::lyricsViewController; StaticLyricsContentViewController::___lazy_storage___textView (through FUN_10092c448).
- Calls out: _objc_msgSendSuper2 (viewDidLoad); __s7LyricsX06SyncedA14ViewControllerCMa (metadata); _swift_getObjCClassFromMetadata; _objc_allocWithZone + objc_stub::init; _memcpy (0x370 bytes from the static specs); FUN_1002a0880 (specs copy helper); a vtable call at +0x1a8 on the new VC with the specs copy (inferred: configure with specs); objc_stub::view; objc_stub::addChildViewController:; objc_stub::addSubview:; objc_stub::setClipsToBounds:; objc_stub::clearColor / setBackgroundColor:; objc_stub::setShowsHorizontalScrollIndicator:; objc_stub::setTranslatesAutoresizingMaskIntoConstraints:; objc_stub::FUN_101027dc0, FUN_10102b020, FUN_10102ed80 + FUN_101028fc0 (text-view config, selectors not recovered); FUN_10092c448 (text view getter, inferred); FUN_10092d514 (metadata accessor).
- Values: setClipsToBounds: YES (1); setShowsHorizontalScrollIndicator: NO (0); setTranslatesAutoresizingMaskIntoConstraints: NO (0); background = UIColor.clearColor; specs copy size 0x370 (880 bytes).
- Unsure: the decompile drops one view argument and the addChildViewController: argument (both show as 0), so the exact child-VC wiring is inferred. The three FUN_1010xxxx text-view setters have no recovered selectors.

## 0x10092c060 StaticLyricsContentViewController::viewDidLayoutSubviews
- Does: calls super, then FUN_10092ce40 (inset/layout helper). If lyricsViewController is set, sets its view's frame to self.view.bounds. Then sets the text view's frame to self.view.bounds.
- Fields r: StaticLyricsContentViewController::lyricsViewController; text view (via FUN_10092c448). w: none directly (frames set through objc calls).
- Calls out: _objc_msgSendSuper2 (viewDidLayoutSubviews); FUN_10092ce40; FUN_10092c448; FUN_10092d514; objc_stub::view; objc_stub::bounds; objc_stub::setFrame:.
- Values: none literal; both frames are the full bounds of self.view.

## 0x10092d514 StaticLyricsContentViewController metadata accessor
- Trivial: caches the singleton class metadata via _swift_getSingletonMetadata (guard DAT_10144d5a8).

## 0x10092ce40 StaticLyricsContentViewController layout/inset helper (name inferred)
- Does: computes a text-view inset/frame (via FUN_10102c080) from either self.view.layoutMargins or the stored `contentMargins` value, and from visibility of an element returned by FUN_10092c4b4. If lyricsViewController is set, also writes a value into a struct field of an accessor-returned object, gated on whether the reportConcern button is hidden.
- Fields r: StaticLyricsContentViewController::lyricsFont (passed to FUN_101014f40); StaticLyricsContentViewController::contentMargins (Double at +0, Bool flag at +8; flag 1 = use view.layoutMargins); StaticLyricsContentViewController::___lazy_storage___reportConcernButton; StaticLyricsContentViewController::lyricsViewController. w: a struct field at +0x48 of an accessor-returned object (owner not named; Unsure).
- Calls out: FUN_10092c448 (text view getter); FUN_10092c4b4 (returns a view whose isHidden is read; Unsure which view); FUN_101014f40 (receives lyricsFont; Unsure); objc_stub::view; objc_stub::layoutMargins; objc_stub::isHidden; FUN_10102c080 (text-view inset/frame setter, 5 args); a Swift accessor via swift isa vtable +0x1b0 (Unsure).
- Values: 48.0 literal (base offset; minus a double from a previous call, which is not visible); 80.0 (0x4054000000000000) when the FUN_10092c4b4 result isHidden is nonzero, otherwise 0.0; contentMargins flag = 1 means "use view.layoutMargins".
- Unsure: the decompile reuses IVar4 for several values, so the exact arguments to FUN_10102c080 and FUN_10092c4b4 are not reliable.

## 0x10092d02c StaticLyricsContentViewController::initWithNibName:bundle:
- Does: sets all stored properties to defaults, then calls super initWithNibName:bundle:.
- Fields w: lyricsText (nil, 2 words); lyrics (nil); translation (optional, empty via value-witness at +0x38 with tag 1,1); textColor (UIColor.labelColor); shouldShowReportConcernButton (false); songIdentifier (nil, 2 words); contentMargins (0.0, flag 1); lyricsFont (preferred font); ___lazy_storage___textView (nil); lyricsViewController (nil); ___lazy_storage___reportConcernButton (nil).
- Calls out: __s7LyricsX0A0C11TranslationVMa (metadata); objc_stub::labelColor; FUN_100005e48 (Unsure; called with a font-related descriptor); __sSo6UIFontC11MediaCoreUIE13preferredFont12forTextStyle6weight... (MediaCoreUI UIFont extension); __sSS10FoundationE19_bridgeToObjectiveC (nibName NSString); _swift_bridgeObjectRelease; FUN_10092d514; _objc_msgSendSuper2 (initWithNibName:bundle:).
- Values: lyricsFont = preferredFont(forTextStyle: Title3 (PTR__UIFontTextStyleTitle3), weight: Bold (PTR__UIFontWeightBold)); contentMargins = 0.0 with flag 1; shouldShowReportConcernButton = false.

## 0x10092d248 StaticLyricsContentViewController::initWithCoder:
- Does: identical default initialization to initWithNibName:bundle: (including songIdentifier and contentMargins), then calls super initWithCoder:.
- Fields w: same set as initWithNibName:bundle:.
- Calls out: as above, minus the NSString bridge; _objc_msgSendSuper2 (initWithCoder:).
- Values: lyricsFont = preferredFont(Title3, Bold); contentMargins 0.0 with flag 1; shouldShowReportConcernButton = false.

## 0x100086fc4 DeviceCapabilities.supportsHighFrameRateLyricsBackground getter (name from caller header)
- Trivial: swift_once-guarded read of a static Bool (returns *param_2 after _swift_once(param_1) if the token is not -1).

## 0x100e6c408 SyncedLyricsLineLayer.Line.LineLayer::initWithLayer: (name from caller header)
- Does: copy-initializer from another LineLayer. Sets backgroundColorLayer and gradientLayer to nil, copies the source's specs (0x370 bytes), direction, animationKind and kind, then calls super initWithLayer:. Source cast failure is fatal.
- Fields w: LineLayer::backgroundColorLayer (nil); LineLayer::gradientLayer (nil); LineLayer::specs (copy); LineLayer::direction; LineLayer::animationKind; LineLayer::kind. r: source specs, direction, animationKind, kind.
- Calls out: _swift_getObjectType; FUN_10000e7cc (cast helper, Unsure); _swift_dynamicCast; _memcpy / _memmove (0x370); FUN_10000ab18; FUN_100e6ca58; __ss27_bridgeAnythingToObjectiveC; _objc_msgSendSuper2 (initWithLayer:); _swift_unknownObjectRelease; FUN_100008748 (cleanup, Unsure).
- Values: specs copy size 0x370 (880 bytes). Assertion "Fatal error" on cast failure, file "LyricsX/Line.swift", line 0x1a2 (418) as passed to the assertion.

## 0x100e6c6c8 SyncedLyricsLineLayer.Line.LineLayer::layoutSublayers
- Does: calls super layoutSublayers. If backgroundColorLayer is set, sets its origin to (-W, -H), where W and H are self.frame width and height, and computes 3W and 3H (the 3W/3H values are not passed to setFrame: in the decompile). If gradientLayer is set, writes LineProgressGradientLayer::outerPadding (two Doubles plus a flag cleared to 0) with the 3W/3H values, then calls FUN_100ef6320 with the previous padding and flag.
- Fields r: LineLayer::backgroundColorLayer; LineLayer::gradientLayer; self.frame (x3 reads). w: LineProgressGradientLayer::outerPadding (x, y, flag).
- Calls out: _objc_msgSendSuper2 (layoutSublayers); objc_stub::frame (x4); _CGRectGetWidth; _CGRectGetHeight; objc_stub::setFrame:; FUN_100ef6320 (unnamed, Unsure).
- Values: scale 3.0 (0x4008000000000000) applied to width and height; background origin (-W, -H).
- Unsure: the setFrame: receiver is the super-call result in the decompile; it is probably the background layer (inferred).

## 0x100e6cbb8 destroy thunk (shared .cxx_destruct helper)
- Trivial: calls _swift_cvw_destroy and returns its argument.

## 0x100e6f180 SyncedLyricsLineLayer.SBS_TextContentLayer.TextLayer::initWithLayer: (name from caller header)
- Does: copy-initializer from another TextLayer. Sets defaults first (transliterated/translated text, languages, flags, progress, animators, lastSizedWidth, pendingTranslationUpdate, labels/containers, lineBreakAdjustmentCountMap). Then copies text, adjustedText, the three language values (with exclusivity access), transliteratedText, translatedText, transliteratedWords, specs (0x370), progress, words, kind, alignment, direction and capabilities from the source. Then calls super initWithLayer:. Source cast failure is fatal.
- Fields w: TextLayer::text, adjustedText, transliteratedText, transliteratedWords, translatedText, language, translationLanguage, transliterationLanguage, isScrolling, isSelected, progress, currentAnimators, renderedDirection, lastSizedWidth, pendingTranslationUpdate, translationLabel, textKitManager, textContainer, textLayoutDiffMetadata, lineBreakAdjustmentCountMap, specs, words, kind, alignment, direction, capabilities. r: the same from the source.
- Calls out: __chkstk_darwin; FUN_100005760 (generic metadata helper); __s10Foundation6LocaleV8LanguageVMa (Locale.Language metadata); FUN_100112ac4 and FUN_100194c70 (value copies, Unsure); FUN_100e89a5c (language store helper, Unsure); FUN_100e6ca58; FUN_100e83c24; FUN_100eb9380 (empty collection, inferred); _swift_beginAccess / _swift_endAccess; _swift_dynamicCast; _memcpy / _memmove (0x370); __ss27_bridgeAnythingToObjectiveC; _swift_bridgeObjectRetain / _swift_bridgeObjectRelease; _objc_msgSendSuper2 (initWithLayer:); FUN_100008748 and FUN_10000ab18.
- Values: renderedDirection = 2 (enum case not named); pendingTranslationUpdate tag = 2 (enum case not named); isScrolling = 1; isSelected = 0; progress = 0; lastSizedWidth = 0; assertion file "LyricsX/LyricsTextLayer.swift", line 0xfa (250, stored on stack); specs copy size 0x370.

## 0x100e88670 SyncedLyricsLineLayer.SBS_TextContentLayer.TextLayer::initWithCoder: (name from caller header)
- Does: sets the same defaults as initWithLayer:, then hits an unconditional fatal error. The message string is 37 characters long (0x25), which matches "init(coder:) has not been implemented" (inferred).
- Fields w: transliteratedText, transliteratedWords, translatedText, language, translationLanguage, transliterationLanguage, isScrolling (1), isSelected (0), progress (0), currentAnimators, renderedDirection (2), lastSizedWidth (0), pendingTranslationUpdate (tag 2), translationLabel, textKitManager, textContainer, textLayoutDiffMetadata, lineBreakAdjustmentCountMap.
- Calls out: __s10Foundation6LocaleV8LanguageVMa; FUN_100eb9380; _$ss17_assertionFailure. No super call is visible.
- Values: file "LyricsX/LyricsTextLayer.swift", line 0x115 (277).

## 0x100e6fae0 SyncedLyricsLineLayer.SBS_TextContentLayer.TextLayer::layoutSublayers
- Does: calls super layoutSublayers. If FUN_100e6f804 returns a flag with bit 0 set, removes newline characters from adjustedText (replacingOccurrences of "\n" with "") and stores the bounds width in lastSizedWidth. Then calls FUN_100e761fc (layout, Unsure), FUN_100e6fef4 (Unsure), and FUN_100e6e6c4 with progress (Unsure).
- Fields r: self bounds; TextLayer::progress. w: TextLayer::adjustedText; TextLayer::lastSizedWidth.
- Calls out: _objc_msgSendSuper2 (layoutSublayers); objc_stub::bounds (x2); FUN_100e6f804 (flag check, Unsure); FUN_100009028 (string helper, Unsure); _$sSy10FoundationE20replacingOccurrences(of:with:options:range:); _CGRectGetWidth; FUN_100e83c24; _swift_bridgeObjectRelease.
- Values: replaced character = 0x0A (newline) with empty string.

## 0x100e83f90 TextLayer .cxx_destruct helper
- Trivial: returns if the tag argument is 2, otherwise calls FUN_1004f8268 (release, Unsure).

## 0x100e83fa0 TextLayer .cxx_destruct release helper
- Trivial: returns if the first argument is 0; otherwise releases a set of stored references (_swift_release x1/x19/x20/x21, _swift_bridgeObjectRelease x2) and one more bridge object.

## 0x100e8a320 SyncedLyricsLineLayer.Syllable.SyllableContainerLayer::initWithLayer: (name from caller header)
- Does: copy-initializer. Casts the source to the expected type (fatal on failure), copies syllableLayer from the source, then calls super initWithLayer:.
- Fields w: SyllableContainerLayer::syllableLayer (copy). r: source syllableLayer.
- Calls out: _swift_getObjectType; FUN_10000e7cc; _swift_dynamicCast; FUN_10000ab18; FUN_100e8aa9c (Unsure); __ss27_bridgeAnythingToObjectiveC; _objc_msgSendSuper2 (initWithLayer:); _swift_unknownObjectRelease; FUN_100008748.
- Values: assertion file "LyricsX/Syllable.swift", line 0x7f (127).

## 0x10000ab18 Swift metadata address helper
- Trivial: adjusts the object pointer by the type's alignment when a metadata flag bit (0x11) is set (inferred: value-witness projection).

## 0x100e9d5c4 SyncedLyricsLineLayer::initWithLayer: (name from caller header)
- Does: copy-initializer for the line layer. Sets defaults first, then copies line, transliteratedLine, translatedLine, alignment, specs (0x370) and blurFilter from the source, then calls super initWithLayer:. Source cast failure is fatal.
- Fields w: transliteratedLine (nil); translatedLine (nil); alignment (0); isScrolling (1); isSelected (0); containerLayer (new layer object); contentLayer (nil); backgroundLayer (nil); blurRadius (0.0); isLineFocused (false); brightnessFilter (nil); previousBlurRadius (0.0, flag 1); isHighlighted (false); line; specs (copy); blurFilter. r: source line, transliteratedLine, translatedLine, alignment, specs, blurFilter.
- Calls out: _swift_getObjectType; FUN_100005760 and __chkstk_darwin (metadata helpers); FUN_100ef6068 (returns class for alloc, inferred CALayer subclass); _objc_allocWithZone + objc_stub::init; FUN_10000803c, FUN_100068cb4, FUN_100112ac4, FUN_100194c70, FUN_100e6ca58, FUN_100ea3d68 (Line/TextLine copies, Unsure); _memcpy / _memmove (0x370); _swift_beginAccess / _swift_endAccess; _swift_dynamicCast; _objc_msgSendSuper2 (initWithLayer:); _swift_unknownObjectRelease; FUN_100008748.
- Values: alignment 0; blurRadius 0.0; previousBlurRadius flag 1 (no saved value); isScrolling 1; isSelected 0; isLineFocused false; isHighlighted false; specs size 0x370; assertion file "LyricsX/SyncedLyricsLineLayer.swift", line 0xc1 (193).

## 0x100ea48bc SyncedLyricsLineLayer::initWithCoder:
- Does: sets the same defaults as initWithLayer:, then hits an unconditional fatal error. No super call is visible. Message is 37 characters (0x25), which matches "init(coder:) has not been implemented" (inferred).
- Fields w: transliteratedLine, translatedLine, alignment, isScrolling, isSelected, containerLayer, contentLayer, backgroundLayer, blurRadius, isLineFocused, brightnessFilter, previousBlurRadius, isHighlighted.
- Calls out: FUN_100ef6068; __s7LyricsX0A0C8TextLineVMa; __s7LyricsX0A0C11TranslationV4LineVMa; _objc_allocWithZone; objc_stub::init; _$ss17_assertionFailure.
- Values: file "LyricsX/SyncedLyricsLineLayer.swift", line 0xce (206).

## 0x100e9db28 SyncedLyricsLineLayer::layoutSublayers
- Does: calls super layoutSublayers. Sets containerLayer's untransformed frame from self bounds. If contentLayer is set, sets its untransformed frame. If backgroundLayer is set, sets its untransformed frame to an outset rectangle: origin (-s, -s), size (W + 2s) x (H + 2s), where s is the Double at specs+0x2a8 and W/H are the self bounds.
- Fields r: SyncedLyricsLineLayer::specs (+0x2a8 Double); containerLayer; contentLayer; backgroundLayer; self bounds.
- Calls out: FUN_100ea3d68 (Unsure); _objc_msgSendSuper2 (layoutSublayers); objc_stub::bounds; __sSo7CALayerC14MusicUtilitiesE18untransformedFrame (getter/setter); _CGRectGetWidth; _CGRectGetHeight.
- Values: outset s = specs+0x2a8 (value not in this file); the frame is (-s, -s, W + 2s, H + 2s).
- Unsure: containerLayer and contentLayer frame setter arguments are dropped in the decompile, so only the backgroundLayer frame is fully determined.

## 0x100ee29d4 constant accessor
- Trivial: returns a constant pointer 0x10140fbd8 after _objc_opt_self (class reference, inferred). Callers are SyncedLyricsLineView::isHighlighted/setHighlighted:, shareGestureHandler:, and FUN_100ee23e8.

## 0x100e9cdac SyncedLyricsLineLayer::setHighlighted (name inferred from caller SyncedLyricsLineView::setHighlighted:)
- Does: if the new highlight bit (param_1 & 1) equals the stored isHighlighted, returns. Otherwise it makes sure a backgroundLayer exists (a CALayer styled from specs), manages blur (save/restore previousBlurRadius around FUN_100e9e274), and queues two sets of animators: one keyed by Double tuples, and a CASpringAnimation. The new isHighlighted value is not stored in this function.
- Fields r: SyncedLyricsLineLayer::isHighlighted (old value); specs (+0x290 background color, +0x2a0 corner radius); containerLayer; blurRadius. w: backgroundLayer (new CALayer); previousBlurRadius (Double + flag); animator arrays on the animator objects (at +0x68 of FUN_100e64234 results, inferred).
- Calls out: _objc_allocWithZone (CALayer) + objc_stub::init; objc_stub::setBackgroundColor:, setOpacity:, setCornerCurve: (PTR__kCACornerCurveContinuous), setCornerRadius:; objc_stub::FUN_10101f500 (attaches the new layer, Unsure); FUN_100e9e274 (applies blur radius and a flag, Unsure); _swift_initStackObject / _swift_allocObject; FUN_100e6686c (type metadata for a 0x98-byte object, Unsure); FUN_100e64234 (animator builder, Unsure); FUN_100e64968 (animator run with a duration-like Double, Unsure); FUN_100edc8c4 (array growth); FUN_10004d6bc, thunk_FUN_10004d6bc, FUN_100ea4100, FUN_100ea4108 (closure bodies, Unsure); _swift_isUniquelyReferenced_nonNull_native; _swift_beginAccess / _swift_endAccess; _objc_allocWithZone (CASpringAnimation) + objc_stub::init; objc_stub::FUN_1010292a0, FUN_10102bba0, FUN_1010277a0, FUN_10102cbe0 (CASpringAnimation setters, selectors not recovered).
- Values:
  - Background layer: setOpacity: 0; cornerCurve = kCACornerCurveContinuous; cornerRadius = specs+0x2a0; backgroundColor = specs+0x290.
  - Let b = (old isHighlighted == 0).
  - Tuple A (first animator set), three (Double, Double) pairs plus flag 5: b true: (0.25, 0.1), (0.25, 0.1), (0.3, 0.0); b false: (0.0, 0.0), (0.55, 1.0), (0.2, 0.0).
  - Duration-like Double passed to FUN_100e64968 (both calls): 0.1 when b, 0.0 when not b.
  - CASpringAnimation (mass-like / stiffness-like / damping-like, mapping inferred): b true: 2.0 / 300.0 / 50.0; b false: 1.0 / 322.0 / 24.0. The second tuple also carries 1, 0, 0 (flags).
  - Blur: if old isHighlighted != 0, previousBlurRadius := blurRadius (flag cleared) and FUN_100e9e274(0.0, true) is called. If old isHighlighted == 0 and the saved flag is not 1, FUN_100e9e274(saved radius, true) is called.
  - Early-return compare on bit 0 of param_1.
- Unsure: which Bool value means "highlighted" (the blur branch suggests the decompile may have the sense inverted); selector-to-property mapping for the CASpringAnimation setters; semantics of tuple A and the 0.1 duration; whether isHighlighted is written by the caller.

## 0x100ee23e8 SyncedLyricsLineView::layoutSubviews (name from caller header)
- Does: calls FUN_100ee29d4 and super layoutSubviews. If lineLayer's untransformedFrame differs from the view bounds (CGRectEqualToRect), sets it to the bounds and calls objc_stub::FUN_101020d60 on lineLayer (Unsure, likely a relayout call).
- Fields r: SyncedLyricsLineView::lineLayer; self bounds. w: lineLayer untransformed frame.
- Calls out: _objc_msgSendSuper2 (layoutSubviews); objc_stub::bounds; __sSo7CALayerC14MusicUtilitiesE18untransformedFrame (getter and setter); _CGRectEqualToRect; objc_stub::FUN_101020d60 (Unsure).
- Values: none.

## 0x100ee2528 SyncedLyricsLineView::sizeThatFits: (name from caller header)
- Does: reads the selected state of the view via objc_stub::isSelected (with lineLayer); if the layer argument's contentLayer is non-nil, calls its vtable slot +0x68 with the size arguments and the selected flag (inferred: sizeThatFits-style forwarding). Returns 0.
- Fields r: SyncedLyricsLineView::lineLayer; SyncedLyricsLineLayer::contentLayer (via the layer argument, x3).
- Calls out: _swift_getObjectType; objc_stub::isSelected; vtable +0x68 on contentLayer (protocol method, Unsure).
- Values: none.
- Unsure: the decompiled return is 0; the real CGSize return is probably lost, so the true return value is not known.

## Summary

Classes covered:
- MusicNowPlayingLyricsTranslationButton (containerView getter, context menu config, delegate forwarder)
- StaticLyricsContentViewController (viewDidLoad, viewDidLayoutSubviews, layout/inset helper, initWithNibName:bundle:, initWithCoder:)
- SyncedLyricsLineView (layoutSubviews, sizeThatFits:, via FUN_100ee29d4 constant accessor)
- SyncedLyricsLineLayer (initWithLayer:, initWithCoder:, layoutSublayers, setHighlighted)
- SyncedLyricsLineLayer.Line.LineLayer (initWithLayer:, layoutSublayers)
- SyncedLyricsLineLayer.SBS_TextContentLayer.TextLayer (initWithLayer:, initWithCoder:, layoutSublayers)
- SyncedLyricsLineLayer.Syllable.SyllableContainerLayer (initWithLayer:)
- Helpers: DeviceCapabilities.supportsHighFrameRateLyricsBackground getter, destroy and release helpers, metadata accessors

Flows seen:
1. Translation button builds a UIContextMenuConfiguration from `menu` (0x10073bb04); willDisplay/willEnd delegate calls forward to super and an optional stored closure (0x10073b19c).
2. Static lyrics VC: viewDidLoad (0x10092bdd0) embeds a SyncedLyricsViewController and a text view; viewDidLayoutSubviews (0x10092c060) and the inset helper (0x10092ce40) size them with 48.0 and 80.0 values.
3. Highlight change on a line: SyncedLyricsLineLayer::setHighlighted (0x100e9cdac) creates a background CALayer (opacity 0, continuous corner curve, specs-driven color and radius) and runs timed animators plus a CASpringAnimation (mass/stiffness/damping pairs 2.0/300/50 and 1.0/322/24) and a blur save/restore.
4. Copy-initializers (initWithLayer:) copy specs (0x370 bytes) and state for the line, text and syllable layers. The initWithCoder: paths for SyncedLyricsLineLayer and TextLayer are unconditional fatal errors in this code.

Most important addresses:
- 0x100e9cdac SyncedLyricsLineLayer::setHighlighted (spring and blur values)
- 0x10092bdd0 StaticLyricsContentViewController::viewDidLoad
- 0x10092ce40 layout/inset helper (48.0 / 80.0 margins)
- 0x100e6f180 TextLayer::initWithLayer: (full state copy and defaults)
- 0x100e9d5c4 SyncedLyricsLineLayer::initWithLayer: (line layer defaults and copy)
- 0x10073bb04 MusicNowPlayingLyricsTranslationButton context menu configuration
