# queue-2-p2 read notes

Source: /home/user/ghidra-out/batches/small/queue-2-p2.c (915 lines, read in full). 9 functions. Addresses are Ghidra's; "inferred" marks interpretation beyond what the code shows. Class labels come from the `called by:` comments and the `_TtC/_TtCC5Music...` symbols.

## 0x1002f88cc NowPlayingQueueViewController::collectionView:previewForHighlightingContextMenuWithConfiguration: (FUN_1002f88cc, label inferred from caller)
- Does: Builds a targeted context-menu preview for the cell at the index path taken from the configuration's identifier. Returns nil if the identifier is not an IndexPath, no cell exists, or the item identifier is missing or has an unexpected enum case.
- Fields r/w: reads `NowPlayingQueueViewController.dataSource` (traps via SoftwareBreakpoint if nil, inferred force-unwrap). No writes.
- Calls out: `UICollectionView.cellForItemAtIndexPath:`; `UICollectionViewDiffableDataSource.itemIdentifier(for:)` (`_$s5UIKit34UICollectionViewDiffableDataSourceC14itemIdentifier3for...`); `IndexPath._bridgeToObjectiveC` (NSIndexPath); `_swift_dynamicCast` (identifier to IndexPath); `UIPreviewParameters` init + `setBackgroundColor:`; `UIColor.clearColor`; `UITargetedPreview` alloc, init via `objc_stub::FUN_10101f120` (inferred: initWithView:parameters:). Also FUN_100005760, FUN_1000f5e60, FUN_1002ff628, FUN_1002ffac4, FUN_100301d98, FUN_100454964 (Optional/enum type metadata and copy/destroy helpers, inferred).
- Values: background color = `UIColor.clearColor`. No numeric constants.
- Unsure: Exact name of the Swift class/method (taken from the caller comment). Meaning of the enum case tags 0 and 1 (DAT_101422ef0 / DAT_10142ede0 payloads). Only the success path (item present, enum tag 0 or 1) returns a preview; tag values above 1 return nil.

## 0x1001f84d0 FUN_1001f84d0 (helper called by NowPlayingQueueViewController::controller:defersResponseReplacement:, inferred)
- Does: Spawns a Swift concurrency Task (`swift_task_create`) with a priority and optional executor preference, optionally with a task name built from a String, and captures two words of context. Returns the task handle.
- Fields r/w: none (reads only its arguments).
- Calls out: `_swift_task_create`, `_swift_allocObject`, `String.utf8CString` getter (`_$sSS11utf8CStrings15ContiguousArrayVys4Int8VGvg`), `TaskPriority.rawValue` getter (`_$sScP8rawValues5UInt8Vvg`), `UnownedSerialExecutor` getter (`_$sScA15unownedExecutorScevgTj`), `_swift_getObjectType`, retain/release helpers, FUN_100005760, FUN_1000664e4.
- Values: flags base `0x1c00` OR'd with the priority raw byte (0x1c00 when the optional priority is nil). Context allocation size `0x20`, alignment 7. Task name branch uses `local_b8 = 7` as a length field (inferred).
- Unsure: Whether 0x1c00 is a pure priority/flags encoding (inferred). Exact meaning of the nil-name branch vs named branch.

## 0x100452290 FUN_100452290 (trivial getter)
- Does: Returns the constant pointer 0x1013fb020 as a 16-byte value.
- Fields r/w: none.
- Calls out: `_objc_opt_self` (replaced by injection).
- Values: none.
- Unsure: Which class object 0x1013fb020 is (inferred: a class reference used for the PlayingHeaderView/UIView path).

## 0x100451d28 NowPlayingQueueViewController.PlayingHeaderView::initWithFrame: (FUN_100451d28)
- Does: Designated frame initializer. Creates a `footer` UIView with autolayout, pins it to the leading, trailing and bottom of a reference view with zero constants, activates the constraints, and registers for accessibility-contrast trait changes.
- Fields r/w: writes `PlayingHeaderView.didUpdateAttributes` (2 words zeroed, optional closure cleared). Writes `PlayingHeaderView.footer` (the new UIView). Reads `self` for `footer`.
- Calls out: `UIView.MusicUtilities.forAutolayout` getter (`__sSo6UIViewC14MusicUtilitiesE13forAutolayoutABXDvg`); `objc_stub::initWithFrame:` (zero frame) on the footer; `objc_stub::FUN_101028e20` (applies UIEdgeInsets.zero to footer, inferred: layout/margin insets); `objc_msgSendSuper2 initWithFrame:` (super init); `objc_stub::addSubview:`; `objc_stub::FUN_101020e20` (reference object for anchors, inferred: self or a layout guide); `bottomAnchor`, `leadingAnchor`, `trailingAnchor`, `constraintEqualToAnchor:`; `NSArray` bridging; `objc_stub::activateConstraints:`; `UITraitAccessibilityContrast` metadata; `UIView.registerForTraitChanges(_:handler:)` with handler FUN_100454fec; FUN_100454940, FUN_100452110(0), FUN_100452290, FUN_100039dfc.
- Values: UIEdgeInsets zero (all four fields 0). Constraint constants 0 (leading, trailing, bottom). Trait list has 2 entries: `UITraitAccessibilityContrast` and a second trait from FUN_100039dfc (`DAT_10131a380`).
- Unsure: Identity of the reference view from FUN_101020e20. Whether FUN_101028e20 is `setLayoutMargins:` or a similar inset setter. Meaning of FUN_100452110(0) and FUN_100454940. Contents of the second trait.

## 0x1004522b4 NowPlayingQueueViewController.CollectionView::dealloc (FUN_1004522b4)
- Does: If `interactiveMovementDidEndBlock` is set, dispatches that closure asynchronously on the main queue (with the qos and flags below), then calls `[super dealloc]`.
- Fields r/w: reads `CollectionView.interactiveMovementDidEndBlock` (function pointer at +0, context at +8). No writes.
- Calls out: `DispatchQueue.main`; `DispatchQueue.async(group:qos:flags:execute:)`; `DispatchQoS.unspecified`; `DispatchWorkItemFlags` empty set; `Block_copy` / `Block_release`; `_swift_allocObject` (0x20-byte capture context); FUN_10004d6c4 and FUN_10005604c (block helpers, inferred); FUN_100033874 / FUN_10002d600 (retain/release of the closure); FUN_1004530a0 (class ref for super); `objc_msgSendSuper2 dealloc`.
- Values: block flags `0x42000000`. qos = unspecified. Flags = empty set. Queue = main.
- Unsure: What the closure does (it receives the captured context, so possibly the movement-ended callback). Whether the async dispatch is the intended behavior at deinit.

## 0x1004527b8 NowPlayingQueueViewController.CollectionView::beginInteractiveMovementForItemAtIndexPath: (FUN_1004527b8)
- Does: Bridges the Swift IndexPath to NSIndexPath, calls super to begin interactive movement, sets `hasInteractiveMovement` to true, calls FUN_10045269c with the old value, and calls `interactiveMovementDidBeginBlock` if set. Returns super's result.
- Fields r/w: reads and writes `CollectionView.hasInteractiveMovement` (old value read, set to 1). Reads `CollectionView.interactiveMovementDidBeginBlock` (closure fn + context). Read-only otherwise.
- Calls out: `IndexPath._bridgeToObjectiveC`; `objc_msgSendSuper2 beginInteractiveMovementForItemAtIndexPath:`; FUN_1004530a0; FUN_10045269c (inferred: observer or didSet hook given the old value passed in); FUN_100033874 and FUN_10002d600 (closure retain and release).
- Values: `hasInteractiveMovement = 1` (true).
- Unsure: What FUN_10045269c does.

## 0x100452960 NowPlayingQueueViewController.CollectionView::endInteractiveMovement (FUN_100452960)
- Does: Calls super's endInteractiveMovement, then dispatches closure FUN_1004558b4 (capturing self) asynchronously on the main queue.
- Fields r/w: none directly. Captures `self`.
- Calls out: `objc_msgSendSuper2 endInteractiveMovement`; `DispatchQueue.main`; `DispatchQueue.async(group:qos:flags:execute:)`; `DispatchQoS.unspecified`; empty `DispatchWorkItemFlags` set; `Block_copy` / `Block_release`; `_swift_allocObject` (0x18-byte context); FUN_10005604c / FUN_1004558b4 (block body, inferred); FUN_1004530a0.
- Values: qos = unspecified. Flags = empty set. Block flags `0x42000000`.
- Unsure: Whether FUN_1004558b4 runs `interactiveMovementCompletionHandlers` (inferred from the field name, not shown here). Meaning of the `_swift_release_x20` call on the block.

## 0x100452d34 NowPlayingQueueViewController.CollectionView::cancelInteractiveMovement (FUN_100452d34)
- Does: Clears `hasInteractiveMovement`, calls FUN_10045269c with the old value, calls super's cancelInteractiveMovement, then calls `interactiveMovementDidEndBlock` synchronously if set.
- Fields r/w: reads and writes `CollectionView.hasInteractiveMovement` (set to 0). Reads `CollectionView.interactiveMovementDidEndBlock`.
- Calls out: FUN_10045269c; `objc_msgSendSuper2 cancelInteractiveMovement`; FUN_1004530a0; FUN_100033874 and FUN_10002d600 (closure retain and release).
- Values: `hasInteractiveMovement = 0` (false).
- Unsure: Same as 0x1004527b8 for FUN_10045269c.

## 0x1004530a0 FUN_1004530a0 (trivial getter)
- Does: Returns constant 0x1013fb118 as a 16-byte value (class reference for the super call).
- Fields r/w: none.
- Calls out: `_objc_opt_self`.
- Values: none.
- Unsure: Which class object 0x1013fb118 is (inferred: NowPlayingQueueViewController.CollectionView's superclass).

## 0x100452fc0 NowPlayingQueueViewController.CollectionView::initWithCoder: (FUN_100452fc0)
- Does: Initializes the stored properties to empty values, then calls super's initWithCoder:.
- Fields r/w: writes `CollectionView.interactiveMovementDidBeginBlock` (nil), `CollectionView.interactiveMovementDidEndBlock` (nil), `CollectionView.shouldRecognizePanGestureBlock` (nil), `CollectionView.interactiveMovementCompletionHandlers` (empty array storage), `CollectionView.hasInteractiveMovement` (false).
- Calls out: `objc_msgSendSuper2 initWithCoder:`; FUN_1004530a0.
- Values: `hasInteractiveMovement = 0`. Closure fields zeroed. Array = empty storage.
- Unsure: None significant.

## 0x100453dfc AutoPlayBackgroundView::initWithFrame: (FUN_100453dfc)
- Does: Builds a vertical black gradient view as `backgroundView`, adds it as a full-bleed subview, and pins it with autolayout (leading, trailing, top, bottom, plus a height constraint).
- Fields r/w: writes `AutoPlayBackgroundView.backgroundView` (the GradientView). Reads `self` for the constraint anchors.
- Calls out: `MusicCoreUI.Gradient.vertical(colors:locations:interpolations:)` (`_$s11MusicCoreUI8GradientV8vertical6colors9locations14interpolations...`); `MusicCoreUI.Gradient.View(configuration:)` (`_$s11MusicCoreUI8GradientV4ViewC13configuration...`); `UIColor.black`; `colorWithAlphaComponent:` (x2); `objc_msgSendSuper2 initWithFrame:`; `UIView.MusicUtilities.forAutolayout` getter (applied to the gradient view, inferred); `objc_stub::addSubview:`; `leadingAnchor`, `trailingAnchor`, `topAnchor`, `bottomAnchor`; `constraintEqualToAnchor:`; `objc_stub::FUN_10101cfe0` (likely heightAnchor, inferred); `objc_stub::FUN_101019860` (constraint with constant, inferred constraintEqualToConstant:); `objc_stub::FUN_101030420` (priority setter, inferred setPriority:); `objc_stub::FUN_1010198e0` (bottom constraint, unsure which relation); `activateConstraints:`; FUN_100454234.
- Values:
  - Gradient colors: black with alpha `0x3fb999999999999a` = 0.1, then black with alpha 0.0.
  - Gradient locations nil, interpolations nil.
  - Height constraint constant `0x4062c00000000000` = 150.0 pt.
  - Height constraint priority `0x443b8000` (Float32) = 750.0 (UILayoutPriority defaultHigh, inferred).
  - Leading, trailing, top, bottom constants 0 (equal-to-anchor).
- Unsure: Which relation FUN_1010198e0 applies on the bottom constraint (equal or less-than-or-equal). Whether the height constraint is on `backgroundView` or the self anchor. Meaning of FUN_100454234.

## 0x1004556a0 AutoPlayBackgroundView::initWithCoder: (FUN_1004556a0)
- Does: Builds the same gradient as initWithFrame: and stores it in `backgroundView`, then calls `fatalError`. Unimplemented coder init.
- Fields r/w: writes `AutoPlayBackgroundView.backgroundView` before the trap.
- Calls out: `MusicCoreUI.Gradient.vertical(colors:locations:interpolations:)`; `MusicCoreUI.Gradient.View(configuration:)`; `UIColor.black`; `colorWithAlphaComponent:` (x2); `_$ss17_assertionFailure...` (`Swift._assertionFailure(_:_:file:line:flags:)`, flags 2 = fatal).
- Values:
  - Gradient colors: black alpha 0.1 (`0x3fb999999999999a`) and black alpha 0.0.
  - Fatal prefix "Fatal error" (length 11).
  - Message length 37, which reads as "init(coder:) has not been implemented" (inferred from length).
  - File "Music/NowPlayingQueueViewController+Extras.swift" (length 48 = 0x30).
  - Line 0x123 = 291 (inferred).
- Unsure: Exact message text (inferred from length only). Whether line 291 is the line or column.

## 0x1004542a0 NowPlayingQueueViewController.NowPlayingQueueFooterView::initWithFrame: (FUN_1004542a0)
- Does: Creates a 1-pt hairline `separator` view at the top of the footer, pins it leading, trailing, and to a fixed height (1/displayScale), clears a compositing filter, and registers a trait-change handler.
- Fields r/w: writes `NowPlayingQueueFooterView.___lazy_storage___topPaddingConstraint` and `___lazy_storage___bottomPaddingConstraint` (both nil). Writes `NowPlayingQueueFooterView.separator`. Reads `self` for anchors.
- Calls out: `UIView.init` (`objc_stub::init`); `UIView.MusicUtilities.forAutolayout` getter; `objc_stub::setTranslatesAutoresizingMaskIntoConstraints:`; `objc_stub::setBackgroundColor:` (global DAT_1014d2db0, lazily initialized via `swift_once` FUN_1005c46fc); `objc_msgSendSuper2 initWithFrame:`; `objc_stub::addSubview:`; `leadingAnchor`, `trailingAnchor`, `constraintEqualToAnchor:`; `objc_stub::FUN_10101cfe0` (heightAnchor, inferred); `objc_stub::traitCollection`; `objc_stub::displayScale`; `objc_stub::FUN_101019860` (constraintEqualToConstant:, inferred); `objc_stub::layer`; `objc_stub::setCompositingFilter:`; `UITraitCollection` subscript accessor (`__sSo17UITraitCollectionC5UIKitEy...luig`) with trait DAT_10131a360, result unused; FUN_10003a688; `UIView.registerForTraitChanges(_:handler:)` with handler thunk_FUN_1004557f8; FUN_100454740 and FUN_1004547f4 (constraints placed in the constraint array); FUN_100454940; `objc_stub::FUN_101020e20` (reference view for anchors, unsure); `swift_once`.
- Values:
  - Separator height = `1.0 / displayScale` (hairline).
  - Leading and trailing constants 0.
  - Separator translatesAutoresizingMaskIntoConstraints = false.
  - Separator compositingFilter = nil.
  - Separator background color = global DAT_1014d2db0 (value not decoded).
  - Trait list has 2 entries: DAT_10131a360 and the value from FUN_10003a688 (trait-change registration).
- Unsure: What FUN_100454740 and FUN_1004547f4 return (inferred: top and bottom padding constraints, from the lazy-storage names). Identity of DAT_1014d2db0 and DAT_10131a360 traits. Meaning of the subscript result (unused).

## Summary

Classes covered (from caller comments and symbols):
- NowPlayingQueueViewController (context-menu preview helper, via `collectionView:previewForHighlightingContextMenuWithConfiguration:`; a concurrency task helper via `controller:defersResponseReplacement:`).
- NowPlayingQueueViewController.PlayingHeaderView (initWithFrame:).
- NowPlayingQueueViewController.CollectionView (dealloc, beginInteractiveMovementForItemAtIndexPath:, endInteractiveMovement, cancelInteractiveMovement, initWithCoder:).
- NowPlayingQueueViewController.AutoPlayBackgroundView (initWithFrame:, initWithCoder:).
- NowPlayingQueueViewController.NowPlayingQueueFooterView (initWithFrame:).
- Unnamed helpers: FUN_1001f84d0 (task spawn), FUN_100452290 and FUN_1004530a0 (class-reference getters).

Flows seen:
- Interactive reorder lifecycle: begin sets `hasInteractiveMovement` true and fires `interactiveMovementDidBeginBlock`; end dispatches the completion closure to main async; cancel clears the flag and fires `interactiveMovementDidEndBlock` synchronously; deinit dispatches `interactiveMovementDidEndBlock` to main async.
- Context-menu preview: identifier to IndexPath to cell to diffable item identifier to `UITargetedPreview` with a clear background.
- Autolayout view construction: header footer, autoplay gradient background (black alpha 0.1 to 0.0, 150 pt height at priority 750), footer hairline separator (1/displayScale).
- Both `initWithCoder:` paths for the AutoPlayBackgroundView and CollectionView zero their closure fields, or trap (AutoPlayBackgroundView).

Most important addresses:
- 0x1002f88cc (context-menu preview provider).
- 0x100452960 (endInteractiveMovement, main-queue dispatch).
- 0x100452d34 (cancelInteractiveMovement, synchronous DidEnd callback).
- 0x1004522b4 (CollectionView::dealloc, async DidEnd callback).
- 0x100453dfc (AutoPlayBackgroundView gradient and height/priority constants).
- 0x1004542a0 (NowPlayingQueueFooterView hairline separator).
