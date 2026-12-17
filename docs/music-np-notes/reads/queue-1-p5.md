# queue-1-p5 reads (Music.app iOS 27.0.1, Ghidra decompile)

Source: /home/user/ghidra-out/batches/small/queue-1-p5.c (2064 lines, read in full).
Scope: NowPlayingQueueViewController and helpers (CollectionView, CompositionalLayout, CollectionViewDragDropController, NowPlayingQueueCell). CarPlay skipped.
Naming: class/method names come from the "called by" header of each function; anything else is marked inferred.

## 0x1002d5c7c NowPlayingQueueViewController::viewDidLoad

- Does: Calls super viewDidLoad, configures the collection view (layer blending/opacity, delegate, layout, gesture recognizer, cell and supplementary registrations), creates the drag/drop controller, and wires Combine subscriptions and notification observers. Also registers trait-change handlers.
- Fields r/w:
  - w `NowPlayingQueueViewController::wantsPlayingItemHeader` (= `traitCollection.userInterfaceIdiom != 6`).
  - r `NowPlayingQueueViewController::prefetchingController`; w `old_ArtworkPrefetchingController::defaultCatalogMetricsProviding` (set to closure FUN_1002d7758) and `::catalogProviding` (closure FUN_100301cb8).
  - r `NowPlayingQueueViewController::___lazy_storage___collectionView`.
  - w `CompositionalLayout::dataSource` (layout cast from collectionViewLayout, set to `NowPlayingQueueViewController::dataSource`).
  - w `NowPlayingQueueViewController::CollectionView::shouldRecognizePanGestureBlock` (closure FUN_100301cc0); w `::interactiveMovementDidBeginBlock` (closure FUN_100301cc8).
  - r `NowPlayingQueueViewController::dataSource`.
  - w `NowPlayingQueueViewController::dragDropController` (new `CollectionViewDragDropController`; `activeDropContext` initialized; `dragDelegate` and `dropDelegate` set to nil; closure FUN_100301cd0 stored at +0x28; a flag byte at +0x58 set to 1).
  - r/w `NowPlayingQueueViewController::updateContext` (accessed under `_swift_beginAccess`).
  - r/w `NowPlayingQueueViewController::bindings` (array; appended with `Whitetail.Binding` objects).
  - w `NowPlayingQueueViewController::useListeningHistoryObserver` (only if feature flag enabled).
  - w `NowPlayingQueueViewController::applicationCapabilitiesSubscription`, `::sharedListeningCancellable`, `::playerResponseSubscription`.
  - r `NowPlayingQueueViewController::historyRequestController` (passed to FUN_101017fc0).
- Calls out:
  - `_objc_msgSendSuper2("viewDidLoad")` (super call). `FUN_1002fa454(0)` runs first (purpose unknown).
  - `view.layer.setAllowsGroupBlending:NO`, `view.layer.setAllowsGroupOpacity:NO`.
  - Collection view: `setDelegate:`, `FUN_101026180(cv, 1)` (selector unresolved), `setRemembersLastFocusedIndexPath:YES`, `frame`/`setFrame:`, `FUN_101026780(cv, 0x12)` (selector unresolved), `collectionViewLayout`.
  - `view.addSubview:` (collection view). `view.setViewRespectsSystemMinimumLayoutMargins:NO`, `view.setInsetsLayoutMarginsFromSafeArea:NO`.
  - `UILongPressGestureRecognizer` alloc/init (FUN_10101ee40), then `addGestureRecognizer:`.
  - Supplementary registrations (`register(_:forSupplementaryViewOfKind:withReuseIdentifier:)`):
    - SectionHeader: FUN_1006177e0, FUN_10060e8d4, FUN_10060d6dc (reuse id = the class's own reuseIdentifier).
    - SectionHeader with reuse id "PlayingHeader" (FUN_100452290).
    - SectionHeader with reuse id "ControlsHeader" (FUN_10027baa0).
    - SectionFooter with reuse id "SpacingFooter" (FUN_100454940; kind is `UICollectionListLayoutElementKindSectionFooter`).
  - Cell registrations (`register(_:withReuseIdentifier:)`): FUN_10027d924, FUN_100281820, FUN_100280a84, FUN_1005ec010 (last one likely NowPlayingQueueCell, inferred).
  - Traits: `UIViewController.registerForTraitChanges` with four handler closures: thunk_FUN_1002fc9c8 (UITraitPreferredContentSizeCategory), thunk_FUN_1002fcb20 (UITraitAccessibilityContrast), thunk_FUN_1002fcea8 (second trait, type unresolved), FUN_1002fa6d8 (third trait, type unresolved).
  - Combine: `ApplicationCapabilities.Controller.shared` `_capabilities` publisher, `.receive(on:)` main queue, `.sink` (FUN_100301d40). `GroupActivitiesManager._participantsCount` publisher, `.sink` (FUN_100301d48). Player-response publisher `.sink` (FUN_100301d50).
  - Bindings: `Whitetail.Binding(needsInitialConfiguration:configurationBlock:)` with closures FUN_100301d14, FUN_100301d1c, FUN_100301d24, thunk_FUN_100301d24. A `KeyValueObservationTrigger` observes the collection view via a key path (key path DAT_1010ff208, unresolved).
  - `ApplicationCapabilities.NotificationNames.subscriptionDidChange` (notification name, used by a binding).
  - Feature flag: `FeatureFlags.isEnabled` on `Feature` enum case at `&Feature.O0A0ON` (FUN_1000288a0 supplies the flag key). If enabled: `NotificationObserver(name:object:dispatchOnMainThread:usesLocalNotificationCenter:handler:)` with dispatchOnMainThread=true, usesLocal=false, handler FUN_100301d58.
  - `GroupActivitiesManager` and `historyRequestController` touched (FUN_100009860 / FUN_10036e818 are `_swift_once` initializers).
  - `FUN_1002d3678()` (collection view lazy getter), `FUN_10102a580(…, prefetchingController)` (prefetch wiring), `FUN_1002ed3bc(0)`, `FUN_1002e5220(0)`, `FUN_1002d600` (closure retain/release helper).
  - Drag/drop helpers: FUN_100320728, FUN_10032082c, FUN_10031c094, FUN_10031c2d0.
  - Main-queue dispatch: `OS_dispatch_queue.main`, `async(group:qos:flags:execute:)` with QoS unspecified; the block captures self (block flags word 0x42000000 is Block ABI, not UI).
  - `UICollectionViewDiffableDataSource` snapshot access (FUN_1002fffa4 / FUN_100027454 / FUN_1000f5e60 are generic Swift helpers).
  - Trait registration arrays built with `UITraitChangeRegistration` descriptors.
- Values:
  - UIUserInterfaceIdiom raw value 6 (excluded from `wantsPlayingItemHeader`; enum case not resolved, inferred vision idiom).
  - Booleans: `setRemembersLastFocusedIndexPath:1`, `FUN_101026180(...,1)`, `setAllowsGroupBlending:0`, `setAllowsGroupOpacity:0`, `setViewRespectsSystemMinimumLayoutMargins:0`, `setInsetsLayoutMarginsFromSafeArea:0`.
  - Selector-arg constant `0x12` (18) to FUN_101026780 (meaning unknown).
  - Reuse-identifier string literals (Swift small strings): "PlayingHeader", "ControlsHeader", "SpacingFooter".
  - Frame: `setFrame_` receives caller-supplied params (no literal).
  - Trait enum raw values 2 and 4 (in trait-definition arrays for the two unnamed registrations).
  - Block flags 0x42000000 (Block ABI).
  - Initial `currentSection` is not set here (done in viewDidAppear).
- Unsure:
  - Meaning of FUN_101026180 / FUN_101026780 selectors, FUN_1002fa454, FUN_1002ed3bc, FUN_1002e5220.
  - Types of the two unnamed trait registrations (thunk_FUN_1002fcea8, FUN_1002fa6d8).
  - Key path behind DAT_1010ff208 and the object called through DAT_1014d28b8 vtable +0x1c8 (`_swift_once` at DAT_101430cf8).
  - Exact meaning of the Feature enum case (feature name not resolved).

## 0x1002da85c NowPlayingQueueViewController::viewDidAppear:

- Does: Calls super viewDidAppear:(BOOL). On first appearance only, sets `currentSection` to 3, calls FUN_1002d47a0 with the previous section value, and sets `didAppearOnce`. Then always calls FUN_1002da8d8.
- Fields r/w: r/w `NowPlayingQueueViewController::didAppearOnce` (bit 0 of a byte); r/w `::currentSection` (1-byte enum).
- Calls out: `_objc_msgSendSuper2("viewDidAppear:")`, `FUN_1002fa454(0)`, `FUN_1002d47a0(prevSection)` (purpose unknown), `FUN_1002da8d8()` (purpose unknown).
- Values: `currentSection = 3` on first appear (enum raw 3; the section meaning is inferred as "Up Next", see scroll notes).
- Unsure: FUN_1002d47a0 and FUN_1002da8d8 bodies are not in this file.

## 0x1002dc178 NowPlayingQueueViewController::(helper of viewSafeAreaInsetsDidChange; FUN_1002dc178)

- Does: Computes the collection view's bottom content inset from `upNextSectionMinY` (plus empty-state height and an optional header height) and the safe-area insets, then applies `setContentInset:` and a scroll-indicator inset (FUN_10102aea0). Also looks up visible decoration views of a kind and casts the first one to a class (FUN_1002e1510).
- Fields r/w: r `::upNextSectionMinY` (Double); r `::needsEmptyState`; w `::previousContentSize` (zeroed when bit 0 of param_5 is set); r `::bottomContentInset` (Double); r `::___lazy_storage___collectionView`.
- Calls out: FUN_1002d56f0 (empty-state view, inferred), `objc_stub::frame`, `CGRectGetHeight` (x2), `FUN_1002ed3bc(3)` (header height, inferred), FUN_1002d3678 (collection view getter), `objc_stub::safeAreaInsets`, `objc_stub::contentInset`, `setContentInset:(0,0,dVar9,0)`, FUN_10102aea0 (inferred scroll-indicator inset setter), FUN_100454234 (class ref for the supplementary view type), `_visibleDecorationViewsOfKind:` (kind via reuse id bridge), `_swift_dynamicCast`, FUN_1002e1510.
- Values:
  - Clamp to 0.0 (`if (0.0 < dVar11)`).
  - `FUN_1002ed3bc(3)` argument 3 (layout section kind, inferred).
  - Insets are 0 on the top, left and right sides.
  - Return value is `ID` from the dynamic cast path (0 when not cast).
- Unsure: What param_3 is (likely a safe-area top inset, inferred); meanings of FUN_1002d56f0, FUN_1002ed3bc, FUN_10102aea0, FUN_1002e1510.

## 0x1002d3678 NowPlayingQueueViewController::collectionView (lazy getter; FUN_1002d3678)

- Does: Returns `___lazy_storage___collectionView`; creates it through FUN_1002d36dc if nil and stores it.
- Fields r/w: r/w `NowPlayingQueueViewController::___lazy_storage___collectionView`.
- Calls out: FUN_1002d36dc (creator; body not in this file).
- Values: none.
- Unsure: Creation body not here.

## 0x1002dac98 NowPlayingQueueViewController::viewDidLayoutSubviews

- Does: Calls super viewDidLayoutSubviews. If `view.bounds` differs from `lastSeenBounds`, stores the new bounds, and when `needsEmptyState` is set calls FUN_1002dadf0(1). Returns the result of that call (0 otherwise).
- Fields r/w: w `::lastSeenBounds` (four Doubles); r `::needsEmptyState`; r `view`.
- Calls out: `_objc_msgSendSuper2("viewDidLayoutSubviews")`, `objc_stub::view`, `objc_stub::bounds`, `_CGRectEqualToRect`, FUN_1002dadf0(1), FUN_1002fa454(0).
- Values: argument 1 to FUN_1002dadf0 (enabled flag, inferred).
- Unsure: FUN_1002dadf0 body not here.

## 0x1002db46c NowPlayingQueueViewController::handleLongPress:

- Does: Handles the long-press gesture by switching on its state. Began (1) hit-tests the collection view for an index path and runs an item action (FUN_101018020). Changed (2) forwards the touch location to FUN_10102f8c0 (interactive movement update, inferred). Ended (3) calls FUN_10101bae0 (end movement, inferred). Any other state goes to FUN_101018780 (cancel, inferred).
- Fields r/w: r `::___lazy_storage___collectionView`; r `::dataSource` (via the diffable data source witness at +0x20).
- Calls out: `objc_stub::state`, `objc_stub::view`, `objc_stub::locationInView:`, FUN_10101d760 (`indexPathForItemAtPoint:`, inferred), `IndexPath._bridgeToObjectiveC`, FUN_101018020, FUN_10102f8c0, FUN_10101bae0, FUN_101018780, FUN_1002d3678.
- Values: UIGestureRecognizerState raw values: 1 = began, 2 = changed, 3 = ended (others implied by else branch: possible/cancelled/failed).
- Unsure: The `began` branch bridges the lazy collectionView slot into IndexPath, which looks like a decompile mismatch; meaning of FUN_101018020 and FUN_10101bae0.

## 0x1002db7d4 NowPlayingQueueViewController::scrollViewDidScroll:

- Does: Syncs the scroll position to the delegate (NowPlayingViewController) and controls: sets `MusicNowPlayingControlsViewController::artworkTopOffset = upNextSectionMinY - param_2` when the delegate mode allows it (and calls FUN_1001b4994 if it changed). Updates `currentSection` from the scroll offset (unless `updateContext` flag is set), and drives a haptic when the distance crosses a threshold. Calls FUN_1002dadf0(0) when `needsEmptyState` is set.
- Fields r/w:
  - w `MusicNowPlayingControlsViewController::artworkTopOffset` (on `NowPlayingViewController::controlsViewController`).
  - r `NowPlayingViewController::mode` (top bits checked, `>>0x3e`); r `::controlsViewController`; r weak `NowPlayingQueueViewController::delegate`.
  - r `::upNextSectionMinY`; r `::initialDraggingOffset` (y at +8).
  - r/w `::currentSection`; r `::updateContext` (flag byte at +8).
  - r/w `::shouldPlayHapticFeedback` (byte); r `::feedbackGenerator`; r `::needsEmptyState`; r `::___lazy_storage___collectionView`.
- Calls out: `_swift_unknownObjectWeakLoadStrong(delegate)`, `_swift_unknownObjectRelease`, `objc_stub::contentOffset`, `objc_stub::frame`, FUN_10101f9e0 (controls state check, inferred), FUN_1001b4994 (controls layout update, inferred), FUN_1002d47a0 (section change, inferred), FUN_10101d600 (feedback generator impact, inferred), `_CGRectGetHeight`, `_swift_once(&DAT_10142efd8, FUN_1002db710)`, FUN_1002dadf0(0).
- Values:
  - `currentSection = 0` when offset is below `upNextSectionMinY`, else `3`.
  - Haptic threshold: global Double DAT_10142efe0 (value not in this file). Haptic fires when distance >= threshold and `shouldPlayHapticFeedback` is set, then clears the flag; the flag is re-armed when distance drops below.
  - `param_2` (Double) is subtracted from `upNextSectionMinY` (inferred: scroll content offset y).
- Unsure: Exact names of FUN_10101f9e0, FUN_1001b4994, FUN_1002d47a0; what `mode >> 0x3e` encodes; DAT_10142efe0 value.

## 0x1002dbadc NowPlayingQueueViewController::scrollViewWillEndDragging:withVelocity:targetContentOffset:

- Does: Adjusts the target content offset (pointer param_6) to snap to the Up Next boundary (`upNextSectionMinY`) using approximate equality comparisons, adding a header height from FUN_1002ed3bc(1) when `wantsPlayingItemHeader` is set. If no adjustment was needed, sets the scroll view deceleration rate to fast.
- Fields r/w: r `::upNextSectionMinY`; r `::initialDraggingOffset` (x and y); r `::updateContext` (flag); r `::wantsPlayingItemHeader`; r `::___lazy_storage___collectionView`; w target offset (param_6 y).
- Calls out: `_swift_once(&DAT_10142efd8, FUN_1002db710)`, `objc_stub::contentOffset`, `objc_stub::frame`, `CGRectGetHeight` (x several), MediaCoreUI approximate-comparison witnesses (`ApproximatelyEquatable` ==/!=, `ApproximatelyComparable` </>), FUN_1000f3d7c (CGPoint approx-equatable witness), FUN_1002ed3bc(1), FUN_1002d3678, `objc_stub::FUN_1010278a0(scrollView, UIScrollViewDecelerationRateFast)` (inferred `setDecelerationRate:`).
- Values:
  - `UIScrollViewDecelerationRateFast` (named constant).
  - Comparisons against 0.0 and DAT_10142efe0 (same threshold as scrollViewDidScroll).
  - Header height argument 1 to FUN_1002ed3bc.
  - Approx-equal tolerance lives in MediaCoreUI (value not in file).
- Unsure: Exact snapping rules (which bound wins in each branch); FUN_1000f3d7c identity; tolerance.

## 0x1002fd518 NowPlayingQueueViewController::configureCell:forSong:

- Does: Configures a NowPlayingQueueCell from a song (`param_2`, inferred MPModelSong). Sets title from `song.title` (nil-safe), sets subtitle to `song.preferredBylineAttribution(with:from:)` (empty array, nil radio station), updates accessibility layout from `preferredContentSizeCategory.isAccessibilityCategory`, and sets `isExplicit` from FUN_10101fd60 then refreshes via FUN_1005e9f10.
- Fields r/w: w `NowPlayingQueueCell::title`, `::subtitle`, `::isExplicit` (Bool); r `traitCollection.preferredContentSizeCategory`.
- Calls out: `objc_stub::title`, `objc_stub::traitCollection`, `objc_stub::preferredContentSizeCategory`, `UIContentSizeCategory.isAccessibilityCategory` (`...isAccessibilityCategory` getter), `MPModelSong.preferredBylineAttribution(with:from:)`, FUN_1005e99f0, FUN_1001d101c (subtitle assign), FUN_1005eb8ec (accessibility layout, inferred), FUN_1005e9f10 (explicit refresh, inferred), FUN_10101fd60 (explicit flag, inferred).
- Values: no numeric UI constants. Empty array literal (`_StaticArrayStorage`) and nil radio station.
- Unsure: Whether param_2 is strictly MPModelSong; purpose of FUN_1005eb8ec and FUN_1005e9f10.

## 0x1002fd894 NowPlayingQueueViewController::collectionView:willDisplayCell:forItemAtIndexPath:

- Does: Before a cell is shown, looks up the diffable item for the index path (returns early if none), sets artwork from the model (MPModelSong / MPModelMovie / MPModelTVEpisode, else trap), sets the badge artwork from the tracklist item when the item is case 1, clears the cell background, and if the reorder closure (DAT_101435168) returns true, sets `UICollectionViewListCell.accessories` to a reorder accessory.
- Fields r/w: w `NowPlayingQueueCell::artwork`; w `::badgeArtworkCatalog`; w `NowPlayingQueueCell::artworkContainerView`.`badgeArtworkCatalog` (nested class field); r `NowPlayingQueueViewController::dataSource`, `::___lazy_storage___collectionView`.
- Calls out: `UICollectionViewDiffableDataSource.itemIdentifier(for:)`, FUN_1002ffac4 (item unwrap, inferred), FUN_1004518c8 (model object for item), `_swift_dynamicCastObjCClass` to MPModelSong, MPModelMovie, MPModelTVEpisode, `objc_stub::artworkCatalog`, FUN_1005e9e14, `_swift_getEnumCaseMultiPayload`, `objc_stub::tracklist`, FUN_10101b300, `itemAtIndexPath:`, FUN_1005ec50c (badge set, inferred), FUN_101017c80 (tracklist item lookup, inferred), `MusicAttributionMetadata.artworkCatalog` / `.placeholderArtworkCatalog`, FUN_101017e20 (cell content view getter, inferred), `UIColor.clearColor`, `objc_stub::setBackgroundColor:`, FUN_1002d3678, DAT_101435168 closure (reorder predicate), `UICellAccessory.reorder(displayed:options:)`, `ReorderOptions.init`, `LayoutDimension.custom`, `DisplayedState.always`, `UICollectionViewListCell.accessories` setter, FUN_10056a218, FUN_10056ba08, FUN_100301d98 (release helper).
- Values:
  - `DisplayedState.always`.
  - `LayoutDimension.custom(28.0)` (bits 0x403c000000000000 = 28.0 CGFloat).
  - ReorderOptions: isHidden = nil (raw 2), tintColor = nil (0), showsVerticalSeparator = nil (raw 2) (inferred: Optional Bool encoding 2 = nil).
  - Enum tag checks: `== 1` means empty item, `== 1` in multi-payload check means the track/tracklist case.
  - Background: `UIColor.clear`.
- Unsure: Exact predicate DAT_101435168; FUN_1005ec50c args; FUN_10056a218 / FUN_10056ba08 purpose; that the Optional encoding for ReorderOptions fields is nil.

## 0x1002fe0a4 NowPlayingQueueViewController::collectionView:willDisplaySupplementaryView:forElementKind:atIndexPath:

- Does: If the supplementary view is of the expected class (FUN_100454234 type), calls FUN_1002e1510 and returns. Otherwise reads the diffable snapshot's section identifiers, computes a section value from the trait-collection bool, and if the view's section matches and `needsEmptyState` is set, calls FUN_1002dadf0(1).
- Fields r/w: r `NowPlayingQueueViewController::dataSource`; r `::needsEmptyState`.
- Calls out: FUN_100454234 (type), `_swift_dynamicCastClass`, `objc_stub::traitCollection`, FUN_100039dfc (trait value, inferred), FUN_100039e50, `UITraitCollection` subscript (bool result), `UICollectionViewDiffableDataSource.snapshot`, `NSDiffableDataSourceSnapshot.sectionIdentifiers`, thunk_FUN_10087e114 (section lookup, inferred), `IndexPath.section`, FUN_1002e1510, FUN_1002dadf0(1).
- Values: section argument 5 (trait bool false) or 3 (true); section compared to 1 (excluded). Raw enum values, meanings unknown.
- Unsure: What the trait bool is; what sections 1, 3, 5 mean.

## 0x1002ef6b0 NowPlayingQueueViewController::collectionView:targetContentOffsetForProposedContentOffset: (inferred name)

- Does: Returns the content offset to use. If the scroll view is a CollectionView and either interactive movement is off or `upNextSectionMinY <= proposed y`, returns the proposed offset (unless `updateContext` flag is set, then the current offset). If interactive movement is on and `upNextSectionMinY > proposed y`, returns (0,0) when `currentSection == 3`, else the current offset.
- Fields r/w: r `CollectionView::hasInteractiveMovement`; r `::upNextSectionMinY`; r `::updateContext` (flag, via `_swift_beginAccess`); r `::currentSection`.
- Calls out: FUN_1004530a0 (CollectionView class ref), `_swift_dynamicCastClass`, `_swift_beginAccess`, `objc_stub::contentOffset`.
- Values: section raw 3 check; returns CGPoint (0,0) in one branch.
- Unsure: Whether param_2 is the proposed y (inferred).

## 0x10007a9f4 NowPlayingQueueViewController::collectionView:targetIndexPathForMoveOfItemFromOriginalIndexPath:atCurrentIndexPath:toProposedIndexPath: (inferred name)

- Does: Picks the target index path for an interactive move. If there is no drag/drop context, uses the default context and the proposed path. Otherwise reads the active drop context; if the destination section's identifier byte is 0, returns IndexPath(item 0, section). Otherwise checks the item at the proposed path: if it is case 1 (track) and `tracklist.reorderCommand` exists, calls `limitedDisplayIndexPathForMovingIndexPath:toProprosedIndexPath:` and returns that. Otherwise returns the proposed path.
- Fields r/w: r `NowPlayingQueueViewController::dragDropController` and `CollectionViewDragDropController::activeDropContext`; r `::dataSource`; r `objc_stub::tracklist` / `reorderCommand`.
- Calls out: FUN_100112ac4 (activeDropContext access, inferred), `_swift_beginAccess`, FUN_10032082c (context type), `IndexPath.init(item:section:)`, `IndexPath.section`, `UICollectionViewDiffableDataSource.snapshot`, `NSDiffableDataSourceSnapshot.sectionIdentifiers`, `UICollectionViewDiffableDataSource.itemIdentifier(for:)`, `UICollectionViewDiffableDataSource.indexPath(for:)`, `objc_stub::reorderCommand`, `objc_stub::limitedDisplayIndexPathForMovingIndexPath:toProprosedIndexPath:`, `_swift_storeEnumTagMultiPayload`, `_swift_getEnumCaseMultiPayload`, FUN_100301d98.
- Values: section identifier byte 0 selects the item-0 fallback; enum tag 1 = track case.
- Unsure: Meaning of section byte values; what the active drop context carries.

## 0x10007c134 NowPlayingQueueViewController::collectionView:shouldSelectItemAtIndexPath: (inferred name)

- Does: Returns whether the item at the index path can be selected. Default true. If the item exists, is selectable (FUN_100451a10), and its cell is a NowPlayingQueueCell, returns `!isDisabled`. If the cell is missing or not the expected class, returns false.
- Fields r: r `NowPlayingQueueViewController::dataSource`; r `NowPlayingQueueCell::isDisabled`.
- Calls out: `UICollectionViewDiffableDataSource.itemIdentifier(for:)`, FUN_1002ffac4, FUN_100451a10 (selectable predicate, inferred), IndexPath bridge, `objc_stub::cellForItemAtIndexPath:`, FUN_1005ec010 (cell class), `_swift_dynamicCastClass`, FUN_100301d98.
- Values: returns Bool (1 = selectable).
- Unsure: FUN_100451a10 body not here.

## Summary

Classes covered:
- NowPlayingQueueViewController (lifecycle, scrolling, layout insets, selection, reorder)
- NowPlayingQueueViewController::CollectionView (interactive movement and pan blocks, hasInteractiveMovement)
- CompositionalLayout (dataSource pointer set in viewDidLoad)
- CollectionViewDragDropController (created in viewDidLoad; activeDropContext used in move targeting)
- NowPlayingQueueCell (title, subtitle, isExplicit, artwork, badge, isDisabled, reorder accessory)
- old_ArtworkPrefetchingController (catalog and metrics closure slots)
- NowPlayingViewController and MusicNowPlayingControlsViewController (mode, controlsViewController, artworkTopOffset; touched by scroll)

Flows seen:
1. Setup: viewDidLoad registers cells and supplementary views (reuse ids "PlayingHeader", "ControlsHeader", "SpacingFooter"), wires gestures, drag/drop, Combine subscriptions and trait handlers.
2. First appearance: viewDidAppear sets `currentSection = 3` (inferred Up Next) and marks didAppearOnce.
3. Scroll: scrollViewDidScroll sets `currentSection` to 0 or 3 by comparing offset to `upNextSectionMinY`, updates controls `artworkTopOffset`, and fires haptics at DAT_10142efe0.
4. Drag end: scrollViewWillEndDragging snaps the target offset to Up Next (with optional header height) or sets fast deceleration.
5. Layout: viewDidLayoutSubviews and the insets helper recompute the bottom content inset.
6. Cell display: willDisplayCell sets artwork and badge, and attaches a reorder accessory (`.always`, custom width 28.0) when the predicate allows.
7. Move and selection gating: move target resolution uses the drag context and tracklist reorderCommand; shouldSelect returns false only for selectable disabled cells.

Most important addresses:
- 0x1002d5c7c (viewDidLoad: full setup)
- 0x1002db7d4 (scrollViewDidScroll: section, controls offset, haptics)
- 0x1002dbadc (scrollViewWillEndDragging: snap and deceleration)
- 0x1002fd894 (willDisplayCell: artwork, badge, reorder accessory)
- 0x10007a9f4 (move target index path logic)
- 0x1002dc178 (content inset helper for viewSafeAreaInsetsDidChange)
