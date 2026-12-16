# lyrics-2

Source: /home/user/ghidra-out/batches/lyrics-2.c (8256 lines). Notes are written in file order. Names come from the `_TtC7LyricsX...` field and class names in the decompile. Global constants (DAT_...) whose values are not in this file are marked as such.

## 0x100ee2f6c SyncedLyricsTimestampLabel::initWithFrame: (FUN_100ee2f6c)
- Does: builds the timestamp label (a pill showing the line time, with a play.fill glyph). It creates the subviews and two NSDateComponentsFormatters, zeroes the stored `line` value, sets `isInFocusedState = true`, runs the super `initWithFrame:`, adds the container and the glyph, and activates the constraints.
- Fields: w containerView, label, secondsFormatter, minutesFormatter, line (zeroed), isInFocusedState (= 1).
- Calls out: UIView/UILabel init, MusicUtilities `forAutolayout`, UIImage `systemImageNamed:` with the string "play.fill", `UIImageSymbolConfiguration configurationWithFont:scale:` (scale arg 1), UIFont text style UIFontTextStyleCaption2, UIImageView `initWithImage:`, CALayer shadow setters, NSLayoutConstraint `constraintEqualToAnchor:` and `activateConstraints:`. Calls FUN_100ee384c (appears to be a focus-colour refresh, see 0x100ee384c if read), FUN_100ee3b9c (appears to be a line-state init), FUN_100ee3ce4 (returns the constraint array).
- Values: formatter options FUN_10102cba0(formatter, 0x10000) and FUN_101026080(formatter, 0xc0) (unsure, likely unitsStyle and allowedUnits). Shadow colour black. Shadow opacity = float from global DAT_1014d7e28 (value not in this file). Shadow offset (2.0, 8.0) (0x4000000000000000, 0x4020000000000000). Tint colour black. Six constraints: leading/trailing inset from globals DAT_1014d7e30 (also used as the trailing constant with a minus sign) and DAT_1014d7e40 (label leading), top inset DAT_1014d7e38, bottom inset -DAT_1014d7e38. Those global values are not in this file. Glyph is a caption2 symbol at configuration scale 1.
- Unsure: exact anchor pairs for constraints 0 and 1 (the call passes a 0 anchor, which may be a superview anchor); what FUN_101016100(label, 1) and FUN_101015b80 do.

## 0x100ee36c0 SyncedLyricsTimestampLabel::layoutSubviews (FUN_100ee36c0)
- Does: after super layoutSubviews, sizes the container to the bounds and sets a pill shadow path.
- Fields: r containerView.
- Calls out: `setFrame:`, `bounds`, `frame`, `layer`, `setShadowPath:`, `UIBezierPath bezierPathWithRoundedRect:cornerRadius:`, `CGPath`, CGRectGetHeight, FUN_101015b80 (unsure; probably corner radius setter for the container).
- Values: corner radius = height * 0.5 (0x3fe0000000000000 = 0.5). Full pill.
- Unsure: FUN_101015b80 is called with height*0.5 (likely cornerRadius).

## 0x100ee3bc0 SyncedLyricsTimestampLabel::init(coder:) (FUN_100ee3bc0)
- Does: the required `init(coder:)` only builds the same subviews as the frame init, then calls `_assertionFailure` with the message "Fatal error" at LyricsX/SyncedLyricsTimestampLabel.swift line 40. It traps; it does not decode.
- Fields: w containerView, label, secondsFormatter, minutesFormatter, line, isInFocusedState.
- Calls out: `_$ss17_assertionFailure...` (Swift trap), then SoftwareBreakpoint.
- Values: none beyond the above.

## 0x100eccec4 SyncedLyricsTimestampLabel::.cxx_destruct (FUN_100eccec4)
- Does: destroys the stored `line` value (a Swift struct at a metadata-described offset).
- Fields: destroys line.
- Calls out: FUN_100005760 (metadata accessor), value-witness destroy.

## 0x100eeb7d0 ScrollView class accessor (FUN_100eeb7d0)
- Does: returns static metadata for the nested scroll view class `SyncedLyricsViewController.ScrollView` (one line, trivial).
- Calls out: `_objc_opt_self`.

## 0x100ef4b38 witness table init for UITouch (FUN_100ef4b38)
- Does: one-time lazy init of the NSObject-to-ObjC witness table for UITouch arrays (trivial).

## 0x100ee6c98 SyncedLyricsViewController.viewDidLoad (_$s7LyricsX06SyncedA14ViewControllerC11viewDidLoadyyF)
- Does: runs super.viewDidLoad, configures the root view and the two child views, registers trait and notification observers, adds the tap or press gesture, and applies the layout specs struct.
- Fields: r view; r/w containerView, scrollView, menuRecognizer (w, for the idiom==2 path), _specs (read byte at +0x2f0 for vertical scroll indicator). Reads the 0x370-byte _specs struct via FUN_100ef31a4 and applies it with FUN_100ee9ee8.
- Calls out: `setViewRespectsSystemMinimumLayoutMargins:`, `setClipsToBounds:`, `setShowsHorizontalScrollIndicator:`, `setShowsVerticalScrollIndicator:`, `setDelegate:`, `addSubview:`, `addGestureRecognizer:`, `addTarget:action:`, `UITapGestureRecognizer init`, `UITraitPreferredContentSizeCategory` and `registerForTraitChanges:handler:` (handlers FUN_100ef2d5c and FUN_100ef3138), `NotificationCenter notifications(named:)` for UISceneDidEnterBackgroundNotification and UISceneWillEnterForegroundNotification (async sequences that go through `AsyncCompactMapSequence` and MusicUtilities `register`), `traitCollection.userInterfaceIdiom`, `UITraitCollection systemTraitsAffectingColorAppearance`. Also FUN_10102a5c0, FUN_101015d40, FUN_101028940, FUN_101026780, FUN_1010297a0, FUN_101026020 (unsure about each one's selector).
- Values: autoresizing mask 0x12 (= FlexibleWidth 2 | FlexibleHeight 16) on containerView and scrollView. Scroll view `clipsToBounds` = false. `showsHorizontalScrollIndicator` = false. The vertical indicator flag comes from `_specs`+0x2f0. Notification handler for the tap path: the tap gesture gets `allowedPressTypes` [5] (NSNumber 5) when `userInterfaceIdiom == 2`. This is the raw UIKit enum value 2 (`.tv` in UIKit; inferred, odd for an iPhone build). Otherwise the tap gesture is added to `view`.
- Unsure: the meaning of the raw idiom value 2 (see the `== 2` branches in the whole file); FUN_10102a5c0(view,1), FUN_101028940(scroll,2), FUN_1010297a0(scroll,0), FUN_101015d40(scroll,0xf).

## 0x100ee80c0 SyncedLyricsViewController::bottom-tap handler (FUN_100ee80c0)
- Does: called from the tap handler. If the view is full-screen and the manager is not in its flag state (+0x3c8 == 0), and a bottom tap area height > 0, and the tap point is in the bottom strip, it calls the delegate (slot 0x28) once.
- Fields: r isFullScreen, bottomTapAreaHeight, delegate (weak), manager flag at +0x3c8.
- Calls out: `locationInView:`, `frame`, CGRectGetHeight, `_swift_unknownObjectWeakLoadStrong`.
- Values: tap is "in the bottom strip" when `height - bottomTapAreaHeight < y`.

## 0x100ef3378 SyncedLyricsViewController::menuHandler (FUN_100ef3378)
- Does: when the manager's flag (+0x3c8) is set, it reads the first element of the manager's line array and builds a timing/animation pair, then calls `objc_stub::FUN_1010175a0` with a block pair and duration 0x3fd0000000000000 = 0.25 s.
- Fields: r manager (___lazy_storage___manager), timingProvider; r manager+0x3d8 (line array); r/w manager+0x3c9 (set to 1).
- Calls out: FUN_100ee7db0, FUN_100ee82bc, `untransformedFrame` (MusicUtilities), `__Block_copy`, `FUN_1010175a0` (likely UIView animate helper).
- Values: duration 0.25 s. Two blocks: FUN_100ef4e14 and FUN_100ef4eb8.
- Unsure: the concrete UIKit call behind FUN_1010175a0.

## 0x100ee8574 SyncedLyricsViewController.viewDidAppear(_:) (_$s7LyricsX06SyncedA14ViewControllerC13viewDidAppearyySbF)
- Does: calls super, creates the display link (UIUpdateLink) on the view if missing and adds an action with frame rate 0x403e000000000000 = 30.0 (FUN_100ef31e4 as handler), toggles isBackgrounded back, re-arms the manager's elapsed-time provider, and sets the link's enabled state from manager flag FUN_100ed1e64.
- Fields: r/w displayLink, isBackgrounded (w 0), manager (FUN_100ee6c10).
- Calls out: `UIUpdateLink` (`MusicUtilities` `addAction:withFrameRate:handler:`), `setElapsedTimeProvider:needsUpdate:` on the manager, `setEnabled:`, `os_log` ("[SyncedLyricsViewController] Creating new display link", "viewDidAppear (displayLinkShouldPause: %s").
- Values: frame rate 30.0 (0x403e000000000000). Log string format.

## 0x100ee6c10 SyncedLyricsViewController::manager getter (FUN_100ee6c10)
- Does: lazily creates the SyncedLyricsVisualExperienceManager (stored in `___lazy_storage___manager`) and returns it.
- Fields: r/w ___lazy_storage___manager.
- Calls out: FUN_100edb7c4 (metadata), FUN_100ef3264 (init), `_swift_allocObject`.
- Values: none.

## 0x100ecff70 SyncedLyricsVisualExperienceManager per-frame update (FUN_100ecff70)
- Does: the per-frame tick (driven by the display link). It walks the lines and writes each line's text-layer progress, sets the manager's animation state, and calls `manager.update()`.
- Fields: r viewController weak (owner, at offset 0x10), manager-owned array at +0x3d0 (lines). r lineView.lineLayer.contentLayer, r/w SBS_TextContentLayer.progress, backgroundTextLayer, textLayer progress, r manager +0x50 (spatial flag), +0x58 (time provider closure), r currentAnimators.
- Calls out: `SyncedLyricsLineView` line layer casts, `_$s7LyricsX0A0C13spatialOffset` (spatial offset getter), `FUN_100e6e6c4(progress, 1)` (sets word progress, unsure), `_$s7LyricsX06SyncedA7ManagerC6updateyyF` (manager update).
- Values: progress is clamped by 0.5 (`dVar12 - dVar11 < 0.5` skips small changes). The progress of the text layers is set to `time - spatialOffset` when the spatial flag is set, otherwise `time`. Per-word progress is pushed to both the text layer and the background text layer.
- Unsure: exact meaning of FUN_100e6e6c4's second arg; how FUN_100ecdcc4 and FUN_100edaab4 decide the animation. FUN_100e9dc90 is called with the line's lineLayer when the animator returns no match.

## 0x100ee8dac SyncedLyricsViewController.viewDidDisappear(_:) (_$s7LyricsX06SyncedA14ViewControllerC16viewDidDisappearyySbF)
- Does: calls super. If the view has no window, it sets isBackgrounded = true and logs "[SyncedLyricsViewController] viewDidDisappear, nil window".
- Fields: w isBackgrounded.
- Calls out: `window`, `view`, os_log.

## 0x100ee9024 SyncedLyricsViewController.viewDidLayoutSubviews (_$s7LyricsX06SyncedA14ViewControllerC21viewDidLayoutSubviewsyyF)
- Does: calls super, compares the current bounds with `previousBounds` using the MusicUtilities approximate-equality helper. If the height changed it calls FUN_100ed1f9c and possibly FUN_100eeb1c0 (when `containerHeight` changed). If the width changed it calls FUN_100ed040c. Then stores the new bounds.
- Fields: r view bounds; r/w previousBounds (4 doubles), containerHeight, scrollView, containerView; r manager (FUN_100ee6c10).
- Calls out: `ApproximatelyEquatable` (MediaCoreUI), CGRectGetHeight/Width, `bounds`, `view`.
- Values: none concrete (equality is approximate).

## 0x100ee9308 SyncedLyricsViewController.viewLayoutMarginsDidChange (_$s7LyricsX06SyncedA14ViewControllerC26viewLayoutMarginsDidChangeyyF)
- Does: calls super, compares the layout margins with `lastSeenLayoutMargins`. If they changed, it calls manager (FUN_100ee6c10) and FUN_100ed040c to re-layout, then stores the new margins.
- Fields: r/w lastSeenLayoutMargins (UIEdgeInsets, 4 doubles).
- Calls out: `layoutMargins`, `view`.

## 0x100eeace8 SyncedLyricsViewController share gesture handler (FUN_100eeace8)
- Does: the share action for a tapped line. It takes the line's text layer, makes a copy of its `contentLayer` (CALayer copy), wraps it in a UIView with a sublayer, reads the line's untransformed frame, and builds a `SharingTransitionInfo` value (line layer, a 0/2 state flag, frame, a selected flag). Then it calls the `shareHandler` closure with it.
- Fields: r lineView.lineLayer, lineLayer.line, lineLayer.contentLayer; r scrollView, shareHandler (closure), isSelected (line view).
- Calls out: `copy`, `frame`, `initWithFrame:`, `layer`, `addSublayer:`, `isSelected`, `untransformedFrame` (MusicUtilities), FUN_10102f420 (setter on the line view), FUN_101018800, FUN_10101a140.
- Values: state value 2 when the cast flag is true, else 0.
- Unsure: what the two closures FUN_1006992d8 and FUN_100ef4d98 do.

## 0x100eed428 SyncedLyricsViewController.didUpdateFocus(in:with:animationCoordinator:) (_$s7LyricsX06SyncedA14ViewControllerC14didUpdateFocus2in4withySo07UIFocusF7ContextC_So0J20AnimationCoordinatorCtF)
- Does: only for idiom == 2 (see the note in viewDidLoad). It tracks focus between the scroll view and the timestamp label. When focus leaves the scroll view, it disables the focused child (FUN_101022800(scrollView)), then re-enables it after 0.1 s on the main queue. It also updates the timestamp label's `isInFocusedState` and its tint colour, then calls FUN_100ee384c.
- Fields: r scrollView, timestampLabel; r/w SyncedLyricsTimestampLabel.isInFocusedState.
- Calls out: `nextFocusedItem`, `setEnabled:`, `setTintColor:`, `blackColor`, `whiteColor`, `DispatchQueue.main`, `DispatchTime.now() + 0.1`, `asyncAfter(deadline:qos:flags:execute:)`.
- Values: delay 0.1 s (0x3fb999999999999a). Tint black when focused, white when not.
- Unsure: what the disabled child is (FUN_101022800 of scrollView).

## 0x100eedb14 SyncedLyricsViewController.init(nibName:bundle:) (_$s7LyricsX06SyncedA14ViewControllerC7nibName6bundleACSSSg_So8NSBundleCSgtcfc)
- Does: default init. Sets the view state flags and specs, creates the child views and the tap-feedback generator, sets the lazy manager, displayLink, timing, translation, and animator fields to empty, then calls super.
- Fields: w isPlayingSpatial=false, isFullScreen=false, bottomTapAreaHeight, containerHeight (both from `Int.seconds`, the value passed is 0 so the number is not visible here), ignoreTaps=false, _specs (copied from FUN_100eca838, 0x370 bytes), delegate (weak nil), lyrics=nil, timingProvider=nil, bottomViewMetadata=nil, shareHandler=nil, containerView (new UIView), scrollView (new ScrollView), menuRecognizer=nil, currentTranslation/currentTransliteration=nil, ___lazy_storage___manager=nil, displayLink=nil, tapFeedbackGenerator (new UISelectionFeedbackGenerator), automaticallyCreatedDisclaimerLabel=nil, timestampLabel=nil, currentAnimators=(nil, empty array), lineUpdateAnimationData=nil, previousBounds=zero, isBackgrounded=false, lastSeenLayoutMargins=UIEdgeInsetsZero, isSettingLyrics=false.
- Calls out: `UISelectionFeedbackGenerator init`, `initWithNibName:bundle:` (super), `Int.seconds` (MusicUtilities), FUN_100eca838 (default specs), `_memcpy`.
- Values: specs struct 0x370 bytes.
- Unsure: value of `Int.seconds` call (argument 0 hides the number).

## 0x100eedec8 SyncedLyricsViewController.init(coder:) (_$s7LyricsX06SyncedA14ViewControllerC5coderACSgSo7NSCoderC_tcfc)
- Does: same field setup as the nib init, then super `initWithCoder:`. Differs only in the super call and no bundle.
- Fields: same as above.

## 0x10000fdc8 release helper (FUN_10000fdc8)
- Does: releases a Swift bridge object if non-nil. Helper for `.cxx_destruct` (trivial).

## 0x100ef031c SyncedLyricsViewController.gestureRecognizer(_:shouldRecognizeSimultaneouslyWith:) (_$s7LyricsX06SyncedA14ViewControllerC17gestureRecognizer_33shouldRecognizeSimultaneouslyWithSbSo09UIGestureF0C_AGtF)
- Does: for idiom == 2 it returns false for the menu recognizer paired with the other gesture, and false for the scroll view's child; otherwise true.
- Fields: r menuRecognizer, scrollView.
- Calls out: `NSObject ==` (`eeoi`), `UIGestureRecognizer` type metadata, `FUN_101022800`.

## 0x100ef3798 SyncedLyricsViewController.gestureRecognizer(_:shouldReceiveTouch:) (FUN_100ef3798, named by caller)
- Does: for idiom == 2 accepts all touches. Otherwise, when full-screen and the manager flag (+0x3c8) is clear and the bottom tap area is > 0, it accepts touches in the bottom strip (y > height - bottomTapAreaHeight). Otherwise false.
- Fields: r isFullScreen, bottomTapAreaHeight, manager flag.
- Calls out: `locationInView:`, `frame`, CGRectGetHeight.

## 0x100ef051c SyncedLyricsViewController.gestureRecognizerShouldBegin(_:) (_$s7LyricsX06SyncedA14ViewControllerC28gestureRecognizerShouldBeginySbSo09UIGestureF0CF)
- Does: for idiom == 2 and the menu recognizer: returns the manager's flag (+0x3c8 == 1). Otherwise true.
- Fields: r menuRecognizer; manager flag.

## 0x100eeca10 SyncedLyricsViewController::repositionTimestamp (FUN_100eeca10, called by scrollViewDidScroll and others)
- Does: positions the timestamp label next to the current line. It reads the timestamp label's `line` value, picks the line view at the manager's current index (manager +0x3d0 array via FUN_100068cb4), reads that line's layer alignment (`SyncedLyricsLineLayer.alignment`; value 2 = right-aligned, which uses the max X), and moves the scroll view with FUN_10101a0c0 and the label with `setFrame:`.
- Fields: r timestampLabel.line, manager +0x3d0, scrollView; r lineView.lineLayer.alignment.
- Calls out: `untransformedFrame`, `CGRectGetMaxX`, `setFrame:`, `view`, FUN_10102e7a0 (sizing call with +inf sizes, inferred).
- Values: alignment 2 (right) uses max X. The frame height argument is +inf (likely a sizing placeholder, inferred).

## 0x100ef3900 SyncedLyricsViewController.scrollViewWillBeginDragging(_:) (FUN_100ef3900)
- Does: on the start of a user drag, if the layout specs flag (`_specs`+0x0 byte) is clear, it sets the manager's flag (+0x3c8) to 1 on idiom == 2 and notifies the delegate (slot 0x10). It then calls the manager, animates the timestamp label (highlight of the line at manager index), and runs an animation block.
- Fields: r _specs, manager, delegate, timestampLabel.line, manager +0x3d0; w manager +0x3c8.
- Calls out: FUN_100ed6cb0 (manager), FUN_100e9e5a0(lineLayer, 0, 1), `UIView animateWithDuration:animations:`, `_swift_unknownObjectWeakLoadStrong`.
- Values: animation duration 0.2 s (0x3fc999999999999a). Block FUN_100ef5094.

## 0x100ef3c20 SyncedLyricsViewController.scrollViewDidEndDragging(_:willDecelerate:) (FUN_100ef3c20)
- Does: if the manager's `allowAnimateToNextLineAfterScrollTimer` is nil, it creates a 3.0 s one-shot NSTimer (scheduled with a block that captures a weak self). This timer re-enables auto-advance after the user stops scrolling.
- Fields: r/w SyncedLyricsVisualExperienceManager.allowAnimateToNextLineAfterScrollTimer; r manager.
- Calls out: `NSTimer scheduledTimerWithTimeInterval:repeats:block:` (FUN_101025440), `Block_copy`, `swift_weakInit`.
- Values: interval 3.0 s (0x4008000000000000); repeats false (0).

## 0x100ef3d58 SyncedLyricsViewController.scrollViewWillEndDragging(_:withVelocity:targetContentOffset:) (FUN_100ef3d58)
- Does: snaps the scroll target to the nearest lyric line. It first updates the manager's auto-scroll flag from the drag velocity (scrolling up clears it, scrolling down sets it), using delegate slots 0x10 and 0x18 and 0x20. It then loops over the manager's lines and picks the one whose midpoint is closest to the centre of the visible region, skipping songwriter credit lines (`SongwritersLine` cast). If found, it replaces the timestamp label with a new `SyncedLyricsTimestampLabel` (old one removed), fades it in (`setAlpha:` 0 then animate to 1), and writes the target content offset y = the computed position with x = 0.
- Fields: r _specs (+0x2f3 flag, +0x38, +0x20, +0x28, +0x30 scroll geometry), scrollView frame, manager +0x3d0 (lines), manager +0x3c8, timestampLabel, delegate; w timestampLabel, targetContentOffset.
- Calls out: FUN_1001d101c (copies line value into label.line), FUN_100e9e5a0 (line state, two calls: old line 0 and new line 1), FUN_100ee2b3c, FUN_100ee3b9c, FUN_100eeca10 (repositionTimestamp), FUN_100ee82bc, `CGRectIntersectsRect`, `CGRectGetMidY`, `UIView addSubview:`, `removeFromSuperview`, `animateWithDuration:animations:`, `_swift_dynamicCast` (SongwritersLine).
- Values: fade duration 0.2 s (0x3fc999999999999a). Delegate-dependent branches: velocity < 0 or > 0.
- Unsure: whether the chosen line is the first visible or the closest one (the code keeps the closest by |midY - centre|); exact meaning of the _specs +0x2f3 flag.

## 0x100f841e8 field setter with didSet (FUN_100f841e8)
- Does: writes a byte field at `self + *param_2` (after beginAccess), then calls the callback with the old value. Used by MusicJSCore lyricsMode and mode setters (JSNowPlayingViewModel).
- Calls out: `_swift_beginAccess`.

## 0x100290db8 MusicNowPlayingLyricsViewController translation-button refresh (FUN_100290db8, level 2)
- Does: refreshes the translation / transliteration button (`translationButton`, a `MusicNowPlayingLyricsTranslationButton`). In one state (`state` enum case with tag 2, payload 0) it clears the button's `availableOptions` set, disables the button, tints it, and returns. Otherwise, with no lyrics, it hides the button. With lyrics, it compares the lyric line's translation and transliteration values against the current `currentTranslation` / `currentTransliteration` values and builds a Swift `Set` of available options (translation and transliteration, each hashed by a Bool flag). It stores that set in `availableOptions`, un-hides and enables the button, and calls the synced-lyrics view controller's update methods (vtable 0x298 and 0x2b0) when the values differ.
- Fields: r state (payload + tag byte), lyrics, translationButton, syncedLyricsViewController, didAppearOnce (r), MusicNowPlayingLyricsTranslationButton.availableOptions (r/w); r/w LyricsX.Translation and LyricsX.Transliteration compared with the value-witness equality (`__derived_struct_equals`).
- Calls out: `Hasher` (seed, combine UInt8, finalize) and `Set` insert, `setTintColor:` (with FUN_10102ed00 colour), `setEnabled:`, `setHidden:`, `setNeedsLayout`, FUN_100739f00 (button menu rebuild, unsure), FUN_10101a080 and FUN_10101b280 (layout helpers, unsure), `OptionsManager.shared` (FUN_100ec1130 accessor) and its vtable 0xe8 with argument 5 (only when `didAppearOnce`; unsure).
- Values: the set uses Bool keys: translation hashes with combine(0), transliteration with combine(1) (inferred mapping of 0 and 1 to the two options). Option byte 0x80 is the "true" marker in the set storage.
- Unsure: the exact meaning of the `state` case test and of OptionsManager key 5.

## 0x10029577c MusicNowPlayingLyricsViewController translation-menu builder (FUN_10029577c, level 2)
- Does: builds the translation/transliteration UIMenu. It reads the lyric's translation and transliteration values, and for the chosen option (`param_1`, an enum byte, the value 8 selects the "current" path) it checks availability with FUN_100629748. If the option is not available it builds a `UIAction` with a title string (27-character string, contents not visible here), a closure capturing the view controller weakly, and adds it to the translation button with `addAction:forControlEvents:` using control event mask 0x40 (UIControlEventTouchUpInside, inferred). It also builds a menu via FUN_10062d584 and FUN_100114818.
- Fields: r lyrics, translationButton, translation/transliteration values; r/w the state enum byte captured in the closure.
- Calls out: `UIAction init(title:subtitle:image:...)`, `addAction:forControlEvents:`, `_swift_once` for a shared global (DAT_10143d770, FUN_10062cee0), `_swift_task_create` not here. Calls FUN_10029fc8c / FUN_10029fc98 / FUN_10029fca0 / FUN_10029fcf0 / FUN_10029fcfc as closures.
- Values: control event mask 0x40. Enum payload values 3, 4, 6 are passed to FUN_100629748 for the three option cases (inferred mapping).
- Unsure: which strings the 27-character title and menu carry.

## 0x1002971f8 MusicNowPlayingLyricsViewController vocal-attenuation slider refresh (FUN_1002971f8, level 2)
- Does: configures the `vocalAttenuationToggleSlider` (a `MusicCoreUI.VerticalToggleSlider`) from the now-playing tracklist. Its hidden state is set from the playing item's `hasStoreLyrics`. When there is no item, the slider gets default values (`isContinuous` false, tap-to-toggle off, long-press mode 2, visually disabled off) and then `FUN_100294cc4()` runs. Otherwise it reads `isContinuous` and `isTapToToggleEnabled` from the item, sets long-press mode (2 when the flag is false, otherwise 0), sets the slider's value range (checked in order, low < high), and then creates a Swift `Task` (`_swift_task_create`, main actor) that does the asynchronous update.
- Fields: r vocalAttenuationToggleSlider, nowPlaying; w slider.isContinuous, isTapToToggleEnabled, longPressMode, isVisuallyDisabled, valueRange.
- Calls out: `hasStoreLyrics` (MPCPlayerResponseItem), `tracklist`, `playingItem`, FUN_101030220 (the item lookup, unsure), `setHidden:`, FUN_10101fac0 / FUN_10101fba0 / FUN_101021660 / FUN_1010218a0 (slider item getters, unsure), `_swift_task_create`.
- Values: long-press mode 2 when no item, and otherwise 2 or 0 depending on the item check (inferred enum). Hidden = !hasStoreLyrics (inferred: the slider is visible when the item has store lyrics).
- Unsure: which MusicCoreUI helpers the FUN_1010xxxx addresses map to.

## 0x10029fec8, 0x10029ff20, 0x10029ff84 value-witness helpers (FUN_10029fec8, FUN_10029ff20, FUN_10029ff84)
- Does: generic copy, init and destroy helpers for the `Translation` and `Transliteration` value types (they call the metadata's value witness table entries; trivial).

## 0x100ebb254 LyricsX.Transliteration metadata accessor (_$s7LyricsX0A0C15TransliterationVMa)
- Does: returns the metadata for `LyricsX.Transliteration` (one line).

## 0x100c09364 MPCPlayerResponseTracklist.currentPlayEvent getter (MusicCore, level 2)
- Does: returns an `MPModelPlayEvent` for the tracklist's current index path. It takes the index path (FUN_101023240), finds the section at that index (`sectionAtIndex:` with `metadataObject`), then builds the play event with `initWithModelObject:identifiers:` style call (FUN_10101e4a0) and a block. Returns nil when no section or metadata exists.
- Calls out: `IndexPath` bridging, `sectionAtIndex:`, `metadataObject`, `identifiers`, `_swift_isEscapingClosureAtFileLocation`.

## 0x100ec1130 LyricsX.OptionsManager.shared accessor (_$s7LyricsX0A14OptionsManagerC6sharedACvau, level 2)
- Does: `swift_once` accessor for `OptionsManager.shared`. Trivial.

## 0x10028a69c MusicNowPlayingLyricsViewController lyrics-load / song-change task (FUN_10028a69c, level 2)
- Does: runs when the song changes (param_1 = a flag). It reads `nowPlaying.song`. If the song exists and converts to a MusicKit `Song`, it checks `MusicKit.Library.ShowLyricsAction` supported status for it. If supported, it cancels the previous `currentLyricsTask` (Task.cancel), clears `lyrics`, and starts a new `_swift_task_create` task that loads the lyrics. The task sets `currentLyricsTask`. If the song does not support lyrics, it clears `lyrics`, resets the state enum (`state`), resets the translation and transliteration to nil, sets the synced view's line data to empty (vtable 0x3d0), sets the attributed text of the lyrics label to nil, and stops the `activityIndicator` (FUN_10102dee0).
- Fields: r song, currentLyricsTask (task + executor), lyrics, state (payload + flag), syncedLyricsViewController, activityIndicator; w lyrics=nil, state=empty, currentLyricsTask.
- Calls out: MusicKit `Library.shared`, `ShowLyricsAction`, `supportedStatus(for:action:)`, `isSupported` (SupportedStatus), `Task.cancel`, `_swift_task_create`, `setAttributedText:`, `FUN_10029c16c` (reset helper), `FUN_100283680` / `FUN_1002892fc` / `FUN_100284034` / `FUN_100284044` (state helpers, unsure).
- Values: none concrete (no durations).
- Unsure: which branch runs the synced view update versus the plain text fallback.

## 0x100289448 LyricsX.Specs selection (FUN_100289448, level 2)
- Does: picks the layout specs for the lyric view. It uses the trait collection's `userInterfaceIdiom` and `MPCPlayerResponseTracklist.playingItemSupportsTimeSyncedLyrics`, then chooses between `LyricsX.Specs` static accessors `.alternative`, `.iPad`, `.static`, `.default` (FUN_1002a0880 and memcpy of the 0x370-byte struct).
- Calls out: `_$s7LyricsX0A5SpecsV11alternativeACvau`, `_$s7LyricsX0A5SpecsV4iPadACvau`, `_$s7LyricsX0A5SpecsV6staticACvau`, `_$s7LyricsX0A5SpecsV7defaultACvau`, `UITraitCollection` subscript, `tracklist`, `userInterfaceIdiom`.
- Continued (lines 4801-5772): the function first checks `lyrics` (non-nil, flag at +0x48 clear) or `nowPlaying.tracklist.playingItemSupportsTimeSyncedLyrics`. If the lyrics path is taken, it copies `Specs.static` (0x370 bytes plus an 800-byte tail), and sets a size value `(idiom > 1 ? 11.5 : 21.0) * (containerSize.height / 100.0)`, then calls the synced view controller's vtable slot 0x1a8 to apply the specs. Otherwise, on idiom == 3 it uses `Specs.alternative`. Otherwise it reads a UITraitCollection custom trait (DAT_10131a380) and picks `Specs.default` (byte 0), `Specs.iPad` (byte 2 or other), with the artwork frame set from `containerSize`: when width/height >= 2.0 and width <= 800 and height > 600 the artwork inset is (20.0, 0, 0, 0) with flag 0x40, otherwise `artworkFrame` is copied with flag 0x80.
- Values: 21.0 and 11.5 (base sizes, selected by idiom), 100.0 (divisor), 2.0 (aspect ratio), 800.0 and 600.0 (thresholds), 20.0 (0x4034000000000000, artwork inset x).
- Unsure: the exact meanings of the trait byte values 0, 2 and >2.

## 0x1002892fc MusicNowPlayingLyricsViewController::staticLyricsTextView getter (FUN_1002892fc, level 2)
- Does: lazily creates and returns the static lyrics text view (`___lazy_storage___staticLyricsTextView`) via FUN_10028935c.
- Fields: r/w ___lazy_storage___staticLyricsTextView.

## 0x100296d0c MusicNowPlayingLyricsViewController vocals-attenuation slider factory (FUN_100296d0c, level 2)
- Does: creates a `MusicCoreUI.VocalsAttenuationSlider` with `visualStyle` and attaches four control-event handlers, each a weakly-captured closure: FUN_10029fc24 (mask 0x40), FUN_10029fc2c (mask 0x10000), FUN_10029fc34 (mask 0x1000), FUN_10029fc3c (mask 0x40000). Returns the slider.
- Calls out: `MusicUtilities.ControlEventHandling.on(_:handler:)`, `_swift_unknownObjectWeakInit`.
- Values: raw UIControl event masks 0x40 (TouchUpInside, inferred), 0x1000 (ValueChanged, inferred), 0x10000 and 0x40000 (names unsure).

## 0x100cb4b30 / 0x100cb4cdc / 0x1000874b8 / 0x100eeb7f4 accessor and metadata helpers
- `_$s9MusicCore23AccessibilityIdentifierV16lyricsStaticViewACvau` (0x100cb4b30) and `..16lyricsSyncedViewACvau` (0x100cb4cdc): `swift_once` accessors for accessibility identifiers (`lyricsStaticView`, `lyricsSyncedView`). Trivial.
- `_$s9MusicCore18DeviceCapabilitiesO17isInternalInstallSbvau` (0x1000874b8): `swift_once` accessor for the internal-install Bool. Trivial.
- `_$s7LyricsX06SyncedA14ViewControllerCMa` (0x100eeb7f4): metadata accessor for `SyncedLyricsViewController`. Trivial.

## 0x1002998b8 MusicNowPlayingLyricsViewController tap-to-radar button factory (FUN_1002998b8, level 2)
- Does: builds the tap-to-radar button, a `MusicCoreUI.SymbolButton` with the SF symbol "ant.fill" and the title "Lyrics TTR" (both visible as 8- and 10-byte string literals; "TTR" is inferred to mean Tap To Radar). It sets a capsule corner configuration (`UICornerConfiguration.capsule(maximumRadius:)`), a material (FUN_100299ccc), and a provider; sets `maximumContentSizeCategory` to `UIContentSizeCategoryExtraExtraExtraLarge`, sets an accessibility-style string (22 characters, not readable here) and adds a touch handler (mask 0x40, FUN_10029f6e8).
- Calls out: `SymbolButton.Configuration`, `SymbolButton.init(configuration:handler:)`, `withProvider`, `SymbolButton.Material.with`, `UICornerConfiguration.capsule`, `setMaximumContentSizeCategory:`, `ControlEventHandling.on(_:handler:)`, FUN_100194c70 (value store helper), FUN_10029f640 and FUN_10029f68c (configuration helpers, unsure), `_swift_once` on DAT_1014d2700 (a shared CGFloat or inset value, not in this file).
- Values: 0x404a000000000000 = 52.0 (both width and height passed to the provider sizing call FUN_10102e7a0 family; inferred button size 52 x 52 pt); mask 0x40.
- Unsure: the 22-character string; the meaning of the provider closure FUN_100299d18.

## 0x1000f3d54 release helper (FUN_1000f3d54)
- Does: calls FUN_10000fd54 to destroy a stored Swift value (trivial).

## 0x10029bf00 MusicNowPlayingLyricsViewController::lyricsVisibility accumulator (FUN_10029bf00, level 2)
- Does: if `lyricsVisibilityStart` (a `Date`) is set, it adds the elapsed time to `visibleDuration` (`visibleDuration = visibleDuration - Date.timeIntervalSinceNow`), then clears `lyricsVisibilityStart` to nil.
- Fields: r/w lyricsVisibilityStart, visibleDuration.
- Calls out: `Date.timeIntervalSinceNow`, `_swift_beginAccess` / `_swift_endAccess`.

## 0x10029c16c lyrics-visible reporting (FUN_10029c16c, level 2)
- Does: runs when the lyrics view state changes (param_1 = a flag). If lyrics exist and the flag is set, it fetches the lyrics' catalog data (`CatalogLyrics`, vtable 0xe8 and 0xf0 on the lyrics object, including `languageCode`), then updates the state (FUN_10029eff0 and FUN_100284034). With the state flag set it calls FUN_10029bf00 to accumulate visible time. If `visibleDuration > 0`, it resets `visibleDuration` to 0 and reports an `MPCReportingLyricsViewEvent` (MusicKitInternal `CatalogLyrics` init, `setModelPlayEvent`, `setDuration:` with the visible duration, FUN_101029760 / FUN_101029720 / FUN_10102c940). It also pushes the translation and transliteration flags to the synced view controller (vtable 0x298 and 0x2b0) and to the event (FUN_101027be0 and FUN_101027c00), comparing with the `Translation` / `Transliteration` values through value-witness equality.
- Fields: r state (payload + tag), lyrics, syncedLyricsViewController, modelPlayEvent, visibleDuration, lyricsVisibilityStart (via FUN_10029bf00); w visibleDuration = 0.
- Calls out: `MPCReportingLyricsViewEvent init`, `Locale.Language.languageCode`, `Locale.LanguageCode.identifier`, `NSString` bridge, `os_log` (LyricsX logger, type default) (inferred from the logger accessor).
- Values: visibleDuration reset to 0.
- Unsure: the body of FUN_10029c16c after the language-code step (the rest of the function is in the next chunk).

## 0x10029bde8 MusicNowPlayingLyricsViewController tap-to-radar visibility (FUN_10029bde8, level 2)

## 0x10029bde8 MusicNowPlayingLyricsViewController tap-to-radar visibility (FUN_10029bde8, level 2)
- Does: updates the `tapToRadarButton` hidden state. It is hidden unless the defaults flag (FUN_1002997f0) is on, `nowPlaying` exists, and the playing item (tracklist.playingItem) exists with store lyrics. Then the button is hidden when the item does not support lyrics.
- Fields: r tapToRadarButton, nowPlaying.
- Calls out: `standardUserDefaults`, `tracklist`, `playingItem`, `MPCPlayerResponseItem hasStoreLyrics` / `supportsLyrics`, `setHidden:`.
- Values: none.

## 0x10028a398 MusicNowPlayingLyricsViewController lyrics gradient-mask layout (FUN_10028a398, level 2)
- Does: sizes and positions the lyrics fade mask. It takes the idiom-based size (21.0 or 11.5, times containerSize.height / 100), and when the state flag is set (and not state 2) and the synced view controller reports true (vtable 0x1d0), it uses height * 7.5 and then height / 100. Otherwise it sizes from the static text view (FUN_10102eda0). It then builds the `gradientMaskLayer` locations as a 4-element NSNumber array (`dVar7 / in_d3`, `1 - dVar8 / in_d3`, `1.0`, ...) and sets the mask frame from the view bounds.
- Fields: r containerSize, state, syncedLyricsViewController, gradientMaskLayer, view bounds; w gradientMaskLayer.locations, frame.
- Calls out: `setLocations:`, `setFrame:`, `bounds`, FUN_10102c080 (layout helper, unsure), `CGFloat` bridging.
- Values: 21.0, 11.5, 100.0, 7.5 (height multiplier, inferred from 0x401e000000000000 path), 4 locations, 1.0 (0x3ff0000000000000), 0x4059000000000000 = 100.0.
- Unsure: the exact location values (depend on in_d3, not visible in this file).

## 0x100296c14 MPCPlayerResponseItem.hasStoreLyrics getter (_$sSo21MPCPlayerResponseItemC5MusicE14hasStoreLyricsSbvg, level 2)
- Does: returns whether the item has store lyrics. It takes the item's metadata object, its innermost model object, casts it to `MPModelSong`, and returns the song's flag (FUN_1010213c0 then FUN_10101cf20). Returns false when any step is nil.
- Calls out: `metadataObject`, `innermostModelObject`, `_swift_dynamicCastObjCClass` (MPModelSong), FUN_1010213c0, FUN_10101cf20.

## 0x100c52a70 / 0x100c51000 SequentialVocalCommandsFilter metadata and init (MusicCore, level 2)
- Does: `SequentialVocalCommandsFilter` metadata accessor (0x100c52a70, returns the class object) and its `init(playbackController:)` (0x100c51000). The init allocates the object, initialises the default actor, zeroes state words at +0x78, +0x7c, +0x80, +0x84, sets byte flags at +0x7e and +0x86 to 1, and stores the playback controller at +0x70.
- Fields: w playbackController (+0x70) and internal state.

## 0x100e13fdc MusicKit.Library.SupportedStatus.isSupported getter (level 2)
- Does: returns true when the enum value equals the `supported` case (compares a witness-table tag to a stored case value).

## 0x10045f8c4 metadata accessor (FUN_10045f8c4, level 2)
- Does: returns a fixed class object (trivial).

## 0x100334844, 0x1003340c0, 0x10033459c value-witness helpers (FUN_100334844, FUN_1003340c0, FUN_10033459c)
- Does: generic destroy, copy and store helpers for value types (trivial).

## 0x100ea6c8c LyricsX Logger accessor (_$s2os6LoggerV7LyricsXE6lyricsACvau, level 2)
- Does: `swift_once` accessor for `Logger.lyrics`. Trivial.

## 0x1003301e8 StaticLyricsViewController lyrics-visibility accumulator (FUN_1003301e8, level 2)
- Does: the same logic as FUN_10029bf00 for `StaticLyricsViewController` (Music module). It adds `Date.timeIntervalSinceNow` to `visibleDuration` and clears `lyricsVisibilityStart`.
- Fields: r/w _TtC5Music26StaticLyricsViewController::lyricsVisibilityStart, visibleDuration.

## 0x100ebb234 LyricsX.Translation metadata accessor (_$s7LyricsX0A0C11TranslationVMa, level 2)
- Does: returns the metadata for `LyricsX.Translation` (trivial).

## 0x10003913c DispatchQueue metadata lazy init (FUN_10003913c, level 2)
- Does: caches the ObjC class metadata for `OS_dispatch_queue` (trivial).

## 0x10043f1b0 MusicLyricsBackgroundView metal view and backdrop setup (FUN_10043f1b0, level 2)
- Does: lazily creates the background Metal view (`metalView`, an MTKView) when `metalView` is nil. It gets the shared `MetalContext`, creates the MTKView with the context device, sets autoresizing 0x12 (FlexibleWidth | FlexibleHeight), turns off the layer setting (FUN_1010260c0), sets paused from `isPaused`, and on devices that support BGRA and have an extended colour display, sets the colour pixel format. It then creates a `Backdrop.CompositeRenderer` (with `context` and a view configuration), sets its observer, placeholder colour and framebuffer pixel format, stores `defaultDuration` from `crossfadeDuration` (Float) and `renderer`, and adds the view.
- Fields: r/w metalView, renderer, defaultDuration (Float), isPaused (r).
- Calls out: `MetalContext.shared`, `MetalContext.device`, `supportsBGRA`, `DeviceCapabilities.hasExtendedColorDisplay` (accessor), `MTKView init`, `setDelegate:`, `addSubview:`, `CompositeRenderer.setPlaceholderColor(_:animated:)`, `framebufferPixelFormat`, `crossfadeDuration`, FUN_101026ec0 (setColorPixelFormat, inferred).
- Values: pixel format 0x228 = 552 (MTLPixelFormatBGRA10_XR, inferred) when the extended-colour check passes. Placeholder colour is a `UIColor` (black or white, unsure). setPlaceholderColor animated: false.
- Unsure: which pixel format is the fallback (not in this function).

## 0x10043fa9c witness table helper (FUN_10043fa9c)
- Does: lazily caches a protocol witness table (trivial).

## 0x10043e298 MusicLyricsBackgroundView gradient view (FUN_10043e298, level 2)
- Does: lazily creates `gradientView`, a `MusicCoreUI.Gradient.View` built from `Gradient(kind: 2?, colors: [c0, c1], locations: [0.5, 0.5, 0.5, 1.0], interpolations: nil, startPoint/endPoint)`. Colours are made with `UIColor` init (FUN_10101f160 with arguments (0, 0) and (0, 1.0)), so the colours go from a clear colour to an opaque one (inferred from alpha 0 and 1.0; the base colour is probably black).
- Fields: r/w ___lazy_storage___gradientView.
- Values: locations 0.5 (0x3fe0000000000000) x3 and 1.0 (0x3ff0000000000000). Count 5 in the array header (inferred).

## 0x10043f8a8 metadata helper (FUN_10043f8a8)
- Does: returns a fixed class object (trivial).

## 0x100cbe1fc AccessibilityIdentifier.translationButton accessor (level 2)
- Does: `swift_once` accessor for the translation button's accessibility identifier. Trivial.

## 0x10073b7d0 accessibility-contrast colour pair (FUN_10073b7d0, level 2)
- Does: returns two colours from the view's `accessibilityContrast`. When contrast is high (value 1), the first colour is white and the second is `MusicCoreUI.Tint.normal` at alpha 0.2 (0x3fc999999999999a). Otherwise the first colour is black, and the second is white at alpha 0.5 (0x3fe0000000000000) with a further white at alpha 0.18 (0x3fc70a3d70a3d70a) used as the third value (inferred for the two-colour return).
- Calls out: `accessibilityContrast`, `UIColor.whiteColor`, `UIColor.blackColor`, `colorWithAlphaComponent:`, `MusicCoreUI.Tint.normal`.

## 0x10073a8b8 blurred backdrop view (FUN_10073a8b8, level 2)
- Does: creates a `UIVisualEffectView` with a `UIBlurEffect` built by FUN_10101b820 with argument 0x4024000000000000 (= 10.0, the blur parameter, inferred), sets the layer's corner curve to continuous, sets a layer flag (FUN_101029280(layer, 1), likely masksToBounds, inferred), and disables user interaction on the view and its contentView.
- Calls out: `UIBlurEffect`, `UIVisualEffectView init(effect:)`, `setCornerCurve:` (kCACornerCurveContinuous), `setUserInteractionEnabled:`, `contentView`, `MusicUtilities forAutolayout`.
- Values: 10.0 (0x4024000000000000), blur effect parameter.

## 0x10092c448 StaticLyricsContentViewController.textView getter (FUN_10092c448, level 2)
- Does: lazily creates the `UITextView` (`___lazy_storage___textView`). Trivial.

## 0x100ec94e0 LyricsX.Specs.static accessor (_$s7LyricsX0A5SpecsV6staticACvau, level 2)
- Does: `swift_once` accessor for `Specs.static`. Trivial.

## 0x1002a0880 Specs value-witness copy (FUN_1002a0880, level 2)
- Does: copies a `LyricsX.Specs` value with `initWithCopy` (trivial).

## 0x10092c4b4 StaticLyricsContentViewController.reportConcernButton getter (FUN_10092c4b4, level 2)
- Does: lazily creates the report-concern button (`___lazy_storage___reportConcernButton`) through FUN_10092c518. Trivial.

## 0x100e6ca58 value-witness copy (FUN_100e6ca58, level 2)
- Does: copies a value through `initWithCopy` (trivial).

## 0x100ef6320 LineProgressGradientLayer padding update (FUN_100ef6320, level 2)
- Does: updates the horizontal padding sublayer of `LineProgressGradientLayer`. It compares the stored `outerPadding` (two doubles) and a flag byte (+0x10) with the new values and returns early if nothing changed. Otherwise it sets the flag, and either removes the padding layer (when the flag is 1) or creates a `CALayer` with `backgroundColor = color`, adds it as a sublayer, and calls `setNeedsLayout` on the layer.
- Fields: r outerPadding, color, horizontalPaddingLayer; w horizontalPaddingLayer.
- Calls out: FUN_101029280 (layer setter, inferred masksToBounds or hidden), `addSublayer:`, `removeFromSuperlayer`, `setBackgroundColor:`, `setNeedsLayout`.

## 0x100e83c24 singleton metadata helper (FUN_100e83c24, level 2)
- Does: caches the singleton class metadata (trivial).

## 0x100eb9380 line-break adjustment dictionary copy (FUN_100eb9380, level 2)
- Does: builds a new `Dictionary` (storage allocation with capacity equal to the element count) from an array of 0x40-byte entries, hashing each key with FUN_100ec3a2c. Used to produce the `lineBreakAdjustmentCountMap` of a text layer.
- Calls out: `_DictionaryStorage.allocate(capacity:)`, `swift_bridgeObjectRetain`.

## 0x100e89a5c witness helper (FUN_100e89a5c, level 2)
- Does: a value-witness store helper (trivial).

## 0x100e761fc SyncedLyricsLineLayer.TextLayer layout (FUN_100e761fc, level 2)
- Does: lays out the text of a lyric line (`SBS_TextContentLayer.TextLayer`, named in the decompile as `...TextLayer`). It first rebuilds the word-level data when the text changed. It removes the newline character (0x0a) from the text (replacingOccurrences of "\n" with ""), and if the text is unchanged and the transliteration is unchanged it returns early. Otherwise it rebuilds `textLayoutDiffMetadata` and the `lineBreakAdjustmentCountMap` (empty dictionary through FUN_100eb9380) and walks the words, measuring each one (FUN_1005be0b0) and storing its frame and progress range (fields at +0x50 to +0x68 of each word record). It then calls the layout helper (FUN_100e75220) and the line-layout helpers (FUN_100e775cc per word), and when `alignment == 2` (right) it adjusts each word's progress offset by the width difference. Finally it stores the layout result in `textContainer` and calls `setNeedsLayout` on the layer.
- Fields: r text, transliteratedText, transliteratedWords, alignment, direction, renderedDirection, textContainer, textLayoutDiffMetadata, lineBreakAdjustmentCountMap, adjustedText; w textContainer, textLayoutDiffMetadata, lineBreakAdjustmentCountMap.
- Calls out: `replacingOccurrences(of:with:options:range:)`, `String` comparison, `CGRectEqualToRect`, `CGRectGetMaxX`, `CGRectGetHeight`, `CGRectGetMaxY`, `Int.seconds` (MusicUtilities, value hidden because argument is 0), `setNeedsLayout`, `setFont`-like helper FUN_10102fb00 (inferred), FUN_1010210a0 (inferred per-segment lookup), FUN_100d389f8 (release helper).
- Values: newline character 10 removed; empty-string replacement; progress threshold for a word when `dVar12 - dVar11 < 0.5` only in the caller (see FUN_100ecff70). Right alignment (2) adjusts word offsets by `max(width, measured)`.
- Unsure: most of the per-word math and FUN_100e775cc / FUN_100e75220 internals (they are in other batches).

## Summary

- Layout: `SyncedLyricsViewController` owns `containerView` and a custom `ScrollView` (scrollView) inside its view, both auto-resizing (mask 0x12). Each lyric line is a `SyncedLyricsLineView` with a `SyncedLyricsLineLayer` (fields `line`, `contentLayer`, `alignment`). The text is drawn by `SBS_TextContentLayer.TextLayer` (`textLayer` and `backgroundTextLayer`) with per-word layout data (FUN_100e761fc). The layout specs (`LyricsX.Specs`: static, alternative, iPad, default) are chosen in FUN_100289448 from the trait collection and the playing item's time-synced flag. The size base is 21.0 (11.5 on the second idiom branch) times `containerSize.height / 100`.
- Highlight and progress: a `UIUpdateLink` display link at 30.0 fps (0x403e000000000000) calls `SyncedLyricsVisualExperienceManager.update` each frame (FUN_100ecff70). For each line it computes the progress as the manager's time (field +0x58 closure) minus `spatialOffset` (only when the spatial flag +0x50 is set), and writes it to `textLayer.progress` and `backgroundTextLayer.progress` when they differ. The per-word glow and line scale/blur are not visible in this file; the file only sets the progress numbers that the layers read.
- Scroll and snap: on drag start (FUN_100ef3900) the manager flag +0x3c8 is set (idiom branch) and a 0.2 s animation runs. On drag end (FUN_100ef3c20) a 3.0 s one-shot NSTimer is armed to re-enable auto-advance (`allowAnimateToNextLineAfterScrollTimer`). On will-end-dragging (FUN_100ef3d58) the target offset snaps to the line whose midpoint is closest to the centre (skipping songwriter lines), and a `SyncedLyricsTimestampLabel` (a pill with a "play.fill" glyph) is moved there and faded in over 0.2 s (repositionTimestamp FUN_100eeca10).
- Open and close: `viewDidAppear` (0x100ee8574) creates the display link and resumes the manager; `viewDidDisappear` (0x100ee8dac) marks `isBackgrounded` when the view has no window. Lyrics load on song change in the now-playing controller (FUN_10028a69c, MusicKit ShowLyricsAction, with an activity indicator). Visible time accumulates in `lyricsVisibilityStart` / `visibleDuration` (FUN_10029bf00) and is reported as a PAF event with the "now_playing" surface (FUN_10029c16c). Full-screen tap handling uses `bottomTapAreaHeight` (FUN_100ef3798, FUN_100ee80c0).
- Timings found in this file: 0.1 s (focus re-enable, FUN_100eed428), 0.2 s (drag-start and timestamp fade), 0.25 s (FUN_10029..., menu handler), 3.0 s (scroll-idle timer), 30.0 fps (display link).

### Most important functions
1. 0x100ee6c98 `SyncedLyricsViewController.viewDidLoad`: view and scroll setup, gestures, traits, notifications.
2. 0x100ecff70 `SyncedLyricsVisualExperienceManager` per-frame update: progress for each line, drives the manager.
3. 0x100ef3d58 `scrollViewWillEndDragging`: snap target, timestamp label placement and fade.
4. 0x100ef3900 `scrollViewWillBeginDragging`: drag-start state and 0.2 s animation.
5. 0x100ef3c20 `scrollViewDidEndDragging`: 3.0 s idle timer.
6. 0x100eeca10 `repositionTimestamp`: timestamp label geometry from the current line's alignment.
7. 0x100ee8574 `viewDidAppear`: display link creation at 30 fps.
8. 0x100eedb14 `init(nibName:bundle:)` and 0x100eedec8 `init(coder:)`: field defaults and the 0x370-byte specs struct.
9. 0x100289448 specs selection (static / alternative / iPad / default by idiom and container size).
10. 0x100e761fc `SyncedLyricsLineLayer.TextLayer` layout (per-word measuring, alignment, newline stripping).
11. 0x10028a69c lyric load for the song change (MusicKit ShowLyricsAction, activity indicator).
12. 0x10029c16c PAF "now_playing" reporting of visible lyric time.

Top three addresses for the report: 0x100ee6c98, 0x100ecff70, 0x100ef3d58.

Function count (sections in this file): see the count in the final report.


