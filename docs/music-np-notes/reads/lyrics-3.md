# lyrics-3

Source: /home/user/ghidra-out/batches/lyrics-3.c (7522 lines, 53 functions, read in full).
Offsets written as `+0xNN` are raw offsets where the decompiler gave no field name. Constants below are decoded from hex bit patterns; "inferred" marks interpretation.

## 0x100e6e6c4 FUN_100e6e6c4
- Does: Layout/update pass on `SyncedLyricsLineLayer.SBS_TextContentLayer.TextLayer`. If the text layer `isSelected`, it either re-applies the spec block to the text container (param bit0 set) or, for each run sublayer, sets a flag, schedules a deferred main-queue callback, and sets background colors. If not selected, it sets the frame of each run's gradient layer.
- Fields: r `TextLayer::isSelected`, `TextLayer::textContainer`, `TextLayer::specs` (0x370-byte block, +0x220 read as a double); sublayer r +0x39, +0x3a, +0x70 (gradientLayer), +0x88 (double), +0xe8/+0xf0 (color), +0xf8; w sublayer +0x78 = 1.
- Calls out: FUN_100e6ca58 (copy specs), FUN_100e6cbb8 (release specs), FUN_100e8b0f8, FUN_100e89920, FUN_100e898e0, FUN_100e6cb20 (color), `CATransaction.performWithoutAnimation`, `OS_dispatch_queue.main`, `asyncAfter`, `CTFont.lineHeight`, `CGRectGetHeight/Width`, `CALayer.setBackgroundColor:`, `setFrame:`.
- Values: specs block 0x370 bytes (880). Gradient frame: `h = lineHeight * local_300`, `d = ABS(h + 2*local_1d0 - rectHeight) * 0.5`; frame = (x = d or -d depending on flag +0x3a, y = -d, w = d, h = 2d + (+0x88)). asyncAfter delay not decoded.
- Unsure: meaning of local_300, local_1d0, the delay argument, and the exact sublayer field semantics.

## 0x100009028 FUN_100009028
- Does: Lazy one-time initializer for the Swift String witness table (cached at DAT_1014672e0).
- Calls out: `_swift_getWitnessTable`.
- Values: none.

## 0x100e6fef4 FUN_100e6fef4
- Does: Main text-layout routine for a TextLayer. Takes a width-like CGFloat (param_3; returns if <= 0), reads `transliteratedText` and `textLayoutDiffMetadata` (12-word record), positions each run by alignment (see Values), builds per-run layers from the spec blocks, adds them as sublayers, and then runs animator setup (FUN_100e64234, FUN_100e71b08, FUN_100e83f90) before a final `FUN_100e64968(0,1)` flush inside `CATransaction.performWithoutAnimation`.
- Fields: r `TextLayer::textContainer`, `transliteratedText`, `textLayoutDiffMetadata` (+0x00..+0x58 words), `renderedDirection` (2 means fall back to `direction`), `direction` (1 checked), `alignment`, `pendingTranslationUpdate` (compared to 0, 1, 2, values >=3 used), `kind`, `specs`. Text container rect at +0x40..+0x58; +0x38 = run array, +0x80 and +0x88/+0x90 used as animator state.
- Calls out: FUN_1005be0b0 (set/lookup), FUN_100e6b260 (create run layer), FUN_100e6fc4c, FUN_100e72bf0, FUN_100e897d8, FUN_100e897b8, FUN_100e89818, FUN_100e8982c, FUN_100edc8c4, FUN_100e64968; `objc_stub::addSublayer:`, `CGRectGetMaxX/Width`, `CGRectEqualToRect`, `CATransaction` begin/perform.
- Values: copies 0x370-byte spec blocks. Alignment handling: alignment == 1 sets run x = (bounds.maxX - runWidth) * 0.5 (centered); alignment == 2 sets x = bounds.maxX - runWidth (trailing); otherwise unchanged. Translation spec sub-blocks read at 0x310/0x318/0x320/0x328/0x330/0x338 (one branch) or 0x340/0x348/0x350/0x358/0x360/0x368 (other branch).
- Unsure: which pendingTranslationUpdate state means what; which spec sub-block is the translation line's.

## 0x100e6f804 FUN_100e6f804
- Does: Returns a Bool-like flag (1 or 0) telling the caller whether the text container must be re-laid out for a new width. Compares param_1 with `lastSizedWidth` and the container/translation label widths.
- Fields: r `TextLayer::textContainer`, `lastSizedWidth`, `translationLabel`, `pendingTranslationUpdate` (< 3 check).
- Calls out: `CGRectGetWidth`, `objc_stub::frame`.
- Values: threshold 1.0 points (`ABS(...) >= 1.0`) on both the width and label-width comparisons.

## 0x1004f8268 FUN_1004f8268
- Does: Tiny enum/Bool normalizer: returns the argument if it is < 2, else 0.
- Values: threshold 2.

## 0x100e8aa9c FUN_100e8aa9c
- Does: Returns an Objective-C class reference (0x10140e660) through objc_opt_self; class name not resolved.

## 0x100ef6068 FUN_100ef6068
- Does: Returns an Objective-C class reference (0x1014108d8) through objc_opt_self; class name not resolved.

## 0x100ebc078 _$s7LyricsX0A0C11TranslationV4LineVMa
- Does: Type metadata accessor for `LyricsX.Translation.Line`.
- Calls out: FUN_1000057d4.

## 0x100ea3d68 FUN_100ea3d68
- Does: Lazy singleton-metadata initializer for a class (cached at DAT_101467dd0).
- Calls out: `_swift_getSingletonMetadata`.

## 0x100ebb214 _$s7LyricsX0A0C8TextLineVMa
- Does: Type metadata accessor for `LyricsX.TextLine`.
- Calls out: FUN_1000057d4.

## 0x100e0389c _$sSo7CALayerC14MusicUtilitiesE18untransformedFrameSo6CGRectVvs
- Does: Setter for a CALayer `untransformedFrame` (MusicUtilities extension). Sets `position` so the layer's anchor lands at the rect's origin plus size times anchor, then sets `bounds` to the rect.
- Calls out: `CGRectGetMinX/MinY/Width/Height`, `objc_stub::anchorPoint`, `objc_stub::setPosition:`, `objc_stub::setBounds:`, `objc_stub::bounds`.
- Values: none; formula is position.x = minX + width * anchor.x, position.y = minY + height * anchor.y (inferred from the calls).

## 0x100e9e274 FUN_100e9e274
- Does: Setter for `SyncedLyricsLineLayer.blurRadius`. Non-animated path: sets a filter value through a key-path string (32-character key, not decoded) with an NSNumber of the radius. Animated path: turns off rasterization, builds a spec object and an animator closure, appends it to the animator list (+0x78) and flushes with `FUN_100e64968(0,1)`. Always stores the new radius.
- Fields: r/w `SyncedLyricsLineLayer::blurRadius`.
- Calls out: `__s12CoreGraphics7CGFloat...NSNumber`, `FUN_10102c720` (setValue:forKeyPath: inferred), `FUN_100e6686c`, `FUN_100e64234`, `FUN_100e6472c`, `FUN_100e64968`, `objc_stub::setShouldRasterize:`, `_swift_isUniquelyReferenced_nonNull_native`.
- Values: spec object = dVar 0.33 (0x3fd51eb851eb851f), 0 (+0x28), 0.2 (0x3fc999999999999a), 0.1 (0x3fb999999999999a), 0.12 (0x3fbeb851eb851eb8), kind byte = 5. Under FUN_100e64968 kind 5 means a cubic-bezier timing (0.33, 0, 0.2, 0.1) over 0.12 s. Spec object size 0x98.
- Unsure: the 32-character key path string.

## 0x100e64234 FUN_100e64234
- Does: Initializes an animator object: stores a target at +0x10, resets state arrays and sets (+0x58..+0x90), creates the object at +0x80 with FUN_100eb9164, stores a key/value object from FUN_100e6364c, and copies a 7-word spec into +0x20..+0x50.
- Fields: w +0x10, +0x18 (flag), +0x20..+0x50 (spec: +0x20 = 0.33, +0x28 = 0, +0x30 = 0.2, +0x38 = 0.1, +0x40 = 0.12, +0x48 = 0, +0x50 = kind byte), +0x58..+0x78 (arrays/set), +0x80..+0x90 (counters).
- Calls out: FUN_100eb9164, FUN_100e6364c, FUN_100e629ac, FUN_100eb9164, `_swift_beginAccess`, `_swift_bridgeObjectRelease`.
- Values: spec layout as above.

## 0x100e6686c FUN_100e6686c
- Does: Returns the metadata/class reference (0x1014670a0) for the animator-spec type; objc_opt_self.

## 0x100edc8c4 FUN_100edc8c4
- Does: Generic Swift array-buffer grow/copy helper (allocates with capacity, copies with arrayInitWithCopy or memmove, releases the source).
- Calls out: `_swift_allocObject`, `_malloc_size`, `_memmove`, `_swift_arrayInitWithCopy`.
- Values: element size 0x10 (two words); header 0x20.

## 0x100e64968 FUN_100e64968
- Does: The animation driver. It snapshots pending animator items, creates one animation per keypath, and attaches them to the target layers inside `CATransaction` with actions disabled. Animation type and timing come from the spec byte at +0x50. Each animation gets a UUID-suffixed key (`<keypath>-<uuid>`), a `fillMode` of Both, a begin time of `CACurrentMediaTime() + delay` (delay in +0x10), and a completion block (FUN_100e68074). If a matching animation already exists on the presentation layer it is removed, or its current value is used as the start value. A re-entrancy guard lives in DAT_1014d6798.
- Fields: r/w `+0x10` (delay), `+0x18` (pending flag), `+0x20..+0x50` (spec), `+0x58` (keypath/value dict), `+0x60` (item array), `+0x68` (pending closures), `+0x70` (set), `+0x78` (closures), `+0x80` (layer -> animation dict), `+0x88` (count).
- Calls out: `CACurrentMediaTime`, `CAMediaTimingFunction` (functionWithName:, initWithControlPoints via FUN_10101dee0), `CAFrameRateRange(minimum:maximum:preferred:)`, `objc_stub::addAnimation:forKey:`, `removeAnimationForKey:`, `presentationLayer`, `CATransaction` begin/commit/setDisableActions:, `CABasicAnimation`/`CASpringAnimation` animationWithKeyPath:, UUID, FUN_10102fdc0, FUN_101014a20 (value add/multiply), FUN_10102a9e0, FUN_1010281c0, FUN_1010286e0.
- Values:
  - kind 0: CASpringAnimation. Setters receive 0.2 (+0x30), 0.33 (+0x20) and 0 (+0x28); duration argument not visible.
  - kind 1: CABasicAnimation, `kCAMediaTimingFunctionEaseInEaseOut`, duration 0.33 (+0x20).
  - kind 2: CABasicAnimation, `kCAMediaTimingFunctionEaseIn`, duration 0.33.
  - kind 3: CABasicAnimation, `kCAMediaTimingFunctionEaseOut`, duration 0.33.
  - kind 4: CABasicAnimation, `kCAMediaTimingFunctionLinear`, duration 0.33.
  - kind 5 (and above): CABasicAnimation with cubic-bezier timing (0.33, 0, 0.2, 0.1) (from +0x20, +0x28, +0x30, +0x38), duration 0.12 (+0x40).
  - Frame rate range: minimum 80 (0x42a00000f), maximum 120 (0x42f00000f), preferred 120.
  - fillMode: kCAFillModeBoth. Option mask passed to FUN_1010286e0: 0x120002.
- Unsure: which FUN_1010277a0 / FUN_1010292a0 / FUN_10102bba0 setters map to which spring property; the spring duration; meaning of FUN_10102a9e0 (1) and of the 0x120002 mask.

## 0x100e037b4 _$sSo7CALayerC14MusicUtilitiesE18untransformedFrameSo6CGRectVvg
- Does: Getter for CALayer `untransformedFrame`. Returns the origin as position minus size times anchor (x shown; y not fully recovered in the output).
- Calls out: `CGRectGetWidth/Height`, `objc_stub::bounds`, `objc_stub::anchorPoint`, `objc_stub::FUN_101023500`.

## 0x100ee3b9c FUN_100ee3b9c
- Does: Returns an Objective-C class reference (0x10140fd68); name not resolved.

## 0x100ee3ce4 FUN_100ee3ce4
- Does: Lazy metadata initializer for `NSLayoutConstraint` (cached at DAT_101469198).

## 0x100ee384c FUN_100ee384c
- Does: Styles `SyncedLyricsTimestampLabel` for focus state. If Reduce Transparency is off and Solarium is enabled, applies a glass background (regular variant, smoothness 0; tint white when focused). Otherwise sets the container's background color to white when focused and to a default color otherwise. Then sets the layer's shadow opacity.
- Fields: r `SyncedLyricsTimestampLabel::isInFocusedState`, `containerView`.
- Calls out: `UIAccessibilityIsReduceTransparencyEnabled`, `SwiftUI.Solarium.isEnabled`, `UIKit._Glass` constructors, `objc_stub::setBackgroundColor:`, `objc_stub::setShadowOpacity:`, `objc_stub::whiteColor`, `objc_stub::FUN_10101cae0`, `objc_stub::layer`.
- Values: shadow opacity = global float DAT_1014d7e28 when focused, else 0. Glass smoothness argument 0.

## 0x100ef321c FUN_100ef321c
- Does: Lazy witness-table cache getter (stores into *param_1 once).
- Calls out: `_swift_getWitnessTable`.

## 0x100e01398 _$sSci14MusicUtilitiesE8register_7handlerScTyyts5Error_pGqd___yqd___7ElementQztYaKctRld__ClF
- Does: MusicUtilities extension that spawns a Swift concurrency task to run a handler, capturing the caller weakly. Called from SyncedLyricsViewController.viewDidLoad (inferred: subscription).
- Calls out: `_swift_task_create`, `_swift_allocObject`, `_swift_unknownObjectWeakInit`, `_$sScA15unownedExecutorScevgTj`, `_$sScP8rawValues5UInt8Vvg`.
- Values: task priority raw value 0x1c00 (OR'd with a UInt8 raw value in the other branch).
- Unsure: which stream/actor this is registered on.

## 0x100ee9ee8 FUN_100ee9ee8
- Does: Applies the controller's current specs (`SyncedLyricsViewController::_specs`, 0x370 bytes) to the view. Resolves the specs against the trait collection (`LyricsX.Specs.resolved(with:)`), pushes them to the line views and layers, sets scroll indicators, and re-lays out (FUN_100eeb1c0) if the resolved specs changed the geometry. Also toggles FUN_100ed34a8 / FUN_100ed1f9c based on a flag.
- Fields: r `_specs`, `scrollView`, `___lazy_storage___manager` (manager at +0x3d0 array of lines), `SyncedLyricsLineView::lineLayer`, `SyncedLyricsLineLayer::specs`; w scroll indicator via `setShowsVerticalScrollIndicator:` from specs +0x2f0.
- Calls out: `FUN_100ef5120` (specs-changed check), `LyricsX.Specs.resolved(with:)`, FUN_100ecde68, FUN_100ee6c10, FUN_100e9ccac, FUN_100ed7808, FUN_100eef2dc, FUN_100eeb1c0, FUN_100ed34a8, FUN_100ed1f9c, `objc_stub::isViewLoaded`, `objc_stub::traitCollection`, `objc_stub::setFrame:`.
- Values: specs byte +0x2f0 = showsVerticalScrollIndicator; byte +0x2f1 = flag compared with the earlier resolved flag.

## 0x100ef31a4 FUN_100ef31a4
- Does: Zero-fills a 0x370-byte specs block.
- Calls out: `_bzero`.

## 0x100ee7db0 FUN_100ee7db0
- Does: Refreshes animator state. If `lineUpdateAnimationData` is nil, it walks `currentAnimators` and calls FUN_100ee2670 per item. Otherwise it applies the update data (FUN_100ef50b4, FUN_100ef12a4, optional thunk_FUN_1000b3b4c) and calls FUN_100ee2670 per item. Finally, for each animator whose `objc_stub::state(...)` equals 1, it calls FUN_10102df00 and FUN_10101c360 with 0.
- Fields: r `currentAnimators` (+0x58/+0x60), `lineUpdateAnimationData`.
- Calls out: FUN_100ee2670, FUN_100eee3fc, FUN_100ef50b4, FUN_100ef12a4, `objc_stub::state`, `objc_stub::FUN_10102df00`, `objc_stub::FUN_10101c360`.
- Values: state == 1 triggers reset (1 = likely "running", inferred).

## 0x100ee82bc FUN_100ee82bc
- Does: Helper that measures a rect's height and minY, using the scroll view frame (mode 1) or contentInset (other mode), to compute a vertical offset. The return value is always 0 in this output, so the useful effect is unclear.
- Fields: r `_specs` (+0x38 mode bits), `scrollView`.
- Calls out: `CGRectGetHeight`, `CGRectGetMinY`, `objc_stub::frame`, `objc_stub::contentInset`.
- Unsure: intended output (returns 0 here).

## 0x100ed1e64 FUN_100ed1e64
- Does: Returns a Bool used by viewDidAppear. If there is a live controller and the manager is not backgrounded, it checks the current animator closure at +0x3a0; if that is false it returns (controller mode +0x3c8 == 2). Returns true when there is no manager or controller.
- Fields: r `+0x398`, `+0x3a0`, `+0x3c8`, `isBackgrounded` (controller).
- Calls out: `_swift_unknownObjectWeakLoadStrong`, FUN_100068cb4, FUN_100008748, FUN_1000f5e60.
- Values: mode byte value 2 is a check.

## 0x100012c3c FUN_100012c3c
- Does: Bridges a Swift String to a C string for os_log argument formatting (helper for FUN_100edaab4).
- Calls out: FUN_10000df34, FUN_10000e7cc, FUN_100008748, `_swift_bridgeObjectRetain`, `_swift_getObjectType`.

## 0x100e40958 _$sSo12UIUpdateLinkC14MusicUtilitiesE9addAction13withFrameRate7handlery...
- Does: Wraps a Swift closure in an Objective-C block (`__Block_copy`) and registers it with the UIUpdateLink through FUN_101016a80. Called from viewDidAppear.
- Calls out: `__Block_copy`, `__Block_release`, `_swift_allocObject`, `objc_stub::FUN_101016a80`.
- Values: the block literal word 0x42000000 is a block-layout field, not a frame rate. The frame rate is a parameter here, not a constant.
- Unsure: the frame-rate argument value.

## 0x100ecc1f4 _$s7LyricsX06SyncedA7ManagerC22setElapsedTimeProvider_11needsUpdate...
- Does: Stores the elapsed-time provider closure (+0x58/+0x60). If `needsUpdate` is set, it reads the provider, subtracts `spatialOffset` when flag +0x50 is set, looks up the line at `t + 0.1` (`line(before:useOriginalLines: false)`), and then either advances to the next line (`line(after:)`), updates the current line (+0x68), or notifies the delegate.
- Fields: r/w `SyncedLyricsManager` +0x58, +0x60 (provider), +0x50 (spatial flag), +0x48 (lines), +0x68 (current line), +0x38/+0x40 (weak delegate and vtable), +0x10 (owner), +0x18.
- Calls out: `_$s7LyricsX0A0C13spatialOffsetSdvg`, `_$s7LyricsX0A0C4line6before16useOriginalLines...`, `_$s7LyricsX0A0C4line5after...`, `_$s7LyricsX06SyncedA7ManagerC6updateyyF`, FUN_100eccf24, FUN_100eccec4, FUN_10002d600, FUN_100033874, `_swift_unknownObjectWeakLoadStrong`.
- Values: lookahead 0.1 s (`t + 0.1`); tolerance `ABS(t - lineStart) <= 0.1`. Delegate vtable offset 0x40 (the call `(*pcVar2)(dVar6)`), and 0x38.

## 0x100edb7c4 FUN_100edb7c4
- Does: Type metadata accessor for a class in LyricsX (TargetClassDescriptor 1011ad5b0).
- Calls out: FUN_1000057d4.

## 0x100ef3264 FUN_100ef3264
- Does: Initializer for `SyncedLyricsVisualExperienceManager`. Sets the weak owner, copies the default specs (FUN_100eca838) into +0x28..+0x398, sets timers/arrays/sets to empty, sets `lastTapDate` to nil and `allowAnimateToNextLineAfterScrollTimer` to 0.
- Fields: w +0x10 (weak owner), +0x18, +0x20, +0x28 (0x370 specs copy), +0x398, +0x3a0, +0x3a8..+0x3c0, +0x3c8 = 0 (mode), +0x3c9 = 1, +0x3d0/+0x3d8 (arrays), +0x3e0 (set), +0x3f0, +0x3f8, `lastTapDate`, `allowAnimateToNextLineAfterScrollTimer`.
- Calls out: FUN_100eca838, `_swift_unknownObjectWeakAssign`, `_swift_unknownObjectWeakInit`, `__s10Foundation4DateVMa`.

## 0x100e91718 FUN_100e91718
- Does: Lazy singleton-metadata initializer (cached at DAT_101467b20) for a class in LyricsX.
- Calls out: `_swift_getSingletonMetadata`.

## 0x100eaabfc _$s7LyricsX0A0C13spatialOffsetSdvg
- Does: Getter for `Lyrics.spatialOffset`. Finds the first set bit in the audio-attributes bitset and returns the double stored at that index in the value array.
- Fields: r `Lyrics::audioAttributes` (+0x20 bit count, +0x30 values, +0x38 bitset).
- Values: none beyond the bitset logic.
- Unsure: exact meaning of the stored value (inferred: offset in seconds).

## 0x100edaab4 FUN_100edaab4
- Does: Scroll and line-position pass. Reads the scroll view's contentOffset and frame, the container height (+0x...; falls back to the view frame height if <= 0), and each line layer's `line` rect. It computes each line's new frame, builds an array of batch closures for the line views, then either commits them (FUN_100eef544) or sets the scroll view's contentOffset to the current offset minus (+0x2e0 + +0xa0). It also writes an os_log message with `%{public}s` when a condition is met.
- Fields: r `scrollView`, `containerHeight`, `+0x2e0`, `+0xa0`, `+0xe0` (per-line spacing, multiplied by the line index), `+0x3d0` (lines), `SyncedLyricsLineView::lineLayer`, `SyncedLyricsLineLayer::line`.
- Calls out: `objc_stub::contentOffset`, `objc_stub::setContentOffset:`, `objc_stub::frame`, `objc_stub::view`, FUN_100ed96a4, FUN_100ed7580, FUN_100ed7808, FUN_100edd5c4, FUN_100eef2dc, FUN_100eef544, `os_log_impl`, `LyricsX.Logger`.
- Values: per-line offset = spacing (+0xe0) * index; spacing constants not decoded here.
- Unsure: the exact log text (only partially decoded) and the spacing field's unit.

## 0x100e9dc90 FUN_100e9dc90
- Does: Marks a lyric line as scrolling. Calls the content layer's vtable slot, sets `isScrolling` = 1, clears the animator closure with FUN_100e9ccac, and calls FUN_100e9ddd0.
- Fields: r/w `SyncedLyricsLineLayer::isScrolling` (set to 1), `contentLayer`.
- Calls out: FUN_100e9ccac, FUN_100e9ddd0, `_swift_getObjectType`.

## 0x100ecc5e4 __s7LyricsX06SyncedA7ManagerC6updateyyF (SyncedLyricsManager.update)
- Does: Per-tick update of the lyrics manager. Reads the time from the provider, subtracts spatialOffset when the flag is set, checks the nearest line (`line(before:)` / `line(after:)`) and the instrumental/songwriters line types, and notifies the delegate through vtable calls for the current line. It also resets to the empty state when no lines remain (FUN_100ecd3ec).
- Fields: r `+0x58`, `+0x60`, `+0x50`, `+0x48` (lines), `+0x18` (time function), `+0x30`, `+0x68`, `+0x38/+0x40` (delegate weak + vtable).
- Calls out: `_$s7LyricsX0A0C16InstrumentalLine...`, FUN_100ec0b24, FUN_100eccf8c (returns Bool: current line changed), FUN_100ecd2b0, FUN_100ecd53c, FUN_100ecd3ec, `_$sST14MusicUtilitiesE6sorted2by...` (sorted by KeyPath), `_swift_getKeyPath`.
- Values: time comparisons only (no literals). Delegate calls at vtable offsets 0x18, 0x28, 0x30, 0x38 (method meanings not recovered).
- Unsure: the delegate method names.

## 0x100ecdcc4 FUN_100ecdcc4
- Does: Linear search over an NSObject collection, returning 1 if any element `==` the argument.
- Calls out: `_$sSo8NSObjectC10ObjectiveCE2eeoiySbAB_ABtFZ`, FUN_100ee29d4.

## 0x100eee3fc FUN_100eee3fc
- Does: Returns the array of line views whose frame intersects the visible rect (contentOffset plus view frame; container height fallback). The visible rect is built from the scroll view.
- Fields: r `scrollView`, `containerHeight`, `+0x3d0` (lines).
- Calls out: `objc_stub::contentOffset`, `objc_stub::view`, `objc_stub::frame`, `CGRectIntersectsRect`, FUN_100ee6c10.
- Values: none beyond the containerHeight fallback (<= 0 uses view height).

## 0x100ed040c FUN_100ed040c
- Does: Schedules a layout pass. If the weak controller is alive: when no animator is running it runs the pass inside `performWithoutAnimation`; when animators are running it queues the pass on them through FUN_101016be0.
- Fields: r `currentAnimators` (+0x58), weak controller (+0x10), +0x18.
- Calls out: `objc_stub::performWithoutAnimation:`, `objc_stub::FUN_101016be0`, `__Block_copy`, `__Block_release`, `_swift_isEscapingClosureAtFileLocation`.

## 0x100eeb1c0 FUN_100eeb1c0
- Does: viewDidLayoutSubviews worker. Runs FUN_100ee7db0 (animator refresh). Then sets the scroll view's contentInset top from the specs: when the specs enable a fixed inset (byte +0 == 1) it applies +0x40; otherwise mode bits (+0x38 >> 6) select between a percent-of-height computation (`value/100 * specs+0x18 - font.ascender`), the first line's untransformed frame (FUN_100ee82bc), or the font's bodyLeading. It then sets contentOffset when the new offset is above the inset.
- Fields: r `_specs` (+0x00, +0x18, +0x38, +0x40, +0xe0 font ref), `scrollView`, `containerHeight`, `manager` (+0x3d0 lines).
- Calls out: FUN_100ee7db0, FUN_100ee82bc, `__sSo9CTFontRefa14MusicUtilitiesE8ascender...`, `...bodyLeading...`, `__sSo6UIViewC14MusicUtilitiesE18untransformedFrame...`, `objc_stub::setContentInset:`, `objc_stub::setContentOffset:`, `objc_stub::contentInset`, `objc_stub::contentOffset`.
- Values: percent divisor 100.0.

## 0x1000273cc FUN_1000273cc
- Does: Forwards to FUN_10000fd54 (generic helper). One-line wrapper.

## 0x100ed1f9c FUN_100ed1f9c
- Does: Applies focus and blur state to the lyric lines. Skips when the controller is gone or when high contrast/accessibility conditions hold (checks specs +0x319 and `accessibilityContrast`). For each line it sets `blurRadius` to min(distance + 3, 4.0) via an animated spec (the same bezier spec as FUN_100e9e274) and sets a per-line offset (3.0 or 0.0) via FUN_100ed9a58. It also updates the active set (+0x3e0) and finally clears `isScrolling` (set to 0) on lines in +0x3d0.
- Fields: r `_specs` (+0x319 flag, +0x3c8 mode), `+0x20` (line set owner), `+0x3d0`, `+0x3e0`; w `SyncedLyricsLineLayer::blurRadius`, `isScrolling` (0), line alpha/offset.
- Calls out: FUN_100e6686c, FUN_100e64234, FUN_100e6472c, FUN_100e64968, FUN_100ed9a58, FUN_100ec4534, FUN_100ec6094, FUN_100e9ccac, FUN_100e9e274, `objc_stub::setShouldRasterize:`, `objc_stub::traitCollection`, `objc_stub::accessibilityContrast`, `objc_stub::FUN_10102c720`, `objc_stub::contentOffset`, `objc_stub::frame`, `objc_stub::view`.
- Values: spec object = 0.33 / 0 / 0.2 / 0.1 / 0.12 / kind 5 (bezier 0.33,0,0.2,0.1, duration 0.12 s); blur cap 4.0; blur distance offset +3; per-line offset 3.0 or 0.0.
- Unsure: which accessibilityContrast value counts as "high".

## 0x100ef4cd8 FUN_100ef4cd8
- Does: Generic value-witness helper (initializeWithCopy, witness slot +0x10).

## 0x100ef4d38 FUN_100ef4d38
- Does: Generic value-witness helper (witness slot +0x20).

## 0x100ef4674 FUN_100ef4674
- Does: Generic value-witness helper (destroy, witness slot +0x8).

## 0x100ee4298 _$s7LyricsX06SyncedA21SharingTransitionInfoVMa
- Does: Type metadata accessor for `SyncedLyricsViewController.SharingTransitionInfo`.
- Calls out: FUN_1000057d4.

## 0x100eca838 FUN_100eca838
- Does: Builds the default `SyncedLyricsViewController` specs block (0x370 bytes), optionally passing it through a builder closure (param_2) and then copying it to param_1. Used by the controller's `init(coder:)` and `init(nibName:bundle:)` and by the manager initializer (FUN_100ef3264).
- Fields: w 0x370-byte specs block (includes font, color, animation and transform fields).
- Calls out: `MediaCoreUI.UIFont.preferredFont(forTextStyle:weight:)`, `shortEmphasizedPreferredFont(forTextStyle:)`, `objc_stub::FUN_10102e6a0` (UIFont with size and weight), `objc_stub::FUN_101023660`, `_CGAffineTransformMakeScale`, `_CGColorCreateGenericGray`, `objc_stub::whiteColor`, `objc_stub::labelColor`, `objc_stub::tintColor`, `objc_stub::colorWithAlphaComponent:`, `objc_stub::initWithDynamicProvider:` (dynamic UIColor), `CASpringAnimation` init + FUN_1010292a0 / FUN_10102bba0 / FUN_1010277a0 / FUN_10102cbe0, `MusicUtilities.Int.seconds`, `CAFrameRateRange`.
- Values (decoded):
  - Font sizes: 22.0 (bold and semibold variants), 14.0 (bold). Font weights: bold (UIFontWeightBold), semibold. Text styles: LargeTitle, Title2, Callout, Title3, Subheadline.
  - Line-height-like multiplier 1.14 (0x3ff23d70a3d70a3d).
  - Colors: white and labelColor with alpha 0.35, 0.85, 0.175, 0.4, 0.65, 0.25 (plus tintColor variants at 0.175 alpha); dynamic colors via initWithDynamicProvider; CGColorCreateGenericGray(0,0).
  - Affine scales: 0.9, 0.98, 0.95.
  - Durations via `Int.seconds`: 1, 100, 18, 7, 4, 5 (conversion unit not read).
  - Spring objects (two CASpringAnimation): mass 1.0, stiffness 150.0 and 160.0, damping 30.0 (setter mapping inferred), with `CASpringAnimation` flag bytes 1, 1, 0.
  - Spec scalars: 0.1, 0.05, 0.5, 0.2, 0.12, 60.0, 39.0, 25.0, 15.0, 16.0, 40.0, 12.0, 8.0, 2.0, 0.85, 0.25, 3 (enum), 1 (flag).
- Unsure: the exact role of each of the many scalars; which setter is mass/stiffness/damping.

## 0x100e62e4c FUN_100e62e4c
- Does: Copies or maps an array of UIViewPropertyAnimator (count = param_3, index = param_2) into a destination buffer. The native-array path uses arrayInitWithCopy; the bridged path calls FUN_100c847d4 per element.
- Calls out: `_swift_arrayInitWithCopy`, FUN_100c847d4, FUN_100769498, FUN_100005760, FUN_100005e48, `_CocoaArrayWrapper.endIndex`.
- Unsure: exact call site purpose (inferred: animator snapshot).

## 0x100ed6cb0 FUN_100ed6cb0
- Does: Stops and resets line animation. If the controller's flag +0x28 is 0, it calls FUN_100ed34a8, refreshes the controller (FUN_100ee7db0), clears +0x3c9, invalidates `allowAnimateToNextLineAfterScrollTimer` and nils it, then iterates the active-line set (+0x3e0) setting each line's alpha to 1.0 and removing it from the set.
- Fields: r/w `+0x28`, `+0x3c9`, `+0x3e0` (set), `allowAnimateToNextLineAfterScrollTimer`, weak controller `+0x10`.
- Calls out: `objc_stub::invalidate`, `objc_stub::setAlpha:`, FUN_100ec6094, FUN_100ee29d4, FUN_100ed34a8, FUN_100ee7db0.
- Values: alpha 1.0 (0x3ff0000000000000).

## 0x100e9e5a0 FUN_100e9e5a0
- Does: Sets focus and brightness state on a `SyncedLyricsLineLayer`. Creates a `CAFilter` (kCAFilterColorBrightness) and stores it with the blur filter as the layer's filters array (`setFilters:` via FUN_1010282a0) on first use. Non-animated: sets the brightness inputAmount and blur radius through key-path values. Animated: builds the same bezier spec (0.33, 0, 0.2, 0.1, 0.12 s, kind 5) and animators for the inputAmount and blur key paths, then flushes with FUN_100e64968. Stores `isLineFocused`.
- Fields: r/w `brightnessFilter`, `blurFilter`, `isSelected`, `isLineFocused`, `blurRadius`, `specs +0x2f4` (flag), `kind`.
- Calls out: `objc_stub::FUN_10101ef40` (CAFilter init), `objc_stub::setValue:forKey:`, `objc_stub::setFilters:` (FUN_1010282a0), FUN_100ea4588, FUN_100ea471c, FUN_100ea4764, FUN_100ea4774, FUN_100e6472c, FUN_100e64968, `objc_stub::setShouldRasterize:`.
- Values: brightness inputAmount = 0 for unfocused lines; for focused lines it is 1, or -1 when specs +0x2f4 == 1. Spec as above (bezier 0.33,0,0.2,0.1; 0.12 s).
- Unsure: meaning of the specs +0x2f4 flag (inferred: invert or dark-mode variant).

## 0x100ee2b3c FUN_100ee2b3c
- Does: Updates `SyncedLyricsTimestampLabel` text from the timestamp line. No line gives nil text. Otherwise, if the time is >= 60 s it formats with the minutes formatter; below 60 s it builds a DateComponents (seconds) through a Calendar and TimeZone and formats with the seconds formatter.
- Fields: r `line` (TimestampLabel), `label`, `minutesFormatter`, `secondsFormatter`.
- Calls out: `DateComponents.calendar(...)` init, `Calendar`, `TimeZone`, `_bridgeToObjectiveC`, `objc_stub::setText:`, `objc_stub::FUN_10102e1a0`, `objc_stub::FUN_10102e200`.
- Values: threshold 60.0 seconds.

## 0x100f83ea8 FUN_100f83ea8
- Does: JS now-playing view-model mode setter (MusicJSCore `JSNowPlayingViewModel`). Maps the requested mode to a string (0 = "controls", 1 = "lyrics", 2 = "upNextQueue"; other modes send NSNull), sends the change to `JSBridge.shared` on the main queue as the "updateMode" event, and handles the mode-3 lyrics sub-state (requested 1 sets `lyricsMode` to 5 and calls FUN_100f842e4 with the old value; requested 3 returns).
- Fields: r/w `JSNowPlayingViewModel::mode`, `lyricsMode`.
- Calls out: `JSBridge.shared` (via FUN_100f06d98 once), `asyncOnMainIfNeeded`, FUN_100f842e4, FUN_100013778, FUN_100021ea0, FUN_100f00d78 (thunk).
- Values: mode enum 0..3 (2 and 3 as above; 3 is a lyrics sub-state, inferred). lyricsMode set to 5.
- Unsure: exact meaning of mode 3 and of lyricsMode 5.

## Summary

Layout. Each lyric line is a `SyncedLyricsLineView` that hosts a `SyncedLyricsLineLayer`. The line's text lives in a `TextLayer` whose `textContainer` holds a run array, and each run becomes its own sublayer (FUN_100e6b260) with a gradient layer (`line +0x70`). FUN_100e6fef4 positions the runs by alignment (1 = centered, 2 = trailing), using the `textLayoutDiffMetadata` rect, and FUN_100e6f804 decides when a re-layout is needed (1.0-point threshold). Per-line geometry is set through `untransformedFrame` (FUN_100e0389c), which writes position from anchor and bounds from the rect.

Highlight. The current-line and per-word highlight is driven by `SyncedLyricsManager.update` (FUN_100ecc5e4), which picks lines by time, and by `setElapsedTimeProvider` (FUN_100ecc1f4), which looks 0.1 s ahead and treats lines within 0.1 s as matched. Per-run (per-word) fill uses the gradient layer's frame (FUN_100e6e6c4). Focus is expressed as brightness inputAmount (0 unfocused; 1 or -1 focused, FUN_100e9e5a0) plus the `isLineFocused` flag, and the `isScrolling` flag (FUN_100e9dc90, FUN_100ed1f9c).

Scroll, scale and blur. Unfocused lines get blur radius min(distance + 3, 4.0) (FUN_100ed1f9c, through FUN_100e9e274). The line scale transforms in the defaults are 0.9, 0.95 and 0.98 (inferred to map to line scale on focus). Scroll position is computed in FUN_100edaab4 (per-line spacing from +0xe0 times index, offset from +0x2e0 + +0xa0) and content insets in FUN_100eeb1c0 (percent of container height minus font ascender, or bodyLeading).

Animation. Animations come from one driver, FUN_100e64968. Its spec block (0.33 / 0 / 0.2 / 0.1 / 0.12 s, kind byte) selects the timing: kind 0 is a spring; kinds 1 to 4 are EaseInEaseOut, EaseIn, EaseOut and Linear at 0.33 s; kind 5 (used for blur, brightness and focus) is a bezier (0.33, 0, 0.2, 0.1) over 0.12 s. Every animation runs at frame rate 80 to 120 (preferred 120), fillMode Both, begin time now + delay, with a UUID-suffixed key.

Open and close in Now Playing. Visible here only as the JS view-model mode (FUN_100f83ea8): 0 "controls", 1 "lyrics", 2 "upNextQueue", posted as "updateMode" through JSBridge. Mode 3 is a lyrics sub-state (lyricsMode 5). The actual open/close transition is not in this batch.

Top functions (addresses):
1. 0x100e64968 FUN_100e64968: animation driver (timing, frame rate, keys).
2. 0x100eca838 FUN_100eca838: default specs block (fonts, colors, springs, durations).
3. 0x100ed1f9c FUN_100ed1f9c: per-line focus, blur (min(d+3, 4.0)) and scroll-state pass.
4. 0x100e6fef4 FUN_100e6fef4: TextLayer run layout and alignment.
5. 0x100ecc5e4 SyncedLyricsManager.update: time-to-line selection and delegate calls.
6. 0x100ecc1f4 setElapsedTimeProvider: 0.1 s lookahead and tolerance.
7. 0x100eeb1c0 FUN_100eeb1c0: viewDidLayoutSubviews inset and offset.
8. 0x100edaab4 FUN_100edaab4: per-line frame and scroll offset.
9. 0x100e9e274 FUN_100e9e274: blurRadius setter (animated or set).
10. 0x100e9e5a0 FUN_100e9e5a0: brightness/blur filter and focus state.
11. 0x100f83ea8 FUN_100f83ea8: now-playing mode setter (controls / lyrics / upNextQueue).

## Unsure (collected)
- Spring setter mapping (FUN_1010277a0 / FUN_1010292a0 / FUN_10102bba0 / FUN_10102cbe0) and spring duration in FUN_100e64968.
- Meaning of the 0x120002 option mask and FUN_10102a9e0 (1).
- Duration unit of MusicUtilities `Int.seconds` (values 1, 4, 5, 7, 18, 100).
- Delegate method names at vtable offsets used in SyncedLyricsManager.
- Exact role of most scalars in the default specs (FUN_100eca838).
- The 32- and 35-character key-path strings (not decoded).
- Log text in FUN_100edaab4.
