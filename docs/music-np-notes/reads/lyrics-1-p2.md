# lyrics-1-p2 notes (Ghidra decompile, Music.app iOS 27.0.1)

Source: /home/user/ghidra-out/batches/small/lyrics-1-p2.c (1734 lines, read in full).
Module prefix in symbols is `LyricsX` (embedded LyricsX-derived component). Items marked "inferred" are not stated by the code.

## 0x100ee2014 SyncedLyricsLineView::setHighlighted:
- Does: Calls super `setHighlighted:`, then recomputes the layer's `isHighlighted` flag from `isHighlighted` on self and stores it into the layer; calls FUN_100e9cdac with the old flag value (side effect, unknown).
- Fields r/w: r `SyncedLyricsLineView` `lineLayer` (self + lineLayer). w `_TtC7LyricsX21SyncedLyricsLineLayer::isHighlighted` (byte, on the object returned in IVar2).
- Calls out: `_objc_msgSendSuper2("setHighlighted:")`; `FUN_100ee29d4()` (superclass getter); `objc_stub::isHighlighted(self, lineLayer)`; `FUN_100e9cdac(old)`.
- Values: none.
- Unsure: IVar2 is the x0 return of `[super setHighlighted:]` (void in source) but is used as the base of the layer field write; the target object is ambiguous (inferred: the layer). FUN_100e9cdac is unnamed.

## 0x100ee20b0 SyncedLyricsLineView::initWithCoder:
- Does: Unimplemented `init(coder:)`: zeroes `layoutAnimator` then hits a Swift fatal error (does not return).
- Fields r/w: w `layoutAnimator` (set to 0).
- Calls out: `_$ss17_assertionFailure...` with message "Fatal error", file `LyricsX/SyncedLyricsLineView_UIKit.swift`, line 40 (0x28).
- Values: line 40 (0x28), column/flags as in the call; no UI constants.

## 0x100ee24e0 SyncedLyricsLineView::layoutSubviews
- Does: Thunk; calls FUN_100ee23e8 (the real layout work, unknown).
- Fields r/w: none.
- Calls out: FUN_100ee23e8.
- Values: none.

## 0x100ee261c SyncedLyricsLineView::sizeThatFits:
- Does: Returns a CGSize whose width comes from FUN_100ee2528(width, self) and whose height is passed through unchanged.
- Fields r/w: none direct.
- Calls out: FUN_100ee2528 (unnamed; returns double).
- Values: none.
- Unsure: the height pass-through is what the decompile shows; the meaning of FUN_100ee2528 is unknown.

## 0x100ee2924 SyncedLyricsLineView::initWithFrame:
- Does: Unimplemented initializer; reports an unimplemented-initializer runtime error for `init(frame:)`.
- Fields r/w: none.
- Calls out: `__swift_stdlib_reportUnimplementedInitializer` ("LyricsX.SyncedLyricsLineView", "init(frame:)"), does not return.
- Values: line 28 (0x1c), name length 12.

## 0x100ee2988 SyncedLyricsLineView::.cxx_destruct
- Does: Releases the `layoutAnimator` reference on deinit.
- Fields r/w: r `layoutAnimator`.
- Calls out: `_swift_release`.
- Values: none.

## 0x100ee369c SyncedLyricsTimestampLabel::initWithFrame:
- Does: Thunk that forwards the frame to FUN_100ee2f6c and returns its object.
- Fields r/w: none.
- Calls out: FUN_100ee2f6c (unnamed, takes the four CGRect doubles).
- Values: none.

## 0x100ee37dc SyncedLyricsTimestampLabel::layoutSubviews
- Does: Thunk; calls FUN_100ee36c0 (layout work, unknown).
- Fields r/w: none.
- Calls out: FUN_100ee36c0.
- Values: none.

## 0x100ee3824 SyncedLyricsTimestampLabel::initWithCoder:
- Does: Thunk forwarding to FUN_100ee3bc0(self).
- Fields r/w: none.
- Calls out: FUN_100ee3bc0.
- Values: none.

## 0x100ee3b20 SyncedLyricsTimestampLabel::.cxx_destruct
- Does: Tears down the `line` stored property on deinit.
- Fields r/w: r `line` (self + line).
- Calls out: FUN_100eccec4(self + line); `_objc_release_x8`.
- Values: none.

## 0x100ee47a4 SyncedLyricsViewController.ScrollView::canBecomeFocused
- Does: Always returns true.
- Fields r/w: none.
- Calls out: none.
- Values: return 1.

## 0x100ee47ac SyncedLyricsViewController.ScrollView::touchesShouldBegin:withEvent:inContentView:
- Does: If `ignoreTaps` is set, returns NO; otherwise bridges the Swift touch set to NSSet and forwards to super.
- Fields r/w: r `ignoreTaps` (byte, flag 1 means ignore).
- Calls out: `FUN_100005e48` (UITouch class lookup), `FUN_100ef4b38`, `__sSh10FoundationE36_unconditionallyBridgeFromObjectiveCyShyxGSo5NSSetCSgFZ`, `__sSh10FoundationE19_bridgeToObjectiveCSo5NSSetCyF`, `_objc_msgSendSuper2("touchesShouldBegin:withEvent:inContentView:")`, `FUN_100eeb7d0(0)` (superclass getter), `_swift_bridgeObjectRelease`.
- Values: `ignoreTaps == 1` returns false.
- Unsure: the bridging helpers' arguments are partly shown; the decompile passes the Swift set into two bridging helpers.

## 0x100ee48bc SyncedLyricsViewController.ScrollView::initWithFrame:
- Does: Clears `ignoreTaps` and calls super `initWithFrame:`.
- Fields r/w: w `ignoreTaps` (set 0).
- Calls out: `FUN_100eeb7d0(0)`, `_objc_msgSendSuper2("initWithFrame:")`.
- Values: ignoreTaps = 0.

## 0x100ee493c SyncedLyricsViewController.ScrollView::initWithCoder:
- Does: Clears `ignoreTaps` and calls super `initWithCoder:`.
- Fields r/w: w `ignoreTaps` (set 0).
- Calls out: `FUN_100eeb7d0(0)`, `_objc_msgSendSuper2("initWithCoder:")`.
- Values: ignoreTaps = 0.

## 0x100ee8078 SyncedLyricsViewController::viewDidLoad
- Does: Thunk to the Swift `viewDidLoad` implementation.
- Fields r/w: none.
- Calls out: `__s7LyricsX06SyncedA14ViewControllerC11viewDidLoadyyF`.
- Values: none.

## 0x100ee8254 SyncedLyricsViewController::tapHandler:
- Does: Thunk to the Swift tap handler (gesture argument not forwarded in the decompile).
- Fields r/w: none.
- Calls out: `FUN_100ee80c0(self, self)`.
- Values: none.
- Unsure: the call passes `self` twice; the gesture argument is not visible.

## 0x100ee8514 SyncedLyricsViewController::menuHandler:
- Does: Thunk to a menu handler (implementation unknown).
- Fields r/w: none.
- Calls out: `FUN_100ef3378()`.
- Values: none.

## 0x100ee8d04 SyncedLyricsViewController::viewDidAppear:
- Does: Thunk to the Swift `viewDidAppear(_:)`.
- Fields r/w: none.
- Calls out: `__s7LyricsX06SyncedA14ViewControllerC13viewDidAppearyySbF`.
- Values: none.

## 0x100ee8d58 SyncedLyricsViewController::displayLinkFired
- Does: Per-frame display-link callback; runs two helpers then releases a value.
- Fields r/w: none direct.
- Calls out: `FUN_100ee6c10()`, `FUN_100ecff70()`, `_swift_release_x20`.
- Values: none.
- Unsure: inferred to be the per-frame lyric/scroll update; both helpers are unnamed.

## 0x100ee8fd0 SyncedLyricsViewController::viewDidDisappear:
- Does: Thunk to the Swift `viewDidDisappear(_:)`.
- Fields r/w: none.
- Calls out: `__s7LyricsX06SyncedA14ViewControllerC16viewDidDisappearyySbF`.
- Values: none.

## 0x100ee92c0 SyncedLyricsViewController::viewDidLayoutSubviews
- Does: Thunk to the Swift `viewDidLayoutSubviews`.
- Fields r/w: none.
- Calls out: `__s7LyricsX06SyncedA14ViewControllerC21viewDidLayoutSubviewsyyF`.
- Values: none.

## 0x100ee9428 SyncedLyricsViewController::viewLayoutMarginsDidChange
- Does: Thunk to the Swift `viewLayoutMarginsDidChange`.
- Fields r/w: none.
- Calls out: `__s7LyricsX06SyncedA14ViewControllerC26viewLayoutMarginsDidChangeyyF`.
- Values: none.

## 0x100eeac50 SyncedLyricsViewController::shareGestureHandler:
- Does: If the gesture state is 1 and the view is non-nil, dynamically casts the view to a class and, on success, calls FUN_100eeace8.
- Fields r/w: none direct.
- Calls out: `objc_stub::state(...)`, `objc_stub::view(...)`, `FUN_100ee29d4(0)` (class getter), `_swift_dynamicCastClass`, `FUN_100eeace8()`.
- Values: state == 1 (UIGestureRecognizer.State.began, inferred from the UIKit raw value).
- Unsure: the decompile passes `param_1` (self) to `objc_stub::state`/`view`, although the gesture is `param_3`; the gesture is probably the intended receiver (inferred).

## 0x100eeda98 SyncedLyricsViewController::didUpdateFocusInContext:withAnimationCoordinator:
- Does: Thunk to the Swift focus-update implementation.
- Fields r/w: none.
- Calls out: `__s7LyricsX06SyncedA14ViewControllerC14didUpdateFocus2in4with...`.
- Values: none.
- Unsure: all three arguments are passed as `param_1` in the decompile.

## 0x100eede68 SyncedLyricsViewController::initWithNibName:bundle:
- Does: Converts the optional nib-name String and calls the Swift designated initializer with the bundle.
- Fields r/w: none.
- Calls out: `__sSS10FoundationE36_unconditionallyBridgeFromObjectiveCySSSo8NSStringCSgFZ` (nil maps to 0), `__s7LyricsX06SyncedA14ViewControllerC7nibName6bundle...`.
- Values: nil nib name passes (0,0) for the String.

## 0x100eee1f0 SyncedLyricsViewController::initWithCoder:
- Does: Thunk to the Swift `init(coder:)`.
- Fields r/w: none.
- Calls out: `__s7LyricsX06SyncedA14ViewControllerC5coderACSgSo7NSCoderC_tcfc`.
- Values: none.

## 0x100eee270 SyncedLyricsViewController::.cxx_destruct
- Does: Tears down stored properties on deinit.
- Fields r/w: r `_specs`, `delegate`, `lyrics`, `timingProvider`, `shareHandler` (closure pair), `currentTranslation`, `currentTransliteration`, `___lazy_storage___manager`, `currentAnimators` (+8), `lineUpdateAnimationData` (closure pair).
- Calls out: `FUN_100e6cbb8(_specs)`, `FUN_1000b93a0(delegate)`, `_swift_release_x8(lyrics)`, `FUN_1000f5e60(timingProvider, ...)`, `FUN_10002d600(shareHandler)`, `FUN_1000f5e60(currentTranslation / currentTransliteration)`, `_swift_release_x8(___lazy_storage___manager)`, `_swift_release_x8(currentAnimators+8)`, `_swift_release_x20`, `FUN_10000fdc8(lineUpdateAnimationData)`.
- Values: none.

## 0x100ef0450 SyncedLyricsViewController::gestureRecognizer:shouldRecognizeSimultaneouslyWithGestureRecognizer:
- Does: Thunk returning the Swift Bool.
- Fields r/w: none.
- Calls out: `__s7LyricsX06SyncedA14ViewControllerC17gestureRecognizer_33shouldRecognizeSimultaneously...`.
- Values: returns low bit of result.

## 0x100ef04bc SyncedLyricsViewController::gestureRecognizer:shouldReceiveTouch:
- Does: Thunk returning Bool from a touch-filter helper.
- Fields r/w: none.
- Calls out: `FUN_100ef3798(self)`.
- Values: returns low bit.

## 0x100ef05dc SyncedLyricsViewController::gestureRecognizerShouldBegin:
- Does: Thunk to the Swift `gestureRecognizerShouldBegin`.
- Fields r/w: none.
- Calls out: `__s7LyricsX06SyncedA14ViewControllerC28gestureRecognizerShouldBegin...`.
- Values: returns low bit.

## 0x100ef0644 SyncedLyricsViewController::scrollViewDidScroll:
- Does: If `timestampLabel` is nil, returns; otherwise calls FUN_100eeca10.
- Fields r/w: r `timestampLabel`.
- Calls out: `FUN_100eeca10()`.
- Values: nil check only.

## 0x100ef06bc SyncedLyricsViewController::scrollViewWillBeginDragging:
- Does: Forwards to FUN_100ef3900.
- Fields r/w: none.
- Calls out: `FUN_100ef3900()`.
- Values: none.

## 0x100ef0720 SyncedLyricsViewController::scrollViewDidEndDragging:willDecelerate:
- Does: Forwards to FUN_100ef3c20.
- Fields r/w: none.
- Calls out: `FUN_100ef3c20()`.
- Values: none.
- Unsure: the `willDecelerate` Bool is not visibly passed in the decompile.

## 0x100ef0788 SyncedLyricsViewController::scrollViewWillEndDragging:withVelocity:targetContentOffset:
- Does: Forwards the drag velocity (x, y) and the controller to FUN_100ef3d58.
- Fields r/w: none.
- Calls out: `FUN_100ef3d58(velocity.x, velocity.y, ..., this)`.
- Values: none.
- Unsure: the `targetContentOffset` pointer (param_5) is not passed in the visible call.

## 0x100f83a54 JSNowPlayingViewModel.LyricsMode::init(rawValue:)  (MusicJSCore)
- Does: Maps a String raw value to a LyricsMode case index; unmatched strings return 5 (nil tag, inferred).
- Fields r/w: none.
- Calls out: `__ss27_stringCompareWithSmolCheck...` (fallback comparisons), `_swift_bridgeObjectRelease`.
- Values (String to case index): "timeSynced" to 0; 18-byte literal (content not in this file; address 0x800000010109ec10) to 1; "none" to 2; "loading" to 3; "static" to 4; anything else to 5.
- Unsure: the return encoding of 5 as nil is inferred from the enum having five cases.

## 0x100f83a58 JSNowPlayingViewModel.LyricsMode::rawValue getter  (MusicJSCore)
- Does: Maps a case index to its String raw value.
- Fields r/w: none.
- Calls out: none.
- Values (index to String): 1 to the 18-byte literal; 2 to "none"; 3 to "loading"; 4 to "static"; 0 and any other index to "timeSynced".

## 0x100f84160 JSNowPlayingViewModel::lyricsMode.setter  (MusicJSCore)
- Does: Setter for `lyricsMode` routed through a helper with an observer callback.
- Fields r/w: w `JSNowPlayingViewModel::lyricsMode`.
- Calls out: `FUN_100f841e8(value, &lyricsMode, FUN_100f842e4)`.
- Values: none.
- Unsure: FUN_100f842e4 is likely the didSet hook (inferred).

## 0x100f8474c JSNowPlayingViewModel::lyricsMode.getter  (MusicJSCore)
- Does: Reads `lyricsMode` under an access scope.
- Fields r/w: r `JSNowPlayingViewModel::lyricsMode`.
- Calls out: `_swift_beginAccess`.
- Values: none.

## 0x100f84794 JSNowPlayingViewModel::lyricsMode.modify  (MusicJSCore)
- Does: Coroutine accessor (yield-once modify): allocates a frame, begins access, copies the current `lyricsMode` into the frame and returns the continuation FUN_100f84818.
- Fields r/w: r/w `JSNowPlayingViewModel::lyricsMode`.
- Calls out: `_swift_coroFrameAlloc(0x30)`, `_swift_beginAccess`, `FUN_100f84818` (continuation).
- Values: frame size 0x30; frame slot at +0x28.

## 0x100f85ea8 JSNowPlayingViewModel.LyricsMode metadata accessor  (MusicJSCore)
- Does: Returns the type metadata for LyricsMode.
- Fields r/w: none.
- Calls out: none.
- Values: metadata at 0x101380168.

## 0x10100e17c MusicKit.Song.hasTimeSyncedLyrics getter  (MusicKit internal)
- Does: Tail-calls the implementation through an indirect pointer.
- Fields r/w: none.
- Calls out: indirect call via PTR at 0x10138c8c8 (target unresolved).
- Values: none.
- Unsure: the jump table could not be recovered; return type Bool is inferred from the `Sb` mangling.

## 0x100281dd0 FUN_100281dd0 (sync of now-playing lyrics; called by MusicNowPlayingLyricsViewController::setNowPlaying:)
- Does: Core "now playing" lyric sync: if nowPlaying is nil, clears `song` and returns. Otherwise resolves the playing item and song model, updates `song` and `modelPlayEvent`, compares lyric/transliteration state, updates the synced lyrics view controller, and refreshes layout.
- Fields r/w: r `MusicNowPlayingLyricsViewController::nowPlaying`, `::lyrics`, `::syncedLyricsViewController`. w `MusicNowPlayingLyricsViewController::song`, `::modelPlayEvent`.
- Calls out: `objc_stub::tracklist`, `objc_stub::playingItem`, `objc_stub::metadataObject`, `objc_stub::innermostModelObject`, `objc_stub::FUN_101030220`, `objc_stub::FUN_10101f7c0`, `objc_stub::view`, `objc_stub::setNeedsLayout`, `objc_stub::layoutIfNeeded`, `__sSo26MPCPlayerResponseTracklistC9MusicCoreE16currentPlayEvent...` (getter), `_swift_dynamicCastObjCClass(MPModelSong)`, `__sScM6sharedScMvgZ` (MainActor.shared), `_swift_task_create` (Task on MainActor, closure `DAT_1010fdb00`), `__s9MusicCore6PlayerC13VocalsCommandO7PrepareV` (gated by a protocol-witness Bool), `__s7LyricsX0A14OptionsManagerC6sharedACvau` (OptionsManager.shared), `__s7LyricsX0A0C15TransliterationV23__derived_struct_equals...`, `FUN_100290db8(0)`, `FUN_10029577c(5)`, `FUN_1002971f8()`, `FUN_10029bde8()`, `FUN_10028a69c`, `FUN_100112ac4`, `FUN_1000f5e60`, `FUN_10029ff20`, `FUN_10029ff84`, `FUN_10029fec8`, `_swift_once` (FUN_100009860 initializer).
- Values: task flags 0x1c00 (inferred); OptionsManager option getter (vtable +0xf8) called with key 2 and key 1; FUN_10029577c(5) with enum/state 5 (inferred).
- Unsure: a large Swift-async branch; the paths through the nested optional comparisons (lyric/transliteration equality) are only partly resolved. The `IVar7` value comes from a stack-probe call artifact in the decompile. Several calls use vtable offsets (+0x140 on lyrics, +0x2b0 on syncedLyricsViewController, +0x2b8 on the options-controlled object); their semantics are inferred as "update lyrics / refresh synced view".

## 0x100283978 FUN_100283978 (trait/size update; called by FUN_1006b0bd8 and MusicNowPlayingLyricsViewController::setContainerSize:)
- Does: Reads a trait value from the self's trait collection and forwards a size (height or 0) to the synced lyrics view controller.
- Fields r/w: r `MusicNowPlayingLyricsViewController::syncedLyricsViewController`, `::containerSize` (+8).
- Calls out: `objc_stub::traitCollection`, `FUN_100039dfc(traitCollection)`, `FUN_100039e50()`, `__sSo17UITraitCollectionC5UIKitEy5ValueQzx...` (trait subscript getter), `FUN_100289448(0)`, vtable +0x178 on syncedLyricsViewController with (value, 0).
- Values: trait result threshold `< 3` picks containerSize (+8); otherwise passes 0.
- Unsure: which trait the subscript reads is not visible; containerSize +8 is inferred as height.

## 0x100296cc0 FUN_100296cc0 (lazy singleton metadata)
- Does: Initializes singleton class metadata once (if a guard word is zero).
- Fields r/w: r guard `DAT_10142d600`.
- Calls out: `_swift_getSingletonMetadata`.
- Values: none.

## 0x100284044 FUN_100284044 (conditional release)
- Does: Releases the argument if non-nil; returns 0.
- Fields r/w: none.
- Calls out: `_swift_release`.
- Values: none.

## 0x100284034 FUN_100284034 (error release)
- Does: Calls `_swift_errorRelease` when the flag byte is zero.
- Fields r/w: none.
- Calls out: `_swift_errorRelease`.
- Values: flag == 0 triggers release.

## Summary

Classes covered:
- LyricsX.SyncedLyricsLineView (highlight, layout, sizing, init stubs)
- LyricsX.SyncedLyricsTimestampLabel (layout thunks, deinit)
- LyricsX.SyncedLyricsViewController (lifecycle, gestures, scroll-drag forwarding, deinit, init thunks)
- LyricsX.SyncedLyricsViewController.ScrollView (private nested; ignoreTaps touch gating)
- MusicJSCore.JSNowPlayingViewModel.LyricsMode (raw-value mapping, lyricsMode accessors)
- MusicKit.Song.hasTimeSyncedLyrics (indirect tail call only)
- Unnamed helpers: FUN_100281dd0 (now-playing sync, from MusicNowPlayingLyricsViewController::setNowPlaying:), FUN_100283978 (trait/size update), and three small helpers.

Flows seen:
- Highlight: setHighlighted: calls super, then writes the layer's isHighlighted from the view's isHighlighted check.
- Scroll and gesture: viewDidLoad/display link/scroll-drag thunks forward to unnamed helpers (FUN_100ee8d58, FUN_100ef0644, FUN_100ef0788); tap and share gestures forward to FUN_100ee80c0 and FUN_100eeace8.
- Now-playing sync: FUN_100281dd0 reads nowPlaying, playing item, song and tracklist, updates song/modelPlayEvent, and refreshes the synced lyrics view (with a MainActor Task gated by VocalsCommand.Prepare).
- Size/trait: FUN_100283978 forwards a height (or 0) to the synced lyrics view controller based on a trait value.
- LyricsMode: String raw values map to five cases (timeSynced 0, 18-byte literal 1, none 2, loading 3, static 4).

Most important addresses:
1. 0x100281dd0 (FUN_100281dd0): now-playing lyric sync core.
2. 0x100ee2014 (SyncedLyricsLineView::setHighlighted:): highlight state propagation to the layer.
3. 0x100eeac50 (SyncedLyricsViewController::shareGestureHandler:): share gesture entry (state 1 gate).
4. 0x100f83a54 (LyricsMode::init(rawValue:)): raw-value to case mapping.
5. 0x100f84160 (lyricsMode setter): setter with FUN_100f842e4 observer.
6. 0x100283978 (FUN_100283978): trait/size-driven height update to the synced view controller.
