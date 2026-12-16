# controls-3-p5 notes

Source: /home/user/ghidra-out/batches/small/controls-3-p5.c (2616 lines, 42 functions). Ghidra decompile of Music.app (iOS 27.0.1). Notes report only what the code shows. Inferences are marked "inferred". CarPlay code (MCD*, CPUI*, Car*) does not appear in this batch. SoftwareBreakpoint and stack-guard checks are ignored. Decompiled receivers are often missing (objc_stub calls with receiver 0), so those are noted where they matter.

## 0x1001a84ec FUN_1001a84ec
- Does: Refreshes controls-layout state. Calls FUN_1001b3a10 only when artworkView is set, then FUN_1001bdf30, then passes a Bool to FUN_100198294. The Bool is computed from mode and shouldUseCollapsedModeInCompactExtended.
- Fields r: MusicNowPlayingControlsViewController::artworkView, ::mode, ::shouldUseCollapsedModeInCompactExtended.
- Calls out: FUN_1001b3a10 (only if artworkView != 0, arg is param_1 then set to 0), FUN_1001bdf30, FUN_100198294(Bool). Called by FUN_1001a6930.
- Values: Bool logic. mode == 3 gives true unless shouldUseCollapsedModeInCompactExtended == 1, which gives false. mode in {0, 4} gives true, since (mode & 0xfb) == 0. Any other mode gives false.
- Unsure: enum meaning of mode values 0, 3, 4 and of the Bool passed to FUN_100198294.

## 0x1001b4204 FUN_1001b4204
- Does: Defers a top-views move while animating. Weak-loads contentView. If mode != 2 and currentLayoutType != 1, it returns 0. Otherwise, if animationData is nil, it runs the move (FUN_1001722c0(1) only when mode == 3 and shouldUseCollapsedModeInCompactExtended bit is clear). If animationData is set, it logs and sets needsTopViewsUpdate = 1.
- Fields r: MusicNowPlayingControlsViewController::contentView (weak), ::mode, ::currentLayoutType, ::animationData, ::shouldUseCollapsedModeInCompactExtended. Fields w: ::needsTopViewsUpdate = 1.
- Calls out: _swift_unknownObjectWeakLoadStrong, FUN_1000f2288 (static array storage x2), FUN_1001722c0(1), FUN_1001cacb8 (x2), FUN_100005f84 and Logger (__s2os6LoggerVMa, logObject, os_log_type_enabled, __os_log_impl), _swift_once.
- Values: mode == 2 or currentLayoutType == 1 passes the gate. mode == 3 is the collapsed-mode check. The log string is "Currently animating, defering top views move" (sic, as in the binary). Arg 1 to FUN_1001722c0.
- Unsure: what FUN_1001cacb8 and FUN_1001722c0 do.

## 0x1006bdd14 FUN_1006bdd14
- Does: Computes a layout value for NowPlayingViewController. Reads a multi-payload enum (6 words plus a tag in the top bits of word 3). Tag 0 calls FUN_1001cf898 then FUN_1006b19a8, then returns FUN_1001cf940(...). Tag 1 requires syncedLyricsViewController and calls a witness method at vtable +0x140 (a Bool). If that is false, it reads the view frame height, subtracts a second height, and calls vtable +0x160 with the difference. Then, if param_5's artworkView is set, it converts its frame into param_5's coordinate space, stores it into artworkFrame, and calls FUN_100289448 if the rect changed and the view is loaded. Any other tag returns param_5.
- Fields r: NowPlayingViewController::mode (enum payload), NowPlayingLyricsViewController::syncedLyricsViewController, MusicNowPlayingControlsViewController::artworkView (on param_5). Fields w: NowPlayingLyricsViewController::artworkFrame (CGRect, 4 words).
- Calls out: FUN_1001cf898, FUN_1001cf940, FUN_1006b19a8, FUN_100289448, FUN_101020dc0, objc_stub::view, ::frame, ::convertRect:toCoordinateSpace:, ::isViewLoaded, _CGRectGetHeight, _CGRectEqualToRect, vtable +0x140 and +0x160 slots.
- Values: none literal. Return value is an ID.
- Unsure: which vtable slots +0x140 and +0x160 are. Meaning of enum tags 0 and 1.

## 0x1001d12e8 FUN_1001d12e8
- Does: Returns an int derived from the byte at param+0x20. It is 0 if the byte is 0 or 1, otherwise byte - 1 (the code computes it with a bit mask).
- Fields r: byte at param+0x20.
- Calls out: none.
- Values: threshold 1 (byte > 1).
- Unsure: what the byte at +0x20 counts. Caller is not in this batch.

## 0x1001be738 FUN_1001be738
- Does: Updates the queue-mode badge (queueModeBadgeView) and queue button for the current track. Picks an SF Symbol from repeat, shuffle, and the "infinity" case, sets the image and content mode, then sets badge visibility and the queue button layer mask.
- Fields r: MusicNowPlayingControlsViewController::nowPlaying, ::currentLayoutType, ::queueModeBadgeView, ::queueButton, ::queueModeBadgeMaskLayer.
- Fields w: queueModeBadgeView image and contentMode, its hidden flag, queueButton layer state (FUN_101029220).
- Calls out: objc_stub::tracklist, ::playingItem, ::repeatType, ::shuffleType, ::isSelected, ::isHidden, ::layer, ::setImage:, ::setHidden:, ::setContentMode:, ::systemImageNamed:, ::systemImageNamed:withConfiguration:, ::FUN_101019300 (UIImageSymbolConfiguration), ::FUN_10101f8e0 (playingItem check), ::FUN_101016780 (tracklist value), ::FUN_101020580, ::FUN_10101d580, FUN_10069c590 (layout flag), FUN_101029220 (layer mask set), Swift String bridging.
- Values:
  - Symbol config: point size 10.0 (0x4024000000000000), weight 7 (inferred to be the UIImageSymbolWeight bold case).
  - Infinity symbol: "infinity", with config arg 3 (meaning unclear). Used when FUN_10101f8e0(playingItem) is non-zero and FUN_101016780(tracklist) == 3.
  - repeatType == 1: symbol "repeat.1".
  - shuffleType != 0: symbol "shuffle".
  - shuffleType == 0 and repeatType == 2: symbol "repeat".
  - shuffleType == 0 and repeatType != 2: badge image cleared, badge hidden, queueButton layer set with FUN_101029220(layer, 0).
  - Content modes: 1 (inferred scaleAspectFit) for the cleared-image path, 4 (inferred center) for the infinity path.
- Unsure: exact image-variable flow in the systemImageNamed fallback path (IVar3 is reassigned in one branch). Meaning of FUN_10069c590, FUN_10101f8e0, FUN_101016780, and FUN_101020580.

## 0x100cbcde8 MusicCore.AccessibilityIdentifier.nowPlayingAudioBadgeDolbyButton (unsafeMutableAddressor)
- Does: Lazy static accessor. Runs swift_once on DAT_10145b9d8, then returns the address of the static.
- Calls out: _swift_once (FUN_100cbcd10 initializer). Called by FUN_1001adf3c.

## 0x1001d1240 FUN_1001d1240
- Does: Lazily caches a witness table for AttributeScopes UIKit Font attribute key (AttributedStringKey).
- Calls out: _swift_getWitnessTable.

## 0x100cbcc3c MusicCore.AccessibilityIdentifier.nowPlayingAudioBadgeLosslessButton (unsafeMutableAddressor)
- Does: Lazy static accessor (swift_once on DAT_10145b9d0). Same shape as the Dolby accessor.
- Calls out: _swift_once (FUN_100cbcb64). Called by FUN_1001adf3c.

## 0x1001aec18 FUN_1001aec18
- Does: Returns the UIImage for an audio-badge enum (param & 0xff). Cases 0, 1, 2 use SF Symbol names. Cases 3, 4, 5, 6 use named images from a bundle. Case 7 returns nil. Everything else falls back to a warning symbol.
- Fields r: none on self (static bundle at DAT_1014d3050, lazy via DAT_10143bd90).
- Calls out: _swift_once (FUN_1005f00fc bundle init), objc_stub::FUN_10101d460 (UIImage named-in-bundle), objc_stub::_systemImageNamed:, Swift String bridging.
- Values (strings as the decompile shows them; literal lengths in the decompile do not all match the visible fragments, so treat exact text as unsure):
  - 0: "apple.haptics.and.music.note".
  - 1: visible fragment "d.music.note.slash" (start cut off in the decompile).
  - 2: a literal labeled s_Hi_Res_Lossless (visible text "Hi-Res Lossless"-like; exact symbol name unsure).
  - 3: key "detail.label.dolby.atmos" with an offset of -0x20 applied to the pointer (text cut in decompile), via the bundle path.
  - 4: key "detail.label.dolby.audio", via the bundle path.
  - 5 and 6: key "detail.label.dolby.atmos" (visible fragment), via the bundle path. Same visible text as case 3, so the real key may differ.
  - 7: returns nil.
  - 8 and above: fallback "...exclamationmark.triangle" (visible fragment "d.exclamationmark.triangle"), via _systemImageNamed:.
- Unsure: exact full literal strings for cases 1, 2, 3, 5, 6, and 8+. Why the bundle path has a -0x20 offset in case 3.

## 0x1001ad730 FUN_1001ad730
- Does: Returns a char (a state byte). It checks the device idiom and the playing item, then either returns the stored _playingItemAudioTrait byte or the hapticsState byte. The haptics path depends on FUN_101021bc0 on musicHapticsManager and on hapticsState != 3.
- Fields r: MusicNowPlayingControlsViewController::nowPlaying, ::musicHapticsManager, ::hapticsState, ::_playingItemAudioTrait.
- Calls out: objc_stub::currentTraitCollection (UITraitCollection), ::userInterfaceIdiom, ::tracklist, ::playingItem, ::duration (fills a 50-byte struct; the byte at offset 46 is read as a flag), FUN_101030220, FUN_10101f7c0, FUN_101021bc0, _swift_unknownObjectRelease.
- Values: hapticsState == 3 is excluded (3 is a sentinel, inferred "none").
- Unsure: what idiom != 0 means (inferred: non-phone idiom). Meaning of the duration flag byte.

## 0x100cbcf94 MusicCore.AccessibilityIdentifier.nowPlayingAudioBadgeSpatialButton (unsafeMutableAddressor)
- Does: Lazy static accessor (swift_once on DAT_10145b9e0). Same shape as the other AccessibilityIdentifier accessors.
- Calls out: _swift_once (FUN_100cbcebc). Called by FUN_1001adf3c.

## 0x1001d1294 FUN_1001d1294
- Does: Lazily caches a witness table for AttributeScopes UIKit ForegroundColor attribute key.
- Calls out: _swift_getWitnessTable.

## 0x1001aedec FUN_1001aedec
- Does: Builds a localized accessibility label (LocalizationValue plus Locale.current plus localized(table:bundle:locale:comment:)) for an audio-badge enum. The result is not returned and not used in the decompile.
- Fields r: none.
- Calls out: __s10Foundation6LocaleV7current, __sSS10FoundationE17LocalizationValue (stringLiteral), __sSS10FoundationE9localized(table:bundle:locale:comment:), __chkstk_darwin.
- Values, by param_1:
  - 0: literal (count 19) from address 0x10107dc00 (text not visible in decompile).
  - 1: "Music Haptics".
  - 2: "Haptics Paused".
  - 3 and 4: no literal (returns).
  - 5: literal (count 18) from address 0x10107dc20 (text not visible).
  - 6: "Lossless".
  - 7: no literal (returns).
  - 8 and above: "Spatial Audio".
- Unsure: whether the localized result is used anywhere. Why cases 3 and 4 have no label. Meaning of the case 0 and 5 literals.

## 0x1001bb848 FUN_1001bb848
- Does: Generic lazy-storage getter. Reads an ivar offset from *param_1, returns the stored object if non-nil; otherwise calls the closure param_2 and stores the result.
- Calls out: the closure param_2 (not named), _objc_retain.

## 0x100e33174 UIViewPropertyAnimator.MusicUtilities.springTimingParameters(UISpringTimingParameters) (convenience init)
- Does: Creates a UIViewPropertyAnimator from UISpringTimingParameters. Allocates the ObjC object, retains the timing parameters, then calls init with them.
- Calls out: _swift_getObjCClassFromMetadata, _objc_allocWithZone, objc_stub::FUN_10102cbe0 (retain-like), objc_stub::FUN_10101e1c0 (init with timing parameters; inferred init(timingParameters:)). Called by FUN_1001b7cd0.
- Values: none in this function (spring values are supplied by the caller).

## 0x100105320 FUN_100105320
- Does: Thunk. Forwards two args to FUN_100012550 with three static data addresses.
- Calls out: FUN_100012550. Called by FUN_10062e090.

## 0x10062cf34 FUN_10062cf34
- Does: Tooltip-active state tracker. If the global flag DAT_10143d6f8 == 1, it logs "ToolTips are disabled, skipping p..." (text cut off in the label) and returns. Otherwise it compares the value passed in (param_1) with the stored value at self+0x10 and logs "Become active %{public}s" or "Resigned active %{public}s" when it changes. On a resign with param_1+8 set, it calls FUN_10062ea00.
- Fields r: DAT_10143d6f8 (global disabled flag), self+0x10 (stored state, accessed under _swift_beginAccess), param_1 (new value), param_1+8 (flag).
- Fields w: self+0x10 (via FUN_100114770 copies).
- Calls out: FUN_100005f84 and the Logger chain, FUN_100112ac4 (copy), FUN_1000f5e60 (destroy), FUN_1001147c4, FUN_100114818, FUN_100114770, FUN_100012840 (string describe), FUN_10062c484, FUN_100008748, FUN_10062ea00, _os_log_type_enabled, __os_log_impl.
- Values: os_log format codes 0x8220102 and 0xc (%{public}s).
- Unsure: what the tracked value is (inferred: tooltip active or app-active state). Meaning of FUN_10062ea00 and FUN_10062c484.

## 0x100909830 FUN_100909830
- Does: Writes one entry into a Swift native dictionary/hash storage at a bucket index (copy-on-write check, bounds check, occupancy-bit check, count check, then write and bookkeeping).
- Fields r: storage +0x20 (log2 capacity), +0x24 (count, uint), +0x30 (entries), +0x38 (occupancy bitmap).
- Calls out: _swift_isUniquelyReferenced_nonNull_native, FUN_100110084 (copy when not unique), FUN_1001147c4 (initWithTake), FUN_100173e8c (bookkeeping).
- Values: entry stride 0x60 bytes.
- Unsure: owning type. It is not UI-specific.

## 0x1006295e0 FUN_1006295e0
- Does: Probes the same Swift native dictionary storage for an entry whose first byte equals param_2. Returns (bucket index, stored count) on a hit, or (0, 0) on a miss.
- Fields r: storage +0x20, +0x24, +0x30, +0x38.
- Calls out: __ss10_HashTableV11startBucket (Swift _HashTable), FUN_1000b9454 (bookkeeping).
- Values: entry stride 0x60, bitmap probing on 64-bit words.
- Unsure: what the key byte is. Owning type.

## 0x100632a70 FUN_100632a70
- Does: Returns the constant string "(NowPlaying)" as a Swift String. The decompile also builds a tooltip identifier from param (0 to 6) and appends it to a local, but that local is not returned.
- Calls out: __sSS6appendyySSF, _swift_bridgeObjectRelease. Called by FUN_10062e714 (and by FUN_10062e714 only in this batch).
- Values, identifiers built (not returned):
  - param 0: "com.apple.Music.Tooltip.Sing"
  - param 1: "Tooltip.SharePlayTogether" (fragment)
  - param 2: "com.apple.Music.Tooltip.LyricsTranslation"
  - param 3: "com.apple.Music.Tooltip.LyricsTransliteration"
  - param 4: "com.apple.Music.Tooltip.LyricsTransliterationSing" (fragment)
  - param 5: "com.apple.Music.LibraryView.RecentlyAdded" (fragment)
  - param 6: "com.apple.Music.Tooltip.SmartTransition" (fragment)
- Unsure: whether the appended identifier is used. The literal list above is partly visible fragments.

## 0x100114818 FUN_100114818
- Does: Thunk. Calls _swift_cvw_destroy and returns its arg.

## 0x10062e714 FUN_10062e714
- Does: Tooltip acknowledgement. If param_1 byte != 3 and thunk_FUN_1000123c8 says the tooltip is acknowledged, it logs "Acknowledging %{public}s after b..." (text cut off), with the identifier from FUN_100632a70(param_3). Then it calls FUN_10062b5c4(param_3) and FUN_100631eb8(param_3).
- Fields r: *param_2 (tooltip record), param_1 byte.
- Calls out: thunk_FUN_1000123c8, FUN_100632a70, FUN_100012840, FUN_10062b5c4, FUN_100631eb8, Logger chain, __os_log_impl, _swift_arrayDestroy, _swift_slowAlloc and _swift_slowDealloc.
- Values: param_1 byte != 3 is the gate. os_log format code 0x8220202.
- Unsure: what FUN_10062b5c4 and FUN_100631eb8 do (inferred: mark-shown and persist). Full log text.

## 0x1004b1920 FUN_1004b1920
- Does: Destroy helper. If param_3 == -1 it returns, otherwise it calls FUN_1000b9454 (release of an enum payload).
- Calls out: FUN_1000b9454.

## 0x1000f22b0 FUN_1000f22b0
- Does: Thunk. Forwards to FUN_1000f57b0 with two static addresses.
- Calls out: FUN_1000f57b0.

## 0x1001147c4 FUN_1001147c4
- Does: Thunk. Calls _swift_cvw_initWithTake(dst, src) and returns dst.

## 0x100632f4c FUN_100632f4c
- Does: Thunk. Fetches a metadata table (FUN_100005760) and calls its value witness at offset +0x18 (copy-like). Returns the destination.
- Calls out: FUN_100005760.

## 0x100484228 NowPlayingAttributionView.backgroundView (lazy getter)
- Does: Returns the lazily-stored backgroundView, creating it with FUN_10048428c when nil.
- Fields r/w: NowPlayingAttributionView::___lazy_storage___backgroundView.
- Calls out: FUN_10048428c.

## 0x100484494 NowPlayingAttributionView.artworkView (lazy getter)
- Does: Returns the lazily-stored artworkView. When nil, it creates a MusicCoreUI.Artwork via Artwork.init() and then an Artwork.View via init(configuration:), and stores the view.
- Fields w: NowPlayingAttributionView::___lazy_storage___artworkView.
- Calls out: __s11MusicCoreUI7ArtworkVACycfC (Artwork init), __s11MusicCoreUI7ArtworkV4ViewC13configurationAeC_tcfc (Artwork.View init with configuration), _objc_allocWithZone, __s11MusicCoreUI7ArtworkV4ViewCMa.
- Values: none.

## 0x100ceb27c MusicCoreUI.Artwork.Caching.Reference (metadata accessor)
- Does: Returns the constant metadata address 0x10145cec0.
- Calls out: _objc_opt_self.

## 0x100047690 MusicCoreUI.Artwork.with(_:) (static)
- Does: Builds a default Artwork value, then runs the caller's closure on it.
- Fields w (default state): Artwork fields zeroed (+0x00 to +0x20 region), the byte at +0x40 set to 0xff (default/unset marker), the byte at +0x20 set to 0, the Decoration corner configuration storage set via storeEnumTagSinglePayload(..., 1, 1), Decoration background color set to UIColor.blackColor, Decoration flag at its +0x1c offset set to 1, a second block zeroed, and the byte at +0x28 set to 1.
- Calls out: UIColor.blackColor (objc_stub::blackColor), Artwork.Decoration metadata, UICornerConfiguration metadata, closure invoke (param_2).
- Values: default byte 0xff, flags 1, corner tag args (1, 1), black background.
- Unsure: exact field names. Meaning of the corner tag args (inferred: none or unset).

## 0x100048064 MusicCoreUI.Artwork.View.typedConfiguration (setter)
- Does: Setter for Artwork.View.typedConfiguration. Copies the old value out, copies the new value in under exclusive access (beginAccess, endAccess), then destroys the old value.
- Fields w: Artwork.View::typedConfiguration.
- Calls out: FUN_100043c40, FUN_1000484a0, FUN_10004851c, FUN_10004509c, _swift_beginAccess, _swift_endAccess.
- Values: access kind 0x21 (modify).

## 0x1004845c0 FUN_1004845c0
- Does: Builds a UILabel with a semibold caption1 font, auto-adjusting for content size, and a max content size category.
- Calls out: objc_allocWithZone (UILabel), objc_stub::init, FUN_100005e48, __sSo6UIFontC11MediaCoreUIE13preferredFont(forTextStyle:weight:), ::setFont:, FUN_101027200(0, float, 1), ::setAdjustsFontForContentSizeCategory:, ::setMaximumContentSizeCategory:.
- Values:
  - Font: preferredFont(forTextStyle: UIFontTextStyleCaption1, weight: UIFontWeightSemibold).
  - FUN_101027200 float arg 0x447a0000 = 1000.0 (the property it sets is not known).
  - setAdjustsFontForContentSizeCategory: 1 (YES).
  - setMaximumContentSizeCategory: UIContentSizeCategoryExtraExtraExtraLarge.
- Unsure: the receiver of several calls is 0 in the decompile, so they probably apply to the new label. The property set by FUN_101027200 (inferred: a max width).

## 0x10048d074 NowPlayingRouteSharePlayTogetherControl (style update)
- Does: Applies the current style to the SharePlay-together route control. It builds a base symbol configuration, then switches on style.byte1 and the style payload. It sets container backgrounds, hides or shows containers, sets the route button symbol configuration, sets a corner configuration, and swaps three constraint sets (active, inactive, routeOnly). Ends with setNeedsUpdateConfiguration on the SharePlay button and invalidateIntrinsicContentSize on self.
- Fields r: NowPlayingRouteSharePlayTogetherControl::style (byte at +8, payload at +0), ::sharePlayTogetherButtonContainerView, ::routeButtonContainerView, ::routeButton, ::sharePlayTogetherButton, ::activeStyleConstraints, ::inactiveStyleConstraints, ::routeOnlyStyleConstraints.
- Fields w: container hidden flags, container background colors, route button preferredSymbolConfiguration, view cornerConfiguration.
- Calls out: objc_stub::configurationWithTextStyle:, ::configurationWithWeight:, ::configurationByApplyingConfiguration:, ::setHidden:, ::setBackgroundColor:, ::clearColor, ::setPreferredSymbolConfiguration:, ::setNeedsUpdateConfiguration, ::invalidateIntrinsicContentSize, ::activateConstraints:, ::FUN_10101a9c0 (constraint array, inferred deactivate for two sets and activate for one), FUN_101023d20, FUN_101017dc0, FUN_10102ed20, UICornerConfiguration.none, UICornerConfiguration.capsule(maximumRadius:), UIView.cornerConfiguration setter.
- Branches:
  - byte1 == 1 and payload nil: route-only layout. Hide the SharePlay container, clear the route container background, set the route button to title3 weight 6, set corner none, activate routeOnly constraints and deactivate active and inactive.
  - byte1 == 1 and payload set: show the SharePlay container, set backgrounds from FUN_101023d20 and FUN_101017dc0, set capsule corner configuration, activate inactive constraints and deactivate active and routeOnly.
  - byte1 != 1: show the SharePlay container, set background from FUN_10102ed20 and FUN_101017dc0, set capsule corner configuration, activate active constraints and deactivate inactive and routeOnly.
- Values:
  - Base symbol config: textStyle UIFontTextStyleSubheadline, weight 7.
  - Route-only symbol config: textStyle UIFontTextStyleTitle3, weight 6.
  - Capsule corner: UICornerConfiguration.capsule(maximumRadius:) called with an optional Double (0 value, flag 1). Whether that means nil is unsure.
  - Background colors: clearColor for route-only; the other colors come from FUN_101023d20, FUN_101017dc0, FUN_10102ed20 (not visible).
- Unsure: exact style case names. Whether the constraint helper is deactivate (inferred). Receiver for the cornerConfiguration setter.

## 0x10069a110 FUN_10069a110
- Does: Thunk. Calls FUN_10069a140(param_1, FUN_1006c3d8c).
- Calls out: FUN_10069a140.

## 0x10048ea90 FUN_10048ea90
- Does: Draws the SharePlay badge. If isBadgeVisible != 1, it clears the containerView layer mask and hides badgeView. Otherwise it creates a CAShapeLayer whose path is a circle plus a rectangle, uses even-odd fill, uses it as the containerView layer mask, shows badgeView, and sets its center and frame.
- Fields r: NowPlayingRouteSharePlayTogetherControl::isBadgeVisible, ::containerView, ::badgeView (w: hidden, center, frame).
- Calls out: _objc_allocWithZone (CAShapeLayer), objc_stub::init, _CGPathCreateMutable, objc_stub::bounds, _CGRectGetMaxX, _CGRectGetWidth, _CGRectGetHeight, CGMutablePath addEllipse(in:transform:), addRect(_:transform:), objc_stub::FUN_101029e00 (setPath, inferred), FUN_1010281e0 (setFillRule), kCAFillRuleEvenOdd, objc_stub::FUN_101029220 (layer mask, inferred), ::setCenter:, ::setFrame:, ::setHidden:, ::frame, ::layer, FUN_10048cdcc, FUN_10048cdf0, FUN_10048ce14 (lazy globals).
- Values:
  - Identity CGAffineTransform: a=1.0 (0x3ff0000000000000), d=1.0, others 0.
  - Ellipse x = maxX - D1 + D2, y = -D2, width and height = D1, where D1 = DAT_1014d2b80 and D2 = DAT_1014d2b88 (lazily set, values not visible).
  - Rect x = 0, y = -D2, width = w + D2, height = h + D2.
  - Fill rule: even-odd.
- Unsure: D1 and D2 values. Meaning of the badge (inferred: SharePlay badge cutout). FUN_10048ce14 value.

## 0x100cbc234 MusicCore.AccessibilityIdentifier.nowPlayingShuffleButton (unsafeMutableAddressor)
- Does: Lazy static accessor (swift_once on DAT_10145b9a0). Called by FUN_1007874e4.

## 0x10003a844 FUN_10003a844
- Does: Lazily caches the ObjC class metadata for UIFont (swift_getObjCClassMetadata).
- Calls out: _swift_getObjCClassMetadata. Called by FUN_1007874e4 and FUN_100933710.

## 0x100cbc3e0 MusicCore.AccessibilityIdentifier.nowPlayingRepeatButton (unsafeMutableAddressor)
- Does: Lazy static accessor (swift_once on DAT_10145b9a8). Called by FUN_100933710.

## 0x100db1e08 FUN_100db1e08
- Does: Refreshes the TrackTitleStackView.Label text. It reads the text (TrackMetadata.StringKind, multi-payload). When text is set, it writes a UIButton.Configuration title (attributedTitle or plain) if contentViewKind flag == 1, otherwise UILabel text or attributedText. It then reads the text again, converts it, and sets a Bool flag on the label view (FUN_101026360), then invalidates intrinsic content size.
- Fields r: TrackTitleStackView.Label::text, ::contentViewKind (byte at +8 used as flag), ::view.
- Fields w: UILabel text and attributedText (via objc_stub::setText:, setAttributedText:) or UIButton configuration.
- Calls out: UIButton.Configuration.plain(), .title setter, .attributedTitle setter, UIButton.configuration getter and setter, _$s10Foundation16AttributedString, FUN_100db3218, FUN_100db4270, FUN_100db543c, FUN_100db5904, FUN_100db3214, FUN_1010155e0 (String check), FUN_101026360 (Bool on view), ::invalidateIntrinsicContentSize, NSString bridging.
- Values: the flag set on the view is 1 only when text is non-nil and FUN_1010155e0(text) returns true, otherwise 0. Plain-text and attributed branches are selected by the enum tag.
- Unsure: meaning of FUN_1010155e0 and FUN_101026360. Exact enum case names for StringKind.

## 0x100db2a7c FUN_100db2a7c
- Does: Computes lineOutsets for TrackTitleStackView.Label. If text is non-nil and containsExcessiveHeightCharacters is true, it uses CTFontGetLanguageAwareOutsets on the label's font to fill four outset values. Otherwise it uses UIEdgeInsetsZero. Writes the result to lineOutsets.
- Fields r: TrackTitleStackView.Label::text, font at +0x10 (inferred UIFont), ::lineOutsets is written.
- Fields w: TrackTitleStackView.Label::lineOutsets (4 values).
- Calls out: _CTFontGetLanguageAwareOutsets, MusicUtilities String.containsExcessiveHeightCharacters, Foundation AttributedString characters, _swift_beginAccess, _swift_bridgeObjectRetain and Release.
- Values: default is UIEdgeInsetsZero.
- Unsure: exact meaning of the Bool check (inferred: tall glyphs needing outsets).

## 0x100dae514 FUN_100dae514
- Does: Returns a Bool that compares the view of the TrackTitleStackView.Label with the view of the other labels (param_1, param_2, param_4). It also checks against a MarqueeView type.
- Fields r: TrackTitleStackView.Label::view on param_1, param_2, param_4.
- Calls out: FUN_100005e48 (metatype), _$sSo8NSObjectC10ObjectiveCE2eeoi (===), and the MarqueeView type (PTR_MarqueeView).
- Values: MarqueeView type comparison (in the decompile this compares a value with itself, so it is always true for that branch; that looks like a decompile artifact).
- Unsure: intent of the MarqueeView branch.

## 0x1000576ec FUN_1000576ec
- Does: Diff-and-apply for TrackTitleStackView.Label configuration. It builds a state snapshot from self+0x10..+0x68 and compares it with the incoming 12-word configuration (param_1). If the state is equal, it returns early after the marquee check. If the incoming flag (param_1[9] == 1) differs from the stored flag, it rebuilds contentViewKind. It then refreshes the text via FUN_100db12fc, and calls FUN_100db1e08 when the text is in the non-nil multi-payload case.
- Fields r: self+0x10..+0x68 (names not visible: text pieces, Double values at +0x30, +0x40, +0x50, flags at +0x58, object refs at +0x10, +0x20, +0x60, +0x68).
- Fields w: TrackTitleStackView.Label::contentViewKind (object + flag byte), and text (via FUN_100db12fc/FUN_1000f5e60).
- Calls out: FUN_100005760, FUN_100005e48, FUN_10003ba80, FUN_10003eb94, FUN_10003f5ec, FUN_10003fde0, FUN_100db35ac, FUN_100db3840, FUN_100db2e40, FUN_100db12fc, FUN_100db1e08, FUN_100db543c, FUN_100db3840, _swift_beginAccess, _swift_getEnumCaseMultiPayload, NSObject ===.
- Values: no literal UI constants. Bool gate on param_1[9] == 1 and self+0x58 == 1.
- Unsure: names of the snapshot fields. Meaning of the marquee path (FUN_10003f5ec and FUN_10003fde0).

## Summary

Classes covered (by name in the decompile): MusicNowPlayingControlsViewController, NowPlayingViewController, NowPlayingLyricsViewController, NowPlayingRouteSharePlayTogetherControl, NowPlayingAttributionView, MusicCoreUI.Artwork and Artwork.View, MusicCore.AccessibilityIdentifier (static accessors), MusicCore.NowPlaying.TrackTitleStackView.Label, UIViewPropertyAnimator.MusicUtilities, Swift native dictionary helpers, and several unnamed FUN_ functions (FUN_1001a84ec, FUN_1001be738, FUN_1001aec18, FUN_1001aedec, FUN_1001ad730, FUN_10062cf34, FUN_10062e714, FUN_100632a70).

Flows seen:
- Queue and repeat and shuffle badge update (FUN_1001be738), which picks an SF Symbol from repeatType, shuffleType, and the infinity case.
- Audio badge (haptics, Dolby, lossless, spatial): image lookup (FUN_1001aec18), accessibility label (FUN_1001aedec), and state byte (FUN_1001ad730).
- SharePlay-together route control style switch and badge cutout (FUN_10048d074, FUN_10048ea90).
- Track title label refresh and diff (FUN_1000576ec, FUN_100db1e08, FUN_100db2a7c).
- Tooltip active and acknowledgement logging (FUN_10062cf34, FUN_10062e714).
- Artwork default configuration (MusicCoreUI.Artwork.with).

Most important addresses:
1. 0x1001be738 FUN_1001be738: queue-mode badge symbol selection.
2. 0x1001aec18 FUN_1001aec18: audio-badge image mapping (case table).
3. 0x1001aedec FUN_1001aedec: audio-badge accessibility labels.
4. 0x10048d074 NowPlayingRouteSharePlayTogetherControl style update: three style branches and symbol and constraint sets.
5. 0x1000576ec FUN_1000576ec: TrackTitleStackView.Label state diff and apply.
6. 0x10062e714 FUN_10062e714: tooltip acknowledgement.
