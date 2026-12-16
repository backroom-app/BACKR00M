# miniplayer-p4 reads (Music.app iOS 27.0.1, Ghidra decompile)

Source: /home/user/ghidra-out/batches/small/miniplayer-p4.c (1621 lines, 29 functions).
Notes are what the decompile shows. Anything not directly shown is marked "inferred".
Ghidra artifacts (stale register names such as IVar7/IVar8 reused across calls, junk arguments after `_swift_release_*`) are called out where they make a receiver or argument uncertain.

## 0x100072284 FUN_100072284 (BottomPlayerViewController, inferred from field names)
- Does: Updates alpha of the bottom-player control buttons from the view's width and `contentMode`, and lazily creates the context-menu, lyrics and queue buttons (HitMyRectButton) when `contentMode > 1`. Called by FUN_1002a324c.
- Fields r: `BottomPlayerViewController::queueButton`, `lyricsButton`, `contextMenuButton`, `contentMode` (byte); `self.view`.
- Fields w: `BottomPlayerViewController::contextMenuButton`, `lyricsButton`, `queueButton` (stores newly built buttons).
- Calls out: `UIView.bounds`, `CGRectGetWidth`, `UIButton.Configuration.plain()`, `UIButton.Configuration` setters (`baseForegroundColor`, `image`, `preferredSymbolConfigurationForImage`), `UIColor.labelColor`, `UIImage.systemImageNamed:`, `UIImageSymbolConfiguration.configurationWithFont:scale:`, `UIFont.preferredFont(forTextStyle:weight:)` (MediaCoreUI), `UIButton(configuration:primaryAction:)`, `UIPointerStyle.capsule(in:)` (MusicCoreUI) as `pointerStyleProvider`, `UIMenu.lazy(title:image:options:cached:childrenProvider:)` (MusicCoreUI) with closure FUN_1002a7c98, `addSubview:`, `layer.setAllowsGroupBlending:`, `setContextMenuInteractionEnabled:`, `setShowsMenuAsPrimaryAction:`, `setShowsMenuFromSource:`, `setMenu:`, `ControlEventHandling.on(_:handler:)` (MusicUtilities) with closures FUN_1002a7ca0 (lyrics) and FUN_1002a7cc8 (queue), `HitMyRectButton` metadata and `init`.
- Values:
  - Width threshold `640.0`: queueButton and lyricsButton alpha = 1.0 if `bounds.width >= 640.0`, else 0.0.
  - contextMenuButton alpha = 0.0 if `contentMode < 2`, else 1.0.
  - Whole button-creation block runs only when `contentMode > 1` (i.e. `>= 2`).
  - Font: `preferredFont(forTextStyle: UIFontTextStyleBody, weight: UIFontWeightSemibold)`.
  - Symbol configuration scale raw value `3` (inferred: UIImageSymbolScale.medium).
  - Context-menu button: plain configuration, SF Symbol `"ellipsis"` (decoded from the string literal; the 8-byte literal reads "ellipsis"), menu-on-primary-action, pointer capsule.
  - Lyrics button: SF Symbol `"quote.bubble"` (decoded as "quote.bubble"), control event `0x40` (inferred: UIControlEvent.touchUpInside = 1<<6).
  - Queue button: SF Symbol `"list.bullet"` (decoded as "list.bullet"), control event `0x40`.
  - Foreground color for all three: `UIColor.labelColor`.
- Unsure:
  - `setAlpha_` receivers for queueButton and lyricsButton are stale registers (`IVar7` set from a chkstk return and from `_swift_beginAccess`). Inferred to be the respective buttons.
  - In the queue block, the button is allocated into IVar8 but the store and addSubview use IVar7. Inferred to be the same object (decompile inconsistency).
  - Which function builds the `ellipsis` vs. menu-only variant is not clear from this function alone; the context-menu button is only created if nil.

## 0x10005e764 FUN_10005e764 (BottomPlayerViewController, inferred)
- Does: Computes the bottom-player `contentMode` (stored byte) from the view's trait collection (horizontal size class), a helper FUN_10005ea00, and a UIFontMetrics scaled value. If the mode changes, calls FUN_1002a324c to re-apply layout.
- Fields r: `BottomPlayerViewController::contentMode`; `self.view`.
- Fields w: `BottomPlayerViewController::contentMode`.
- Calls out: `view.bounds`, `view.traitCollection.preferredContentSizeCategory` (result unused), `traitCollection.horizontalSizeClass`, FUN_10005ea00 (unknown, returns a Int-like value compared to 1, 2, 3), `UIFontMetrics(forTextStyle: UIFontTextStyleBody)`, `UIFontMetrics.scaledValue(forValue:)`, FUN_1002a324c (on change).
- Values:
  - contentMode cases seen: 0, 1, 2, 3 (stored byte). Default case is 1.
  - If helper value == 3: mode = 1 if horizontalSizeClass >= 2 (regular), else 0.
  - If helper value == 2 and horizontalSizeClass == 2: mode is 2 or 3 based on `s = UIFontMetrics(Body).scaledValue(64.0)`:
    - mode 3 if (`s >= 64.0` and `s <= d3`) or (`s < 64.0` and `d3 >= 64.0`), where `d3` is a double input in register d3 (unknown).
    - otherwise mode 2.
  - Otherwise mode 1.
  - `0x4050000000000000` = 64.0 (passed to scaledValue).
- Unsure:
  - Meaning of FUN_10005ea00 and of the `d3` input (not recoverable from this function alone).
  - Whether horizontalSizeClass value 0 and 1 are both treated as "not regular" (code tests `IVar3 != 0 && IVar3 != 1 && IVar3 == 2`, which reduces to `== 2`).

## 0x10007c4cc FUN_10007c4cc
- Does: Thunk; forwards to FUN_100030f60 with a fixed string/key argument and the UIView metadata.
- Calls: FUN_100030f60.

## 0x1000394d8 FUN_1000394d8
- Does: Lazily caches a witness table (`_swift_getWitnessTable`) for the MusicUtilities `Feature.MediaRemote` flags key type into `DAT_10142da78`.
- Calls: `_swift_getWitnessTable`.

## 0x100d9c90c _$s11MusicCoreUI15HitMyRectButtonCMa (HitMyRectButton metadata accessor)
- Does: Returns the class metadata for `MusicCoreUI.HitMyRectButton` (0x10140b760).

## 0x1009a2a90 FUN_1009a2a90
- Does: Thin wrapper; calls FUN_1009a2d70 with the HitMyRectButton metadata accessor and the string literal `"HitMyRectButton"` (decoded from two 8-byte words).
- Calls: FUN_1009a2d70 (unknown).
- Unsure: Purpose of the string argument (inferred: a name or identifier for the button class).

## 0x100039864 _$sSi14MusicUtilitiesE7secondsSdvg (Int.seconds getter)
- Does: Converts an `Int` to `Double` (the value as seconds). No other work.

## 0x1002a3a64 FUN_1002a3a64 (Swift Array in-place reverse, inferred)
- Does: Reverses a Swift array of objects in place by swapping the first and last elements repeatedly. Copy-on-write is handled through `_swift_isUniquelyReferenced_nonNull_bridgeObject` and `thunk_FUN_10085ba78`.
- Calls: FUN_10007c4cc (element access wrapper), `_CocoaArrayWrapper.endIndex` getter, `_swift_isUniquelyReferenced_nonNull_bridgeObject`, `thunk_FUN_10085ba78` (unique-copy).
- Values: none.
- Unsure: Element type (inferred: UIView, from FUN_10007c4cc).

## 0x10002d2cc _$s12FeatureFlags0aB3KeyP14MusicUtilitiesE9isEnabledSbvg (FeatureFlags key `isEnabled` getter)
- Does: Boxes `self` as an existential, calls `FeatureFlags.isEnabled(_:)` (`__s12FeatureFlags02isA7EnabledySbAA0aB3Key_pF`), returns the Bool.
- Calls: FUN_10002aba4 (existential box), witness-table call through the metadata at `+0x10`, `FeatureFlags.isEnabled(_:)`, FUN_100008748 (existential destroy).
- Values: none.

## 0x100027454 FUN_100027454 (lazy witness table getter, generic)
- Does: If the cached slot is 0, fetches metadata via FUN_100005bbc and caches `_swift_getWitnessTable(param_4, metadata)`.
- Calls: FUN_100005bbc, `_swift_getWitnessTable`.

## 0x100c8f444 _$s9MusicCore22GroupActivitiesManagerC10$isLoading...Vgvg (`$isLoading` publisher getter)
- Does: Returns a Combine Published publisher for `GroupActivitiesManager._isLoading` (Bool).
- Calls: FUN_10002cbd0.

## 0x100c8e594 _$s9MusicCore22GroupActivitiesManagerC18$participantsCount...Vgvg (`$participantsCount` publisher getter)
- Does: Returns a Combine Published publisher for `GroupActivitiesManager._participantsCount` (Int).
- Calls: FUN_10002cbd0.

## 0x1002a324c FUN_1002a324c (content-mode layout apply, inferred)
- Does: Re-applies the bottom-player layout for the current `contentMode`: refreshes button state, sets the view's maximum content size category, sets directional layout margins, and requests layout. Called from FUN_10005e764 on mode change, and from FUN_100033904 (not in this file).
- Fields r: `BottomPlayerViewController::contentMode`; `self.view`.
- Calls out: FUN_10003c808, FUN_10005866c, FUN_100072284 (button alpha/creation), FUN_100033484, `view.setMaximumContentSizeCategory:`, `view.setDirectionalLayoutMargins:`, `view.setNeedsLayout`, `view` getter (with nil breakpoint).
- Values:
  - Max content size category: `UIContentSizeCategoryAccessibilityMedium` if `contentMode > 2` (i.e. 3); otherwise `UIContentSizeCategoryExtraExtraExtraLarge`.
  - Directional layout margins (top, leading, bottom, trailing):
    - `contentMode <= 2`: (3.0, 14.0, 3.0, 14.0) (decoded from 0x4008000000000000 and 0x402c000000000000).
    - `contentMode > 2`: (8.0, 16.0, 8.0, 16.0) (decoded from 0x4020000000000000 and 0x4030000000000000).
- Unsure: Whether FUN_10003c808, FUN_10005866c and FUN_100033484 are layout helpers (not visible here).

## 0x100cbc088 _$s9MusicCore23AccessibilityIdentifierV16bottomPlayerViewACvau (static `bottomPlayerView` addressor)
- Does: Lazily initializes (`swift_once`) and returns the address of the static `AccessibilityIdentifier.bottomPlayerView` (MusicCore).
- Calls: `_swift_once`, FUN_100cbbfb0.

## 0x1002a5c04 FUN_1002a5c04
- Does: Returns a fixed ObjC class object (0x1013f73f8). Owner class not named in the decompile.

## 0x10005f36c FUN_10005f36c (drag interaction install/remove, inferred)
- Does: When the enable flag at `self+0x68` is 1 and `self+0x28` is non-nil, creates or reuses a `DragDropController.DragDelegate` (cached at `self+0x88`), assigns its closures (`dragItemsProvider`, `onDragSessionWillBegin`, `onDragSessionDidEnd`), and creates a `UIDragInteraction(initWithDelegate:)`, then installs it through FUN_10005f894. Otherwise clears the cached delegate at `self+0x88` and calls FUN_10005f894 with it (removal path).
- Fields r: owner `+0x68` (Bool-like enable flag), `+0x28` (provider object), `+0x30` (context), `+0x88` (cached DragDelegate).
- Fields w: owner `+0x88` (DragDelegate), DragDelegate `dragItemsProvider`, `onDragSessionWillBegin`, `onDragSessionDidEnd`.
- Calls: `DragDropController.DragDelegate` allocation and `init`, FUN_10005f5c0, FUN_100033874, FUN_10002d600 (closure release), FUN_100321f0c (dragItemsProvider closure), FUN_100321f14 (onDragSessionWillBegin, weak context), FUN_100321f44 (onDragSessionDidEnd, weak context), `_swift_weakInit`, `UIDragInteraction(initWithDelegate:)`, FUN_10005f894.
- Values: none.
- Unsure:
  - Owner class is not named (fields at unaff_x20 offsets; inferred DragDropController).
  - The argument passed to `UIDragInteraction.initWithDelegate:` is a stale register (`uVar6` from `_swift_release_x21`). Inferred to be the DragDelegate.
  - `self+0x88` holds the DragDelegate (per the store at line 831), not the interaction.

## 0x10005ed24 FUN_10005ed24
- Does: Returns a fixed ObjC class object (0x10142f870). Owner not named.

## 0x100036860 FUN_100036860 (compositing filter per appearance, inferred)
- Does: Sets `CALayer.compositingFilter` on the image views of the bottom-player controls (shuffle, repeat, queue, lyrics, context menu) based on the trait collection's user interface style.
- Fields r: `BottomPlayerViewController::shuffleButton`, `repeatButton`, `queueButton`, `lyricsButton`, `contextMenuButton`; `self.traitCollection`.
- Calls: `traitCollection.userInterfaceStyle`, `UIButton.imageView`, `layer`, `setCompositingFilter:`, `_swift_beginAccess` (lyricsButton), `NSString` bridging of `kCAFilterPlusL` / `kCAFilterPlusD`.
- Values:
  - `UIUserInterfaceStyle` value `2` selects filter `kCAFilterPlusL`; any other value selects `kCAFilterPlusD`. (Inferred: 2 = dark. So dark gets "plus lighter" and non-dark gets "plus darker".)
  - shuffle and repeat image views are always updated (nil-checked); queue, lyrics and context-menu image views only if the button exists.
- Unsure: Mapping of style value 2 to dark (inferred from the UIUserInterfaceStyle enum).

## 0x100e3e4a8 _$s14MusicUtilities20ControlEventHandlingPAASo9UIControlCRbzrlE2on_7handler... (`ControlEventHandling.on(_:handler:)`)
- Does: Wraps a closure in a `UIAction` with an empty title and adds it to the control with `addAction:forControlEvents:`.
- Calls: FUN_100005e48, `UIAction(title:subtitle:image:...)` init, `_swift_allocObject` (context objects), `_swift_unknownObjectWeakInit`, `_swift_retain_x22`, FUN_100e3e824 (action closure body), `UIControl.addAction:forControlEvents:`.
- Values: title is the empty string; event mask is the `param_1` argument (callers pass `0x40`).
- Unsure: none.

## 0x1002cb5cc FUN_1002cb5cc (MotionArtworkManager now-playing motion publisher, inferred)
- Does: Builds an array of `EditorialVideoArtworkFlavor` values and returns a Combine publisher over it, for the now-playing motion artwork. If `allowNowPlayingTallMotionArtwork` is not 1, publishes a single-element array holding `motionDetailSquare`. Otherwise, if `window` (weak) is present, reads the square and tall details, compares them, and publishes a 2-element array in one of two orders. If `window` is nil, publishes `[motionDetailSquare, motionDetailTall]`.
- Fields r: `MotionArtworkManager::allowNowPlayingTallMotionArtwork` (Bool), `MotionArtworkManager::window` (weak).
- Fields w: none directly (publishes through Combine keypath pair).
- Calls: `EditorialVideoArtworkFlavor` metadata (`_$s16MusicKitInternal27EditorialVideoArtworkFlavorVMa`), `motionDetailSquare` / `motionDetailTall` getters, `_swift_unknownObjectWeakLoadStrong`, `UIWindow.frame` (`objc_stub::frame`), FUN_10005de10, FUN_10005e1f8, FUN_1000f5e60 (destroy), FUN_1002d3184 (copy), FUN_10025a19c (layout helper), `==` (`__sSQ2eeoiySbx_xtFZTj`), `_swift_getKeyPath` x2, Combine `Published` projection (`__s7Combine9Published...`).
- Values:
  - Array headers written: count 1 with capacity 2 (single-flavor path), count 2 with capacity 4 (two-flavor paths). Not UI constants.
  - Element order in the two-flavor paths: `[tall, square]` in one path and `[square, tall]` in the other.
- Unsure:
  - Decision logic (nil checks, equality result `uVar8 & 1`) is hard to follow due to stale registers; the exact condition that picks each order is not certain.
  - Meaning of FUN_10025a19c and the `lVar3 + 0x30` offset.

## 0x1002a3368 FUN_1002a3368 (now-playing artwork swap, inferred)
- Does: Installs a new artwork view (`param_1`, a `NowPlayingContentView`) into the owner's view hierarchy and updates its layout state. It consumes the `deferArtworkUpdates` and `mode` flags, and on iPad with a certain feature flag enabled, removes the square motion container and un-hides the artwork view.
- Fields r: `NowPlayingContentView::deferArtworkUpdates` (Bool), `NowPlayingContentView::mode` (UInt16), `NowPlayingContentView::squareMotionContainerView`, `NowPlayingContentView::artworkView`; owner `artworkView`; `self.view`; `traitCollection`.
- Fields w: `NowPlayingContentView::deferArtworkUpdates` (set to 0), `NowPlayingContentView::mode` (set to 0).
- Calls: `objc_stub::artworkView`, FUN_10003926c and vtable slots `+0x108` / `+0x110` (generic artwork setter/configure), FUN_10006052c, FUN_1002a6f04, `objc_stub::FUN_101026580`, `view.addSubview:`, FUN_10004716c, `traitCollection.userInterfaceIdiom`, FUN_1000288a0 and `FeatureFlags` check for `MusicUtilities.Feature` case, `squareMotionContainerView.removeFromSuperview`, `artworkView.setHidden:`, `setNeedsLayout`, FUN_100054204.
- Values:
  - `mode` flags mask `0xc101` (early exit if none set).
  - `mode >> 14` (top 2 bits) == 0, or == 2 with `mode == 0x8000`, gates the hide/remove branch.
  - `userInterfaceIdiom == 1` (inferred: UIUserInterfaceIdiom.pad) additionally requires the feature flag to be enabled.
  - `setHidden:` is called with `false`.
- Unsure: Meaning of the `mode` bit fields; what FUN_10004716c and FUN_100054204 do; the owner class (inferred: a now-playing controller that owns `artworkView`).

## 0x1000088f4 _$s14MusicUtilities20NotificationObserverCMa (NotificationObserver metadata accessor)
- Does: Returns the class metadata for `MusicUtilities.NotificationObserver` (0x101464ea8).

## 0x10006011c _$s14MusicUtilities27UIGestureRecognizerHandling...addHandler... (`UIGestureRecognizerHandling.addHandler(_:)`)
- Does: Creates a `GestureRecognizerHandler` for the gesture recognizer, appends it to an array stored as an associated object on the recognizer, and returns the handler.
- Calls: `_swift_once` (static key, FUN_100060340), `_objc_getAssociatedObject`, `_objc_setAssociatedObject`, `_swift_dynamicCast` (to array), FUN_100013898 (empty array), `GestureRecognizerHandler` metadata and `init(gestureRecognizer:handler:)`, FUN_100e3eba4 (handler closure), `_swift_allocObject` x2, Array append helpers, Array-to-NSArray bridge.
- Values: `_objc_setAssociatedObject` policy `1` (inferred: OBJC_ASSOCIATION_RETAIN_NONATOMIC).
- Unsure: None significant.

## 0x100d045cc _$sSo14UIPointerStyleC11MusicCoreUIE7capsule2in... (`UIPointerStyle.capsule(in:)`)
- Does: Allocates a 0x18-byte context that captures the button argument and returns a pointer-style provider closure (FUN_100d067a0) as a function/context pair.
- Calls: `_swift_allocObject`.
- Values: none.

## 0x10005fa00 FUN_10005fa00 (drop interaction install/remove, inferred)
- Does: Same pattern as FUN_10005f36c for drop. When the enable flag at `self+0x68` is 1 and `self+0x38` is non-nil, creates or reuses a `DragDropController.DropDelegate` (cached at `self+0x98`), sets `canHandleSession`, `onDropSessionDidUpdate`, `onDropSessionDidExitOrEnd`, `onPerformDrop`, and creates `UIDropInteraction(initWithDelegate:)`, then calls FUN_10005ff60. Otherwise clears `self+0x98` and calls FUN_10005ff60 with it.
- Fields r: owner `+0x68`, `+0x38`, `+0x40`, `+0x98`.
- Fields w: owner `+0x98`; DropDelegate `canHandleSession`, `onDropSessionDidUpdate`, `onDropSessionDidExitOrEnd`, `onPerformDrop`.
- Calls: FUN_10005fdf4, FUN_100033874, `DropDelegate` alloc and `init`, `_swift_weakInit`, closures FUN_100321d58 (didUpdate), FUN_100321d64 (didExitOrEnd), FUN_100321dac (performDrop), thunk_FUN_10031d6a0 (canHandleSession), FUN_10002d600, `UIDropInteraction(initWithDelegate:)`, FUN_10005ff60.
- Values: none.
- Unsure: Owner class; the `uVar8` argument to `initWithDelegate:` is a stale register (inferred DropDelegate).

## 0x10005ed24 FUN_10005ed24
- Does: Returns a fixed ObjC class object (0x10142f870). Owner not named.

## 0x10002d750 FUN_10002d750 (lazy witness table, dispatch queue scheduler)
- Does: Lazily caches the witness table for `OS_dispatch_queue` as a Combine `Scheduler` into `DAT_101424a40`.
- Calls: FUN_100005e48, `_swift_getWitnessTable`.

## 0x10004d5c8 _$sSo29UIAccessibilityIdentificationP9MusicCoreE28musicAccessibilityIdentifier...vs (`musicAccessibilityIdentifier` setter)
- Does: Sets `accessibilityIdentifier` on the object from an optional String (nil clears it; non-nil is bridged to NSString).
- Calls: `_swift_bridgeObjectRelease`, NSString bridging, `objc_stub::setAccessibilityIdentifier:`.
- Values: none.

## 0x10006052c FUN_10006052c
- Does: Thin wrapper; calls FUN_1000057d4 with a fixed string and a class descriptor (`TargetClassDescriptor_1011943e4`). Owner not named.

## 0x10000ef70 _$s14MusicUtilities20NotificationObserverC4name6object20dispatchOnMainThread09usesLocalCenter... (`NotificationObserver.init`)
- Does: Initializes a `NotificationObserver`: stores the name, a weak reference to the observer object, the `dispatchOnMainThread` flag, and a handler closure. Picks the center, then registers the observer with `addObserver:selector:name:object:`.
- Fields w: `+0x10` (name), `+0x18` (weak observer), `+0x20` (dispatchOnMainThread), `+0x28` (center), `+0x30` / `+0x38` (handler closure).
- Calls: `_swift_unknownObjectWeakInit` / `WeakAssign` / `WeakLoadStrong`, `NSNotificationCenter.defaultCenter`, `MusicDistributedNotificationCenter.default`, `objc_stub::addObserver:selector:name:object:`.
- Values: center choice: `usesLocalCenter` true -> `NSNotificationCenter.defaultCenter`; false -> `MusicDistributedNotificationCenter.default`.
- Unsure: Which argument is the selector vs. the object in `addObserver:selector:name:object:` (stale registers).

## Summary

Classes covered (Apple names where the decompile shows them):
- Music.BottomPlayerViewController: control-button setup (queue, lyrics, context menu), `contentMode` computation, layout margins, compositing filters.
- MusicCoreUI.HitMyRectButton and UIPointerStyle/UIMenu extensions.
- MusicUtilities: `ControlEventHandling.on(_:handler:)`, `UIGestureRecognizerHandling.addHandler`, `NotificationObserver`, `FeatureFlags` key `isEnabled`, `Int.seconds`.
- Music.MotionArtworkManager: now-playing tall/square motion-artwork publisher.
- Music.NowPlayingContentView (artwork swap, deferred updates, mode flags).
- Music.DragDropController: DragDelegate and DropDelegate install and remove paths.
- MusicCore.GroupActivitiesManager (`$isLoading`, `$participantsCount` publishers), MusicCore.AccessibilityIdentifier.bottomPlayerView.
- MusicKitInternal.EditorialVideoArtworkFlavor (`motionDetailSquare`, `motionDetailTall`).

Flows seen:
1. Bottom-player layout: FUN_10005e764 computes `contentMode` (0 to 3) from size class and font metrics, then FUN_1002a324c applies max content size category and margins, and FUN_100072284 shows or creates the buttons (width 640.0 gates queue and lyrics alpha).
2. Appearance: FUN_100036860 sets compositing filters on control image views (dark style selects kCAFilterPlusL).
3. Drag and drop: FUN_10005f36c and FUN_10005fa00 create or remove UIDragInteraction and UIDropInteraction with delegate closures.
4. Now-playing motion artwork: FUN_1002cb5cc builds EditorialVideoArtworkFlavor arrays for the Combine publisher; FUN_1002a3368 installs the artwork view on a NowPlayingContentView.
5. Notifications: NotificationObserver.init selects the notification center.

Most important addresses:
- 0x100072284 (button creation and alpha, width 640.0, contentMode > 1 gate)
- 0x10005e764 (contentMode computation, 64.0 font-metric threshold)
- 0x1002a324c (max content size category and margins: (3,14,3,14) vs (8,16,8,16))
- 0x100036860 (compositing filter per appearance)
- 0x10005f36c and 0x10005fa00 (drag and drop delegate install)
- 0x1002cb5cc (motion artwork publisher)
