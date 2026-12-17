# queue-1-p2 notes (Music.app iOS 27.0.1, Ghidra decompile)

Source: /home/user/ghidra-out/batches/small/queue-1-p2.c (1666 lines, 58 functions). Classes are Swift/ObjC in the `Music` module. "Apple field names" are the offset symbols Ghidra resolved (e.g. `didUpdateAttributes`). `FUN_<addr>` = unnamed helper. Retain/release and stack-check noise skipped.

## 0x100302188 NowPlayingQueueViewController::configureCell:forMovie:
- Does: thunk. Forwards param_1 to FUN_1002fd6e0 with self as both args.
- Fields r/w: none.
- Calls out: FUN_1002fd6e0.
- Values: none.
- Unsure: the 2nd arg passed to FUN_1002fd6e0 is the same as the 1st (decompiler output, unverified).

## 0x100451c74 NowPlayingQueueViewController.PlayingHeaderView::applyLayoutAttributes:
- Does: calls super `applyLayoutAttributes:`, then invokes the stored `didUpdateAttributes` closure if non-nil.
- Fields r/w: r `didUpdateAttributes` (closure fn ptr + context at +0/+8).
- Calls out: FUN_100452290 (returns the superclass pointer), `_objc_msgSendSuper2`, FUN_100033874 (inferred: retain closure context before call), FUN_10002d600 (inferred: release context after call).
- Values: none.
- Unsure: the closure is called with the FUN_100452290 result as its single argument (inferred: that is the superclass value, so the closure's argument is probably self).

## 0x100452080 NowPlayingQueueViewController.PlayingHeaderView::initWithFrame:
- Does: thunk. Forwards the CGRect to FUN_100451d28.
- Fields r/w: none.
- Calls out: FUN_100451d28.
- Values: none.
- Unsure: none.

## 0x1004520a4 NowPlayingQueueViewController.PlayingHeaderView::initWithCoder:
- Does: zeroes the `didUpdateAttributes` closure slot, then calls Swift `assertionFailure` ("Fatal error"). Non-returning. Unimplemented coder init.
- Fields r/w: w `didUpdateAttributes` (fn ptr and context set to 0).
- Calls out: `_$ss17_assertionFailure__4file4line5flagss5NeverOs12StaticStringV_SSAHSus6UInt32VtF`.
- Values: prefix "Fatal error" (length 0xb). File string "Music/NowPlayingQueueViewController+Extras.swift" (length 0x30 = 48). Line 0x2b = 43 (inferred from arg order). Flags 2.
- Unsure: `0x800000010107b950` and `&DAT_d000000000000025` are Swift string-literal internals; not decoded.

## 0x100452240 NowPlayingQueueViewController.PlayingHeaderView::.cxx_destruct
- Does: releases the `didUpdateAttributes` closure context.
- Fields r/w: r `didUpdateAttributes` (fn ptr, context).
- Calls out: FUN_10002d600 (inferred: release).
- Values: none.
- Unsure: none.

## 0x1004525fc NowPlayingQueueViewController.CollectionView::dealloc
- Does: thunk. Calls FUN_1004522b4 on self.
- Fields r/w: none.
- Calls out: FUN_1004522b4.
- Values: none.
- Unsure: none.

## 0x100452624 NowPlayingQueueViewController.CollectionView::.cxx_destruct
- Does: releases three interactive-movement closure contexts, then releases the completion-handler array.
- Fields r/w: r `interactiveMovementDidBeginBlock`, `interactiveMovementDidEndBlock`, `shouldRecognizePanGestureBlock` (each fn ptr + context); r `interactiveMovementCompletionHandlers` (Swift array).
- Calls out: FUN_10002d600 (x3, inferred: release), `_swift_bridgeObjectRelease`.
- Values: none.
- Unsure: none.

## 0x100452870 NowPlayingQueueViewController.CollectionView::beginInteractiveMovementForItemAtIndexPath:
- Does: bridges the ObjC `NSIndexPath` argument to Swift `Foundation.IndexPath`, calls FUN_1004527b8 on it, and returns its result as Bool (`& 1`). Destroys the temp value through the metadata witness.
- Fields r/w: none.
- Calls out: `_$s10Foundation9IndexPathVMa` (metadata), `_$s10Foundation9IndexPathV36_unconditionallyBridgeFromObjectiveCyACSo07NSIndexC0CSgFZ`, FUN_1004527b8 (inferred: decides whether the move may begin), `__chkstk_darwin`, `_objc_retain_x20`/`_objc_release_x20`.
- Values: stack buffer 0x80 bytes (decompiler-derived, not a UI value).
- Unsure: the meaning of FUN_1004527b8 is not visible in this file. Its return is the Bool answer.

## 0x100452cec NowPlayingQueueViewController.CollectionView::endInteractiveMovement
- Does: thunk. Calls FUN_100452960 (the end-of-move work).
- Fields r/w: none.
- Calls out: FUN_100452960.
- Values: none.
- Unsure: none.

## 0x100452dbc NowPlayingQueueViewController.CollectionView::cancelInteractiveMovement
- Does: thunk. Calls FUN_100452d34 (the cancel work).
- Fields r/w: none.
- Calls out: FUN_100452d34.
- Values: none.
- Unsure: none.

## 0x100452e04 NowPlayingQueueViewController.CollectionView::gestureRecognizerShouldBegin:
- Does: returns whether a pan gesture may begin. If `shouldRecognizePanGestureBlock` is set and an equality check passes, it calls the block with the `locationInView:` point and returns the block result. Otherwise returns true.
- Fields r/w: r `shouldRecognizePanGestureBlock` (fn ptr + context), read off the object from FUN_100005e48 (decompiled as `self`), not off param_1.
- Calls out: FUN_100005e48 (called with 0, a `DAT_101426680` value and `NSObject` class; returns an object), `objc_stub::FUN_101022800` (ObjC message, selector not resolved), `_$sSo8NSObjectC10ObjectiveCE2eeoiySbAB_ABtFZ` (NSObject `==`), `objc_stub::locationInView_`, FUN_100033874 and FUN_10002d600 (inferred: retain/release closure context), `_objc_retainAutoreleasedReturnValue`.
- Values: default return true (1).
- Unsure: which object FUN_100005e48 returns, and the second message's receiver/argument (both decompiled as `self`), so the `==` operand pair is not established. The block is called with `locationInView:` result, so the arguments are a CGPoint.

## 0x100452ef8 NowPlayingQueueViewController.CollectionView::initWithFrame:collectionViewLayout:
- Does: zeroes the three interactive-movement closure slots, sets the completion-handler array to Swift's empty array, clears `hasInteractiveMovement`, then calls super `initWithFrame:collectionViewLayout:`.
- Fields r/w: w `interactiveMovementDidBeginBlock`, `interactiveMovementDidEndBlock`, `shouldRecognizePanGestureBlock` (set to 0); w `interactiveMovementCompletionHandlers` (= `__swiftEmptyArrayStorage`); w `hasInteractiveMovement` (= 0, Bool).
- Calls out: FUN_1004530a0 (superclass), `_objc_msgSendSuper2`.
- Values: none.
- Unsure: none.

## 0x100453078 NowPlayingQueueViewController.CollectionView::initWithCoder:
- Does: thunk. Calls FUN_100452fc0.
- Fields r/w: none.
- Calls out: FUN_100452fc0.
- Values: none.
- Unsure: none.

## 0x1004541c0 NowPlayingQueueViewController.AutoPlayBackgroundView::initWithFrame:
- Does: thunk. Calls FUN_100453dfc.
- Fields r/w: none.
- Calls out: FUN_100453dfc.
- Values: none.
- Unsure: none.

## 0x1004541e4 NowPlayingQueueViewController.AutoPlayBackgroundView::initWithCoder:
- Does: thunk. Calls FUN_1004556a0.
- Fields r/w: none.
- Calls out: FUN_1004556a0.
- Values: none.
- Unsure: none.

## 0x100454224 NowPlayingQueueViewController.AutoPlayBackgroundView::.cxx_destruct
- Does: empty.
- Fields r/w: none.
- Calls out: none.
- Values: none.
- Unsure: none.

## 0x1004546a8 NowPlayingQueueViewController.NowPlayingQueueFooterView::initWithFrame:
- Does: thunk. Calls FUN_1004542a0.
- Fields r/w: none.
- Calls out: FUN_1004542a0.
- Values: none.
- Unsure: none.

## 0x1004546cc NowPlayingQueueViewController.NowPlayingQueueFooterView::initWithCoder:
- Does: zeroes the lazy-storage slots for the top and bottom padding constraints, then calls Swift `assertionFailure` ("Fatal error"). Non-returning.
- Fields r/w: w `___lazy_storage___topPaddingConstraint`, w `___lazy_storage___bottomPaddingConstraint` (both set to 0).
- Calls out: `_$ss17_assertionFailure__4file4line5flagss5NeverOs12StaticStringV_SSAHSus6UInt32VtF`.
- Values: prefix "Fatal error" (0xb). File "Music/NowPlayingQueueViewController+Extras.swift" (0x30 = 48). Line 0x17b = 379 (inferred). Flags 2.
- Unsure: none beyond the mangled-name internals.

## 0x1004548e4 NowPlayingQueueViewController.NowPlayingQueueFooterView::.cxx_destruct
- Does: no-op in the body (only the stack-check path). Release calls are in the symbol comment but not in the body.
- Fields r/w: none.
- Calls out: none in the body.
- Values: none.
- Unsure: the release calls shown in the header comment are not present in the decompiled body.

## 0x1005eae8c NowPlayingQueueCell::initWithFrame:
- Does: thunk. Calls FUN_1005ea030.
- Fields r/w: none.
- Calls out: FUN_1005ea030.
- Values: none.
- Unsure: none.

## 0x1005eaeb0 NowPlayingQueueCell::initWithCoder:
- Does: thunk. Calls FUN_1005ed008.
- Fields r/w: none.
- Calls out: FUN_1005ed008.
- Values: none.
- Unsure: none.

## 0x1005eaed8 NowPlayingQueueCell::layoutSubviews
- Does: calls super `layoutSubviews`, then runs FUN_1005eb2a4 (cell-specific layout).
- Fields r/w: none in body.
- Calls out: FUN_1005ec010 (superclass), `_objc_msgSendSuper2`, FUN_1005eb2a4.
- Values: none.
- Unsure: what FUN_1005eb2a4 lays out is not visible here.

## 0x1005eaf34 NowPlayingQueueCell::_disableRasterizeInAnimations
- Does: returns true. Overrides a UIKit-private hook (rasterization in animations is disabled).
- Fields r/w: none.
- Calls out: none.
- Values: return 1 (true).
- Unsure: the selector name is from the symbol, not from a call in the body.

## 0x1005ebed8 NowPlayingQueueCell::.cxx_destruct
- Does: releases the `title` string, destroys `subtitle`, and releases `artworkCachingReference`.
- Fields r/w: r `title` (+8 bridge object), r `subtitle` (via FUN_1005ed4e8), r `artworkCachingReference` (a ref-counted object).
- Calls out: `_swift_bridgeObjectRelease`, FUN_1005ed4e8 (inferred: destroy `subtitle` value), `_swift_release_x8`, `_objc_release`.
- Values: none.
- Unsure: none.

## 0x1005ec1a0 NowPlayingQueueCell.TextView::layoutSubviews
- Does: calls super `layoutSubviews`, then invokes the stored `didLayoutSubviews` closure if non-nil.
- Fields r/w: r `didLayoutSubviews` (fn ptr + context).
- Calls out: FUN_1005ec37c (superclass), `_objc_msgSendSuper2`, FUN_100033874 (inferred: retain), FUN_10002d600 (inferred: release).
- Values: none.
- Unsure: none.

## 0x1005ec238 NowPlayingQueueCell.TextView::initWithFrame:textContainer:
- Does: zeroes the `didLayoutSubviews` closure slot, then calls super `initWithFrame:textContainer:`.
- Fields r/w: w `didLayoutSubviews` (set to 0).
- Calls out: FUN_1005ec37c (superclass), `_objc_msgSendSuper2`.
- Values: none.
- Unsure: none.

## 0x1005ec2c8 NowPlayingQueueCell.TextView::initWithCoder:
- Does: zeroes the `didLayoutSubviews` closure slot, then calls super `initWithCoder:`.
- Fields r/w: w `didLayoutSubviews` (set to 0).
- Calls out: FUN_1005ec37c (superclass), `_objc_msgSendSuper2`.
- Values: none.
- Unsure: none.

## 0x1005ec368 NowPlayingQueueCell.TextView::.cxx_destruct
- Does: releases the `didLayoutSubviews` closure context.
- Fields r/w: r `didLayoutSubviews`.
- Calls out: FUN_10002d600 (inferred: release).
- Values: none.
- Unsure: none.

## 0x1005ecb98 NowPlayingQueueCell.ArtworkContainerView (private, _30B386DF66C9CA3B1688A89B8614D8A4) ::initWithFrame:
- Does: thunk. Calls FUN_1005eca64.
- Fields r/w: none.
- Calls out: FUN_1005eca64.
- Values: none.
- Unsure: none.

## 0x1005ecbbc NowPlayingQueueCell.ArtworkContainerView (private, _30B386DF...) ::initWithCoder:
- Does: thunk. Calls FUN_1005ed370.
- Fields r/w: none.
- Calls out: FUN_1005ed370.
- Values: none.
- Unsure: none.

## 0x1005ecd84 NowPlayingQueueCell.ArtworkContainerView (private, _30B386DF...) ::layoutSubviews
- Does: thunk. Calls FUN_1005ecbe4 (the layout work). No super call in the body.
- Fields r/w: none.
- Calls out: FUN_1005ecbe4.
- Values: none.
- Unsure: none.

## 0x1005ece20 NowPlayingQueueCell.ArtworkContainerView (private, _30B386DF...) ::.cxx_destruct
- Does: releases `cachingReference`.
- Fields r/w: r `cachingReference`.
- Calls out: `_swift_release_x8`.
- Values: none.
- Unsure: none.

## 0x10060d258 NowPlayingHistoryHeaderView::initWithFrame:
- Does: thunk. Calls FUN_10060c5d8.
- Fields r/w: none.
- Calls out: FUN_10060c5d8.
- Values: none.
- Unsure: none.

## 0x10060d27c NowPlayingHistoryHeaderView::initWithCoder:
- Does: thunk. Calls FUN_10060d700.
- Fields r/w: none.
- Calls out: FUN_10060d700.
- Values: none.
- Unsure: none.

## 0x10060d2a4 NowPlayingHistoryHeaderView::applyLayoutAttributes:
- Does: calls super `applyLayoutAttributes:`, then sets `clipsToBounds` from the Bool returned by FUN_10060e9b8.
- Fields r/w: none.
- Calls out: FUN_10060d6dc (superclass), `_objc_msgSendSuper2`, FUN_10060e9b8 (Bool), `objc_stub::setClipsToBounds:`.
- Values: none.
- Unsure: what FUN_10060e9b8 computes is not visible here.

## 0x10060d3dc NowPlayingHistoryHeaderView::layoutSubviews
- Does: thunk. Calls FUN_10060d324 (layout work). No super call in body.
- Fields r/w: none.
- Calls out: FUN_10060d324.
- Values: none.
- Unsure: none.

## 0x10060d424 NowPlayingHistoryHeaderView::traitCollectionDidChange:
- Does: calls super `traitCollectionDidChange:`, then FUN_10060d494.
- Fields r/w: none.
- Calls out: FUN_10060d6dc (superclass), `_objc_msgSendSuper2`, FUN_10060d494 (inferred: react to trait change).
- Values: none.
- Unsure: FUN_10060d494 body not visible.

## 0x10060d66c NowPlayingHistoryHeaderView::.cxx_destruct
- Does: releases `sizeCategoryObserver` and the `clearButtonAction` closure context.
- Fields r/w: r `sizeCategoryObserver`, r `clearButtonAction` (fn ptr + context).
- Calls out: `_swift_release_x8`, FUN_10002d600 (inferred: release).
- Values: none.
- Unsure: `sizeCategoryObserver` is presumably a content-size-category observer (inferred from its name).

## 0x10060e3b4 NowPlayingAutoPlayHeaderView::initWithFrame:
- Does: thunk. Calls FUN_10060d7f8.
- Fields r/w: none.
- Calls out: FUN_10060d7f8.
- Values: none.
- Unsure: none.

## 0x10060e3d8 NowPlayingAutoPlayHeaderView::initWithCoder:
- Does: allocates two subviews into `backdropView` and `bottomGradientView`, then calls Swift `assertionFailure` ("Fatal error"). Non-returning, so the init always fatals after creating the views.
- Fields r/w: w `backdropView`, w `bottomGradientView` (object pointers).
- Calls out: FUN_100482d88(0) (a class/metadata value used for the second alloc), `_objc_allocWithZone` (x2), FUN_10048284c (x2, inferred: init-from-zone/configure view), `_$ss17_assertionFailure__4file4line5flagss5NeverOs12StaticStringV_SSAHSus6UInt32VtF`, `_objc_retain_x19`.
- Values: prefix "Fatal error" (0xb). File "Music/NowPlayingAutoPlayHeaderView.swift" (0x28 = 40). Line 0x62 = 98 (inferred). Flags 2.
- Unsure: the first alloc's class is not shown; the decompiler shows the second as `_objc_allocWithZone(uVar3)`.

## 0x10060e48c NowPlayingAutoPlayHeaderView::applyLayoutAttributes:
- Does: calls super `applyLayoutAttributes:`, then sets `clipsToBounds` from the Bool returned by FUN_10060e9b8.
- Fields r/w: none.
- Calls out: FUN_10060e8d4 (superclass), `_objc_msgSendSuper2`, FUN_10060e9b8 (Bool), `objc_stub::setClipsToBounds:`.
- Values: none.
- Unsure: none.

## 0x10060e5d0 NowPlayingAutoPlayHeaderView::layoutSubviews
- Does: thunk. Calls FUN_10060e50c.
- Fields r/w: none.
- Calls out: FUN_10060e50c.
- Values: none.
- Unsure: none.

## 0x10060e858 NowPlayingAutoPlayHeaderView::.cxx_destruct
- Does: no-op in the body (stack-check path only).
- Fields r/w: none.
- Calls out: none.
- Values: none.
- Unsure: the release calls in the header comment are not in the body.

## 0x10060f088 NowPlayingQueueViewController.CompositionalLayout::layoutAttributesForSupplementaryViewOfKind:atIndexPath:
- Does: bridges the `NSIndexPath` to Swift `IndexPath`, bridges it back, calls super with the bridged NSIndexPath, and if the result is non-nil calls FUN_10060ea94(0). Returns the result.
- Fields r/w: none.
- Calls out: `_$s10Foundation9IndexPathVMa`, `_$s10Foundation9IndexPathV36_unconditionallyBridgeFromObjectiveCyACSo07NSIndexC0CSgFZ`, `_$s10Foundation9IndexPathV19_bridgeToObjectiveCSo07NSIndexC0CyF`, FUN_10060fe58 (superclass), FUN_10060ea94 (inferred: post-process non-nil attributes), `_objc_msgSendSuper2`, `__chkstk_darwin`.
- Values: none.
- Unsure: what FUN_10060ea94 does is not visible here.

## 0x10060f6a4 NowPlayingQueueViewController.CompositionalLayout::layoutAttributesForElementsInRect:
- Does: calls FUN_10060f1f0 with the rect and self. If the Swift array result is non-zero, bridges it to `NSArray`. Otherwise returns nil.
- Fields r/w: none.
- Calls out: FUN_10060f1f0 (inferred: builds the Swift attribute array for the rect), FUN_10060feac(0) (array element type/metadata), `_$sSa10FoundationE19_bridgeToObjectiveCSo7NSArrayCyF`, `_swift_bridgeObjectRelease`.
- Values: none.
- Unsure: none beyond the inferred helper roles.

## 0x10060f744 NowPlayingQueueViewController.CompositionalLayout::layoutAttributesForInteractivelyMovingItemAtIndexPath:withTargetPosition:
- Does: calls super with the target point to get the attributes, then if the attributes' frame minY is less than `upNextHeaderMaxY`, sets the frame back. Otherwise leaves it alone.
- Fields r/w: r `upNextHeaderMaxY` (Double, read from the object the decompiler shows as IVar3); the frame of the super result is read via `objc_stub::frame` and written via `objc_stub::setFrame:`.
- Calls out: `_$s10Foundation9IndexPathV19_bridgeToObjectiveCSo07NSIndexC0CyF`, `_$s10Foundation9IndexPathV36_unconditionallyBridgeFromObjectiveCyACSo07NSIndexC0CSgFZ`, FUN_10060fe58 (superclass), `_objc_msgSendSuper2`, `_CGRectGetMinY`, `objc_stub::frame`, `objc_stub::setFrame:`, `__chkstk_darwin`.
- Values: none.
- Unsure: the decompiler reads `upNextHeaderMaxY` from `IVar3` (the bridged index path), which is probably a decompiler mix-up with `this` (inferred). The argument to `setFrame:` is not shown, so the clamp value is unknown.

## 0x10060f8bc NowPlayingQueueViewController.CompositionalLayout::initWithSection:
- Does: zeroes `upNextHeaderMaxY` and `dataSource`, then calls super `initWithSection:`.
- Fields r/w: w `upNextHeaderMaxY` (Double = 0.0), w `dataSource` (object = 0).
- Calls out: FUN_10060fe58 (superclass), `_objc_msgSendSuper2`.
- Values: 0.0.
- Unsure: none.

## 0x10060f91c NowPlayingQueueViewController.CompositionalLayout::initWithSection:configuration:
- Does: zeroes `upNextHeaderMaxY` and `dataSource`, then calls super `initWithSection:configuration:`.
- Fields r/w: w `upNextHeaderMaxY` (0.0), w `dataSource` (0).
- Calls out: FUN_10060fe58 (superclass), `_objc_msgSendSuper2`.
- Values: 0.0.
- Unsure: none.

## 0x10060f98c NowPlayingQueueViewController.CompositionalLayout::initWithSectionProvider:
- Does: copies the section-provider Block, boxes it in a Swift object, zeroes `upNextHeaderMaxY` and `dataSource`, builds a stack Block whose invoke is `thunk_FUN_10060fea4`, copies it, and passes it to super `initWithSectionProvider:`.
- Fields r/w: w `upNextHeaderMaxY` (0.0), w `dataSource` (0).
- Calls out: `__Block_copy` (x2), `__Block_release`, `_swift_allocObject` (class `DAT_10132cc28`, size 0x18, align 7), `thunk_FUN_10060fea4` (block invoke), `FUN_10065e9a8` (block helper), FUN_10060fe58 (superclass), `_objc_msgSendSuper2`, `_swift_retain_x20`, `_swift_release_x20`, `_swift_release_x22`.
- Values: Block flags 0x42000000 (has copy/dispose + signature). Box size 0x18. Alloc align 7.
- Unsure: the Block's signature/descriptor (`DAT_10132cc40`) is not decoded.

## 0x10060fa9c NowPlayingQueueViewController.CompositionalLayout::initWithSectionProvider:configuration:
- Does: same pattern as `initWithSectionProvider:` (box and copy the Block, zero the fields), then calls super `initWithSectionProvider:configuration:`.
- Fields r/w: w `upNextHeaderMaxY` (0.0), w `dataSource` (0).
- Calls out: `__Block_copy`, `__Block_release`, `_swift_allocObject` (class `DAT_10132cbd8`, size 0x18), `thunk_FUN_10060fea4`, `FUN_10065e9a8`, FUN_10060fe58 (superclass), `_objc_msgSendSuper2`, `_swift_retain_x20`, `_swift_release_x20`, `_swift_release_x23`.
- Values: Block flags 0x42000000. Box size 0x18.
- Unsure: the super call passes `pvVar1` for both the provider and the configuration argument (decompiler output), so the configuration may be mis-decoded.

## 0x10060fbc8 NowPlayingQueueViewController.CompositionalLayout::initWithCoder:
- Does: zeroes `upNextHeaderMaxY` and `dataSource`, then calls super `initWithCoder:`.
- Fields r/w: w `upNextHeaderMaxY` (0.0), w `dataSource` (0).
- Calls out: FUN_10060fe58 (superclass), `_objc_msgSendSuper2`.
- Values: 0.0.
- Unsure: none.

## 0x10060fd78 NowPlayingQueueViewController.CompositionalLayout::initWithSection:sectionProvider:configuration:
- Does: copies the provider Block and boxes it (if non-nil), then calls FUN_10060fc58 with the section, `thunk_FUN_10060fea4` (or nil), and the box.
- Fields r/w: none.
- Calls out: `__Block_copy`, `_swift_allocObject` (class `DAT_10132cb88`, size 0x18), FUN_10060fc58 (inferred: the designated initializer), `thunk_FUN_10060fea4`, `_objc_retain_x19`, `_objc_retain_x21`.
- Values: box size 0x18.
- Unsure: this is not a direct super call. FUN_10060fc58 is the real init and its body is not in this file.

## 0x10060fe48 NowPlayingQueueViewController.CompositionalLayout::.cxx_destruct
- Does: no-op.
- Fields r/w: none.
- Calls out: none.
- Values: none.
- Unsure: none.

## 0x100616b2c NowPlayingQueueHeaderView::initWithFrame:
- Does: thunk. Calls FUN_100614354.
- Fields r/w: none.
- Calls out: FUN_100614354.
- Values: none.
- Unsure: none.

## 0x100616b50 NowPlayingQueueHeaderView::initWithCoder:
- Does: thunk. Calls FUN_100617a9c.
- Fields r/w: none.
- Calls out: FUN_100617a9c.
- Values: none.
- Unsure: none.

## 0x100616b78 NowPlayingQueueHeaderView::applyLayoutAttributes:
- Does: calls super `applyLayoutAttributes:`, then sets `clipsToBounds` from the Bool returned by FUN_10060e9b8.
- Fields r/w: none.
- Calls out: FUN_1006177e0 (superclass), `_objc_msgSendSuper2`, FUN_10060e9b8 (Bool), `objc_stub::setClipsToBounds:`.
- Values: none.
- Unsure: FUN_10060e9b8 is the same helper used by the other header views, so it probably returns a shared "clip to bounds" flag (inferred).

## 0x100616bfc NowPlayingQueueHeaderView::layoutSubviews
- Does: calls super `layoutSubviews`, then sets its own frame to x=0, y=maxY of the gradient view's bounds, width = self's bounds width, height = 5.0.
- Fields r/w: r `gradientView` (object, read at +offset and passed to `objc_stub::bounds`); r self `bounds`; w self `frame` via `setFrame:`.
- Calls out: FUN_1006177e0 (superclass), `_objc_msgSendSuper2`, `_CGRectGetMaxY`, `_CGRectGetWidth`, `objc_stub::bounds` (x2), `objc_stub::setFrame:`, `_objc_retain_x8`.
- Values: x = 0 (0.0). Height = 0x4014000000000000 = 5.0. The y value is `CGRectGetMaxY` of the gradient-view bounds (inferred).
- Unsure: the first `objc_stub::bounds` call passes `self` as receiver and `gradientView` as the argument. The reading as "gradient view bounds" is inferred.

## 0x100616df4 NowPlayingQueueHeaderView::traitCollectionDidChange:
- Does: calls FUN_100616ca4 with the previous trait collection and self. No super call in body.
- Fields r/w: none.
- Calls out: FUN_100616ca4 (inferred: reacts to trait change).
- Values: none.
- Unsure: FUN_100616ca4 body is not visible here.

## Summary

Classes covered (58 functions, 1666 lines):
- `NowPlayingQueueViewController` (its nested types): `CollectionView`, `PlayingHeaderView`, `AutoPlayBackgroundView`, `NowPlayingQueueFooterView`, `CompositionalLayout`, `NowPlayingQueueHeaderView`, plus the `configureCell:forMovie:` method.
- `NowPlayingQueueCell`: `TextView`, `ArtworkContainerView` (private type `_30B386DF66C9CA3B1688A89B8614D8A4`).
- `NowPlayingHistoryHeaderView`, `NowPlayingAutoPlayHeaderView`.
- CarPlay (MCD*, CPUI*, Car*): none in this chunk.

Flows seen:
- Init paths: most `initWithFrame:` and `initWithCoder:` are thunks into FUN_ helpers. Four `initWithCoder:` bodies call Swift `assertionFailure("Fatal error")`: `PlayingHeaderView` (line 43, inferred), `NowPlayingQueueFooterView` (line 379, inferred), and `NowPlayingAutoPlayHeaderView` (line 98, inferred, after allocating its two subviews).
- Closure slots: several views keep a Swift closure (`didUpdateAttributes`, `didLayoutSubviews`, `clearButtonAction`) and a CollectionView keeps three interaction closures. They are zeroed in init and released in `.cxx_destruct`.
- Layout: `applyLayoutAttributes:` and `layoutSubviews` call super, then FUN_ helpers. `NowPlayingQueueHeaderView::layoutSubviews` sets a 5.0 pt height and stacks below `gradientView`.
- Interactive move: `CollectionView` begin/end/cancel call FUN_1004527b8, FUN_100452960 and FUN_100452d34. `gestureRecognizerShouldBegin:` gates the pan via `shouldRecognizePanGestureBlock`. `CompositionalLayout::layoutAttributesForInteractivelyMovingItem...` clamps the frame against `upNextHeaderMaxY`.
- Layout provider: `CompositionalLayout` initializers box the section-provider Block (flags 0x42000000) and pass it to super.

Most important addresses:
- 0x100452e04 CollectionView::gestureRecognizerShouldBegin: (pan gate, block call, default true)
- 0x10060f744 CompositionalLayout::layoutAttributesForInteractivelyMovingItemAtIndexPath:withTargetPosition: (upNextHeaderMaxY clamp)
- 0x100616bfc NowPlayingQueueHeaderView::layoutSubviews (height 5.0, y from gradientView bounds)
- 0x10060e3d8 NowPlayingAutoPlayHeaderView::initWithCoder: (allocates backdropView and bottomGradientView, then fatal)
- 0x100452870 CollectionView::beginInteractiveMovementForItemAtIndexPath: (Bool from FUN_1004527b8)
