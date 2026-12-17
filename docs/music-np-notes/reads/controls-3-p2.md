# controls-3-p2 notes (Music.app iOS 27.0.1, Ghidra decompile)

Source: /home/user/ghidra-out/batches/small/controls-3-p2.c (1616 lines, 12 functions).
Notes only: what the code shows. Inferences are marked "inferred". Ghidra names kept where no Apple name is visible.

## 0x100114864 FUN_100114864 (class unknown)
- Does: Generic thunk. Gets a type metadata via FUN_100005760(param_3, param_4), then calls witness slot 0x20 on it with (param_2, param_1, metadata), returns param_2.
- Fields r/w: none.
- Calls out: FUN_100005760; indirect witness call (offset 0x20).
- Values: none.
- Unsure: nothing beyond the thunk shape.

## 0x100239664 FUN_100239664 (class unknown)
- Does: Thin wrapper; calls FUN_1000057d4(param_1, &DAT_101429e50, &TargetClassDescriptor_101183d58).
- Fields r/w: none.
- Calls out: FUN_1000057d4.
- Values: none.
- Unsure: what the descriptor pair refers to.

## 0x1001b3830 MusicNowPlayingControlsViewController::lyricsButtonStateImages (lazy getter, FUN_1001b3830)
- Does: Lazy getter. If `___lazy_storage___lyricsButtonStateImages` is nil, builds a 2-element Swift array of UIImage values from `UIImage systemImageNamed:` and caches it in the lazy-storage slot (retained). Otherwise returns the cached array.
- Fields r/w: r `MusicNowPlayingControlsViewController::___lazy_storage___lyricsButtonStateImages` (read, and written on first build).
- Calls out: `objc_stub::systemImageNamed:` on `UIImage` class (2 calls); `__sSS10FoundationE19_bridgeToObjectiveC` (String to NSString); `FUN_1001b37b4(0)` and `objc_stub::FUN_10101d580(image, x)` (inferred: image configuration/rendering step, applied when the image is non-nil); `FUN_1000f0908` (builds the final array from the stack-initialized storage); `_swift_initStackObject`, `_swift_arrayDestroy`, `_swift_setDeallocating`, bridgeObject retain/release.
- Values:
  - Image 1 symbol: "quote.bubble" (decoded from the small-string constants 0x75622e65746f7571 / 0xec000000656c6262, length 12).
  - Image 2 symbol: not decoded (large-string constant 0xd000000000000011 with pointer 0x800000010107db00). Unsure.
  - Array header: count 2 (+0x10), capacity 4 (+0x18). Element slots at +0x20, +0x28, +0x30, +0x38 (layout inferred).
  - Literal 4 stored at +0x30 (not identified).
- Unsure: exact element layout (the stored 4 and the nil at +0x20 suggest a tuple element, inferred). Image 2 name.

## 0x100d04ae8 UIView::safeAreaBarRegions getter (MusicCoreUI extension)
- Does: Trivial getter. Returns `FUN_100d067a8(48.0, self)`.
- Fields r/w: none.
- Calls out: FUN_100d067a8.
- Values: 0x4048000000000000 = 48.0 (Double) passed as the first argument.
- Unsure: what FUN_100d067a8 computes with 48.0.

## 0x1001a26c8 FUN_1001a26c8 (UIViewController method, class unknown)
- Does: Returns a view-like object for self. Branch A (parent nil or not FUN_10101f9e0-true, and parent nil or not being dismissed) returns `self.view`. Branch B returns `self.view.window`, falling back to `self.view` if window is nil. Traps (SoftwareBreakpoint) if the view is nil.
- Fields r/w: none.
- Calls out: `objc_stub::parentViewController` (x2), `objc_stub::FUN_10101f9e0` (returns a bool-like value, unnamed), `objc_stub::isBeingDismissed`, `objc_stub::view` (x3 possible), `objc_stub::window`.
- Values: none.
- Unsure: what FUN_10101f9e0 tests (inferred: presented/modal-related check).

## 0x1001bf054 MusicNowPlayingControlsViewController::updateLyricsButton (FUN_1001bf054)
- Does: Recomputes the lyrics button state. Enabled when the button is selected or the playing item supports lyrics. When neither holds, it disables the button, clears the transform, and sets a disabled tint and background. Otherwise it enables the button and sets the enabled tint and background. Both paths log the Remote-reachability flag.
- Fields r/w:
  - r `MusicNowPlayingControlsViewController::nowPlaying` (then `objc_stub::tracklist`).
  - r `MusicNowPlayingControlsViewController::lyricsButton` (trap if nil).
  - w via setters on `lyricsButton`: transform, tintColor, backgroundColor, enabled.
  - r `ICEnvironmentMonitor` shared instance (`objc_stub::sharedMonitor`) for the log value.
- Calls out:
  - Lyrics-capable flag: `objc_stub::tracklist` (nowPlaying), `objc_stub::playingItem`, `_$sSo21MPCPlayerResponseItemC5MusicE14supportsLyricsSbvg` (MPCPlayerResponseItem.supportsLyrics), `objc_stub::FUN_101030220` and `objc_stub::FUN_10101f7c0` (fallback item lookup and bool, unnamed), `_swift_unknownObjectRelease`.
  - Dark flag: `objc_stub::traitCollection` then `FUN_10003a688` and `_$sSo17UITraitCollectionC5UIKitEySbxmcAC0A10DefinitionRzSb5ValueRtzluig` (Bool trait subscript getter; trait key DAT_10131a360).
  - Button: `objc_stub::isSelected` (lyricsButton), `_CGAffineTransformMakeTranslation`, `objc_stub::setTransform:`, `objc_stub::setEnabled:`.
  - Colors: `objc_stub::FUN_101023d00(UIColor class)` (unnamed), `objc_stub::clearColor`, `objc_stub::blackColor`, `objc_stub::systemBackgroundColor`, `__sSo7UIColorC11MusicCoreUIE0B4TintO6normalABvau` (UIColor.MusicCoreUI Tint.normal), `objc_stub::setTintColor:`, `objc_stub::setBackgroundColor:`, `_swift_once` on DAT_10143a510 (FUN_1005c44a8), DAT_10143a550 (FUN_1005c45b8).
  - Logging: `FUN_100049c28` (once), `FUN_100005f84`, `__s2os6LoggerV9logObject`, `__sSo13os_log_type_ta0A0E7defaultABvgZ`, `_os_log_type_enabled`, `__os_log_impl`, `_swift_slowAlloc/_swift_slowDealloc`. Logged value: `objc_stub::sharedMonitor` then `objc_stub::FUN_1010203a0` (inferred: isRemoteServerLikelyReachable).
  - Stack: `___chkstk_darwin` (ignored).
- Values:
  - Transform: `CGAffineTransformMakeTranslation(tx=0, ty=1.0)` if lyricsButton.isSelected is true; `ty=0` otherwise.
  - Disabled path (not selected and not lyrics-capable): setEnabled NO; tint = FUN_101023d00 (light) or cached global (dark); background = clearColor (light) or blackColor (dark).
  - Enabled path, light, not selected: tint = Tint.normal getter; background = clearColor.
  - Enabled path, light, selected: tint = systemBackgroundColor; background = Tint.normal.
  - Enabled path, dark, not selected: tint = cached global (DAT_10143a550); background = blackColor.
  - Enabled path, dark, selected: tint = blackColor; background = cached global (DAT_10143a550).
  - setEnabled YES on the enabled path.
  - Log strings:
    - "[NowPlayingControlsViewController] updateLyricsButton disabling lyrics button isRemoteServerLikelyReachable=%{bool,public}d"
    - "[NowPlayingControlsViewController] updateLyricsButton enabling lyrics button; isRemoteServerLikelyReachable=%{bool,public}d"
- Unsure: exact meaning of FUN_101023d00, FUN_101030220, FUN_10101f7c0 and FUN_1010203a0 (unnamed). The Bool trait key's identity (inferred: dark/light style). The 'once' globals' colors are not visible here.

## 0x1005c4cb4 FUN_1005c4cb4 (class unknown, layout-metrics builder)
- Does: Fills a 52-slot Double array (416 bytes, 0x34 doubles) with layout metrics. Metrics are chosen by a size-class byte (param_10: 0, 1, 2, or 3+) and by whether the content size category is an accessibility category. The function reads `safeAreaBarRegions.top/bottom` and rect geometry from its arguments. Returns 0. Inferred: this fills `MusicNowPlayingControlsViewController::specs` (416-byte block, see FUN_1001a25ac).
- Fields r/w: none directly (writes into param_1).
- Calls out: `__sSi14MusicUtilitiesE7secondsSdvg` (called 16 times, see Values), `objc_stub::FUN_101015860` (x2, UIFont class, returns Double, traps if 0), `objc_stub::preferredContentSizeCategory`, `__sSo21UIContentSizeCategorya5UIKitE015isAccessibilityC0Sbvg` (isAccessibilityCategory), `__sSo6UIViewC11MusicCoreUIE18SafeAreaBarRegionsV3top...` and `...V6bottom...` getters, `_CGRectGetMinY`, `_CGRectGetMaxY` (x2), `_swift_bridgeObjectRelease`.
- Values:
  - Input-driven constants:
    - Level 0 (param_10 == 0): local_140 = 7 (12 if param_6 <= 20); local_170 = 32 if param_5 <= 754 else 40; local_150 = 2 (6 if param_8 != 0); local_158 = 22; local_160 = 13; local_168 = 36; local_178 = 110; local_148 = 32; dVar7 = 200. dVar8 = 32, max'ed with param_9. Table/param_7 rule for out[1].
    - Level 1 (param_10 == 1): local_150 = 2 (6 if param_8 != 0); local_158 = 23; local_140 = 7; local_160 = 12; local_148 = 32; local_168 = 86; local_178 = 95; local_170 = 40; dVar7 = 140. out[1] = param_7 + sec(14) (or 38 if param_7 <= 0). out[3] = param_9 + sec(14) if param_9 > 0, else 38 (no max applied).
    - Level 2 (param_10 == 2): local_140 = 12; local_150 = 6; local_160 = 14; local_158 = 36; local_170 = 40; local_168 = 50; local_178 = 130; local_148 = 32; dVar7 = 200. dVar8 = 78, max'ed with param_9.
    - Level 3+ (param_10 >= 3): local_140 = 12; local_150 = 6; local_160 = 14; local_148 = 25; local_158 = 16; local_168 = 32; local_178 = 110; local_170 = 40; dVar7 = 140. dVar8 = 52, max'ed with param_9.
  - Non-accessibility vs accessibility (bVar2 = not accessibility):
    - out[17] (0x11): 20 (non-acc), 33 (acc).
    - out[28] (0x1c): local_170 (non-acc), 50 (acc).
  - out[1] (dVar29): DAT_10110d660[param_10] (table, values not in this file), raised to param_7 if smaller; overridden for level 1 as above.
  - out[0] = max(8, safeArea.top.minY). out[2] = max(8, rectMaxY(args) - bottom.maxY). Both floored at 8.0.
  - Fixed pairs: out[4..11] = 0, 24, 0, 24, 0, 12, 0, 12.
  - `sec(N)` calls (Int-to-Double helper, symbol says "seconds", used as layout points, inferred): sec(24) -> out[12]; sec(38) -> out[13]; sec(266) -> out[14]; sec(72) -> out[15]; sec(230) -> out[16]; sec(8) -> out[29]; sec(2) -> out[30]; sec(4) -> out[31] and out[46]; sec(48) -> out[33]; sec(41) -> out[35]; sec(35) -> out[38]; sec(44) -> out[42]; sec(10) -> out[43]; sec(16) -> out[44], out[48], out[49]; sec(66) -> out[47]; sec(14) used only inside the level-1 and out[3] branches.
  - Other fixed: out[18] = 60; out[19] = 4; out[20] = 32; out[21] = 32; out[22] = 20; out[23] = 2; out[24] = 32; out[25] = 32; out[26] = dVar7 (200 or 140); out[27] = local_178; out[32] = local_160; out[34] = 9; out[36] = local_150; out[37] = 17; out[39] = local_168; out[40] = local_140; out[41] = local_158; out[45] = local_148.
  - out[50] = result of FUN_101015860(UIFont, Headline text style, XXXL content size category). out[51] = same with Subheadline text style. Both are Double, trap if 0.
- Unsure: the meaning of out[0..51] field-by-field (only indices and values are shown). DAT_10110d660 table values. Meaning of FUN_101015860's return value (inferred: scaled font metric). Name "seconds" in the symbol is misleading; treated here as an Int-to-points conversion (inferred).

## 0x1001a25ac MusicNowPlayingControlsViewController::FUN_1001a25ac (specs setter, inferred)
- Does: Writes a new 416-byte layout-spec block into `specs`. Compares normalized old and new specs. If they differ and `specsUpdateRequiresLayout` bit 0 is set, calls `view.setNeedsLayout`. Returns 0 in that case; otherwise returns the result of FUN_100199ee8(param_1).
- Fields r: `MusicNowPlayingControlsViewController::specs` (copied out first), `MusicNowPlayingControlsViewController::specsUpdateRequiresLayout` (bit 0). w: `MusicNowPlayingControlsViewController::specs` (memcpy from param_1).
- Calls out: `_memcpy` (x4, 0x1a0 bytes each), `FUN_1001d03f0` (x3, normalize/copy), `FUN_100199ee8` (x3, cleanup), `FUN_1005c493c` (equality/compare, returns bool-like), `objc_stub::view`, `objc_stub::setNeedsLayout`, `_objc_retainAutoreleasedReturnValue` (ignored).
- Values: block size 0x1a0 = 416 bytes (52 Doubles). Flag bit 0 of specsUpdateRequiresLayout.
- Unsure: exact semantics of FUN_1001d03f0, FUN_100199ee8, FUN_1005c493c. Whether the setter is called only from the layout-metrics builder (FUN_1005c4cb4 is listed as a caller in its own header).

## 0x1001c3058 MusicNowPlayingControlsViewController::FUN_1001c3058 (appearance/color refresh, name not in code)
- Does: Full refresh of the now-playing controls' colors, tints, compositing filters, and sub-controls. Behavior splits on the Bool trait (dark flag, see 0x1001bf054): path A (trait false) and path B (trait true). It finishes by calling updateLyricsButton (0x1001bf054), the lyrics/queue/route/reaction updaters, and `FUN_10102f9e0(self)`.
- Fields r: `MusicNowPlayingControlsViewController::` queueButton, volumeSlider, queueModeBadgeView, routeLabel, repeatButton, shuffleButton, timeControl, smartTransitionIndicatorView, lyricsButton, leftButton, playPauseStopButton, rightButton, playingItemAudioTraitButton, routeSharePlayTogetherControl, reactionButton. Also `NowPlayingRouteSharePlayTogetherControl::containerView`, `::style`, `::routeButton`.
- Fields w: `PlayerTimeControl::liveLabelTextColor`, `::elapsedTrackColor`, `::trackingTintColor`, `::timeLabelTextColor`; `VolumeSlider::elapsedTrackColor`, `::remainingTrackColor`, `::trackingColor`; `NowPlayingShuffleButton::selectedColor`, `::defaultColor`, `::selectedBackgroundColor`, `::defaultColor`; `NowPlayingRepeatButton::selectedColor`, `::defaultColor`, `::selectedBackgroundColor`.
- Calls out:
  - Collection: `FUN_1001b33e8` (unnamed, fills slot 0), `objc_stub::FUN_10102f000` (routeLabel), `FUN_100484228`, `objc_stub::superview`, `objc_stub::layer`, `objc_stub::setAllowsGroupBlending:`, `__sSa034_makeUniqueAndReserveCapacity...`, `__sSa16_createNewBuffer...`, `__sSa37_appendElementAssumeUniqueAndCapacity...` (Swift array append over 12 slots, non-nil only), `_swift_initStackObject`, `_swift_arrayDestroy`.
  - Image views: `objc_stub::imageView` (on each of 3 buttons), `FUN_1009a2658`, `FUN_10007c4cc`, `FUN_10069a128`, `__ss17_bridgeCocoaArray`, `objc_stub::setCompositingFilter:`.
  - Colors: `objc_stub::tintColor`, `objc_stub::labelColor`, `objc_stub::whiteColor`, `objc_stub::setTintColor:`, `objc_stub::setBackgroundColor:`, `objc_stub::setTextColor:`, `objc_stub::FUN_10102e700` and `FUN_10102e660` (color getters, unnamed), `objc_stub::view`, `_swift_once` on DAT_10143a528 (FUN_1005c4504), DAT_10143a550 (FUN_1005c45b8), DAT_10143a520 (FUN_1005c4614), DAT_10143a548 (FUN_1005c444c), DAT_10143a518 (FUN_1005c4670), DAT_10143a510 (FUN_1005c44a8), DAT_101436dd8/dd0 (FUN_10048ce80/FUN_10048cf0c).
  - Slider/time: `FUN_100309c1c`, `FUN_100307f9c`, `FUN_1008e5108`, `FUN_10003a02c`, `FUN_10003a3b8` (button update helpers, unnamed; called with 0), Swift vtable slots 0x1f8, 0x228 on `PlayerTimeControl::slider`, and slot 0x100 / 0x1f8 accessors on the color properties.
  - Reactions: `_$s11MusicCoreUI9ReactionsO9StackViewV5modelAE5ModelCvg` (Reactions.StackView.model getter), vtable slot 0x150 on the model (called with the Bool trait).
  - Tail: `FUN_1001ab39c`, `FUN_1001af068` and `FUN_1001af864(0)` (both followed by `objc_stub::setNeedsUpdateConfiguration`), `FUN_1001cc608(0)`, `FUN_1001bf054()` (updateLyricsButton), `FUN_1001bec88()`, `FUN_10102f9e0(self)`.
  - Logic: `_objc_retain_x*` and `_objc_release_x*` ignored.
- Values:
  - Path A (trait false):
    - playingItemAudioTraitButton.layer.compositingFilter = nil; collected image-view layers compositingFilter = nil.
    - routeLabel superview layer allowsGroupBlending = NO (0).
    - Shuffle/repeat selectedColor = tintColor of the button's view; selectedBackgroundColor = view.tintColor.
    - Shuffle defaultColor = DAT_1014d2da8; repeat defaultColor = DAT_1014d2da8 (carried in uVar22 at 0x1001c3058 offset 1437).
    - Time-label and slider colors: liveLabel text = DAT_1014d2da0 (path A reads once DAT_10143a548); elapsedTrackColor (time control) = DAT_1014d2da8; timeLabel text = DAT_1014d2dd8.
  - Path B (trait true):
    - compositingFilter = kCAFilterPlusL (DAT_101398c98) on the image-view layers and playingItemAudioTraitButton.
    - Shuffle/repeat selectedColor = whiteColor; default colors = 0.
    - PlayerTimeControl trackingTintColor = whiteColor; VolumeSlider tint/color = whiteColor; queueModeBadgeView background = DAT_1014d2dd0; remaining and elapsed tint = 0.
  - Common:
    - routeSharePlayTogetherControl.routeButton tint and routeLabel text = DAT_1014d2bb0 if `style` byte +8 == 1, else DAT_1014d2ba8.
    - Button arrays: leftButton, playPauseStopButton, rightButton (3 items, stack capacity 7, count 3). Loop count 3 for imageView lookup.
    - Non-nil required (trap) for: routeLabel, leftButton, playPauseStopButton, rightButton, playingItemAudioTraitButton, timeControl, volumeSlider, lyricsButton, queueModeBadgeView, shuffleButton, repeatButton, reactionButton (optional).
- Unsure: which of the unnamed color globals are "white", "black", "tint" (the stored DAT_ values have no visible names). Exact meaning of the Reactions vtable call (inferred: set a style flag). Whether the path A/B split is exactly "dark" (inferred from the Bool trait key name use in 0x1001bf054).

## 0x100198294 MusicNowPlayingControlsViewController::FUN_100198294 (allowsMotion setter, inferred)
- Does: Sets `allowsMotion` from the Bool argument. If the value changed, it updates the state of `splaweArtworkView` (NowPlayingArtworkView state byte block) and calls FUN_1006f4304 with a packed state word. Then, if the delegate (weak) is non-nil, calls FUN_1006c47fc with the new allowsMotion value.
- Fields r: `MusicNowPlayingControlsViewController::allowsMotion`, `::splaweArtworkView` (Ghidra spelling), `::delegate` (weak).
- Fields w: `::allowsMotion` (byte), `_TtC5Music21NowPlayingArtworkView::state` byte +2 (written to param & 1).
- Calls out: `_swift_unknownObjectWeakLoadStrong`, `_swift_unknownObjectRelease`, `FUN_1006f4304` (packed-state update, unnamed), `FUN_1006c47fc` (delegate notify, unnamed), `_objc_release_x20`, `_objc_retain_x9` (ignored).
- Values: packed state word = (bit 16 if previous state[2] was nonzero) | state[1] << 8 | state[0]. Bit 16 (0x10000) appears only when the previous value was 1.
- Unsure: what FUN_1006f4304 and FUN_1006c47fc do. The delegate protocol. The stack-check branch is ignored.

## 0x10000aa64 _$s21MusicSwiftCollections10_HashTableVyA2C7StorageCcfC (MusicSwiftCollections)
- Does: Empty initializer stub; returns immediately.
- Fields r/w: none.
- Calls out: none.
- Values: none.

## 0x100cde080 UIViewController::observeForPresentedViewControllers (MusicCoreUI)
- Does: Allocates a 0x28-byte Swift context object (metadata DAT_1013640b8), stores three captured values (param_3 at +0x10, param_1 at +0x18, param_2 at +0x20), and calls FUN_100cdf100(context, FUN_100cde114, context). Returns the result of FUN_100cdf100.
- Fields r/w: none (the context object is created here).
- Calls out: `_swift_allocObject`, `_swift_retain_x21`, `FUN_100cdf100` (registration, unnamed), `FUN_100cde114` (callback, not in this file), `_swift_release_x23`, `_objc_retain_x20`, `_objc_release_x19` (ignored).
- Values: allocation size 0x28, alignment flag 7.
- Unsure: what FUN_100cdf100 registers (inferred: an observer on presented view controllers, from the symbol name).

## Summary

Classes covered:
- MusicNowPlayingControlsViewController (lyrics button, layout specs, allowsMotion, appearance refresh)
- UIView (MusicCoreUI) safeAreaBarRegions getter
- UIViewController (MusicCoreUI) observeForPresentedViewControllers
- MusicSwiftCollections _HashTable initializer stub
- Unnamed FUN_ helpers: 0x100114864, 0x100239664, 0x1001a26c8, 0x1005c4cb4

Flows seen:
- Lyrics button: `lyricsButtonStateImages` (cached SF Symbol images) and `updateLyricsButton` (enabled by isSelected or the item's supportsLyrics; logs isRemoteServerLikelyReachable).
- Layout: `FUN_1005c4cb4` builds a 52-Double layout block by size class and accessibility; `FUN_1001a25ac` stores it in `specs` and calls setNeedsLayout when it changed and the layout flag is set.
- Appearance: `FUN_1001c3058` refreshes colors and compositing filters on the Bool-trait split, then calls updateLyricsButton.
- allowsMotion setter: updates the artwork view state and notifies the delegate.

Most important addresses:
1. 0x1001bf054 (updateLyricsButton: enable/disable logic, transform, log strings)
2. 0x1005c4cb4 (layout metrics table: all size-class and accessibility constants)
3. 0x1001a25ac (specs setter; 416-byte block, setNeedsLayout)
4. 0x1001c3058 (appearance refresh: dark/light split, color globals)
5. 0x100198294 (allowsMotion setter and artwork-view state update)
6. 0x1001b3830 (lyricsButtonStateImages lazy getter, "quote.bubble")
