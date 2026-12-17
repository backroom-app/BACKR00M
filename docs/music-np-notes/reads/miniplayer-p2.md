# miniplayer-p2 (Music.app iOS 27.0.1, Ghidra decompile)

Source: /home/user/ghidra-out/batches/small/miniplayer-p2.c (1311 lines, read in full, 3 functions).
Naming: Apple field names are taken from `_TtC5Music26BottomPlayerViewController::<field>` symbols. Ghidra's `FUN_` names are unnamed. Class names for the bodies come from the "called by" header and are inferred.

## 0x100033904 BottomPlayerViewController::viewDidLoad (body; inferred from "called by" header)

- Does: Calls `super viewDidLoad` first, then builds and wires the bottom player UI: a MediaRemote-gated route button and media controls, a drag-drop controller, a two-finger long-press gesture, a route label, the shuffle/repeat/reverse/play-pause/skip transport buttons, trait-change registrations, several Combine subscriptions, two notification observers, and the accessibility identifier. Each field load is followed by a nil check that traps through SoftwareBreakpoint, so the code assumes these fields are non-nil at that point.
- Fields r/w:
  - `mediaControls`: w (MPMediaControls init), only if the MediaRemote feature is on.
  - `routeButton`: w (object of a Swift-side class, allocated with `init`). The class is not named in this file.
  - `routeLabel`: w (MPRouteLabel init).
  - `playbackCancellationGesture`: w (UILongPressGestureRecognizer init).
  - `dragDropController`: w (a new object of about 0xa8 bytes; see Unsure).
  - `shuffleButton`, `repeatButton`, `transportControlsController`, `motionArtworkManager`: r.
  - `reverseButton`, `playPauseButton`, `skipButton`: w (each a `buttonWithType:0` result).
  - `transportControlsController`: r, then at +0x58/+0x60 its callback slot is replaced (FUN_10005dbf0 plus a weak-self box). The old closure is released through FUN_10002d600.
  - `playerSubscriptions`: store target for several AnyCancellable values (Combine `store(in:)`).
  - `cancellables`: store target for the GroupActivitiesManager sinks.
  - `videoArtworksObserver`: w (sink result).
  - `motionRestrictionsObserver`: w (sink result).
  - `invertColorsStatusDidChangeObserver`: w (NotificationObserver).
  - `prefersActionSliderAlternativeDidChangeObserver`: w (NotificationObserver).
  - `lastSpecifiedTabAccessoryEnvironment`: w (Int), plus a Bool at +8 set to 0. Written only when the tab-accessory environment value is greater than 1.
  - `___lazy_storage___nowPlayingItemStackView`: r (through FUN_10003d63c).
  - `MotionArtworkManager.allowNowPlayingTallMotionArtwork`: w (Bool).
  - `MotionArtworkManager._currentNowPlayingMotionData`: r (projectedValue publisher).
  - `NowPlayingShuffleButton` class-level storage: w to `defaultColor`, `selectedColor`, `selectedBackgroundColor`, `dimmedBackgroundColor`. These are written through absolute symbols with no receiver shown.
  - `NowPlayingRepeatButton`: w to `defaultColor` (instance offset, written through the button), plus `selectedColor`, `selectedBackgroundColor`, `dimmedBackgroundColor` (absolute symbols).
  - `NowPlayingTransportButton`: w `wantsHihglightIndicator` (sic, Apple spelling) = false on reverse, play-pause and skip. Reads `highlightIndicatorView` and `highlightIndicatorWidthConstraint`. Writes `highlightIndicatorWidth` = 32.0.
  - `AccessibilityIdentifier.bottomPlayerView`: r (static accessor), then set on the view through `UIAccessibilityIdentification.musicAccessibilityIdentifier`.
- Calls out:
  - Feature gate: `FeatureFlags.FeatureKey.isEnabled` getter applied to `MusicUtilities.Feature.MediaRemoteON`.
  - Objective-C: `_objc_msgSendSuper2("viewDidLoad")`; `MPMediaControls::init`; `MPRouteLabel::init`; `UILongPressGestureRecognizer::init` and `setNumberOfTouchesRequired:`; `UIImage::systemImageNamed:`; `UIColor::labelColor`, `secondaryLabelColor`, `tintColor`, `clearColor`, `setTextColor:`; `UIButton buttonWithType:`; `addSubview:`; `addGestureRecognizer:`; `setDelegate:`; `setHitRectInsets:`; `_setTouchInsets:`; `setContentCompressionResistancePriority:forAxis:`; `setShadowPathIsBounds:`; `setInsetsLayoutMarginsFromSafeArea:`; `setViewRespectsSystemMinimumLayoutMargins:`; `setPointerStyleProvider` (UIButton); `UIPointerStyle capsule(...)`; `setAllowsGroupBlending:`; `invalidateIntrinsicContentSize`; `setConstant:`; `setClipsToBounds:`; `setHidden:`; `setFont:`; `setTintColor:`; `setAccessoryImage:`; `setRouteLabelHidden:`; `traitCollection`; `preferredContentSizeCategory`; `accessibilityContrast`; `tabAccessoryEnvironment`.
  - Control-event wiring: `ControlEventHandling.on(_:handler:)` is used for every event listed under Values.
  - Gesture wiring: `UIGestureRecognizerHandling.addHandler`.
  - Trait changes: `registerForTraitChanges:handler:` on UIView and UIViewController.
  - Combine: `Published.Publisher`, `receive(on:options:)`, `sink(receiveValue:)`, `AnyCancellable.store(in:)`, `_swift_task_create` (a MainActor Task).
  - Notifications: `NotificationObserver(name:object:dispatchOnMainThread:usesLocalNotificationCenter:handler:)`.
  - Restrictions and artwork: `NowPlayingArtworkRestrictionsMonitor.shared` and its `$isMotionDisabled` publisher. `MotionArtworkManager` setter. `FUN_1002cb5cc(0)`.
  - Group activities: `GroupActivitiesManager.$participantsCount` and `$isLoading`.
  - Player: `Player.shared`-like singleton `DAT_1014d28b8`, its vtable slots `+0x1c8`, `+0x1f8`, `+0x228`, `+0x2f0`. `NowPlayingConfiguration.insert(_:_:)` is called with arguments 2 and 0xc.
  - Other FUN_ calls, by role (inferred from position): FUN_1000394d8 (feature-gate context), FUN_1002a5c04 (returns the control used for route-button handlers), FUN_10003d63c (lazy getter, nowPlayingItemStackView), FUN_10003949c (control for reverse/play-pause/skip handlers), FUN_10003a008 (shuffle control), FUN_10003a394 (repeat control), FUN_10003a02c / FUN_10003a3b8 (shuffle/repeat color update), FUN_10005ae8c, FUN_10005ed24 (drag-drop controller init), FUN_10005f36c, FUN_10005fa00, FUN_10005e94c (lazy once), FUN_10005e70c (tab-accessory trait handler), FUN_10005dbf0 (transport callback), FUN_10005de08, FUN_10005f788, FUN_100060330, FUN_100060338 (Combine sinks), FUN_1002cb5cc, FUN_100036860, FUN_1002a324c, FUN_10006052c, FUN_1002a3368, FUN_1000f5e60 (release), FUN_100009860 and FUN_10036e818 (lazy once), FUN_1005c46c8 (lazy once: tint color), FUN_1002a0ef8 (lazy once: route-label font), FUN_10007b65c (viewDidAppear path, see below).
  - Handler function addresses registered by this function (bodies not in this file):
    - Route button (uVar9 control): TouchDown FUN_1002a7ebc, TouchUpOutside FUN_1002a7ec4, TouchUpInside FUN_1002a7ecc.
    - Long press gesture: FUN_1002a1988.
    - Shuffle: TouchUpInside FUN_1002a1d8c.
    - Repeat: TouchUpInside FUN_1002a1f7c.
    - Reverse: TouchUpInside FUN_1002a7d4c, FUN_1002a7d54 (0x1000000), FUN_1002a7d80 (0x2000000).
    - Play-pause: TouchUpInside FUN_1002a7dac.
    - Skip: TouchUpInside FUN_1002a7db4, FUN_1002a7dbc (0x1000000), FUN_1002a7de8 (0x2000000).
    - Trait handlers: FUN_1002a7e14 (view), FUN_1002a6064 and FUN_1002a6088 (VC), thunk_FUN_1002a671c (contrast trait).
    - Combine sinks: FUN_1002a7e1c (participantsCount), FUN_1002a7eac (videoArtworks), FUN_1002a7eb4 (motion restrictions), FUN_10005de08, FUN_100060330, FUN_100060338, FUN_10005f788.
    - Notification handlers: FUN_1002a7e64 (invert colors), FUN_1002a7e6c (prefersActionSliderAlternative).
- Values:
  - MediaRemote feature gate: `MusicUtilities.Feature.MediaRemoteON`.
  - Route button: SF Symbol `"airplayaudio"` (the 12-byte string is decoded from its raw bytes). Route label is hidden: `setRouteLabelHidden:1`. Hit-rect insets are all four edges at -20.0 (0xc034000000000000).
  - Long press: `numberOfTouchesRequired` = 2. `minimumPressDuration` = 2.0 s (0x4000000000000000).
  - Tint color: global `DAT_1014d2db8` (lazy; value not recovered). Used for route button, reverse, play-pause and skip.
  - Route label: font `DAT_1014d2770` (lazy; value not recovered). Text color `UIColor.labelColor`.
  - Shuffle button: clipsToBounds = true. Default color `secondaryLabelColor`. Selected color `tintColor`. Selected background `clearColor`. Dimmed background `clearColor`. Layer `allowsGroupBlending` = false. Pointer style via `UIPointerStyle.capsule`.
  - Repeat button: same as shuffle: clipsToBounds = true, `secondaryLabelColor` default, `tintColor` selected, `clearColor` backgrounds, `allowsGroupBlending` = false.
  - Reverse, play-pause and skip buttons: `wantsHihglightIndicator` = false. Highlight indicator view hidden. clipsToBounds = true. Highlight width = 32.0 and its constraint constant = 32.0 (0x4040000000000000).
  - Reverse and play-pause: `setContentCompressionResistancePriority(752, axis 0)`. 752 decodes from float 0x443c0000. Axis 0 is the horizontal axis. Skip does not call this.
  - Reverse and play-pause: `setHitRectInsets` and `_setTouchInsets` use `UIEdgeInsetsZero`. Skip uses `setHitRectInsets` with zero insets only.
  - Control-event masks: 0x1 (TouchDown), 0x40 (TouchUpInside), 0x80 (TouchUpOutside), 0x1000000 (inferred PrimaryActionTriggered), 0x2000000 (inferred MenuActionTriggered).
  - Container view: `respectsSystemMinimumLayoutMargins` = false. `insetsLayoutMarginsFromSafeArea` = false. `layer.shadowPathIsBounds` = true.
  - Accessibility identifier: `AccessibilityIdentifier.bottomPlayerView`. Its string is not decoded here.
  - Tab-accessory environment: the stored value must be greater than 1. Enum cases are not recovered.
  - Accessibility content-size flag: from `preferredContentSizeCategory.isAccessibilityContentSize`, written to a Bool field at +0x10 of an object obtained through vtable slot +0x100.
  - `allowNowPlayingTallMotionArtwork` = (accessibilityContrast != 1) AND NOT `UIAccessibilityIsInvertColorsEnabled()`. The mapping of value 1 to Normal is inferred from UIAccessibilityContrast.
  - Gesture/task priority word 0x1c00 (OR'd with a UInt8 raw value when present) for `_swift_task_create`.
  - Strings: "Bottom Player" passed to a vtable call (slot +0xc8) on the nowPlayingItemStackView object.
  - Structs: a zero `UIEdgeInsets` followed by a Bool byte 1 is passed to vtable slot +0x60 on the shuffle and repeat button objects.
- Unsure:
  - The receiver of several ObjC stub calls is not shown (`setFont:`, `setTextColor:`, `setAccessoryImage:`, `addSubview:`, `setDelegate:`). Each is assumed to be the field named in the nearby line. The delegate is assumed to be self (inferred).
  - The control argument for several `on(_:handler:)` calls is the return value of FUN_1002a5c04, FUN_10003949c, FUN_10003a008 and FUN_10003a394. Their identities are inferred.
  - The class of `routeButton` is not identified.
  - The `dragDropController` object is about 0xa8 bytes. Its initializer symbol references `MCDSharePlayTogetherViewModel.participantsSubscription`. Per the CarPlay skip rule this file's MCD* symbols are not described.
  - The decompiler reuses the IVar13 register. From about line 1072 onward it is still treated as self, because it is passed to `_swift_unknownObjectWeakInit`. This is inferred.
  - The task body is not in this file (FUN_ closure via the MainActor task).
  - The viewDidLoad trait arrays (lines 940-1012) are only partly decoded.
  - Whether `NowPlayingConfiguration.insert(2, 0xc)` sets a tracklist range is unclear.

## 0x1000741d4 BottomPlayerViewController::viewDidAppear: (inferred from "called by" header)

- Does: Calls `super viewDidAppear:` with the animated flag. Then sets a Bool flag to 1 on two objects (the lazy nowPlayingItemStackView and the object reached through the lazy storage), each via a Swift vtable slot. Then calls FUN_10007b65c with `view.window` if the view exists.
- Fields r/w:
  - `___lazy_storage___nowPlayingItemStackView`: r (through FUN_10003d63c and direct read).
  - Bool at +0x18 on each of those objects: w (set to 1). Field name not recovered.
- Calls out: `_objc_msgSendSuper2("viewDidAppear:")`; FUN_10003d63c; vtable slots +0xe8 and +0x100; `objc_stub::view`; `objc_stub::window`; FUN_10007b65c(window).
- Values: Bool 1 written at +0x18 on both objects.
- Unsure: The second object is read from `unaff_x20` (self), which is not assigned in this function, so the receiver is inferred. FUN_10007b65c is not described. The name of the +0x18 flag is not recovered.

## 0x10002d600 (free function) FUN_10002d600

- Does: Release helper: if the argument is non-zero, calls `_swift_release_x1`. Called from viewDidLoad and many other functions.
- Fields r/w: none.
- Calls out: `_swift_release_x1`.
- Values: none.
- Unsure: none.

## Summary

- Classes covered: `BottomPlayerViewController` (viewDidLoad body, viewDidAppear:). Touched: `NowPlayingShuffleButton`, `NowPlayingRepeatButton`, `NowPlayingTransportButton`, `MotionArtworkManager`, `NowPlayingArtworkRestrictionsMonitor`, `GroupActivitiesManager`, `Player`, `FeatureFlags`, `MusicUtilities` (NotificationObserver, ControlEventHandling, UIGestureRecognizerHandling), `MPMediaControls`, `MPRouteLabel`. CarPlay-style MCD* symbols were skipped.
- Flows seen:
  - The MediaRemoteON feature gate creates the route button and media controls, then attaches three control-event handlers.
  - The transport row (shuffle, repeat, reverse, play-pause, skip) is built with the same pattern: colors, 32.0 highlight width, control-event handlers, and touch insets.
  - Combine plumbing subscribes to the player, GroupActivities, motion artwork and restrictions, and stores results in `playerSubscriptions` and `cancellables`.
  - Trait registrations and the notification observers handle accessibility and appearance changes.
  - viewDidAppear: sets a Bool flag on the stack view.
- Most important addresses:
  - 0x100033904: viewDidLoad body (the whole flow above).
  - 0x1000741d4: viewDidAppear:.
  - 0x10002d600: release helper.
  - 0x1002a7ecc: route-button TouchUpInside handler (inferred from the wiring; body not in this file).
  - 0x1002a1d8c: shuffle TouchUpInside handler (inferred; body not in this file).
  - 0x1002a7e64: invert-colors notification handler (inferred; body not in this file).
