# queue-1-p1 notes (Music.app iOS 27.0.1, Ghidra decompile)

Source: /home/user/ghidra-out/batches/small/queue-1-p1.c (1545 lines, 51 functions). Classes: NowPlayingQueueControlsView, NowPlayingQueueRemainingSongsCell, NowPlayingQueueRepeatCell, NowPlayingQueueAddCell, NowPlayingQueueViewController.

## 0x10027b744 NowPlayingQueueControlsView::initWithFrame:
- Trivial thunk: forwards the CGRect to FUN_100278844 and returns its result.

## 0x10027b768 NowPlayingQueueControlsView::initWithCoder:
- Trivial thunk: calls FUN_10027be90(self) and returns its result.

## 0x10027b8ac NowPlayingQueueControlsView::layoutSubviews
- Trivial thunk: calls FUN_10027b790(); body not in this file.

## 0x10027b8f4 NowPlayingQueueControlsView::accessibilityShuffleType
- Does: returns the shuffle type for accessibility as an Int, or 0 when the stored optional has no value.
- Fields r: shuffleType (payload word at +0, flag byte at +8).
- Calls out: none.
- Values: flag byte == 0x01 means "no value" (returns 0); otherwise returns the payload word.
- Unsure: reading of the +8 byte as a has-value/nil flag is inferred from the comparison.

## 0x10027b914 NowPlayingQueueControlsView::accessibilityRepeatType
- Does: same as accessibilityShuffleType, for repeat.
- Fields r: repeatType (payload at +0, flag byte at +8).
- Calls out: none.
- Values: flag byte == 0x01 means "no value" (returns 0).
- Unsure: same as above (inferred).

## 0x10027b934 NowPlayingQueueControlsView::accessibilityShuffleAvailable
- Does: returns true when shuffleType has a value.
- Fields r: shuffleType flag byte at +8.
- Calls out: none.
- Values: returns (flag != 0x01).
- Unsure: inferred meaning (availability = has value).

## 0x10027b950 NowPlayingQueueControlsView::accessibilityRepeatAvailable
- Does: returns true when repeatType has a value.
- Fields r: repeatType flag byte at +8.
- Calls out: none.
- Values: returns (flag != 0x01).
- Unsure: as above (inferred).

## 0x10027b9a0 NowPlayingQueueControlsView::_cxx_destruct
- Does: ivar destructor; releases the closure-style pair stored for five button actions.
- Fields r: autoPlayButtonAction, shuffleButtonAction, repeatButtonAction, useListeningHistoryButtonAction, transitionsButtonAction (each: word [0] and word [1] passed to release).
- Calls out: FUN_10002d600 (x5), _objc_release_fixup (injected stub, retain/release ignored).
- Values: none.
- Unsure: FUN_10002d600 is presumably a closure-context release (inferred).

## 0x10027d84c NowPlayingQueueRemainingSongsCell::initWithFrame:
- Trivial thunk: forwards the CGRect to FUN_10027d078 and returns its result.

## 0x10027d870 NowPlayingQueueRemainingSongsCell::initWithCoder:
- Trivial thunk: calls FUN_10027da10(self) and returns its result.

## 0x10027d898 NowPlayingQueueRemainingSongsCell::_disableRasterizeInAnimations
- Trivial: returns true.

## 0x10027d8d4 NowPlayingQueueRemainingSongsCell::_cxx_destruct
- Does: releases the bridge object word of the String field.
- Fields r: text (+8 word passed to _swift_bridgeObjectRelease).
- Calls out: _swift_bridgeObjectRelease, _objc_release_fixup.
- Values: none.

## 0x100280858 NowPlayingQueueRepeatCell::initWithFrame:
- Trivial thunk: forwards the CGRect to FUN_100280478 and returns its result.

## 0x10028087c NowPlayingQueueRepeatCell::initWithCoder:
- Trivial thunk: calls FUN_100280b2c(self) and returns its result.

## 0x1002808a4 NowPlayingQueueRepeatCell::_disableRasterizeInAnimations
- Trivial: returns true.

## 0x100280a34 NowPlayingQueueRepeatCell::_cxx_destruct
- Does: releases the bridge object word of the String field.
- Fields r: text (+8 word).
- Calls out: _swift_bridgeObjectRelease, _objc_release_fixup.
- Values: none.

## 0x1002815d0 NowPlayingQueueAddCell::initWithFrame:
- Trivial thunk: forwards the CGRect to FUN_100280c30 and returns its result.

## 0x1002815f4 NowPlayingQueueAddCell::initWithCoder:
- Does: traps. Calls the Swift runtime assertion failure with prefix "Fatal error", file "Music/NowPlayingQueueAddCell.swift", line 0x22 (34). No coder-based init is implemented.
- Fields r/w: none.
- Calls out: _$ss17_assertionFailure__4file4line5flagss5NeverOs12StaticStringV_SSAHSus6UInt32VtF.
- Values: line 34.
- Unsure: that this is fatalError() in init(coder:) is inferred from the message and file.

## 0x100281650 NowPlayingQueueAddCell::traitCollectionDidChange:
- Does: calls super, then reads a Bool trait from the current traitCollection and calls FUN_100281728 under a condition. The condition as decompiled looks odd.
- Fields r/w: none directly.
- Calls out: _objc_msgSendSuper2("traitCollectionDidChange:"), objc_stub::traitCollection, FUN_100281820 (superclass lookup), FUN_10003a688 (converts the traitCollection), UITraitCollection Bool-trait getter (_$sSo17UITraitCollectionC5UIKitEySbxmcAC0A10DefinitionRzSb5ValueRtzluig, trait key DAT_10131a360), FUN_100281728.
- Values: trait key global DAT_10131a360; FUN_100281728 is called with 0 when the superclass pointer is 0.
- Unsure: both trait reads use identical inputs after super, so as decompiled the second branch seems to fire only when the superclass pointer is 0. The intended previous-vs-current comparison may be mis-decompiled. Trait identity is not named in the code.

## 0x1002d3670 NowPlayingQueueViewController::canPresentViewControllers
- Trivial: returns true.

## 0x1002d59bc NowPlayingQueueViewController::dealloc
- Does: removes the player's up-next tracklist range from NowPlayingConfiguration, then calls super dealloc.
- Fields r: upNextPlayingItems (MPCPlayerRequestTracklistRange, via addressor); shared Player object global DAT_1014d28b8 (inferred); once token DAT_101430cf8.
- Calls out: _swift_once with FUN_100009860 (initializer), __sSo30MPCPlayerRequestTracklistRangea9MusicCoreE18upNextPlayingItemsABvau (addressor), vtable slot +0x2f0 on the Player object (begin-modify accessor for NowPlayingConfiguration, inferred), $s9MusicCore6PlayerC23NowPlayingConfigurationV6remove...(MPCPlayerRequestTracklistRange) (remove), FUN_1002fa454(0) (superclass), _objc_msgSendSuper2("dealloc"), _objc_retain_fixup.
- Order: begin modify, remove(range), end modify (call the accessor continuation with 0), then super dealloc.
- Values: none.

## 0x1002d5aa8 NowPlayingQueueViewController::_cxx_destruct
- Does: ivar destructor; releases the view controller's stored properties.
- Fields r: updateContext (FUN_100301d98 with FUN_100454ba8), delegate (FUN_1000b93a0), playerResponseSubscription, bindings (bridge object), useListeningHistoryObserver, sharedListeningCancellable, applicationCapabilitiesSubscription, dragDropController, _hasSeenSharedListeningQueueItemRemoveAlert (words +0x10 and +0x38), onEndContextMenuInteraction (last, via FUN_10002d600).
- Calls out: FUN_100301d98, FUN_1000b93a0, FUN_10002d600, FUN_100454ba8, _swift_release_x8 / _swift_release_x22, _swift_bridgeObjectRelease.
- Values: none.
- Unsure: release order is as decompiled. FUN_100301d98 and FUN_1000b93a0 bodies are not in this file.

## 0x1002d5c54 NowPlayingQueueViewController::initWithCoder:
- Trivial thunk: calls FUN_1002fc680(self) and returns its result.

## 0x1002da814 NowPlayingQueueViewController::viewDidLoad
- Trivial thunk: calls FUN_1002d5c7c(); body not in this file.

## 0x1002daa84 NowPlayingQueueViewController::viewDidAppear:
- Trivial thunk: calls FUN_1002da85c(animated, self); body not in this file.

## 0x1002daad8 NowPlayingQueueViewController::viewWillDisappear:
- Does: calls super, sets canPresentTooltip to false, then calls FUN_10062e090(7, 3) bracketed by retain/release of a shared object.
- Fields w: canPresentTooltip (Bool, set to 0).
- Calls out: FUN_1002fa454(0) (superclass), _objc_msgSendSuper2("viewWillDisappear:"), _swift_once with FUN_10062cee0 (initializer on DAT_10143d770), FUN_10062e090(7, 3), _swift_retain_x20 / _swift_release_x20.
- Values: args 7 and 3 to FUN_10062e090; canPresentTooltip = false.
- Unsure: meaning of FUN_10062e090(7, 3) and of the shared object are not shown.

## 0x1002dab94 NowPlayingQueueViewController::viewDidDisappear:
- Does: calls super, then if the controller is being dismissed, calls FUN_10101ba60 on historyRequestController.
- Fields r: historyRequestController.
- Calls out: FUN_1002fa454(0), _objc_msgSendSuper2("viewDidDisappear:"), objc_stub::isBeingDismissed, objc_stub::FUN_10101ba60.
- Values: none.
- Unsure: FUN_10101ba60 action (inferred: stop/cancel history request).

## 0x1002dac14 NowPlayingQueueViewController::viewSafeAreaInsetsDidChange
- Does: calls super, gets a view via FUN_1002d3678, reads its contentSize, and passes that size to FUN_1002dc178 with a flag of 0.
- Fields r: none directly.
- Calls out: FUN_1002fa454(0), _objc_msgSendSuper2("viewSafeAreaInsetsDidChange"), FUN_1002d3678, objc_stub::contentSize, FUN_1002dc178.
- Values: flag 0 to FUN_1002dc178.
- Unsure: FUN_1002dc178 role is inferred (layout/update).

## 0x1002dada8 NowPlayingQueueViewController::viewDidLayoutSubviews
- Trivial thunk: calls FUN_1002dac98(); body not in this file.

## 0x1002db6a8 NowPlayingQueueViewController::handleLongPress:
- Does: thunk to FUN_1002db46c.
- Calls out: FUN_1002db46c(self, self); the gesture argument is not passed in the decompile.
- Unsure: the second argument is self as decompiled (possible decompile artifact).

## 0x1002db734 NowPlayingQueueViewController::scrollViewWillBeginDragging:
- Does: sets the deceleration rate to normal, stores the current contentOffset as the drag start, and sets the haptic flag.
- Fields w: initialDraggingOffset (CGPoint: two doubles at +0 and +8), shouldPlayHapticFeedback (Bool).
- Calls out: objc_stub::FUN_1010278a0(receiver, PTR__UIScrollViewDecelerationRateNormal_101397518), objc_stub::contentOffset(receiver).
- Values: decelerationRate = UIScrollViewDecelerationRateNormal; shouldPlayHapticFeedback = true.
- Unsure: the receiver passed is param_1 (self) in the decompile, while the delegate's scrollView argument (param_3) is not used. Likely a decompile artifact.

## 0x1002dba74 NowPlayingQueueViewController::scrollViewDidScroll:
- Trivial thunk: calls FUN_1002db7d4(self, self); the scrollView argument is not passed in the decompile.

## 0x1002dc0e4 NowPlayingQueueViewController::scrollViewWillEndDragging:withVelocity:targetContentOffset:
- Does: forwards the velocity (CGPoint x, y) to FUN_1002dbadc with this and the scroll view argument.
- Calls out: FUN_1002dbadc.
- Values: none.
- Unsure: the targetContentOffset pointer argument is not used in the decompile.

## 0x1002dc164 NowPlayingQueueViewController::scrollViewDidEndDecelerating:
- Does: sets the scroll view's deceleration rate back to normal.
- Calls out: objc_stub::FUN_1010278a0(scrollView, PTR__UIScrollViewDecelerationRateNormal_101397518).
- Values: decelerationRate = UIScrollViewDecelerationRateNormal.

## 0x1002ee138 NowPlayingQueueViewController::initWithNibName:bundle:
- Does: traps as an unimplemented initializer via __swift_stdlib_reportUnimplementedInitializer("Music.NowPlayingQueueViewController", "init(nibName:bundle:)").
- Calls out: __swift_stdlib_reportUnimplementedInitializer, _objc_retain_x3 (ignored).
- Values: none.

## 0x1002eefc8 NowPlayingQueueViewController::configureCell:forSong:
- Trivial thunk: calls FUN_1002fd518(self, self); cell and song arguments are not passed in the decompile.

## 0x1002ef488 NowPlayingQueueViewController::collectionView:willDisplayCell:forItemAtIndexPath:
- Does: bridges the NSIndexPath to a Swift IndexPath and passes it to FUN_1002fd894. The collectionView and cell arguments are not used.
- Calls out: __s10Foundation9IndexPathVMa (metadata), _$s10Foundation9IndexPathV36_unconditionallyBridgeFromObjectiveC..., FUN_1002fd894, witness destroy call.
- Values: none.

## 0x1002ef59c NowPlayingQueueViewController::collectionView:willDisplaySupplementaryView:forElementKind:atIndexPath:
- Does: bridges the indexPath (last argument) to a Swift IndexPath and passes it to FUN_1002fe0a4. View and kind are not used.
- Calls out: IndexPath metadata and bridge, FUN_1002fe0a4.
- Values: none.

## 0x1002ef79c NowPlayingQueueViewController::collectionView:targetContentOffsetForProposedContentOffset:
- Does: returns the proposed offset with x replaced by FUN_1002ef6b0(proposed.x, self); y is kept.
- Calls out: FUN_1002ef6b0.
- Values: none.

## 0x1002ef80c NowPlayingQueueViewController::collectionView:targetIndexPathForMoveOfItemFromOriginalIndexPath:atCurrentIndexPath:toProposedIndexPath:
- Does: bridges the original, current and proposed NSIndexPaths to Swift IndexPath, calls FUN_10007a9f4 to compute the target, and returns the result bridged back to NSIndexPath.
- Calls out: FUN_10007a9f4(result, proposed, original), IndexPath metadata and bridge calls.
- Values: none.
- Unsure: the current index path is bridged but not passed to FUN_10007a9f4 in the decompile. Possibly a decompile artifact.

## 0x1002efa00 NowPlayingQueueViewController::collectionView:shouldSelectItemAtIndexPath:
- Does: bridges the indexPath and returns the Bool result of FUN_10007c134.
- Calls out: FUN_10007c134, IndexPath metadata and bridge.
- Values: returns (result & 1).

## 0x1002f1b80 NowPlayingQueueViewController::collectionView:didSelectItemAtIndexPath:
- Does: bridges the indexPath and passes it to FUN_1002efb04.
- Calls out: FUN_1002efb04, IndexPath metadata and bridge.
- Values: none.

## 0x1002f1cd8 NowPlayingQueueViewController::collectionView:willPerformPreviewActionForMenuWithConfiguration:animator:
- Does: retains the animator object and passes it to FUN_1002fe2a8, then releases it.
- Calls out: FUN_1002fe2a8, _swift_unknownObjectRetain, _swift_unknownObjectRelease.
- Values: none.

## 0x1002f87bc NowPlayingQueueViewController::collectionView:contextMenuConfigurationForItemAtIndexPath:point:
- Does: bridges the indexPath and returns the context menu configuration from FUN_1002fe560. The point argument is not used.
- Calls out: FUN_1002fe560, IndexPath metadata and bridge.
- Values: none.
- Unsure: the metadata accessor call receives the CGPoint doubles; likely a decompile artifact.

## 0x1002f8d78 NowPlayingQueueViewController::collectionView:previewForHighlightingContextMenuWithConfiguration:
- Does: returns the result of FUN_1002f88cc(self, self). The configuration is not used.
- Calls out: FUN_1002f88cc.
- Unsure: the self argument passed twice is as decompiled.

## 0x1002f8dec NowPlayingQueueViewController::collectionView:previewForDismissingContextMenuWithConfiguration:
- Does: returns the result of objc_stub::FUN_101018ec0(self).
- Calls out: objc_stub::FUN_101018ec0.
- Values: none.

## 0x1002f8e1c NowPlayingQueueViewController::_collectionView:indexPathOfReferenceItemToPreserveContentOffsetWithProposedReference:
- Does: builds an Optional IndexPath from the proposed NSIndexPath (nil when the argument is nil), passes it to FUN_1000f5e60, and returns nil.
- Calls out: FUN_100005760 (metadata for Optional IndexPath, inferred), IndexPath witness call, FUN_1000f5e60, _objc_autoreleaseReturnValue (injected).
- Values: return value is the literal 0 (nil) on every path.
- Unsure: the Optional value is built and destroyed without being returned, as decompiled.

## 0x1002f92d8 NowPlayingQueueViewController::controller:defersResponseReplacement:
- Does: copies an ObjC block, wraps it in a Swift closure context, and starts an async task on MainActor running FUN_10011acdc with that context.
- Fields r/w: none directly.
- Calls out: FUN_100005760, __Block_copy, _swift_allocObject (x2), _$sScM6sharedScMvgZ (MainActor.shared getter), FUN_1001f84d0 (task launch, inferred), FUN_10011acdc (closure body), _swift_release.
- Values: none.
- Unsure: the selector's meaning is inferred from its name. FUN_10011acdc is not in this file.

## 0x1002f9468 NowPlayingQueueViewController::collectionView:willDisplayContextMenuWithConfiguration:animator:
- Does: takes the onEndContextMenuInteraction closure from its field, sets the field to nil, and releases the old closure.
- Fields r/w: onEndContextMenuInteraction (two words, zeroed).
- Calls out: FUN_10002d600, _objc_retain_fixup, _objc_release_fixup.
- Values: none.

## 0x1002f9548 NowPlayingQueueViewController::collectionView:willEndContextMenuInteractionWithConfiguration:animator:
- Does: if the animator is non-nil, builds a stack block that captures self and registers it with the animator through objc_stub::FUN_101016be0, then releases the block.
- Fields r: self (captured in a heap context).
- Calls out: _swift_allocObject, __Block_copy, __Block_release, FUN_1002fc490 (captured closure, inferred), FUN_10005604c (block invoke), objc_stub::FUN_101016be0 (inferred addCompletion-style call on the animator), _swift_unknownObjectRetain / _swift_unknownObjectRelease.
- Values: block flags 0x42000000 (ABI flags: copy/dispose and signature present, not UI).
- Unsure: block body (FUN_10005604c, FUN_1002fc490) and FUN_101016be0 semantics are not in this file.

## 0x100302184 NowPlayingQueueViewController::configureCell:forTVEpisode:
- Trivial thunk: calls FUN_1002fd6e0(self, self); cell and episode arguments are not passed in the decompile.

## Summary

Classes covered (5): NowPlayingQueueControlsView (accessibility shuffle/repeat state, button action destructors), NowPlayingQueueRemainingSongsCell, NowPlayingQueueRepeatCell (each: frame/coder init thunks, rasterize opt-out, text release), NowPlayingQueueAddCell (frame thunk, coder init traps, trait-change handler), NowPlayingQueueViewController (lifecycle, scroll, collection-view delegate and data source, context menus, dealloc and ivar teardown).

Flows seen:
- Lifecycle: viewWillDisappear sets canPresentTooltip = false; viewDidDisappear stops historyRequestController when being dismissed; dealloc removes the up-next tracklist range from the Player's NowPlayingConfiguration before super dealloc.
- Scroll: drag begin stores initialDraggingOffset and sets haptic flag; deceleration rate is set to normal at drag begin and at end of deceleration.
- Collection view: most delegate methods bridge NSIndexPath to Swift IndexPath and forward to FUN_ helpers.
- Context menus: willDisplay clears the stored onEndContextMenuInteraction closure; willEnd registers a completion block with the animator; defersResponseReplacement hops a block onto a MainActor task.
- Accessibility: shuffle and repeat use an optional with a no-value flag byte at +8.
- No UI constants (durations, springs, sizes, colors, fonts) appear in this file.

Most important addresses:
- 0x1002d59bc NowPlayingQueueViewController::dealloc (removes up-next tracklist range from NowPlayingConfiguration)
- 0x1002f9548 NowPlayingQueueViewController::collectionView:willEndContextMenuInteractionWithConfiguration:animator: (block registered with animator)
- 0x1002f92d8 NowPlayingQueueViewController::controller:defersResponseReplacement: (MainActor task launch)
- 0x1002db734 NowPlayingQueueViewController::scrollViewWillBeginDragging: (deceleration rate, drag-start offset, haptic flag)
- 0x1002ef80c NowPlayingQueueViewController::collectionView:targetIndexPathForMove... (current index path not passed on)
- 0x10027b8f4 NowPlayingQueueControlsView::accessibilityShuffleType (optional with no-value flag at +8)
