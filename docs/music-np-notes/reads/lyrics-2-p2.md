# lyrics-2-p2 notes

Source: /home/user/ghidra-out/batches/small/lyrics-2-p2.c (1550 lines, read in full).
Scope: SyncedLyricsViewController (LyricsX), its line/timestamp helpers, and one MusicNowPlayingLyricsViewController function. CarPlay functions: none in this batch.
Notation: "inferred" marks an inference. Raw hex float bit patterns converted: 0x3fb999999999999a = 0.1, 0x3fc999999999999a = 0.2, 0x4008000000000000 = 3.0, 0x3ff0000000000000 = 1.0, 0x7ff0000000000000 = +inf.

## 0x100eeace8 (unnamed FUN_100eeace8, called by SyncedLyricsViewController::shareGestureHandler)
- Does: Builds a SharingTransitionInfo value from the currently focused TextLine's content layer and hands it to the controller's shareHandler closure. It wraps a copy of the line's contentLayer (a CALayer) inside a new UIView, positioned in the scroll view's coordinate space, and passes that snapshot plus two captured closures to the share handler.
- Fields r: SyncedLyricsViewController::scrollView, shareHandler, SyncedLyricsLineView::lineLayer, SyncedLyricsLineLayer::line, SyncedLyricsLineLayer::contentLayer.
- Fields w: SharingTransitionInfo struct on the stack (offsets 0x14 view, 0x18 enum-like value 0 or 2, 0x1c-0x28 four words from params, 0x20 isSelected byte, 0x24 six words copied from FUN_10102f420, 0x28 closure FUN_1006992d8 with context, 0x2c closure FUN_100ef4d98 with context).
- Calls out: Apple: UIView initWithFrame:, UIView.layer, CALayer addSublayer:, CALayer copy, UIView.frame, UIView.isSelected, UIView.untransformedFrame (MusicUtilities extension), swift_dynamicCast (TextLine, CALayer, Any), swift_allocObject, swift_beginAccess. Metadata accessors: SharingTransitionInfo, TextLine. FUN_: FUN_100005760, FUN_100005e48, FUN_10000803c, FUN_10002d600, FUN_100033874, FUN_100ef4674 (destroy SharingTransitionInfo), FUN_100ef4cd8, FUN_100ef4d38, FUN_1006992d8, FUN_100ef4d98, FUN_100ef4cd8, FUN_101018800 (objc_stub, applied to self), FUN_10101a140, FUN_10102f420. The 0x3c-offset protocol call on the TextLine result returns a Bool (cVar5); true maps to 2, false to 0.
- Values: none as literal UI constants. Enum-like value 2 vs 0 (inferred: alignment or side indicator). Ignore SoftwareBreakpoint nil-view traps.
- Unsure: Exact meaning of the 0x18 value (2 vs 0), and of the 0x1c-0x28 words (probably a rect/frame). Whether the UIView is removed after sharing (not shown here, handled in the closure). The share handler is only invoked if shareHandler is non-nil; no else path.

## 0x100eed428 (SyncedLyricsViewController::didUpdateFocus(in:withAnimationCoordinator:))
- Does: Calls super, then only on idiom 2 handles tvOS-style focus. It schedules a short async block (0.1 s) when focus moves away from the scroll view, and sets tint on the timestamp label to black when focused and white otherwise. Returns 0 on most paths.
- Fields r: SyncedLyricsViewController::scrollView, timestampLabel; SyncedLyricsTimestampLabel::isInFocusedState (read and written).
- Fields w: SyncedLyricsTimestampLabel::isInFocusedState (set to false, or to focused == scrollView).
- Calls out: Apple: objc_msgSendSuper2 (didUpdateFocusInContext:withAnimationCoordinator:), UIViewController traitCollection, UITraitCollection userInterfaceIdiom, nextFocusedItem, setEnabled:, setTintColor:, UIColor.blackColor, UIColor.whiteColor, DispatchQueue.main, DispatchTime.now, DispatchTime + Double, DispatchQueue.asyncAfter(deadline:qos:flags:execute:), Block_copy/Block_release, swift_allocObject. FUN_: FUN_100005e48 (metatype/class bridge), FUN_100027454, FUN_100ef321c (generic set construction), FUN_100ee384c (called last, meaning unknown), FUN_100ef3214 (block body), FUN_10005604c (block helper), FUN_1010239e0, FUN_101020600, FUN_101022800 (objc_stubs on scroll view/focus object).
- Values: idiom compared to raw 2 (inferred: UIUserInterfaceIdiom TV in UIKit's enum; not confirmed by code). Dispatch delay 0.1 s (0x3fb999999999999a). Tint: blackColor when focused, whiteColor otherwise. Block flag word 0x42000000 (runtime value, not a UI constant). setEnabled:NO on an object returned from FUN_101022800 (scroll-view-derived).
- Unsure: The object passed to setEnabled: (FUN_101022800 of the scroll view) and what the 0.1 s block does (FUN_100ef3214 body not in this file). Whether FUN_100ee384c refreshes layout.

## 0x100eedb14 (SyncedLyricsViewController::init(nibName:bundle:))
- Does: Designated initializer. Sets default state (flags off, lengths, empty collections, UI objects, empty translation/transliteration), then calls super initWithNibName:bundle: with the nib name bridged to NSString.
- Fields w: isPlayingSpatial=false, isFullScreen=false, ignoreTaps=false, bottomTapAreaHeight and containerHeight (both set to the same Double from Int.seconds), _specs (880 bytes copied from FUN_100eca838 result), delegate (weak, nil), lyrics=nil, timingProvider (zeroed, 5 words), bottomViewMetadata (zeroed, 5 words), shareHandler=nil, containerView (new UIView), scrollView (new object, class not named in this file), menuRecognizer=nil, currentTranslation and currentTransliteration (empty Optionals via value witness), ___lazy_storage___manager=nil, displayLink=nil, tapFeedbackGenerator (new UISelectionFeedbackGenerator), automaticallyCreatedDisclaimerLabel=nil, timestampLabel=nil, currentAnimators (empty array), lineUpdateAnimationData (zeroed), previousBounds (zeroed, 4 words), isBackgrounded=false, lastSeenLayoutMargins (copy of UIEdgeInsetsZero), isSettingLyrics=false.
- Calls out: Apple: UIEdgeInsetsZero, UIFeedbackGenerator init (UISelectionFeedbackGenerator), UIView init, objc_msgSendSuper2 (initWithNibName:bundle:), swift_unknownObjectWeakInit, swift_getObjCClassFromMetadata, memcpy. Music: Int.seconds (MusicUtilities, FUN_ at __sSi14MusicUtilitiesE7secondsSdvg). FUN_: FUN_100e62e4c and thunk_FUN_100e62924 (bridging an empty array), FUN_100eca838 (default _specs builder), FUN_100eeb7d0 (scroll view builder), FUN_100005760 not used here.
- Values: UIEdgeInsetsZero for lastSeenLayoutMargins. The numeric Int.seconds argument is 0 in the code, but the Double result is opaque here (Unsure). _specs size 0x370 (880 bytes). No other literal UI constants.
- Unsure: value of bottomTapAreaHeight and containerHeight (depends on Int.seconds result, not visible). Whether the scrollView class is a UIScrollView subclass (inferred from the scroll-view naming).

## 0x100eedec8 (SyncedLyricsViewController::init(coder:))
- Does: Same as the nibName initializer, but calls super initWithCoder: and skips the nib-name bridging. Same default state.
- Fields w: same set as 0x100eedb14, minus the nib/bundle-specific parts.
- Calls out: same Apple and FUN_ calls as 0x100eedb14, with objc_msgSendSuper2 "initWithCoder:".
- Values: same as 0x100eedb14 (UIEdgeInsetsZero, 880-byte _specs, Int.seconds based lengths).
- Unsure: same as 0x100eedb14.

## 0x10000fdc8 (FUN_10000fdc8, called by SyncedLyricsViewController::.cxx_destruct)
- Does: Helper that releases a bridged object pointer (if nonnull) through swift_bridgeObjectRelease.
- Calls out: _objc_release (injected fixup), _swift_bridgeObjectRelease.
- Unsure: which property it releases (only the release call is visible).

## 0x100ef031c (SyncedLyricsViewController::gestureRecognizer(_:shouldRecognizeSimultaneouslyWith:))
- Does: On idiom 2 only: returns false if the other gesture is the menuRecognizer (via NSObject ==), then returns false if the other gesture is the scroll view's (FUN_101022800) object. Otherwise true. Non-idiom-2 returns true.
- Fields r: SyncedLyricsViewController::menuRecognizer, scrollView.
- Calls out: Apple: NSObject == (__sSo8NSObjectC10ObjectiveCE2eeoiy...), traitCollection, userInterfaceIdiom, UIGestureRecognizer (class bridge via FUN_100005e48), swift_beginAccess. FUN_: FUN_100005e48, FUN_101022800 (objc_stub).
- Values: idiom 2 (inferred TV, see above). Return values 0 or 1 only.
- Unsure: The first == operand comparison (whether the menuRecognizer is the one compared) and whether FUN_100005e48 returns the menuRecognizer class or instance.

## 0x100ef3798 (FUN_100ef3798, called by SyncedLyricsViewController::gestureRecognizer(_:shouldReceiveTouch:))
- Does: On idiom 2 returns true. Otherwise, if isFullScreen, and the manager flag at +0x3c8 is clear, and bottomTapAreaHeight > 0, it returns true only when the touch point falls in the bottom bottomTapAreaHeight band of the view. Else false.
- Fields r: SyncedLyricsViewController::isFullScreen, bottomTapAreaHeight, view (frame via objc_stub). Manager (FUN_100ee6c10) byte at +0x3c8.
- Calls out: Apple: traitCollection, userInterfaceIdiom, UIView locationInView:, UIView frame, CGRectGetHeight, swift_beginAccess, swift_release. FUN_: FUN_100ee6c10 (SyncedLyricsVisualExperienceManager accessor, inferred), objc_stub::view, objc_stub::frame, objc_stub::locationInView:.
- Values: 0.0 threshold on bottomTapAreaHeight. Comparison: (viewHeight - bottomTapAreaHeight) < touchY (inferred).
- Unsure: Which of the two double args is the touch Y (decompiler reuses registers here), and the meaning of manager+0x3c8.

## 0x100ef051c (SyncedLyricsViewController::gestureRecognizerShouldBegin(_:))
- Does: On idiom 2 with a menuRecognizer, if the gesture is that menuRecognizer, returns the manager flag at +0x3c8 == 1. Otherwise true.
- Fields r: SyncedLyricsViewController::menuRecognizer; manager byte at +0x3c8.
- Calls out: traitCollection, userInterfaceIdiom, NSObject ==, FUN_100ee6c10 (manager), FUN_100005e48.
- Values: idiom 2 (inferred TV). Flag comparison to 1.
- Unsure: Meaning of the +0x3c8 flag (same flag as used in 0x100ef3798, 0x100ef3900, 0x100ef3d58).

## 0x100eeca10 (FUN_100eeca10, called by FUN_100ef3d58, SyncedLyricsViewController::scrollViewDidScroll:)
- Does: Repositions the timestamp label to sit alongside the line currently at the timestamp label's stored line index. It reads the timestamp label's line, finds the matching SyncedLyricsLineView in the manager's lines array (+0x3d0), reads its alignment, and sets the label's frame. Alignment value 2 uses the line's maxX; otherwise the line's leading edge (inferred).
- Fields r: SyncedLyricsViewController::timestampLabel, scrollView; SyncedLyricsTimestampLabel::line; SyncedLyricsLineView::lineLayer; SyncedLyricsLineLayer::line, alignment; manager +0x3d0 (lines array).
- Fields w: none directly; writes via objc_stub setFrame: on the label and via FUN_10101a0c0 (frame setter helper, with scroll view).
- Calls out: Apple: CGRectGetMaxX, UIView untransformedFrame, UIView.view, setFrame:, swift_bridgeObjectRetain/Release, swift_beginAccess. FUN_: FUN_100112ac4 (reads Optional line), FUN_1000f5e60, FUN_100068cb4, FUN_10000ab18, FUN_100008748, FUN_100ee6c10, FUN_10102e7a0 (called with +inf, +inf).
- Values: 2 = alignment case selecting MaxX. Infinity (0x7ff0000000000000) passed as a size argument to FUN_10102e7a0 (inferred: unbounded size for sizeThatFits-style call).
- Unsure: The decompiled arithmetic (dVar10 = dVar10 - dVar9 with dVar9 = +inf) looks like a register-reuse artifact (inf minus inf); the final y-offset is not reliable from this listing alone.

## 0x100ef3900 (FUN_100ef3900, called by SyncedLyricsViewController::scrollViewWillBeginDragging:)
- Does: On drag start. Returns early if the _specs flag byte at +0 is set. Otherwise, on idiom 2 it sets the manager flag +0x3c8 to 1 and informs the delegate (weak). Then it calls FUN_100ed6cb0 (manager work), updates the line highlight for the current line (FUN_100e9e5a0 with 0 and animated 1), and runs a UIView animation (0.2 s) with an animation block FUN_100ef5094.
- Fields r: _specs byte at +0; SyncedLyricsViewController::___lazy_storage___manager, delegate (weak), timestampLabel; SyncedLyricsTimestampLabel::line; manager +0x3c8, +0x3d0; SyncedLyricsLineView::lineLayer.
- Fields w: manager +0x3c8 = 1 (idiom 2 path).
- Calls out: Apple: UIView animateWithDuration:animations:, swift_unknownObjectWeakLoadStrong, swift_getObjectType, Block_copy/Block_release, traitCollection, userInterfaceIdiom, UIView class object. FUN_: FUN_100ee6c10, FUN_100ed6cb0, FUN_100e9e5a0, FUN_100008748, FUN_10000ab18, FUN_100068cb4, FUN_1000f5e60, FUN_100112ac4, FUN_100ef5094 (animation block body), FUN_10005604c (block helper).
- Values: animateWithDuration 0.2 s (0x3fc999999999999a). Animated flag 1 in FUN_100e9e5a0(…, 0, 1). Delegate vtable slot +0x10 called on idiom 2.
- Unsure: What FUN_100ed6cb0 does, what FUN_100e9e5a0's first two args mean (inferred: highlight/active state), and what the animation block FUN_100ef5094 animates.

## 0x100ef3c20 (FUN_100ef3c20, called by SyncedLyricsViewController::scrollViewDidEndDragging:willDecelerate:)
- Does: If the manager flag at +0x28 is clear, schedules a one-shot NSTimer with a 3.0 s interval (repeats = false) whose block is FUN_100ef508c, and stores the timer in SyncedLyricsVisualExperienceManager::allowAnimateToNextLineAfterScrollTimer. If the flag is set, it does nothing.
- Fields r: manager +0x28 (Bool).
- Fields w: SyncedLyricsVisualExperienceManager::allowAnimateToNextLineAfterScrollTimer.
- Calls out: Apple: NSTimer (scheduledTimer with block via objc_stub::FUN_101025440), Block_copy/Block_release, swift_weakInit, swift_allocObject. FUN_: FUN_100ee6c10, FUN_100ef508c (timer block body), FUN_100329d28, FUN_1013782a0-based context.
- Values: 3.0 s timer interval (0x4008000000000000). repeats = 0 (false).
- Unsure: The meaning of the +0x28 flag (inferred: "animating to next line" or "user scrolling"). What FUN_100ef508c does when the timer fires.

## 0x100ef3d58 (FUN_100ef3d58, called by SyncedLyricsViewController::scrollViewWillEndDragging:withVelocity:targetContentOffset:)
- Does: Drag-end snapping. Returns early when the _specs flag at +0 is set. On non-idiom-2 it toggles the manager flag +0x3c8 and calls delegate slots based on the vertical velocity (negative: clear flag and call slot +0x18 and +0x20; positive: set flag and call slot +0x10). Then, if the _specs snap flag at +0x2f3 is 1 and the scroll state byte at +0x38 passes a test, it finds the line whose vertical center is nearest the target offset (skipping SongwritersLine lines) and rewrites targetContentOffset.y to snap to it. It also re-homes the timestamp label to that line, animating its alpha in over 0.2 s, and dims the previous line.
- Fields r: _specs bytes +0, +0x2f3, +0x38 and doubles +0x18, +0x20, +0x28, +0x30; scrollView (frame); timestampLabel; manager +0x3c8, +0x3d0 (lines array); delegate (weak).
- Fields w: manager +0x3c8 (set to 0 or 1); timestampLabel (replaced with a new SyncedLyricsTimestampLabel); SyncedLyricsTimestampLabel::line (via FUN_1001d101c with an exclusive access); targetContentOffset (param_5[0] = 0, param_5[1] = snapped y).
- Calls out: Apple: UIView.frame, CGRectIntersectsRect, CGRectGetMidY, CGRectGetHeight, CGRectGetWidth, UIView animateWithDuration:animations:, UIView addSubview:, UIView removeFromSuperview, setAlpha:, UIView init (SyncedLyricsTimestampLabel alloc/init), UIView untransformedFrame, traitCollection, userInterfaceIdiom, Block_copy/Block_release, swift_dynamicCast (SongwritersLine), swift_endAccess. FUN_: FUN_100ee6c10, FUN_100ee3b9c, FUN_100ee2b3c, FUN_100ee82bc, FUN_100eeca10 (label repositioning), FUN_100e9e5a0 (two calls: previous line with 0, nearest line with 1), FUN_1005d2734 (animation block, alpha change), FUN_1001d101c, FUN_1001d101c, FUN_100112ac4, FUN_100068cb4, FUN_10000ab18, FUN_1000f5e60, FUN_100008748, FUN_1001d101c.
- Values: animateWithDuration 0.2 s (0x3fc999999999999a). Midpoint factor 0.5 (height * 0.5 added to the frame origin). setAlpha: 0 on the new timestamp label before animating. Velocity comparison against 0. Snap flag at +0x2f3 == 1. Byte test at +0x38 (value -0x41 threshold and & 0x3f == 1). Writes targetContentOffset.x = 0.
- Unsure: Exact velocity axis (listed as Y, inferred), which Double carries the snapped target (dVar20 = frame-derived y; inferred center of nearest line), the animation block's final alpha (inferred 1.0, not shown), and the meaning of the +0x38 byte test.

## 0x100f841e8 (FUN_100f841e8, called by _$s11MusicJSCore21JSNowPlayingViewModelC10lyricsMode... setter and mode setter)
- Does: Generic property setter helper: swaps a one-byte field at (self + offset) to the new value under an exclusive access, then calls a callback with the old value.
- Fields w: field at (self + *param_2) (byte; the field is not named in this file).
- Calls out: swift_beginAccess, function pointer param_3 (callback with old value).
- Values: none. Access kind 1 (modify).
- Unsure: Which JSNowPlayingViewModel field (name comes from the caller's symbol only).

## 0x10029bde8 (FUN_10029bde8, called by FUN_100281dd0, FUN_100284084)
- Does: Updates the visibility of MusicNowPlayingLyricsViewController::tapToRadarButton. The button is shown only if a UserDefaults flag (via FUN_1002997f0) is true, nowPlaying.tracklist.playingItem is nonnil, and the item has store lyrics and supports lyrics. Otherwise hidden. Returns 0 when the button exists, or param_1 when it does not.
- Fields r: MusicNowPlayingLyricsViewController::tapToRadarButton, nowPlaying (r).
- Calls out: Apple: standardUserDefaults (objc_stub), tracklist, playingItem, setHidden:, MPCPlayerResponseItem.hasStoreLyrics getter (__sSo21MPCPlayerResponseItemC5MusicE14hasStoreLyricsSbvg), MPCPlayerResponseItem.supportsLyrics getter (__sSo21MPCPlayerResponseItemC5MusicE14supportsLyricsSbvg). FUN_: FUN_1002997f0 (UserDefaults bool read, key not visible).
- Values: none numeric. Boolean rule: hidden = !(defaultsFlag && playingItem != nil && hasStoreLyrics && supportsLyrics); the early-out sets hidden = true.
- Unsure: The UserDefaults key read by FUN_1002997f0 (not in this file). The order of the store-lyrics check and the supports check (both are required, per the code).

## Summary

Classes covered:
- _TtC7LyricsX26SyncedLyricsViewController (SyncedLyricsViewController): inits, focus, gestures, scroll drag lifecycle, share gesture, timestamp label placement.
- Helper structs and types referenced: SharingTransitionInfo, TextLine, SongwritersLine, SyncedLyricsLineView, SyncedLyricsLineLayer, SyncedLyricsTimestampLabel, SyncedLyricsVisualExperienceManager (manager accessed via FUN_100ee6c10).
- MusicNowPlayingLyricsViewController (tap-to-radar button visibility) and _$s11MusicJSCore21JSNowPlayingViewModel (property setter helper) in a few trailing functions.

Flows seen:
- Share: shareGestureHandler calls FUN_100eeace8, which snapshots the focused TextLine's contentLayer into a UIView and calls the shareHandler closure with a SharingTransitionInfo.
- Drag: scrollViewWillBeginDragging (FUN_100ef3900) sets the manager state and highlights; scrollViewDidEndDragging (FUN_100ef3c20) starts a 3.0 s one-shot timer; scrollViewWillEndDragging (FUN_100ef3d58) snaps targetContentOffset to the nearest non-Songwriters line and moves the timestamp label (0.2 s animation).
- Focus (tvOS-style, idiom 2): didUpdateFocus (FUN_100eed428) toggles focus tint and disables a scroll-related object after 0.1 s.
- Gesture gating: shouldRecognizeSimultaneously, shouldReceiveTouch and shouldBegin apply menu-recognizer and bottom-band rules.
- Init: init(nibName:bundle:) and init(coder:) set identical defaults; _specs is 880 bytes.

Most important addresses:
- 0x100ef3d58 (scroll-end snap, largest logic in the batch).
- 0x100eeace8 (share snapshot and handler).
- 0x100eedb14 (designated init with default state).
- 0x100eed428 (focus handling and timing constants).
- 0x10029bde8 (tap-to-radar visibility rule).

Unsure, overall: the meaning of the manager flags (+0x28, +0x3c8) and the _specs bytes (+0, +0x2f3, +0x38); decompiled arithmetic in 0x100eeca10 (inf minus inf); whether idiom value 2 is TV (inferred).
