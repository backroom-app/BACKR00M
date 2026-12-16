# lyrics-2-p5 notes (Ghidra decompile, Music.app iOS 27.0.1)

Source: /home/user/ghidra-out/batches/small/lyrics-2-p5.c (2081 lines, 31 functions). Read in full. Notes describe what the code shows; inferences are marked "inferred". CarPlay (MCD*, CPUI*, Car*) not present in this batch. Class names come from the `_TtC...` / `Class::field` labels in the decompile; unnamed functions are shown as `(unnamed)`.

## 0x10029c16c MusicNowPlayingLyricsViewController::FUN_10029c16c (class inferred from field prefixes)
- Does: Records a "PAF" (inferred: play-activity feed) lyrics-view event when lyrics were visible: if `visibleDuration > 0`, it builds an `MPCReportingLyricsViewEvent` from the current `CatalogLyrics`, sets its fields, submits it to `reportingController`, and logs it. Called by FUN_100288700. Has a large Swift stack-frame prologue (only the buffers matter).
- Fields r: `lyrics` (optional CatalogLyrics), `state` (2-word enum: value word plus flag byte at +8), `visibleDuration` (Double), `syncedLyricsViewController` (must be non-nil, else SoftwareBreakpoint trap), `modelPlayEvent`, `reportingController`.
- Fields w: `visibleDuration` set to 0 (line 185) once an event is about to be sent.
- Calls out:
  - Swift/Apple: `Locale.Language.languageCode.identifier` (language string for event), `MusicKitInternal.CatalogLyrics` metadata, `MPCReportingLyricsViewEvent` init taking a CatalogLyrics (`..._MusicKitInternal_MediaPlaybackCore...CatalogLyrics...cfC`), `Double.description`, `String(describing:)`, `os.Logger` (`lyrics` addressor, `logObject`), `os_log_type_t.default`, `_os_log_type_enabled`, `__os_log_impl`.
  - ObjC stubs: FUN_101029760(event, param_1), FUN_101029720(event, modelPlayEvent), FUN_10102c940(event, visibleDuration), FUN_101027be0(event, Bool), FUN_101027c00(event, Bool), FUN_101028d40(event, language or nil), FUN_101027c20(event, type code), FUN_101028140(event, "now_playing"), FUN_10102c600(event, 2), FUN_101024100(reportingController, event) (submit), FUN_10101b420 / FUN_1010213e0 / FUN_10101d1c0 (event property reads for the log), FUN_10102c940.
  - Swift methods via vtable on `syncedLyricsViewController` at +0x298 (called with an optional Translation-related value and the event) and at +0x2b0 (optional Transliteration-related value and the event). Exact role inferred only.
  - Swift vtable on `lyrics` at +0xe8 (fetches optional catalog data) and +0xf0 (returns optional Locale.Language).
  - Helpers: FUN_10029bf00 (called on the state==1 path, body not in batch), FUN_10029eff0 and FUN_100284034 (state-dependent handling, bodies not in batch), FUN_10029ff20 / FUN_10029ff84 / FUN_10029fec8 (outlined copy/destroy of Translation / Transliteration values), FUN_100112ac4 (optional copy), FUN_1000f5e60 (outlined destroy), FUN_100005760 / FUN_100005e48 (metadata and ObjC class accessors), FUN_1000f5f30, FUN_100012840 (string/interpolation helpers).
  - Translation check: `__s7LyricsX0A0C11TranslationV23__derived_struct_equals` and `__s7LyricsX0A0C15TransliterationV23__derived_struct_equals` (LyricsX Translation / Transliteration `==`).
- Values:
  - Event string `"now_playing"` (decoded from immediates 0x79616c705f776f6e / 0xeb00000000676e69).
  - Event type code from `state` value word: state 1 -> 2; state 2 -> 0; any other value -> 1 (passed to FUN_101027c20).
  - Early exit when `visibleDuration <= 0.0`.
  - Log format: `"Recorded PAF Event of type=%{public}s; id=%{public}s; duration=%{public}ss; song=%{public}s"` (sic, as in binary).
  - Constant 0x822 is a log-argument format tag (not a UI value).
- Unsure: Meaning of `param_1` (nonzero guard; passed to FUN_101029760 and the log's id path). Meaning of the FUN_10102c600 argument 2. Whether the state-flag branch (`cVar1 != 1`) is a "not visible" path (inferred).

## 0x10028a398 MusicNowPlayingLyricsViewController::FUN_10028a398 (class inferred)
- Does: Configures a gradient mask (`gradientMaskLayer`) with four locations derived from the view's height and the container size, with the stop positions depending on the device idiom and whether the synced lyrics VC reports a state. Returns 0.
- Fields r: `containerSize` (height read at +8), `state` (value and flag byte at +8), `syncedLyricsViewController`, `gradientMaskLayer`, view bounds.
- Fields w: none directly (writes into `gradientMaskLayer` via ObjC setters).
- Calls out: `traitCollection`, `userInterfaceIdiom`, `view`, `bounds`, `setLocations:`, `setFrame:`, `CGFloat -> NSNumber`, `Array -> NSArray` bridging, `_swift_allocObject`, FUN_1002892fc (returns an object; its result is set via FUN_10102eda0 and FUN_10102c080), synced-VC vtable +0x1d0 (returns Bool).
- Values:
  - Base percent: 21.0 when `userInterfaceIdiom` is 0 or 1 (phone/pad); 11.5 otherwise (idiom >= 2). Both are percentages of container height (inferred, since the code divides height by 100.0).
  - Height divisor: `containerSize.height / 100.0` (1 percent unit).
  - Active-state multiplier: 7.5 (applied to the 1-percent unit when `state` flag byte == 1 and state value != 2, and the synced VC is non-nil).
  - If synced VC returns true, the 21/11.5 base is replaced with the 1-percent unit.
  - Four gradient locations: `[0.0, a / H, 1.0 - b / H, 1.0]` where H is the view bounds height (`in_d3`, inferred), a is the 7.5-multiplied unit (or the else-branch value), and b is the base percent value.
  - `setFrame:` called with doubles 1.0 and 100.0 (argument mapping unreliable).
- Unsure: The else-branch value (FUN_1002892fc path, `extraout_d0`). Exact meaning of the `setFrame:` arguments. Whether H is the bounds height (inferred from the d3 register).

## 0x100296c14 MPCPlayerResponseItem (Music)::hasStoreLyrics.getter
- Does: Returns true when the response item's metadata object is an `MPModelSong` with a store-lyrics-related value. Calls `metadataObject`, `innermostModelObject`, `_swift_dynamicCastObjCClass` (MPModelSong), FUN_1010213c0, FUN_10101cf20.
- Values: none. Unsure: meaning of FUN_1010213c0 / FUN_10101cf20 results.

## 0x100c52a70 SequentialVocalCommandsFilter::metadataAccessor
- Does: Returns the class metadata singleton at 0x1014598e0.

## 0x100c51000 SequentialVocalCommandsFilter::init(playbackController:)
- Does: Allocates the actor (`swift_defaultActor_initialize`) and sets the stored defaults, then stores the controller argument.
- Fields w (offsets only, Apple names not in decompile): +0x70 = `playbackController` argument (strong ref); +0x78 u32 = 0; +0x7c u16 = 0; +0x7e u8 = 1; +0x80 u32 = 0; +0x84 u16 = 0; +0x86 u8 = 1.
- Calls out: `_swift_allocObject`, `_swift_defaultActor_initialize`.
- Values: flags default to 0 / 1 as listed above.
- Unsure: Names of the offset fields.

## 0x100e13fdc MusicKit.Library SupportedStatus (MusicUtilities)::isSupported.getter
- Does: Returns whether the enum case index equals the `supported` case index (compares a word read via the type's vtable +0x58 to a stored int).
- Values: none beyond the enum case compare.

## 0x10045f8c4 (unnamed)::FUN_10045f8c4
- Does: Returns the ObjC class singleton at 0x1013fb6a8 (`_objc_opt_self` thunk).

## 0x100334844 (unnamed)::FUN_100334844
- Does: Generic helper: gets metadata from `param_2`, calls its value-witness `destroy` (VWT +0x08) on `param_1`, returns `param_1`.

## 0x100ea6c8c os.Logger (LyricsX)::lyrics addressor
- Does: Lazy `swift_once` accessor for the `os.Logger` category `LyricsX.lyrics` static (from FUN_100eb4440 initializer).

## 0x1003301e8 StaticLyricsViewController::FUN_1003301e8
- Does: Ends a lyrics-visibility interval. If `lyricsVisibilityStart` (optional Date) is non-nil, adds the elapsed time to `visibleDuration` and sets `lyricsVisibilityStart` back to nil.
- Fields r: `lyricsVisibilityStart` (Date?), `visibleDuration` (Double).
- Fields w: `visibleDuration` (updated with `visibleDuration - timeIntervalSinceNow`), `lyricsVisibilityStart` (set to nil).
- Calls out: `Date.timeIntervalSinceNow`, `Date` metadata, `_swift_beginAccess` (read, then modify flag 0x21), `_swift_endAccess`, FUN_100112ac4 (optional copy), FUN_100194c70 (optional assign), FUN_1000f5e60 (destroy).
- Values: `beginAccess` flags 0 and 0x21.
- Unsure: Since `timeIntervalSinceNow` is negative for a past date, `visibleDuration - timeIntervalSinceNow` increases `visibleDuration` by the elapsed time (inferred from arithmetic).

## 0x1003340c0 (unnamed)::FUN_1003340c0
- Does: Value-witness `initializeWithTake` (VWT +0x20) on the given metatype. Helper only.

## 0x10033459c (unnamed)::FUN_10033459c
- Does: Value-witness `initializeWithCopy` (VWT +0x10). Helper only.

## 0x100ebb234 LyricsX (...)::Translation metadataAccessor
- Does: Cached metadata accessor for `LyricsX...Translation` (calls FUN_1000057d4 with the metadata cache slot). Helper only.

## 0x10003913c (unnamed)::FUN_10003913c
- Does: Lazily caches the ObjC class metadata for `OS_dispatch_queue` via `_swift_getObjCClassMetadata` (global DAT_101424a30). Helper only.

## 0x10043f1b0 MusicLyricsBackgroundView::FUN_10043f1b0 (class inferred from field prefixes)
- Does: On first call, if `metalView` is nil and `MediaCoreUI.MetalContext.shared` is non-nil, creates an `MTKView` with the view's bounds and the Metal device, configures it, creates a `MediaCoreUI.Backdrop.CompositeRenderer` with a nil ViewConfiguration, sets it as the view's delegate and as `renderer`, stores the default crossfade duration, and adds the MTKView as a subview.
- Fields r: `metalView`, `isPaused`, `renderer` (read for nil check), `defaultDuration` (written).
- Fields w: `metalView` (set to the MTKView), `renderer` (set), `defaultDuration` (Float at the field plus a flag byte 0 after it).
- Calls out: `MediaCoreUI.MetalContext.shared` getter, `MetalContext.device`, `MetalContext.supportsBGRA`, `MusicCore.DeviceCapabilities.hasExtendedColorDisplay` getter, `CompositeRenderer.init(context:configuration:)`, `CompositeRenderer.observer` setter (via FUN_10043fa9c witness-table builder and FUN_10043f8a8), `CompositeRenderer.framebufferPixelFormat` setter, `CompositeRenderer.setPlaceholderColor(_:animated:)`, `CompositeRenderer.crossfadeDuration` getter, `UIColor` (FUN_10102e700 class and FUN_10102e700 result), `objc MTKView init(frame:device:)` (FUN_10101e320), `addSubview:`, `setDelegate:`, `layer`, `bounds`.
- Values:
  - ObjC arg 0x12 (18) passed to FUN_101026780 on the MTKView. Unsure; one reading is UIView autoresizing mask `flexibleWidth | flexibleHeight` (2 | 16), not confirmed.
  - FUN_1010260c0(layer, 0) on the layer.
  - FUN_101027e40(view, isPaused) sets the view's paused state.
  - Pixel format 0x228 (552) passed to FUN_101026ec0 only when `supportsBGRA` and `hasExtendedColorDisplay` are both true (552 = MTLPixelFormatBGRA10_XR, inferred).
  - `setPlaceholderColor:animated:` with `animated = false`.
  - Stored default crossfade duration is a Float returned by the `crossfadeDuration` getter.
- Unsure: The `addSubview:` argument is the register value from the crossfadeDuration call (`uVar5`), most likely the MTKView (decompiler artifact, inferred). Meaning of FUN_101018f60, FUN_10102eda0 (not here), and FUN_1010260c0 argument 0. Which UIColor the placeholder uses (FUN_10102e700 result).

## 0x10043fa9c (unnamed)::FUN_10043fa9c
- Does: Lazy witness-table builder: if `*param_1` is zero, computes the witness table with `_swift_getWitnessTable` and caches it.

## 0x10043e298 MusicLyricsBackgroundView::FUN_10043e298 (lazy `gradientView` getter, class inferred)
- Does: Lazily creates and caches a `MusicCoreUI.Gradient.View` with a two-color gradient.
- Fields r/w: `___lazy_storage___gradientView` (read; written when nil).
- Calls out: `_swift_allocObject`, `_objc_allocWithZone(UIColor)`, UIColor init (FUN_10101f160), `MusicCoreUI.Gradient.init(kind:colors:locations:interpolations:startPoint:endPoint:)` (FUN_... named in the decompile), `MusicCoreUI.Gradient.View.init(configuration:)`.
- Values:
  - Colors array of two UIColors: first created with doubles (0.0, 0.0), second with (0.0, 1.0). Probably white/alpha (inferred from the 0.0 / 1.0 pattern).
  - Four doubles passed to the Gradient init: 0.5, 0.5, 0.5, 1.0 (inferred as startPoint (0.5, 0.5) and endPoint (0.5, 1.0)).
  - Locations and interpolations passed as nil (0, 0).
  - Gradient `kind` argument: not recoverable from the decompile.
- Unsure: Exact UIColor components and the gradient kind.

## 0x10043f8a8 (unnamed)::FUN_10043f8a8
- Does: Returns the ObjC class singleton at 0x1013fadf0 (`_objc_opt_self` thunk). Used as the protocol-conformance type for the observer.

## 0x100cbe1fc AccessibilityIdentifier (MusicCore)::translationButton.unsafeMutableAddressor
- Does: Lazy `swift_once` accessor for the `translationButton` static (initializer FUN_100cbe124).

## 0x10073b7d0 (unnamed)::FUN_10073b7d0
- Does: Returns a pair of UIColors based on accessibility contrast: first is white if `accessibilityContrast == high` (1), else black; second is always white.
- Values:
  - `UIAccessibilityContrast.high` (1) selects white; any other value selects black.
  - Alpha values computed but not in the returned pair: 0.2 (0x3fc999999999999a) with `MusicCoreUI.UIColor.Tint.normal` in the high-contrast branch; 0.5 (0x3fe0...) and 0.18 (0x3fc70a3d70a3d70a) with white in the other branch.
- Unsure: Whether the alpha colors are dropped on purpose (they are not in the return, so probably dead in this decompile, or the caller ignores them).

## 0x10073a8b8 (unnamed)::FUN_10073a8b8
- Does: Builds a `UIVisualEffectView` with a `UIBlurEffect`, sets continuous corners and masking on its layer, and disables user interaction on the view and its content view.
- Calls out: `UIBlurEffect` factory (FUN_10101b820 with an argument), `UIVisualEffectView` init (FUN_10101e200), `MusicUtilities UIView.forAutolayout` getter, `layer`, `setCornerCurve:` with `kCACornerCurveContinuous`, `setUserInteractionEnabled:`, `contentView`.
- Values:
  - Blur argument 0x4024000000000000 decodes as double 10.0 (style argument likely; unsure).
  - Corner curve: `kCACornerCurveContinuous`.
  - FUN_101029280(layer, 1) (likely `masksToBounds = true`, inferred).
  - `setUserInteractionEnabled:` false on two views.
- Unsure: Receiver of several calls is 0 in the decompile (lost); exact blur style.

## 0x10092c448 StaticLyricsContentViewController::FUN_10092c448 (lazy `textView` getter)
- Does: Lazily creates and caches a `UITextView` (`objc_allocWithZone` then `init`).
- Fields r/w: `___lazy_storage___textView`.
- Values: none.

## 0x100ec94e0 LyricsX.Specs::static addressor
- Does: Lazy `swift_once` accessor for `LyricsX.Specs.static` (initializer FUN_100ec9220).

## 0x1002a0880 (unnamed)::FUN_1002a0880
- Does: Value-witness `initializeWithCopy` helper (calls `_swift_cvw_initWithCopy`).

## 0x10092c4b4 StaticLyricsContentViewController::FUN_10092c4b4 (lazy `reportConcernButton` getter)
- Does: Lazily creates and caches the report-concern button via FUN_10092c518 (body not in batch).
- Fields r/w: `___lazy_storage___reportConcernButton`.

## 0x100e6ca58 (unnamed)::FUN_100e6ca58
- Does: Value-witness `initializeWithCopy` helper (calls `_swift_cvw_initWithCopy`).

## 0x100ef6320 LineProgressGradientLayer::FUN_100ef6320 (class from field prefix `_TtC7LyricsX25LineProgressGradientLayer`)
- Does: Updates the optional outer-padding state. If the stored padding is nil (flag byte set), removes and nils the horizontal padding sublayer. Otherwise it creates the sublayer if needed (background color = `color`), adds it as a sublayer, and requests layout. Also calls `setNeedsLayout` on self.
- Fields r: `outerPadding` (two doubles at +0 and +8, Optional flag byte at +16), `horizontalPaddingLayer`, `color`.
- Fields w: `outerPadding` (value/flag, via the stored compare path), `horizontalPaddingLayer` (set to nil or to a new layer).
- Calls out: FUN_101029280(self, Bool), FUN_100ef6068 (layer setup, body not in batch), `_objc_allocWithZone` / `init`, `setBackgroundColor:`, `addSublayer:`, `removeFromSuperlayer`, `setNeedsLayout`.
- Values: argument pair (d0, d1) is compared to the stored padding; if they are equal (no NaN) and the flag is clear and the request isn't forced, returns early.
- Unsure: Meaning of the Bool passed to FUN_101029280 (`hidden` or similar). Exact role of the d0/d1 pair (size or offset).

## 0x100e83c24 (unnamed)::FUN_100e83c24
- Does: Lazy singleton metadata initializer (`_swift_getSingletonMetadata`) guarded by DAT_101467650.

## 0x100eb9380 (unnamed)::FUN_100eb9380
- Does: Builds a Swift `Dictionary` from an input Array of 64-byte records (count at +0x10). Each record's first 56-byte struct is the hashed key (hashed via FUN_100ec3a2c), its trailing Int is the value. Returns the empty-dictionary singleton when the input is empty. Used as the `lineBreakAdjustmentCountMap` builder in FUN_100e761fc.
- Calls out: `_$ss18_DictionaryStorageC8allocate8capacity`, `_swift_bridgeObjectRetain` / Release, `_swift_retain_x20` / release.
- Values: none.
- Unsure: Key struct meaning.

## 0x100e89a5c (unnamed)::FUN_100e89a5c
- Does: Value-witness `assignWithTake` (VWT +0x28) on a cached metatype. Helper only.

## 0x100e761fc SyncedLyricsLineLayer.SBS_TextContentLayer.TextLayer::FUN_100e761fc (class from field prefix)
- Does: Lays out the synced-lyrics text for a line layer. It compares the current `text` and `transliteratedText` with the cached `textContainer`. If they match and `force` is clear, it returns early. Otherwise it rebuilds the per-line diff metadata (`textLayoutDiffMetadata`) and the `lineBreakAdjustmentCountMap`, computes line frames and right-aligns them when `alignment == 2`, and updates or creates the `textContainer` object. Ends with `setNeedsLayout` on self.
- Fields r: `textContainer`, `text`, `transliteratedText`, `transliteratedWords`, `textLayoutDiffMetadata`, `alignment`, `renderedDirection`, `direction`, `adjustedText`, `lineBreakAdjustmentCountMap`.
- Fields w: `textContainer` (set to new object or nil), `lineBreakAdjustmentCountMap` (rebuilt), `textLayoutDiffMetadata` (replaced), per-line rects (`+0x50` x, `+0x58` y, `+0x60` w, `+0x68` h via the line records), `+0x80` (cache cleared on changed lines), `textContainer`'s stored width/height (`+0x50`, `+0x58`).
- Arguments: `param_5` (bit 0) forces a rebuild; `param_6` (bit 0) skips the diff update.
- Calls out:
  - Swift: `String.replacingOccurrences(of:with:)`, `String` compare helper (`_stringCompareWithSmolCheck`), `Int.seconds` (MusicUtilities), `CGRectEqualToRect`, `CGRectGetMaxX`, `CGRectGetHeight`, `CGRectGetMaxY`, `_swift_isUniquelyReferenced_nonNull_native`, Dictionary insert helpers (FUN_100eb7648, FUN_100eb7e00, FUN_100eb8538, FUN_100eb516c), FUN_1005be0b0 (returns (Int, Bool) per line), FUN_100ec6fb4, FUN_100eb9618, FUN_100eb9744, FUN_100eb9380 (dictionary builder), FUN_100e773c4 (words layout), FUN_100e775cc (per-line layout, returns Bool success), FUN_100e75220 (layout provider), FUN_100e76198 (layout cache accessor), FUN_100e79904 (change notification with Bool), FUN_100e8ad34, FUN_100e8b37c (metadata for the container class), FUN_100d389f8, FUN_100e62b44, thunk_FUN_100e62924.
  - ObjC: FUN_1010210a0 (line-to-view bridge), FUN_10102fb00, `setNeedsLayout`.
- Values:
  - Newline stripping: `replacingOccurrences(of: "\n", with: "")` (character 0x0A; small-string count 1).
  - `alignment == 2` triggers a per-line right-edge adjustment (`maxX - width`, or the RTL-style shift); exact enum name unknown.
  - `direction` and `renderedDirection` compared against 1 and 2 (`2` appears to be an "auto" direction value; inferred).
  - `Int.seconds(0)` used as a Double base for the layout width (`local_e0`); argument meaning unclear.
- Unsure: Meaning of several Bool arguments; exact alignment enum name; what `_CGRectGetHeight` operates on; the purpose of the two index dictionaries built per line (text-key to index / count).

## Summary

Classes covered (by label): MusicNowPlayingLyricsViewController (inferred), StaticLyricsViewController, StaticLyricsContentViewController, MusicLyricsBackgroundView, LineProgressGradientLayer, SyncedLyricsLineLayer.SBS_TextContentLayer.TextLayer, MPCPlayerResponseItem (Music), SequentialVocalCommandsFilter, LyricsX.Specs / Translation / Transliteration, AccessibilityIdentifier (MusicCore), os.Logger (LyricsX), and generic value-witness helpers.

Flows seen:
- Lyrics visibility time accumulation (FUN_1003301e8) feeding a PAF / lyrics reporting event (FUN_10029c16c) with a fixed "now_playing" source and type mapping from the lyrics state.
- Background Metal view setup (FUN_10043f1b0): MetalContext, MTKView, CompositeRenderer, crossfade duration, plus a gradient view (FUN_10043e298) and an accessibility-aware color pair (FUN_10073b7d0).
- Synced-lyrics text layout (FUN_100e761fc): newline strip, diff against cached container, per-line rect computation, alignment, and setNeedsLayout.
- Gradient mask location math for the lyrics view (FUN_10028a398), with a per-idiom percentage (21.0 or 11.5) and a 7.5 multiplier.

Most important addresses:
1. 0x10029c16c (FUN_10029c16c): lyrics reporting event build and submit, "now_playing", state-to-type mapping.
2. 0x100e761fc (FUN_100e761fc): synced-lyrics text layout and diff, largest function in the batch.
3. 0x10043f1b0 (FUN_10043f1b0): Metal backdrop view setup (MTKView, CompositeRenderer, 0x228 pixel format when extended color is available).
4. 0x10028a398 (FUN_10028a398): gradient mask locations (21.0 / 11.5 base, 7.5 multiplier, 4 locations).
5. 0x1003301e8 (FUN_1003301e8): visibility interval accounting into `visibleDuration`.
6. 0x100ef6320 (FUN_100ef6320): line progress padding sublayer toggle.
