# lyrics-2-p1 notes (Music.app iOS 27.0.1, LyricsX module)

Source: /home/user/ghidra-out/batches/small/lyrics-2-p1.c (1424 lines, read in full).
Scope: 15 functions. Names are Ghidra's; Apple class names come from the `_TtC7LyricsX...` and `_$s7LyricsX...` symbols. CarPlay skipped (none present).

## 0x100ee2f6c SyncedLyricsTimestampLabel::initWithFrame: (FUN_100ee2f6c)
- Does: Designated init. Builds the timestamp label's subviews (container view, play.fill symbol image view, a label, two NSDateComponentsFormatters), zeroes the `line` struct, sets `isInFocusedState = true`, calls super initWithFrame:, adds the container, and activates six Auto Layout constraints tying the label to the container.
- Fields r/w: writes `containerView`, `label`, `secondsFormatter`, `minutesFormatter`, `line` (5 words zeroed), `isInFocusedState` (= 1). Reads `self.containerView` and `self.label` after super init.
- Calls out: `_objc_msgSendSuper2("initWithFrame:")`; `UIView init`; `UILabel init`; `UIImageView initWithImage:`; `UIImage systemImageNamed:` (SF symbol "play.fill", literal 0x6c69662e79616c70/0xe90000000000006c); `UIFont preferredFontForTextStyle:` (via FUN_101023660, text style `UIFontTextStyleCaption2`); `UIImageSymbolConfiguration configurationWithFont:scale:` (FUN_101023660 + objc_stub::configurationWithFont_scale_); `applyingSymbolConfiguration` (FUN_10101d580, inferred); `CALayer shadowColor/shadowOpacity/shadowOffset`; `UIColor blackColor`; `CGColor`; `tintColor`; `NSLayoutConstraint constraintEqualToAnchor:` plus anchor getters; `NSLayoutConstraint activateConstraints:`; `Array<NSLayoutConstraint>` bridging (FUN_100ee3ce4, `_$sSa10FoundationE19_bridgeToObjectiveCSo7NSArrayCyF`); `NSString` bridge for "play.fill"; `_swift_once` lazies for three constraint constants and the shadow opacity; FUN_100ee384c(0), FUN_100ee3b9c() (unnamed, not in this file); FUN_101016100, FUN_101018980, FUN_101019820 (unnamed ObjC stubs).
- Values:
  - `NSDateComponentsFormatter` on `secondsFormatter`: FUN_10102cba0(…, 0x10000) and FUN_101026080(…, 0xc0). Inferred: zeroFormattingBehavior = `.pad` (0x10000) and allowedUnits = minute|second (0xc0 = 64|128). `minutesFormatter` has no configuration.
  - Symbol configuration scale argument = 1 (inferred UIImageSymbolScale.small).
  - Shadow: color black; opacity = (float) DAT_1014d7e28 (value not in this file); offset = (2.0, 8.0) from 0x4000000000000000 / 0x4020000000000000.
  - Tint color: black.
  - Six constraints: (a) anchor(0) == anchor(self) with no constant; (b) leading(0) == leading(self) + DAT_1014d7e30 (dVar4); (c) label.top == self.top + DAT_1014d7e38 (dVar5); (d) label.bottom == self.bottom - dVar5; (e) label.leading == trailing(0) + DAT_1014d7e40; (f) label.trailing == self.trailing - dVar4. Constant values are not in this file.
  - FUN_101016100(label, 1): argument 1 (unsure what property).
- Unsure: which object the zero-receiver anchors (constraints a, b, e) refer to; the meaning of FUN_101016100(label, 1); FUN_100ee384c(0); FUN_100ee3b9c contents.

## 0x100ee36c0 SyncedLyricsTimestampLabel::layoutSubviews (FUN_100ee36c0)
- Does: Calls super.layoutSubviews, then sizes the container view to its bounds, applies a half-height corner radius, and sets the layer shadowPath to a rounded-rect Bezier path.
- Fields r/w: reads `containerView`. No writes to Swift fields.
- Calls out: `_objc_msgSendSuper2("layoutSubviews")`; `UIView frame` (objc_stub::frame) and `CGRectGetHeight`; FUN_101015b80(containerView, height * 0.5) (inferred: cornerRadius); `UIView bounds`; `setFrame:`; `layer`; `UIBezierPath bezierPathWithRoundedRect:cornerRadius:` (`_$sSo6UIViewC...` not used); `UIBezierPath.cgPath` (objc_stub::CGPath); `layer.setShadowPath:`.
- Values: corner radius = height × 0.5 (pill). Literal 0x3fe0000000000000 = 0.5 is also passed as an argument to bezierPathWithRoundedRect (position unclear).
- Unsure: whether FUN_101015b80 sets `cornerRadius` on the container view or its layer; the exact rect arguments, since Ghidra register mapping is garbled.

## 0x100ee3bc0 SyncedLyricsTimestampLabel::initWithCoder: (FUN_100ee3bc0)
- Does: Same field setup as initWithFrame: (container, label, formatters, line zeroing, isInFocusedState = 1), then calls a non-returning assertion/fatal path. No super init and no subviews are added. Inferred: this is the `required init?(coder:)` that calls `fatalError`.
- Fields r/w: writes `containerView`, `label`, `secondsFormatter`, `minutesFormatter`, `line`, `isInFocusedState`.
- Calls out: UIView/UILabel/NSDateComponentsFormatter init; `_objc_allocWithZone`; FUN_101026080, FUN_10102cba0 (same as above); `_$ss17_assertionFailure__4file4line5flagss5NeverOs12StaticStringV_SSAHSus6UInt32VtF` with message "Fatal error", file `LyricsX/SyncedLyricsTimestampLabel.swift`, line 0x28 (= 40); SoftwareBreakpoint (non-returning).
- Values: line 40 (from the assertion args).
- Unsure: the exact message literal (pointer arg is unresolved; inferred `init(coder:) has not been implemented`).

## 0x100eccec4 SyncedLyricsTimestampLabel::.cxx_destruct (FUN_100eccec4)
- Does: Destroys one stored property of the label (inferred: the `line` struct) via its metadata's value-witness destroy.
- Fields r/w: reads one field at param_1 (offset not resolved).
- Calls out: FUN_100005760 (type metadata accessor); value-witness destroy (vwt +8).
- Values: none.
- Unsure: which property is destroyed.

## 0x100eeb7d0 SyncedLyricsViewController::(unnamed getter) (FUN_100eeb7d0)
- Trivial getter: returns the constant 0x101410338 in a 16-byte return. Inferred: a static class/metadata reference.

## 0x100ef4b38 (unnamed, lazy witness table) (FUN_100ef4b38)
- Does: One-time lazy initializer that caches a Swift witness table (NSObject conformance for UITouch) in DAT_1014694f8. Called from the view controller's gesture/touch code.
- Fields r/w: reads/writes global DAT_1014694f8.
- Calls out: FUN_100005e48 (metadata for UITouch, `_$sSo8NSObjectC...`); `_swift_getWitnessTable`.
- Values: none.

## 0x100ee6c98 SyncedLyricsViewController::viewDidLoad (_$s7LyricsX06SyncedA14ViewControllerC11viewDidLoadyyF)
- Does: Configures the view hierarchy and gestures. Sets up `containerView` and `scrollView` as subviews, configures the scroll view's behavior, registers trait-change handlers (preferred content size category and color appearance) and notification observers (scene did-enter-background and will-enter-foreground), then adds a tap gesture. The tap gesture goes on the scroll view on pad-like idioms and on `self.view` otherwise. Ends by copying an 880-byte value and calling FUN_100ee9ee8.
- Fields r/w: reads `containerView`, `scrollView`, `_specs` (byte at +0x2f0). Writes `menuRecognizer` (tap gesture, on the idiom-2 path only).
- Calls out: `_objc_msgSendSuper2("viewDidLoad")`; `view`; `setViewRespectsSystemMinimumLayoutMargins:`; `setFrame:` (from bounds); `addSubview:`; `setClipsToBounds:`; `setShowsHorizontalScrollIndicator:` / `setShowsVerticalScrollIndicator:`; `setDelegate:`; `addGestureRecognizer:`; `addTarget:action:`; `UITraitCollection` / `traitCollection` / `userInterfaceIdiom`; `UITapGestureRecognizer init`; `UITraitPreferredContentSizeCategory` and `systemTraitsAffectingColorAppearance` with `registerForTraitChanges:handler:` (handlers FUN_100ef2d5c, FUN_100ef3138); `NotificationCenter.default.notifications(named:)` for `UISceneDidEnterBackgroundNotification` and `UISceneWillEnterForegroundNotification`; AsyncCompactMapSequence (`$ss23AsyncCompactMapSequenceV...`); `MusicUtilities register` (`$sSci14MusicUtilitiesE8register...`); FUN_100ef321c, FUN_100ef31a4 (unnamed); FUN_100027454 (unnamed); FUN_100005760 (metadata); FUN_100ee9ee8 (unnamed, receives 0x370-byte value copy).
- Values:
  - `scrollView.setContentInsetAdjustmentBehavior`-style call: FUN_101028940(scroll, 2) (inferred: `.never`).
  - FUN_101026780(containerView, 0x12) and FUN_101026780(scrollView, 0x12): 0x12 = width|height flexible autoresizing (inferred).
  - FUN_1010297a0(scroll, 0) and FUN_101015d40(scroll, 0xf): unknown.
  - Vertical scroll indicator visibility = byte at `_specs + 0x2f0`.
  - Horizontal scroll indicator = NO.
  - `setViewRespectsSystemMinimumLayoutMargins:` = NO.
  - Clips to bounds = NO.
  - Trait-registration array: 2 entries.
  - Tap gesture on idiom-2 path: NSNumber(5) array passed to FUN_101026020 (inferred: allowed press/touch types; unsure).
  - Idiom comparison: `userInterfaceIdiom == 2` (per UIKit enum, 2 = UIUserInterfaceIdiomTV; unsure this build path is intended).
- Unsure: nature of the idiom-2 vs. else tap-gesture branches; whether the idiom-2 branch is really tvOS-style; meaning of FUN_1010297a0, FUN_101015d40, FUN_101028940; which notification handlers the AsyncCompactMapSequence chains into.

## 0x100ee80c0 SyncedLyricsViewController::tapHandler: (FUN_100ee80c0)
- Does: Tap handler. Only acts when `isFullScreen` is true and the manager's flag at +0x3c8 is 0. If a bottom tap-area height is positive and the Double argument (likely the tap y, inferred) lies within the bottom area (height − bottomTapAreaHeight < argument), it calls one unnamed delegate method.
- Fields r/w: reads `isFullScreen`, `bottomTapAreaHeight`, `delegate` (weak), `view` frame; no writes.
- Calls out: FUN_100ee6c10 (manager accessor); `locationInView:` (result is unused in the decompile); `view`; `frame`; `CGRectGetHeight`; `_swift_unknownObjectWeakLoadStrong` on `delegate`; delegate protocol method at witness offset +0x28 (unnamed).
- Values: condition `0.0 < bottomTapAreaHeight`; `height − bottomTapAreaHeight < argument`.
- Unsure: which delegate method is invoked; whether the Double argument is the tap y coordinate (the CGPoint return from locationInView is not used in the decompile).

## 0x100ef3378 SyncedLyricsViewController::menuHandler: (FUN_100ef3378)
- Does: Menu-gesture handler. Requires the manager's flag at +0x3c8 to be 1 and a non-empty array at manager +0x3d8. It reads the last of the manager's entries (inferred), obtains a value from the `timingProvider` existential, sets the manager's flag at +0x3c9 to 1, reads an untransformed frame, and then runs a UIView animation with two blocks.
- Fields r/w: reads manager `+0x3c8`, `+0x3d8`, `timingProvider`. Writes manager `+0x3c9` = 1. Reads `___lazy_storage___manager`.
- Calls out: FUN_100ee6c10 (manager accessor); `_swift_beginAccess`; `_swift_bridgeObjectRetain/Release`; `__ss12_ArrayBufferV19_getElementSlowPath...`; `__ss18_CocoaArrayWrapperV8endIndex...`; FUN_100112ac4 (existential open), FUN_1000f5e60 / FUN_10000ab18 (unnamed); FUN_100ee7db0 (unnamed); `UIView untransformedFrame`; FUN_100ee82bc (unnamed); `__Block_copy` / `__Block_release`; blocks FUN_100ef4e14 and FUN_100ef4eb8 (with invoke FUN_10005604c and FUN_10069c530); `objc_stub::FUN_1010175a0(view, 0.25, block1, block2)` (inferred: `UIView.animate(withDuration:animations:completion:)`).
- Values: animation duration 0x3fd0000000000000 = 0.25 s (inferred). Flag gate 0x3c8 == 1.
- Unsure: which array element is used; what the timingProvider value represents; the animation's curve (not visible); the contents of both blocks.

## 0x100ee8574 SyncedLyricsViewController::viewDidAppear(_:) (_$s7LyricsX06SyncedA14ViewControllerC13viewDidAppearyySbF)
- Does: Calls super, then creates the display link (a UIUpdateLink on the view) if none exists, with a 30 fps action whose handler is FUN_100ef31e4 and which captures self weakly. If `isBackgrounded` is set, it hands an elapsed-time provider (thunk_FUN_100ef50fc, weak self) to the manager with needsUpdate = true, then clears the flag. Finally it sets the display link enabled to the negation of FUN_100ed1e64(). Logs at default level.
- Fields r/w: reads/writes `displayLink`; reads/writes `isBackgrounded` (set to 0 after the provider handoff). Reads manager `+0x20` (non-nil gate for the provider handoff).
- Calls out: `_objc_msgSendSuper2("viewDidAppear:")`; `view`; `+[UIUpdateLink updateLinkForView:]` (objc_stub::FUN_10102f900, inferred); `UIUpdateLink addAction:withFrameRate:handler:` (`$sSo12UIUpdateLinkC14MusicUtilitiesE9addAction13withFrameRate7handler...`); `setPaused:`/`setEnabled:`-style (objc_stub::FUN_10102ab80(link, 1), name unclear); `SyncedLyricsManager.setElapsedTimeProvider(_:needsUpdate:)` (`$s7LyricsX06SyncedA7ManagerC22setElapsedTimeProvider_11needsUpdate...`); `os.Logger` (`lyrics` category, `$s2os6LoggerV7LyricsX...`); `os_log_impl`; `os_log_type_enabled`; FUN_100ed1e64 (unnamed bool, reads displayLinkShouldPause); FUN_100012c3c (string formatter for the "true"/"false" log arg); `_swift_unknownObjectWeakInit`.
- Values:
  - Frame rate 0x403e000000000000 = 30.0 fps.
  - Enabled = !(FUN_100ed1e64() & 1).
  - Log strings: "[SyncedLyricsViewController] Creating new display link"; "[SyncedLyricsViewController] viewDidAppear (displayLinkShouldPause: %s" (verbatim, no closing paren); "true"/"false" chosen by the low bit of FUN_100ed1e64().
  - Logs also on the nil-display-link path only in the first log.
- Unsure: receiver of the final `setEnabled:` call (register reuse makes it ambiguous, likely the display link); meaning of FUN_10102ab80(link, 1).

## 0x100ee6c10 SyncedLyricsViewController::manager (lazy getter) (FUN_100ee6c10)
- Does: Lazily creates and caches the `SyncedLyricsManager` (via FUN_100edb7c4 metadata and FUN_100ef3264 init) in `___lazy_storage___manager`, returning the existing one otherwise.
- Fields r/w: reads/writes `___lazy_storage___manager`.
- Calls out: FUN_100edb7c4 (metadata, unnamed); `_swift_allocObject`; FUN_100ef3264 (init, unnamed); `_swift_retain`/`_swift_release`.
- Values: none.
- Unsure: that the stored type is `SyncedLyricsManager` (inferred from the `$s7LyricsX06SyncedA7ManagerC` references elsewhere in the file).

## 0x100ecff70 (per-frame worker called by displayLinkFired) (FUN_100ecff70)
- Does: Per-frame lyric progress update. It loads a weak reference to the view controller and returns if nil. For each line in the array from FUN_100eee3fc, it casts the line's contentLayer to the text-content layer class (FUN_100e91718) and, if there is an elapsed-time closure, computes progress = closure() − (spatialOffset if the gate flag is set, else 0). It writes `progress` to the content layer and to its `textLayer` and `backgroundTextLayer` (via FUN_100e6e6c4), but only when the change is not a small backward move. If the controller's `currentAnimators` array is empty, it checks a pending object (+0x3f0) against the last entry of the array at +0x3d8. If there is a mismatch it clears +0x3f0 and calls FUN_100edaab4 / FUN_100e9dc90. Finally, if the provider object (+0x20) is set, it calls `SyncedLyricsManager.update()`.
- Fields r/w: reads `weak` ref (+0x10), provider `+0x20`, closure `+0x58/+0x60`, gate flag `+0x50`, `+0x3d8`, `+0x3f0`; reads `currentAnimators`; writes `MusicSBS_TextContentLayer::progress` on the content layer, the text layer, and the background text layer.
- Calls out: `_swift_unknownObjectWeakLoadStrong`; FUN_100eee3fc (lines array, unnamed); `lineView.lineLayer.contentLayer` (`LyricsX.SyncedLyricsLineView.lineLayer`, `SyncedLyricsLineLayer.contentLayer`); `_swift_dynamicCastClass`; FUN_100e91718 (cast target class, unnamed); FUN_100033874 / FUN_10002d600 (closure retain/release wrappers); `_$s7LyricsX0A0C13spatialOffsetSdvg` (`spatialOffset` getter, LyricsX class, read loosely); FUN_100e6e6c4(progress, 1) (layer update, unnamed); FUN_100ecdcc4 (unnamed check); FUN_100edaab4, FUN_100e9dc90 (unnamed); `_$s7LyricsX06SyncedA7ManagerC6updateyyF` (`SyncedLyricsManager.update()`).
- Values: backward-move tolerance 0.5 (a change where new < old and old − new < 0.5 is suppressed; other changes are written). Spatial-offset subtraction only when the flag at +0x50 is 1.
- Unsure: the precise identity of the closure's owner at `unaff_x20` (its +0x20/+0x3d8/+0x3f0 fields are not resolved); the meaning of `currentAnimators` gating; what FUN_100e6e6c4(progress, 1) does with the second argument.

## 0x100ee8dac SyncedLyricsViewController::viewDidDisappear(_:) (_$s7LyricsX06SyncedA14ViewControllerC16viewDidDisappearyySbF)
- Does: Calls super. If `view.window` is nil, it sets `isBackgrounded = true` and logs "[SyncedLyricsViewController] viewDidDisappear, nil window". Otherwise it does nothing.
- Fields r/w: writes `isBackgrounded` = 1 on the nil-window path.
- Calls out: `_objc_msgSendSuper2("viewDidDisappear:")`; `view`; `window`; `os.Logger` (`lyrics`); `os_log_impl`.
- Values: none.

## 0x100ee9024 SyncedLyricsViewController::viewDidLayoutSubviews (_$s7LyricsX06SyncedA14ViewControllerC21viewDidLayoutSubviewsyyF)
- Does: Calls super, then compares `view.bounds` with the stored `previousBounds`. If bounds changed, it compares the height and calls FUN_100ed1f9c(0) if the height changed (and FUN_100eeb1c0 if `containerHeight` also changed). If the width changed it calls FUN_100ed040c. Finally it stores the new bounds.
- Fields r/w: reads/writes `previousBounds` (CGRect); reads `containerHeight`; reads `view`.
- Calls out: `_objc_msgSendSuper2("viewDidLayoutSubviews")`; `view.bounds`; `CGRectGetHeight` / `CGRectGetWidth`; `ApproximatelyEquatable` equality on CGRect and CGFloat (`MediaCoreUI`); FUN_1000273cc, FUN_100ee6c10 (manager accessor), FUN_100ed1f9c, FUN_100eeb1c0, FUN_100ed040c (unnamed).
- Values: none directly; equality is approximate (MediaCoreUI).
- Unsure: what FUN_100ed1f9c, FUN_100eeb1c0 and FUN_100ed040c do.

## 0x100ee9308 SyncedLyricsViewController::viewLayoutMarginsDidChange (_$s7LyricsX06SyncedA14ViewControllerC26viewLayoutMarginsDidChangeyyF)
- Does: Calls super, compares `view.layoutMargins` with the stored `lastSeenLayoutMargins`. On any difference it calls FUN_100ed040c, then stores the new margins.
- Fields r/w: reads/writes `lastSeenLayoutMargins` (4 doubles, UIEdgeInsets-shaped; inferred); reads `view`.
- Calls out: `_objc_msgSendSuper2("viewLayoutMarginsDidChange")`; `view.layoutMargins`; FUN_100ee6c10 (manager accessor); FUN_100ed040c (unnamed).
- Values: none.
- Unsure: which margin components are compared (the decompile compares values [1] and [3] only, then stores all four); meaning of FUN_100ed040c.

## Summary

Classes covered:
- `LyricsX.SyncedLyricsTimestampLabel` (initWithFrame:, initWithCoder:, layoutSubviews, .cxx_destruct).
- `LyricsX.SyncedLyricsViewController` (viewDidLoad, viewDidAppear:, viewDidDisappear:, viewDidLayoutSubviews, viewLayoutMarginsDidChange, tapHandler:, menuHandler:, manager getter, and the per-frame worker).
- Unnamed helpers: the trait/notification handlers, the lazy witness-table getter, and a 30 fps frame worker. The `SyncedLyricsManager` and `SyncedLyricsLineLayer` / `SBS_TextContentLayer` types are referenced but not defined in this file.

Flows seen:
- Timestamp label construction: container view, "play.fill" symbol, caption2 text label, formatter config, and six Auto Layout constraints. Corner radius is half the height, with a shadow path.
- View-controller lifecycle: viewDidLoad registers trait-change and scene-notification handlers and installs a tap gesture. viewDidAppear creates a 30 fps UIUpdateLink and resumes or pauses it according to `displayLinkShouldPause`. viewDidDisappear sets `isBackgrounded` if there is no window. Layout callbacks re-run work when bounds or margins change.
- Per-frame progress: the display-link action drives `progress` across the line layers, with a 0.5 s backward tolerance and an optional spatial offset. It calls `SyncedLyricsManager.update()`.
- Input: the tap handler fires a delegate method in the bottom tap area when not in the manager's gated state. The menu handler animates over 0.25 s when the gate is set.

Most important addresses:
1. 0x100ee6c98 (viewDidLoad): view hierarchy, gestures, trait and notification registration.
2. 0x100ee8574 (viewDidAppear): 30 fps UIUpdateLink creation and pause logic.
3. 0x100ecff70 (per-frame worker): progress propagation, 0.5 s backward tolerance, manager update.
4. 0x100ee80c0 (tapHandler): bottom-tap-area delegate trigger.
5. 0x100ef3378 (menuHandler): gated 0.25 s animation with blocks.
6. 0x100ee2f6c (initWithFrame:): label subview and constraint construction.
