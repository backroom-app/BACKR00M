# queue-2

Source: /home/user/ghidra-out/batches/queue-2.c (6050 lines). Notes are in file order. "inferred" marks interpretation beyond what the code shows.

## 0x1002efb04 NowPlayingQueueViewController tap handler (FUN_1002efb04)
- Does: handles a tap on a queue cell (called from `collectionView:didSelectItemAtIndexPath:`). It returns 0 early if `_playerResponse` is nil. It resolves the tapped item from the diffable data source and branches on the item's enum case and on the section kind. One branch collects the song/video/track items of a section into an array and hands them to the weak `delegate` (playback from this point, inferred). Another branch builds `Player.InsertCommand` / `Player.ChangeCommand` / `Player.PlaybackCommand` values and dispatches them in a Swift `Task` (inferred: Up Next insert or play-next). A third path shows the subscription upsell when `ApplicationCapabilities.shared` reports a gated state (inferred).
- Fields: r `_playerResponse`, `dataSource`, `upNextSectionMinY`, `currentSection`, `delegate`. w `currentSection` (set to 3 in two branches).
- Calls out: `UICollectionViewDiffableDataSource.itemIdentifier(for:)` and `snapshot(for:)`, `NSDiffableDataSourceSectionSnapshot.items`, `sectionIdentifiers`, `IndexPath.section`, `IndexPath._bridgeToObjectiveC`, `OrderedSet(_uniqueElements:)`, `SubscriptionUpsellPresenter.present(for:)` (`Placement`), `ApplicationCapabilities.shared`, `PlaybackIntentDescriptor.intent`, `Player.InsertCommand`, `Player.ChangeCommand`, `Player.PlaybackCommand`, `_swift_task_create`, `MusicKit.Song`, `MusicKit.Video`, `MusicKit.Track`, `MPModelSong` cast. objc stubs: `itemAtIndexPath:`, `tracklist`, `metadataObject`, `innermostModelObject`, `objc_stub::FUN_10101aea0(collectionView, indexPath, 1)` (inferred: deselectItem animated). `objc_stub::FUN_101027320(view, 0, upNextSectionMinY, 1 or 0)` (inferred: scroll to offset, animated flag 1 in one branch and 0 in the other). Music.app FUN_ calls: FUN_100005760 (metadata lookup), FUN_1002ee974, FUN_1002ffac4, FUN_100455014, FUN_100301d98 (release), FUN_1002d3678 (inferred: get the Up Next scroll/collection target), FUN_1002d47a0 (inferred: section-change side effect), FUN_100734844 (delegate play call), FUN_100300660 (completion closure), FUN_1001e0a64, FUN_100008748, FUN_10000803c, FUN_100114a24, FUN_100068cb4, FUN_10030055c, FUN_1009a2b14.
- Values: `currentSection = 3`. Enum tests on section: `< 2` (0 and 1 handled), `== 2` (snapshot section 2 used). `_swift_task_create` flags `0x1c00` (with `uVar & 0xff` added as priority byte; inferred TaskPriority/QoS byte). Payload counts stored: `0x48`/`0x70`-byte boxes with fields 4, 2, 1, 6.
- Unsure: which `Player` command goes where, the exact meaning of section values 0, 1, 2, 3, and the exact target of the `FUN_1002d3678` view.

## 0x1002fe2a8 (FUN_1002fe2a8)
- Does: handles `collectionView:willPerformPreviewActionForMenuWithConfiguration:animator:`. It reads the item identifier from the configuration identifier, dynamic-casts it to the queue item type, and runs a check (`FUN_1002ee16c`). If the check passes it captures a weak `self` and the item into a closure, wraps it in a stack block (`FUN_100300374` / `FUN_10005604c`), and passes that block to the animator (`objc_stub::FUN_101016b00`, inferred: `addCompletion`). Otherwise it calls `objc_stub::FUN_10102a300(animator, 0)` (inferred: complete with nil).
- Fields: none read directly (weak self stored through `_swift_unknownObjectWeakInit`).
- Calls out: `IndexPath` metadata (`_$s10Foundation9IndexPathVMa`), `objc_stub::identifier`, `_swift_dynamicCast`, `__Block_copy`/`__Block_release`, `_swift_allocObject`.
- Values: block descriptor flags `0x42000000` (ABI, ignore).
- Unsure: what `FUN_1002ee16c` checks (inferred: item is playable or previewable).

## 0x1002fe560 NowPlayingQueueViewController contextMenuConfigurationForItemAtIndexPath:point: (FUN_1002fe560)
- Does: builds a `UIContextMenuConfiguration` for a queue item. It returns nil if the data source yields a section-kind item with no model, or if there is no innermost model object (`FUN_1004518c8` / `objc_stub::innermostModelObject`). Otherwise it creates a `MusicKitInternal.GenericItem` from the MPModelObject, a `MetricsEvent.Page` and `MetricsReportingContext` for analytics, and a `ContextMenuPreview.ViewModel`. It then calls `+[UIContextMenuConfiguration configurationWithIdentifier:previewProvider:actionProvider:]` (`objc_stub::FUN_1010192a0`) with two stack blocks (`FUN_1002ff514`, `FUN_1002ffb24` through `FUN_100909710` / `FUN_100909758`).
- Fields: r `dataSource`. Reads group-activity state via `GroupActivitiesManager.shared` (`hasJoined`, `participantsCount`, a `maxParticipantsCount` static). Writes the view model struct fields (participant count, hasJoined bool, maxParticipants value) into the view model.
- Calls out: `MetricsReportingController.shared`, `MetricsEvent.Page(pageIdentifier:pageType:pageURL:...)`, `UIApplication.sharedApplication`, `FUN_100304bec` (inferred: current delegate or responder, protocol-conformance checked against a Swift protocol descriptor), `FUN_100930f74` (inferred: URL or action value), `FUN_100112ac4`, `FUN_100194c70`, `FUN_100223e98`, `_swift_conformsToProtocol2`, `_swift_beginAccess`, `_swift_once`.
- Values: Metrics page string literals decoded from the constants: pageIdentifier `"UpNext"` (6 bytes), pageType `"NowPlaying"` (10 bytes) (inferred argument order from the Swift mangling). Constant payload fields written: `[+0x18]=6`, `[+0x0]=0`, a `Bool` byte (from group activity `hasJoined`), an `Int` (participant count) and a `UInt`.
- Unsure: the exact meaning of `FUN_100930f74` return values and of the `-0x18/-0x10/-0x8/-0x20` tag writes (inferred: enum case tags of a Swift Actions option set).

## 0x1002f88cc (FUN_1002f88cc)
- Does: `collectionView:previewForHighlightingContextMenuWithConfiguration:`. It resolves the item identifier from the configuration identifier, then fetches the cell with `cellForItemAtIndexPath:`. If the item's enum case is 0 or 1 (non-section item), it creates a `UIPreviewParameters` with a clear background and returns a `UITargetedPreview(view: cell, parameters:)`. Otherwise it returns nil.
- Fields: r `dataSource`.
- Calls out: `UIPreviewParameters.init`, `setBackgroundColor:` with `UIColor.clearColor`, `UITargetedPreview.init(view:parameters:)` (`objc_stub::FUN_10101f120`), `cellForItemAtIndexPath:`, `identifier`.
- Values: background color `UIColor.clear`. No insets, radii or durations.
- Unsure: which enum cases map to which section kinds.

## 0x1001f84d0 (FUN_1001f84d0)
- Does: a bridge helper that creates a Swift `Task` on the executor of `param_5`. If `param_2` (a string) is nonzero it converts the string to a C string (`FUN_1000664e4`, `utf8CString`) and creates a task with a 7-byte stack payload; otherwise it creates a task with a heap context. The task runs under the default executor (`unownedExecutor`) from `param_5 + 0x10`.
- Fields: r `param_5 + 0x10` (executor object), `param_5 + 0x18`.
- Calls out: `_swift_task_create` (flags `0x1c00`), `_swift_allocObject`, `__sScA15unownedExecutorScevgTj`, `FUN_1000664e4` (release).
- Values: flags `0x1c00`, payload `0x7` (task-continuation marker), `0x20` box size.
- Unsure: the Swift caller (`controller:defersResponseReplacement:`) and what the task does.

## 0x100452290 (FUN_100452290)
- Does: trivial getter returning one class reference (`0x1013fb020`, via `_objc_opt_self`). Inferred: class object used by `PlayingHeaderView`.

## 0x100451d28 NowPlayingQueueViewController.PlayingHeaderView initWithFrame: (FUN_100451d28)
- Does: initializes `PlayingHeaderView`. It zeroes the `didUpdateAttributes` closure, creates a `UIView` for autolayout as `footer` (MusicUtilities `forAutolayout`), sets its insets to `UIEdgeInsetsZero` (`objc_stub::FUN_101028e20`), calls `[super initWithFrame:]`, adds `footer` as a subview, and activates three constraints: footer bottom = self bottom, footer leading = self leading, footer trailing = self trailing. It then calls `FUN_100452110(0)` and registers for trait changes on `UITraitAccessibilityContrast` with handler `FUN_100454fec`.
- Fields: w `didUpdateAttributes` (2 words), `footer`. r `footer`.
- Calls out: `UIView.forAutolayout`, `addSubview:`, `bottomAnchor`, `leadingAnchor`, `trailingAnchor`, `constraintEqualToAnchor:`, `NSLayoutConstraint.activateConstraints:` (`objc_stub::activateConstraints:`), `UIView.registerForTraitChanges`, `UITraitAccessibilityContrast`, `_objc_msgSendSuper2 initWithFrame:`.
- Values: constraint constants are the default 0 (no top, no height). Edge insets are `UIEdgeInsetsZero`. Trait changes are observed for accessibility contrast.
- Unsure: what `FUN_100452110` configures (inferred: header content/layout setup).

## 0x1004522b4 CollectionView::dealloc (FUN_1004522b4)
- Does: `CollectionView` deinit. If `interactiveMovementDidEndBlock` is set, it copies the closure and dispatches it asynchronously to `DispatchQueue.main` (`qos: unspecified`, default work-item flags) through a stack block. It then calls `[super dealloc]` on the superclass returned by `FUN_1004530a0`.
- Fields: r `interactiveMovementDidEndBlock` (closure, 2 words).
- Calls out: `DispatchQueue.main`, `DispatchQoS.unspecified`, `DispatchQueue.async(group:qos:flags:execute:)`, `Set` init (`SetAlgebra`), `__Block_copy`/`__Block_release`, `_objc_msgSendSuper2 dealloc`. Music.app FUN_: `FUN_10004d6c4` (block body), `FUN_1004530a0` (superclass ref), `FUN_100454fa4`, `FUN_100027454`, `FUN_10002d600` (release closure), `FUN_100033874` (retain closure).
- Values: none concrete (block flags `0x42000000` are ABI).

## 0x1004527b8 CollectionView beginInteractiveMovementForItemAtIndexPath: (FUN_1004527b8)
- Does: calls super's `beginInteractiveMovementForItemAtIndexPath:`, sets `hasInteractiveMovement = true`, calls `FUN_10045269c` with the old flag value (inferred: change handler), then calls `interactiveMovementDidBeginBlock` if set. Returns the super result.
- Fields: r/w `hasInteractiveMovement` (Bool, set to 1), r `interactiveMovementDidBeginBlock`.
- Calls out: `IndexPath._bridgeToObjectiveC`, `_objc_msgSendSuper2`.
- Values: Bool `1`.

## 0x100452960 CollectionView endInteractiveMovement (FUN_100452960)
- Does: calls super's `endInteractiveMovement`, then dispatches a closure (`FUN_1004558b4`, capturing `self`) to `DispatchQueue.main` with `qos: unspecified`. Inferred: runs `interactiveMovementCompletionHandlers`.
- Calls out: same Dispatch helpers as the dealloc path (`FUN_100454fa4`, `FUN_100027454`), `__Block_copy`/`__Block_release`, `_objc_msgSendSuper2 endInteractiveMovement`.
- Values: none concrete.

## 0x100452d34 CollectionView cancelInteractiveMovement (FUN_100452d34)
- Does: sets `hasInteractiveMovement = false`, calls `FUN_10045269c` with the old value (inferred: change handler), calls super `cancelInteractiveMovement`, then calls `interactiveMovementDidEndBlock` if set.
- Fields: w `hasInteractiveMovement` (0), r `interactiveMovementDidEndBlock`.
- Values: Bool `0`.

## 0x1004530a0 (FUN_1004530a0)
- Does: trivial getter returning the superclass metadata/object `0x1013fb118` (via `_objc_opt_self`). Inferred: `UICollectionView`.

## 0x100452fc0 CollectionView initWithCoder: (FUN_100452fc0)
- Does: zeroes the closure slots `interactiveMovementDidBeginBlock`, `interactiveMovementDidEndBlock`, `shouldRecognizePanGestureBlock` (2 words each), sets `interactiveMovementCompletionHandlers` to the empty array storage, sets `hasInteractiveMovement = false`, then calls super `initWithCoder:`.
- Fields: w the three closure slots, `interactiveMovementCompletionHandlers`, `hasInteractiveMovement` (0).
- Values: Bool `0`.

## 0x100453dfc AutoPlayBackgroundView initWithFrame: (FUN_100453dfc)
- Does: builds the AutoPlay background. It creates a vertical `MusicCoreUI.Gradient` with two `UIColor.black` stops: alpha `0x3fb999999999999a` (= 0.1) and alpha `0` (locations and interpolations are nil). It wraps the gradient in `MusicCoreUI.Gradient.View` and stores it in `backgroundView`. It calls super `initWithFrame:`, adds `backgroundView` as a subview, and activates constraints.
- Fields: w `backgroundView` (gradient view). r `backgroundView`.
- Calls out: `UIColor.black`, `colorWithAlphaComponent:`, `MusicCoreUI.Gradient.vertical(colors:locations:interpolations:)`, `Gradient.View.init(configuration:)`, `UIView.forAutolayout`, `addSubview:`, `leadingAnchor`/`trailingAnchor`/`topAnchor`/`bottomAnchor`, `constraintEqualToAnchor:`, `NSLayoutConstraint.activateConstraints:`. Music.app FUN_: `FUN_100454234` (inferred: init setup), `FUN_10101cfe0`, `FUN_101019860`, `FUN_101030420`, `FUN_1010198e0`.
- Values: gradient top alpha 0.1 (`0x3fb999999999999a`), bottom alpha 0. Vertical gradient, no explicit locations. Constraint set: leading, trailing, top equal to self (constant 0). A height-style constraint with constant `0x4062c00000000000` = 150.0 (double) and a float `0x443b8000` = 748.0, which is inferred to be a constraint priority. Bottom constraint built with `FUN_1010198e0`. Constraint block tag values `0x0b` (11) and `5`.
- Unsure: whether `FUN_1010198e0` is equal or less-than-or-equal, and whether the 150 pt constant is a height or a bottom offset.

## 0x1004556a0 AutoPlayBackgroundView initWithCoder: (FUN_1004556a0)
- Does: same gradient setup as `initWithFrame:` (black alpha 0.1 to alpha 0, vertical, into `backgroundView`), then hits `fatalError` at `Music/NowPlayingQueueViewController+Extras.swift`, line 0x30 (48).
- Values: gradient stops as above; file/line from the assertion literal.

## 0x1004542a0 NowPlayingQueueFooterView initWithFrame: (FUN_1004542a0)
- Does: zeroes `___lazy_storage___topPaddingConstraint` and `___lazy_storage___bottomPaddingConstraint`. It creates a `UIView` `separator` for autolayout, sets `translatesAutoresizingMaskIntoConstraints = false` and `backgroundColor` from global `DAT_1014d2db0` (lazy once, `FUN_1005c46fc`). It calls super `initWithFrame:`, adds `separator` as a subview, and activates constraints: separator leading and trailing to self, plus a height constraint equal to `1.0 / displayScale`. It clears `layer.compositingFilter`. It registers a trait-change handler (`thunk_FUN_1004557f8`) on a trait from `DAT_10131a360` (inferred: `UITraitUserInterfaceStyle` or similar).
- Fields: w `___lazy_storage___topPaddingConstraint`, `___lazy_storage___bottomPaddingConstraint`, `separator`. r `separator`.
- Calls out: `UIView.forAutolayout`, `setTranslatesAutoresizingMaskIntoConstraints:`, `setBackgroundColor:`, `UITraitCollection` lookups, `traitCollection`, `displayScale`, `layer`, `setCompositingFilter:`, `registerForTraitChanges`, `NSLayoutConstraint.activateConstraints:`. Music.app FUN_: `FUN_100454740`, `FUN_1004547f4` (inferred: leading and trailing constants), `FUN_10101cfe0`, `FUN_101019860`, `FUN_10003a688`.
- Values: hairline separator height `1.0 / displayScale` (one pixel). Leading and trailing constants come from `FUN_100454740` / `FUN_1004547f4`, whose values are not in this file. Compositing filter set to nil.
- Unsure: the trait type behind `DAT_10131a360`; the leading/trailing constants.

## 0x1005ea030 NowPlayingQueueCell initWithFrame: (FUN_1005ea030)
- Does: builds the queue cell. It zeroes the properties (`title`, `subtitle`, `artwork`, `badgeArtworkCatalog`, `isExplicit`, `isDisabled`, `artworkCachingReference`, `cachedExplicitBadgeLabelWidth`, the constraint slots, `lastSeenTitleText`, `lastSeenTitleLabelBounds`). It creates `artworkContainerView` (`NowPlayingQueueCell.ArtworkContainerView`, accessibility identifier), `titlesStackView` (UIStackView), `titleLabel`, `subtitleLabel` and `explicitBadgeLabel` (UILabels, each with an accessibility identifier). It calls super `initWithFrame:`, wires `TextView.didLayoutSubviews` to a weak-self closure (`FUN_1005ed5b4`), sets layer and blending flags, configures the labels, and builds the constraints. It then registers trait-change handlers (preferred content size category, `FUN_1005ecec0`; and a second trait, `FUN_1005ecee4`). The function ends with `return 0` in the decompile; the real return is probably `self` (inferred).
- Fields: w `title`, `subtitle`, `artwork`, `badgeArtworkCatalog`, `isExplicit` (0), `isDisabled` (0), `artworkCachingReference`, `cachedExplicitBadgeLabelWidth`, `lastSeenTitleLabelBounds`, `lastSeenTitleText`, `artworkContainerViewTopConstraint`, `artworkContainerViewCenterYConstraint`, `titlesStackViewTopConstraint`, `titlesStackViewCenterYConstraint`, `titlesStackViewTrailingConstraint`, `artworkContainerView`, `titlesStackView`, `titleLabel`, `subtitleLabel`, `explicitBadgeLabel`, `cachedExplicitBadgeLabelWidth`. r `explicitBadgeLabel`, `titleLabel`, `subtitleLabel`.
- Calls out: `UIStackView.init`, `UILabel.init` (`objc_stub::FUN_10101d960`), `UIView.forAutolayout`, `withAccessibilityIdentifier`, `AccessibilityIdentifier(name:)`, `AccessibilityString.explicitBadgeLabel`, `ExplicitRestrictionsController.shared.symbol`, `UIFont.preferredFont(forTextStyle:)` (`UIFontTextStyleBody`), `UIColor.secondaryLabel`, `setAdjustsFontForContentSizeCategory:`, `setTextColor:`, `setHidden:`, `sizeThatFits:`, `setAxis:`, `addArrangedSubview:` (`FUN_101016b40`), `addSubview:`, `layer.allowsGroupOpacity`, `layer.allowsGroupBlending`, `setContentCompressionResistancePriority:forAxis:`, `setUserInteractionEnabled:`, `setBackgroundColor:` (clearColor), `NSLayoutConstraint` (topAnchor, bottomAnchor, leadingAnchor, trailingAnchor, centerY), `activateConstraints:`, `registerForTraitChanges`, `UITraitPreferredContentSizeCategory`.
- Values:
  - Constraint constants: `artworkContainerView.top == contentView.top + 10.0` (`0x4024000000000000`); `titlesStackView.top == artworkContainerView.bottom - 3.0` (`0xc008000000000000` = -3.0); `titlesStackView.bottom == contentView.bottom - 4.0` (`0xc010000000000000` = -4.0); the inner `titlesStackView`/`contentView` trailing and centerY constraints use the same layout guide or margin anchors (inferred: `contentView` margins).
  - Compression resistance: float `0x447a0000` = 1000.0 (required), applied to `titleLabel`, `subtitleLabel` and `titlesStackView` on axis 1 (vertical).
  - `explicitBadgeLabel`: text from `ExplicitRestrictionsController.shared.symbol`, font `UIFontTextStyleBody`, color `secondaryLabel`, hidden initially. `cachedExplicitBadgeLabelWidth` set from `sizeThatFits` at max size.
  - `titleLabel`: `numberOfLines = 0`, `lineBreakMode` code 4 (inferred: byTruncatingTail), `adjustsFontForContentSizeCategory = true`, background `clearColor`, `isUserInteractionEnabled = false`. `titlesStackView.axis = 1` (vertical).
  - `UIEdgeInsetsZero` applied to `titleLabel` (`FUN_10102c080`).
  - `layer.allowsGroupOpacity = false` on the cell, `layer.allowsGroupBlending = false` on `contentView` and `titlesStackView`.
  - Accessibility identifier name lengths: 0x1d (29), 0x1b (27), 0x1e (30), 0x23 (35) characters.
- Unsure: the exact role of `FUN_101020e20` (leading/trailing anchor source: contentView or layout margins), the values of `DAT_1014d3030`/`3040`/`3048` used later, and the return value.

## 0x1005ed008 NowPlayingQueueCell initWithCoder: (FUN_1005ed008)
- Does: same property zeroing and subview construction as `initWithFrame:` (no constraints), then `fatalError` at `Music/NowPlayingQueueCell.swift`, line 0x1f (31), column 0xd3 (211). Inferred: `init(coder:)` is unimplemented.
- Fields: w as in `initWithFrame:` (no constraint slots beyond the zeroed ones).

## 0x1005ec010 (FUN_1005ec010)
- Does: lazy singleton metadata guard. If `DAT_10143bb98` is 0 it calls `_swift_getSingletonMetadata` on `TargetClassDescriptor_10118f10c`.

## 0x1005eb2a4 NowPlayingQueueCell layoutSubviews helper (FUN_1005eb2a4)
- Does: only runs when `isExplicit` is true. It compares the title label's `attributedText` with `lastSeenTitleText` and updates it if changed. It also updates `lastSeenTitleLabelBounds` if the title label's bounds changed. If either changed (or on a re-run), it sets a transform on `explicitBadgeLabel`: translate x = title max-x + `DAT_1014d3048` + an extra term, and y = title max-y minus the badge height. The extra term is `DAT_1014d3030 + DAT_1014d3040` when `local_b1` is false (inferred: badge not hidden or not truncated). The transform is applied in a closure (`FUN_1005ed548`/`FUN_1005eb8a8`) that runs via `FUN_10101bda0` (inferred: `UIView` animation or layout observer).
- Fields: r `isExplicit`, `titleLabel`, `lastSeenTitleText`, `lastSeenTitleLabelBounds`, `explicitBadgeLabel`. w `lastSeenTitleText`, `lastSeenTitleLabelBounds`.
- Calls out: `attributedText`, `bounds`, `frame`, `setTransform:`, `CGRectEqualToRect`, `CGRectGetMaxX`, `CGRectGetMaxY`, `CGRectGetHeight`, `CGAffineTransformMakeTranslation`, `NSObject ==` (`FUN_100005e48` class lookup, `NSAttributedString`), `_swift_isEscapingClosureAtFileLocation`.
- Values: the spacing constants are runtime globals (`DAT_1014d3030`, `DAT_1014d3040`, `DAT_1014d3048`), so their values are not in this file. Translation is `(maxX + DAT_1014d3048 + extra, maxY - badgeHeight)`.
- Unsure: what `local_b1` tracks.

## 0x1005ed4e8 NowPlayingQueueCell .cxx_destruct helper (FUN_1005ed4e8)
- Does: releases one stored member (metadata lookup `FUN_100005760`, then destroy). Trivial.

## 0x1005ec37c (FUN_1005ec37c)
- Does: trivial getter returning a class reference `0x1013fe8a0` (via `_objc_opt_self`). Inferred: `UIStackView`.

## 0x1005eca64 NowPlayingQueueCell.ArtworkContainerView initWithFrame: (FUN_1005eca64)
- Does: sets `cachingReference`, `artwork`, `badgeArtworkCatalog` to nil. It creates `artworkView` as `MusicCoreUI.Artwork.View` from `Artwork()` with `configuration`, sets `badgeArtworkView` to nil, calls super `initWithFrame:`, and adds `artworkView` as a subview.
- Fields: w `cachingReference`, `artwork`, `badgeArtworkCatalog`, `artworkView`, `badgeArtworkView`. r `artworkView`.
- Calls out: `MusicCoreUI.Artwork()`, `Artwork.View.init(configuration:)`, `addSubview:`, `_objc_msgSendSuper2 initWithFrame:`.
- Values: none concrete.

## 0x1005ed370 NowPlayingQueueCell.ArtworkContainerView initWithCoder: (FUN_1005ed370)
- Does: the same property and `artworkView` setup as `initWithFrame:`, then `fatalError` at `Music/NowPlayingQueueCell.swift`, line 0x1f (31), with column literal 0x173 (371). Inferred: `init(coder:)` is unimplemented.

## 0x1005ecbe4 NowPlayingQueueCell.ArtworkContainerView layoutSubviews (FUN_1005ecbe4)
- Does: calls super `layoutSubviews`. With no `badgeArtworkCatalog`, it sets `artworkView.frame` to the container's bounds. With a catalog, it sets `artworkView`'s frame and then the badge view's frame (via `FUN_1005e98ec` / `FUN_1005e98c8` lazy constants). The badge branch returns early when `badgeArtworkView` is nil.
- Fields: r `badgeArtworkCatalog`, `artworkView`, `badgeArtworkView`.
- Calls out: `bounds`, `frame`, `setFrame:`, `_objc_msgSendSuper2 layoutSubviews`.
- Values: none concrete (the badge frame constants are in lazy globals).
- Unsure: the badge frame calculation.

## 0x10060c5d8 NowPlayingHistoryHeaderView initWithFrame: (FUN_10060c5d8)
- Does: builds the history header. It zeroes `clearButton` and `sizeCategoryObserver`, creates `gradientView` (`BackdropView`), and zeroes `clearButtonAction`. It creates a `titleLabel` ("History", localized, `UIFontTextStyleHeadline`, `adjustsFontForContentSizeCategory`, max content size category ExtraExtraExtraLarge), then calls super `initWithFrame:`. It builds the `clearButton` (`UIButton.Configuration.plain()`, title localized from "Clear", content insets zero, clear background, font regular weight, `buttonWithType`-style primary action), adds it with a `ControlEventHandling.on(_, handler)` closure for touch-up (event mask `0x40`, `FUN_10060d7e8`), and adds `titleLabel`, `clearButton` and `gradientView` as subviews. When `FeatureFlags.MediaPlayer` is enabled it sets `gradientView.gradientMaskType = 1` and adds `gradientView`. It then constrains title and clear button (top, leading, trailing, bottom) and a `NotificationObserver` for the content size category change (`FUN_10060d7f0`). It calls `FUN_10060d494` (theme update) and returns self.
- Fields: w `clearButton`, `sizeCategoryObserver`, `gradientView`, `clearButtonAction` (2 words), `titleLabel` (via lazy storage), constraint arrays. r `clearButton`, `gradientView`, `sizeCategoryObserver`.
- Calls out: `UIButton.Configuration.plain()`, `UIButton.Configuration.contentInsets` setter/getter, `UIBackgroundConfiguration.clear()`, `Locale.current`, `LocalizationValue(stringLiteral:)`, `String.localized(table:bundle:locale:comment:)`, `ControlEventHandling.on(_:handler:)`, `NotificationObserver(name:object:dispatchOnMainThread:usesLocalCenter:handler:)`, `UIView.withAccessibilityIdentifier`, `UIFont` (`preferredFont(forTextStyle:)`, `UIFontTextStyleHeadline`), `UIFontWeightRegular`, `setMaximumContentSizeCategory:`, `setAdjustsFontForContentSizeCategory:`, `NSLayoutConstraint` (topAnchor, leadingAnchor, trailingAnchor, bottomAnchor, `constraintEqualToAnchor:`, `activateConstraints:`), `_swift_unknownObjectWeakInit`. Music.app FUN_: `FUN_100482d88`, `FUN_10048284c` (BackdropView create), `FUN_100482468` (gradient mask), `FUN_10060d7e8`, `FUN_10060d7f0`, `FUN_10060d494`, `FUN_10060d6dc`, `FUN_100176a0c` (feature flags), `FUN_10102f000`, `FUN_10101c620`, `FUN_101023440`.
- Values:
  - Strings: "History" (`0x79726f74736948`, 7 bytes), "Clear" (`0x7261656c43`, 5 bytes).
  - Title font `UIFontTextStyleHeadline`; clear-button font `UIFontWeightRegular`; max content size category `UIContentSizeCategoryExtraExtraExtraLarge`.
  - Touch-up control event mask `0x40` (`.touchUpInside`).
  - Accessibility identifier name lengths `0x24` (36) for title, `0x2a` (42, `&DAT_d00000000000002a`) for clear button.
  - `FUN_101027420(view, 3)` applied to the title (inferred: content hugging/compression axis 3); `setTranslatesAutoresizingMaskIntoConstraints:` false.
  - `gradientMaskType` set to `1` when the MediaPlayer feature flag is on.
  - Notification observer dispatch flags `dispatchOnMainThread=1`, `usesLocalCenter=1`.
- Unsure: exact constraint constants (none appear as literal doubles in this function beyond the generic `param_4`), and the role of `FUN_100612b10`.

## 0x10060d700 NowPlayingHistoryHeaderView initWithCoder: (FUN_10060d700)
- Does: zeroes `clearButton`, `sizeCategoryObserver`, `clearButtonAction`, creates `gradientView`, then `fatalError` at `Music/NowPlayingHistoryHeaderView.swift`, line 0x27 (39), column 0x5b (91). Inferred: `init(coder:)` is unimplemented.

## 0x10060d6dc (FUN_10060d6dc)
- Does: trivial getter returning the class reference `0x1013feed0`. Inferred: `NowPlayingHistoryHeaderView` metadata.

## 0x10060e9b8 (FUN_10060e9b8)
- Does: reads a Bool stored as an associated object on a view, with a lazy key (`DAT_10143c530`, once-initialized by `FUN_10060fe7c`). It returns `false` when there is no value, otherwise it bridges the `Any` to `Bool` with `_swift_dynamicCast`. Used by the headers' `applyLayoutAttributes:` (inferred: a "pinned" or "hidden" flag).
- Calls out: `objc_getAssociatedObject`, `_swift_dynamicCast`, `_$ss018_bridgeAnyObjectToB0yypyXlSgF`.
- Values: returns 0 or 1.

## 0x10060d324 NowPlayingHistoryHeaderView layoutSubviews (FUN_10060d324)
- Does: calls super `layoutSubviews`. If the `FeatureFlags.MediaPlayer` flag is enabled, it sets a frame on the gradient view: x 0, y = max-y of the gradient view's bounds, width = width of the header bounds, height 5.0 (inferred: a bottom gradient strip). Returns 0.
- Fields: r `gradientView`.
- Calls out: `bounds`, `CGRectGetMaxY`, `CGRectGetWidth`, `setFrame:`, `_objc_msgSendSuper2 layoutSubviews`, `FUN_100176a0c`, `FeatureFlags.MediaPlayer.isEnabled`.
- Values: height `0x4014000000000000` = 5.0.
- Unsure: which view receives the frame (the decompile reuses the flag variable as `self`).

## 0x10060d494 NowPlayingHistoryHeaderView theme refresh (FUN_10060d494)
- Does: called from init and `traitCollectionDidChange:`. It reads a Bool from the trait collection (`UITraitCollection` lookup with `DAT_10131a360`). If `userInterfaceIdiom != 6` (inferred: not vision), it sets the header background to `clearColor` when the trait is true, otherwise to `systemBackgroundColor`. It sets the clear button's tint: when the trait is true it uses the global color `DAT_1014d2da8` (lazy once `FUN_1005c45b8`), otherwise nil. It also sets `layer.compositingFilter` to the layer when the trait is true, otherwise nil (inferred).
- Fields: r `clearButton`, `gradientView` via layer. w background color.
- Calls out: `traitCollection`, `userInterfaceIdiom`, `systemBackgroundColor`, `clearColor`, `setBackgroundColor:`, `setTintColor:`, `layer`, `setCompositingFilter:`.
- Values: idiom compare `6`; color tokens: `UIColor.systemBackgroundColor`, `UIColor.clear`, `DAT_1014d2da8` (not in file).
- Unsure: which trait the Bool reads (probably accessibility or dark-mode flag, inferred).

## 0x10060d7f8 NowPlayingAutoPlayHeaderView initWithFrame: (FUN_10060d7f8)
- Does: builds the AutoPlay header. It creates `backdropView` and `bottomGradientView` (`BackdropView`). It creates `titleLabel` ("AutoPlay", localized) with `UIFontTextStyleHeadline`, `adjustsFontForContentSizeCategory`, max category ExtraExtraExtraLarge, and `FUN_101029ac0(label, 1)`, `FUN_10102b740(label, 1)`, `FUN_1010161a0(label, 1)`. It creates `subtitleLabel` (localized, 31-char key, `UIFontTextStyleFootnote`, `secondaryLabelColor`, `adjustsFontForContentSizeCategory`, max category XXXL, `FUN_101029ac0(label, 0)`). It creates `autoplayImageView`, a `UIImageView` from `UIImage(systemName: "infinity", withConfiguration:)`, tinted with `labelColor`, `contentMode = center`. It calls super `initWithFrame:`, sets `layer.allowsGroupBlending = false`, sets `bottomGradientView.gradientMaskType = 1`, adds `backdropView`, adds `bottomGradientView` when the MediaPlayer flag is on, adds `titleLabel`, `subtitleLabel` and `autoplayImageView`, and activates constraints. It finally registers trait-change handlers (`FUN_10060e8f8` on `DAT_10131a360`, `FUN_10060e91c` on `DAT_10131a380`) and sets `hidden` from `FUN_10069c590` (inferred: trait-based visibility).
- Fields: w `backdropView`, `bottomGradientView`, `titleLabel`, `subtitleLabel`, `autoplayImageView`. r `backdropView`, `bottomGradientView`, `titleLabel`, `subtitleLabel`, `autoplayImageView`.
- Calls out: `UIImage(systemName:withConfiguration:)`, `UIImageSymbolConfiguration` (`FUN_101019300`), `UIImageView.init(image:)`, `UIColor.labelColor`, `UIColor.secondaryLabelColor`, `UIFont` (`preferredFont`), `setContentMode:`, `setAllowsGroupBlending:`, `setTintColor:`, `setHidden:`, `NSLayoutConstraint` anchors, `activateConstraints:`, `FUN_10027db04` (constraint array), `FUN_10060e618`, `FUN_10060e8d4`, `FUN_10069c590`, `FUN_100039dfc`, `FUN_100039e50`.
- Values:
  - Strings: "AutoPlay" (`0x79616c506f747541`, 8 bytes), "infinity" (`0x7974696e69666e69`, 8 bytes, SF Symbol name), subtitle key length `0x1f` (31) with a literal, accessibility id name lengths `0x25`/`0x28`/`0x25`.
  - Fonts: `UIFontTextStyleHeadline` (title), `UIFontTextStyleFootnote` (subtitle), max content size category `ExtraExtraExtraLarge`.
  - Symbol configuration point size `0x402e000000000000` = 15.0 with an enum argument `7` (inferred: weight/scale; unsure).
  - `contentMode` `4` = `.center` (inferred from UIViewContentMode).
  - Constraints (21 entries): image leading == self leading; image centerY (`FUN_10101cfe0`) == `FUN_101030340`; title centerY (`FUN_101018980`) == self centerY; title top == self top + `0x403b000000000000` = 27.0; title leading == image trailing + `0x4000000000000000` = 2.0; title trailing == self trailing; subtitle leading == self leading; subtitle top == title bottom + `0x3ff0000000000000` = 1.0; subtitle trailing == title trailing; subtitle bottom == self bottom - `0xc020000000000000` = -8.0 with priority `0x443b8000` = 748.0 (inferred).
  - `gradientMaskType = 1`.
- Unsure: which anchors `FUN_101018980`/`FUN_10101c400`/`FUN_101020e20` return (centerY, firstBaseline, layout margins; inferred), and the meaning of the `FUN_10060e8f8`/`FUN_10060e91c` trait handlers.

## 0x10060e8d4 (FUN_10060e8d4)
- Does: trivial getter returning the class reference `0x1013ff008`. Inferred: `NowPlayingAutoPlayHeaderView` metadata.

## 0x10060e50c NowPlayingAutoPlayHeaderView layoutSubviews (FUN_10060e50c)
- Does: calls super `layoutSubviews`, sets `backdropView`'s frame to the view's bounds, then sets the `bottomGradientView` frame to x 0, y = max-y of `backdropView`'s frame, width = bounds width, height 5.0 (`0x4014000000000000`). Returns 0.
- Fields: r `backdropView`, `bottomGradientView`.
- Calls out: `bounds`, `frame`, `setFrame:`, `CGRectGetMaxY`, `CGRectGetWidth`, `_objc_msgSendSuper2 layoutSubviews`.
- Values: height 5.0.

## 0x10060ea94 CompositionalLayout supplementary header adjustment (FUN_10060ea94)
- Does: for a supplementary header view (`param_5`), it looks up the header's section through the diffable data source snapshot `sectionIdentifiers` and checks the layout section kind (`thunk_FUN_10087e114(5, ...)`). It stores a Bool (`minY <= nextMinY`) as an associated object, sets `alpha = 1.0`, and nudges the header frame so it does not overlap the next header (set via `setFrame:`). It also sets the view's `zPosition` to `Int.max` (`FUN_10102cb60(view, 0x7fffffffffffffff)`, inferred).
- Fields: r `dataSource`. Uses the associated-object key `DAT_10143c530`.
- Calls out: `IndexPath._unconditionallyBridgeFromObjectiveC`, `IndexPath.section`, `IndexPath(item:section:)`, `NSDiffableDataSourceSnapshot.sectionIdentifiers`, `UICollectionViewDiffableDataSource.snapshot()`, `objc_setAssociatedObject`, `setAlpha:`, `setFrame:`, `CGRectGetMinY`, `CGRectGetMaxY`, `CGRectGetHeight`. Music.app FUN_: `FUN_10101d6e0`, `FUN_101015660`, `FUN_101020d20`, `FUN_10102cb60`, `FUN_10060fe7c`, `thunk_FUN_10087e114`.
- Values: alpha `0x3ff0000000000000` = 1.0. zPosition `0x7fffffffffffffff` (Int.max, inferred). Associated-object policy `3` (`OBJC_ASSOCIATION_RETAIN_NONATOMIC`, inferred from the enum value).
- Unsure: the exact frame-nudge rule (it looks like "push the header up when the next section's header is close", inferred).

## 0x10060fe58 (FUN_10060fe58)
- Does: trivial getter returning class reference `0x1013ff168`. Inferred: `CompositionalLayout` metadata.

## 0x10060f1f0 CompositionalLayout layoutAttributesForElementsInRect: (FUN_10060f1f0)
- Does: calls super `layoutAttributesForElementsInRect:`. If it gets attributes, it checks the diffable data source for each section and whether a section header (kind compared against `UICollectionElementKindSectionHeader`, via `_stringCompareWithSmolCheck`) is already present in the array. Where a header is missing for a section that has items, it creates new header attributes (`IndexPath(item:section:)`, `objc_stub::FUN_101020d20`, `FUN_10102cb60`), appends them, and runs `FUN_10060ea94` on the header. It returns the resulting array.
- Fields: r `dataSource`.
- Calls out: `objc_msgSendSuper2 layoutAttributesForElementsInRect:`, `UICollectionViewLayoutAttributes` metadata (`FUN_10060feac`), `FUN_1009a30fc` (array subscript), `FUN_101024ba0` (kind), `FUN_10101d6e0`, `FUN_101020d20`, `FUN_10102cb60`, `thunk_FUN_10087e114`, array append helpers `_$sSa37_appendElementAssumeUniqueAndCapacity`.
- Values: kind `UICollectionElementKindSectionHeader` (global `PTR___UICollectionViewListLayoutElementKindSectionHeader_101397580`).

## 0x10060feac (FUN_10060feac)
- Does: lazy metadata for `UICollectionViewLayoutAttributes` (`DAT_10143c5a8`).

## 0x10060fc58 CompositionalLayout initWithSection:sectionProvider:configuration: (FUN_10060fc58)
- Does: zeroes `upNextHeaderMaxY` and `dataSource`, wraps the optional `sectionProvider` closure in a stack block (`FUN_10065e9a8`), and calls super `initWithSection:sectionProvider:configuration:` (the selector string in the decompile). If the closure is nil, it passes a nil block.
- Fields: w `upNextHeaderMaxY` (0), `dataSource` (0).
- Calls out: `__Block_copy`/`__Block_release`, `FUN_100033874` (retain closure), `FUN_10002d600` (release), `_objc_msgSendSuper2`.
- Values: block flags `0x42000000` (ABI).

## 0x100614354 NowPlayingQueueHeaderView initWithFrame: (FUN_100614354)
- Does: builds the queue header (title, subtitle button, transition and AutoPlay buttons, clear button, buttons stack, backdrop and gradient). It creates `backdropView` and `gradientView` (`BackdropView`), sets `subtitleButtonConstraints` to empty, zeroes `buttonsStackView`, `buttonsStackViewSpacerView`, `autoPlayButtonState` (false), `___lazy_storage___clearButton` (nil), `transitionsButtonState` (false). It creates `autoplayButton` (`UIButton`), reads `transitionStyle = MPPlaybackUserDefaults.standard.transitionStyleForCatalogPlayback` into `transitionStyle`, and creates `transitionButton` (`UIButton`). It zeroes `title`, `playSource`, the button action closures and the constraint slots. It sets `gradientMaskType = 1` on the backdrop. `titleLabel` is a `UILabel` with `UIFontTextStyleHeadline`, `adjustsFontForContentSizeCategory`, max category XXXL, and compression resistance 250 on axis 0. `subtitleButton` is a plain `UIButton.Configuration` with zero content insets and a clear background, `buttonWithType: system`, `setClipsToBounds(true)`, font `UIFontTextStyleFootnote`, and max category XXXL. `clearButton` uses a regular-weight font, is hidden by default, and has the `FUN_100617ccc`/`FUN_100617cd4` handlers. `autoplayButton` and `transitionButton` are hidden by default. The buttons stack is a horizontal `UIStackView` with `[subtitleButton, spacer, autoplayButton, transitionButton]`, `distribution` code 3 (inferred: equalSpacing), `spacing 12.0`, and `allowsGroupBlending = false`. The header then installs constraints, registers `ControlEventHandling` (touchUpInside `0x40`) on `subtitleButton` (`FUN_100617d48`/`FUN_100617d50`) and on the stack buttons (`FUN_100617d00`, `FUN_100617d24`), and calls `FUN_100616e60`.
- Fields: w `backdropView`, `gradientView`, `subtitleButtonConstraints`, `buttonsStackView`, `buttonsStackViewSpacerView`, `autoPlayButtonState`, `autoplayButton`, `___lazy_storage___clearButton`, `transitionsButtonState`, `transitionStyle`, `transitionButton`, `title`, `playSource`, `titleLabel`, `subtitleButton`, `subtitleButtonConfiguration`, `titleLabelTopConstraint`, `titleLabelBottomAnchorConstraint`, `buttonsStackViewTrailingConstraint`, `subtitleButtonBottomAnchorConstraint`, action closure slots. r `titleLabel`, `subtitleButton`, `autoplayButton`, `transitionButton`, `___lazy_storage___clearButton`, `buttonsStackView`, `backdropView`, `gradientView`.
- Calls out: `MPPlaybackUserDefaults.standard.transitionStyleForCatalogPlayback`, `UIButton.Configuration.plain()`, `UIBackgroundConfiguration.clear()`, `UIButton.buttonWithType:`, `UIStackView.init(arrangedSubviews:)` (`FUN_10101daa0`), `UIStackView` axis/distribution/spacing (`setAxis:`, `FUN_101025fe0`, `FUN_10102b960`), `ControlEventHandling.on(_:handler:)`, `UIView.withAccessibilityIdentifier`, `NSLayoutConstraint` anchors and `activateConstraints:`, `FUN_1006177e0`, `FUN_100616e60`. Music.app FUN_: `FUN_100482d88`/`FUN_10048284c` (BackdropView), `FUN_100482468`, `FUN_100612b10` (inferred: returns the title-container view used by the sizing path), `FUN_10060d6dc`-style class getters.
- Values:
  - Font `UIFontTextStyleHeadline` (title), `UIFontTextStyleFootnote` (subtitle), `UIFontWeightRegular` (clear button), max category `UIContentSizeCategoryExtraExtraExtraLarge`.
  - Compression resistance: `0x437a0000` = 250.0 (title, subtitle button), `0x447a0000` = 1000.0 (clear button, inferred required).
  - Stack `spacing` `0x4028000000000000` = 12.0; stack distribution code 3; axis 0 (horizontal).
  - Constraints: title top == self top + `0x4030000000000000` = 16.0; title bottom == self bottom - `0xc02e000000000000` = -15.0; title trailing == buttons stack leading - `0xc024000000000000` = -10.0; buttons stack trailing == self trailing (or layout margin, with `param_4` when content insets are nonzero, inferred); `FUN_101019820` constraints with `0x4052000000000000` = 72.0 (minimum width of the transition/subtitle buttons, inferred) and `0x4043000000000000` = 38.0 (button height, inferred); subtitle button top == title bottom + `0x3ff0000000000000` = 1.0; subtitle button bottom == self bottom - `0xc026000000000000` = -11.0; subtitle button leading/trailing == title leading/trailing.
  - Accessibility name lengths: 0x1d (29) for title, `0x20` (32) for subtitle button.
  - Metrics: `FUN_100617d48` etc. touchUpInside mask `0x40`.
- Unsure: the exact role of constraint types (`FUN_101019820` may be `constraintGreaterThanOrEqualTo…` or `…EqualTo…`), and the meaning of `FUN_101027420(…, 3)` and `FUN_1010271e0(…, 4)` (inferred: content hugging/line-break settings).

## 0x100617a9c NowPlayingQueueHeaderView initWithCoder: (FUN_100617a9c)
- Does: same property setup as `initWithFrame:` (backdrop, gradient, zeroed slots, autoplay and transition buttons, `transitionStyle`), then `fatalError` at `Music/NowPlayingQueueHeaderView.swift`, line 0x25 (37), column 0x19b (411). Inferred: `init(coder:)` is unimplemented.

## 0x1006177e0 (FUN_1006177e0)
- Does: lazy singleton metadata guard for the header class (`DAT_10143c918`, `TargetClassDescriptor_10118fcc8`).

## 0x100616ca4 NowPlayingQueueHeaderView traitCollectionDidChange: (FUN_100616ca4)
- Does: calls super, then reads a Bool trait (`DAT_10131a360`) from the current and previous trait collections (the previous value is a sentinel `2` when `param_1` is nil) and a value trait (`DAT_10131a380`, inferred: content size category or similar). If the Bool trait changed and the value trait changed (or the previous was nil), it calls `FUN_100616e60` to re-lay out the header. Returns 0.
- Calls out: `objc_msgSendSuper2 traitCollectionDidChange:`, `UITraitCollection` lookups (`FUN_10003a688`, `FUN_100039dfc`, `FUN_100039e50`), `FUN_100616e60`.
- Values: sentinel `2` (previous unknown) and `4` (unset value).

## 0x100617294 NowPlayingQueueHeaderView systemLayoutSizeFittingSize: (FUN_100617294)
- Does: sizes the header's wrapped text. It builds an array of the non-hidden buttons from `[FUN_100612b10() result, autoplayButton, transitionButton]` (`isHidden` filter). With `n` visible buttons it computes `n * 28.0 + (n - 1) * 12.0` for the button row. It sets `layoutMargins` from that row width, then sets `preferredMaxLayoutWidth` on the `subtitleButton` and `titleLabel` to `width - (margins + 10.0 + buttonRowWidth)` (the width is the `param_1` target width). Finally it calls `super systemLayoutSizeFittingSize:withHorizontalFittingPriority:verticalFittingPriority:` with horizontal priority `0x447a0000` = 1000.0 (required) and vertical `0x42480000` = 50.0 (low).
- Fields: r `subtitleButton`, `titleLabel`, `autoplayButton`, `transitionButton`.
- Calls out: `isHidden`, `layoutMargins`, `FUN_10102a380` (inferred: `setPreferredMaxLayoutWidth:`), `FUN_10102f000`, `FUN_1009a3110` (array element), `_swift_initStackObject`, array append helpers.
- Values: per-button width `28.0`, row spacing `12.0`, extra horizontal padding `10.0`, priorities `1000.0` and `50.0`.
- Unsure: which margin value is subtracted (`CONCAT44(uVar12,uVar11)` is a float pair from `param_4`).

## 0x100705b94 (FUN_100705b94)
- Does: trivial getter returning class reference `0x101400cf0` (inferred: `NowPlayingAutoPlayButton` metadata).

## 0x10070584c NowPlayingAutoPlayButton updateAppearance (FUN_10070584c)
- Does: refreshes the button for the current trait Bool (`DAT_10131a360`, inferred: dark or high-contrast style) and `isSelected`.
  - Trait false: `setImage(nil, forState: .selected)`; tint = `selectedColor` when selected, else `defaultColor`; background `clearColor` when not selected; `layer.cornerCurve = .continuous`; corner radius 7.0.
  - Trait true: sets the image from `imageNamed:inBundle:compatibleWithTraitCollection:` (a 20-character asset name, bundle global `DAT_1014d3050`) for `.selected`; tint = `DAT_1014d2da0` when selected, else `DAT_1014d2da8` (lazy colors); background `clearColor`; corner radius 0.
- Fields: r `defaultColor`, `selectedColor`, `isSelected`.
- Calls out: `UIImage(named:inBundle:compatibleWithTraitCollection:)`, `setImage:forState:`, `setTintColor:`, `setBackgroundColor:`, `layer.setCornerCurve:` (`kCACornerCurveContinuous`), `setCornerRadius:`.
- Values: state `4` (UIControlStateSelected); corner radius `0x401c000000000000` = 7.0 (trait false) and 0.0 (trait true); corner curve continuous; colors `DAT_1014d2da0`, `DAT_1014d2da8` (not in file).

## 0x100705500 NowPlayingAutoPlayButton initWithFrame: (FUN_100705500)
- Does: zeroes `defaultColor` and `selectedColor`, calls super `initWithFrame:`, builds the button image `UIImage(systemName: "infinity", withConfiguration: UIImageSymbolConfiguration(pointSize: 15.0, weight: 7))`, sets it for `.normal` (state 0), calls `FUN_101025f00(button, 1)` (inferred: `adjustsImageWhenHighlighted`-style), and sets `musicAccessibilityIdentifier` from `AccessibilityIdentifier.nowPlayingAutoPlayButton`.
- Fields: w `defaultColor`, `selectedColor` (0).
- Calls out: `UIImageSymbolConfiguration` (`FUN_101019300`), `systemImageNamed:withConfiguration:`, `setImage:forState:`, `AccessibilityIdentifier.nowPlayingAutoPlayButton`.
- Values: SF Symbol `"infinity"` (`0x7974696e69666e69`, 8 bytes), point size `0x402e000000000000` = 15.0, weight code `7` (unsure of enum name), state `0`.

## 0x100705718 NowPlayingAutoPlayButton traitCollectionDidChange: (FUN_100705718)
- Does: calls super, reads the Bool trait for the previous value (sentinel `2` when nil) and the current value, and calls `FUN_10070584c` (`updateAppearance`) if the value changed or the previous was nil.

## 0x100b66134 MPModelSong.preferredBylineAttribution(with:from:) (FUN_100b66134)
- Does: builds the byline for a song. If the given `param_3` maps to a non-nil value (`FUN_101017c60`), it returns that text as an `AttributedString` with an empty `AttributeContainer`. Otherwise it walks the song's component array (`FUN_100b66518` per element, `isNil` filter), collects the non-empty components, and joins them with the separator `" — "` (space, em dash U+2014, space; literal `0x209480e220`, 5 bytes). If no component is found it returns nil.
- Fields: none directly.
- Calls out: `AttributedString(stringLiteral:)`, `AttributedString(_:attributes:)`, `AttributeContainer()`, `Array.joined(separator:)` (`MusicUtilities`), `_swift_isUniquelyReferenced_nonNull_native`, `FUN_100a670d0` (array grow), `FUN_100b66518` (component value), `FUN_101017c60`.
- Values: separator `" — "`.

## 0x100013778 (FUN_100013778)
- Does: releases a value of one metadata type and returns it. Trivial helper used by `FUN_10060e9b8`.

## 0x10027baa0, 0x10027d924, 0x100280a84, 0x10023f58c (class getters)
- Each returns a constant class reference (`0x1013f64b8`, `0x1013f67c8`, `0x1013f6a00`, `0x1013f5ca8`). Inferred: metadata for `UIView`-family or Music types. Trivial.

## 0x10027db04 (FUN_10027db04)
- Does: lazy metadata for `NSLayoutConstraint` (`DAT_10143fbc0`). Trivial.

## 0x100cb0544 AccessibilityIdentifier.init(name:) (`_$s9MusicCore23AccessibilityIdentifierV4nameACSS_tcfC`)
- Does: builds an identifier string `"<prefix>.<name>"` by appending `"."` (`0x2e`) and the `name` to a lazily initialized prefix global (`DAT_10145b5d8` / `DAT_10145b5e0`).
- Values: separator `"."`.

## 0x100cc587c UIView.withAccessibilityIdentifier (`_$sSo6UIViewC9MusicCoreE27withAccessibilityIdentifieryABXDAC0eF0VF`)
- Does: sets the view's `musicAccessibilityIdentifier` and returns the view. Trivial wrapper.

## 0x1002808ac NowPlayingQueueRepeatCell label color update (FUN_1002808ac)
- Does: updates the repeat cell's `label` text color from a trait Bool: when false it uses `UIColor.secondaryLabel`; when true it uses a fixed color built from components `0.45` (`0x3fdccccccccccccd`) and `1.0` (`0x3ff0000000000000`) (`objc_stub::FUN_10101f160`, inferred: gray at alpha 1.0). It also clears `contentView.layer.compositingFilter`.
- Fields: r `label` (`NowPlayingQueueRepeatCell::label`).
- Calls out: `secondaryLabelColor`, `contentView`, `layer`, `setTextColor:`, `setCompositingFilter:`, `traitCollection`.
- Values: `0.45` gray, alpha `1.0`.

## 0x100d06dd0 UICornerConfiguration.small (MusicCoreUI) (`_$s5UIKit21UICornerConfigurationV11MusicCoreUIE5smallACvau`)
- Does: lazy static accessor for the `small` corner configuration (`FUN_100d08118`). Trivial.

## 0x100044c90 UIView.border setter (`_$sSo6UIViewC14MusicUtilitiesE6borderAbCE6BorderVSgvs`)
- Does: sets a view's `Border?` (`FUN_100044388`). Trivial.

## 0x100011eb4 UserDefault(wrappedValue:defaults:key:) (`_$s14MusicUtilities11UserDefaultV12wrappedValue8defaults3keyACyxq_q_Gq__So14NSUserDefaultsCxtcq0_Rs_rlufC`)
- Does: allocates two closure contexts (get and set) that capture `defaults` and `key`, then calls `FUN_100011f98` with `FUN_100e3b2b0` and `FUN_10002ac08` (inferred: wires the user-default get/set and observation).
- Values: context sizes `0x28`.

## 0x1004515e4 indexPath response queue setup (FUN_1004515e4)
- Does: creates a serial `DispatchQueue` labeled `"indexPath response "` (45-byte label) with qos unspecified, `attributes` as an empty set, `autoreleaseFrequency: .inherit` and `target: nil`, and stores it in `param_1` with a Bool byte cleared at `param_1 + 8`. It then initializes two members (inferred: a pending-count and an empty array).
- Calls out: `DispatchQueue(label:qos:attributes:autoreleaseFrequency:target:)`, `DispatchQoS.unspecified`, `DispatchQueue.Attributes`, `DispatchAutoreleaseFrequency.inherit`, `FUN_100454ba8`, `FUN_1000efde4` (empty array).
- Values: `autoreleaseFrequency` inherit (`0x...AutoreleaseFrequencyO7inherit`), label prefix `"indexPath response "`.
- Unsure: the Music caller (`FUN_1002fc680`, not in this batch).

## 0x100008ed8 (FUN_100008ed8)
- Does: lazy witness-table getter for `String: Sequence`-style conformance (`DAT_101425910`). Trivial.

## 0x100320728 (FUN_100320728)
- Does: calls `FUN_1000057d4` with a class descriptor (lazy metadata init for a Swift class). Trivial.

## 0x100e2e718 UICollectionView.register(_:ofKind:reuseIdentifier:) (`_$sSo16UICollectionViewC14MusicUtilitiesE8register_6ofKind15reuseIdentifieryxm_S2StSo0a8ReusableB0CRbzlF`)
- Does: gets the Objective-C class from metadata, bridges the kind and reuse identifier strings to `NSString`, and calls `objc_stub::FUN_101024280` (inferred: `register(_:forSupplementaryViewOfKind:withReuseIdentifier:)`). Returns 0.

## 0x10031c2d0 CollectionViewDragDropController drop delegate setup (FUN_10031c2d0)
- Does: if the controller's enable Bool (`+0x58 == 1`) and its drop-delegate source (`+0x28`) are set, it creates or reuses a `DropDelegate` object and assigns closure slots: `canHandleSession` (`thunk_FUN_10031d6a0`), `onPerformDrop` (`FUN_100320a84`, weak self and item source), `onDropSessionDidUpdate` (`FUN_100320a90`), `onDropSessionDidExitOrEnd` (`FUN_100320a9c`). It stores the delegate in `dropDelegate` and calls `objc_stub::FUN_101027d00(view, oldDelegate)` (inferred: `setDropDelegate:`). Otherwise it clears `dropDelegate` and calls the same setter with nil.
- Fields: r `+0x58` (Bool), `+0x28`, `+0x30`, `dropDelegate`. w `dropDelegate`.
- Calls out: `_objc_allocWithZone`, `objc_stub::init`, `_swift_weakInit`, `_swift_allocObject`, `FUN_10002d600` (release closure), `FUN_100033874` (retain).

## 0x10031c094 CollectionViewDragDropController drag delegate setup (FUN_10031c094)
- Does: same shape as the drop setup. It creates or reuses a `DragDelegate`, sets `dragItemsProvider` (`FUN_100321a70`), `onDragSessionWillBegin` (`FUN_100321a78`) and `onDragSessionDidEnd` (`FUN_100321aa8`), stores it in `dragDelegate`, and calls `objc_stub::FUN_101027cc0(view, oldDelegate)` (inferred: `setDragDelegate:`). Otherwise it clears `dragDelegate` and calls the setter with nil.
- Fields: r `+0x58` (Bool), `+0x18`, `+0x20`, `dragDelegate`. w `dragDelegate`.

## Summary

Queue structure (what the code shows):
- Queue header (`NowPlayingQueueHeaderView`): title label, `subtitleButton` (plain configuration, footnote font), `autoplayButton` (`infinity` symbol, 15 pt), `transitionButton` (transition style from `MPPlaybackUserDefaults`), and a hidden `clearButton`. These sit in one horizontal stack with 12 pt spacing and `equalSpacing` distribution (inferred). Sizing uses 28 pt per visible button and a 10 pt padding.
- History header (`NowPlayingHistoryHeaderView`): "History" headline and a "Clear" button, with a 5 pt bottom gradient strip when the MediaPlayer flag is on.
- AutoPlay header (`NowPlayingAutoPlayHeaderView`): "AutoPlay" headline, a footnote subtitle, and an `infinity` image view (15 pt symbol, center mode). It has a 5 pt bottom gradient and is hidden by trait-driven visibility.
- AutoPlay background (`AutoPlayBackgroundView`): vertical gradient from black at alpha 0.1 to alpha 0. Height constraint 150 pt, inferred priority 748.
- Queue cell (`NowPlayingQueueCell`): title and subtitle labels in a vertical stack, an explicit-content badge (`ExplicitRestrictionsController.shared.symbol`, body font, secondary color), and an artwork container (`ArtworkContainerView`, `MusicCoreUI.Artwork.View`). Vertical spacing: artwork top 10, title stack top -3 from artwork bottom, stack bottom -4.
- Footer (`NowPlayingQueueFooterView`): a 1 px separator (`1.0 / displayScale`) across the width.
- Repeat cell (`NowPlayingQueueRepeatCell`): label-only, with a 0.45 gray text color in one trait state. No shuffle or repeat control is read in this batch beyond that label.
- Playing header (`PlayingHeaderView`): a footer view pinned to the leading, trailing and bottom edges.
- Section kinds: the decompile uses enum tags 0, 1, 2 and 3. `currentSection = 3` is written when items are inserted or changed (the Up Next path, inferred). Section 2 is the snapshot section read in the tap handler (inferred).

Reordering, swipe and selection:
- Reordering: the `CollectionView` subclass tracks interactive movement. `beginInteractiveMovementForItemAtIndexPath:` sets `hasInteractiveMovement = true` and calls the begin block. `endInteractiveMovement` dispatches completion handlers to the main queue. `cancelInteractiveMovement` clears the flag and calls the end block.
- Drag and drop: `CollectionViewDragDropController` installs a drop delegate (canHandleSession, performDrop, sessionDidUpdate, sessionDidExitOrEnd) and a drag delegate (itemsProvider, sessionWillBegin, sessionDidEnd).
- Tap: `collectionView:didSelectItemAtIndexPath:` (`FUN_1002efb04`) either plays from the tapped item (a delegate call with the section's songs or videos) or inserts/changes it through `Player` commands, scrolling to `upNextSectionMinY`. It can also show the subscription upsell (inferred).
- Context menu: `FUN_1002fe560` builds a `UIContextMenuConfiguration` with a preview and actions. The metrics page is "UpNext" with page type "NowPlaying". `FUN_1002f88cc` returns a targeted preview with a clear background.
- Swipe actions: not seen in this batch.

Most important functions:
1. `0x1002efb04` (`NowPlayingQueueViewController` tap handler, playback and Up Next insert).
2. `0x1002fe560` (context menu configuration, metrics and group-activity state).
3. `0x100614354` (queue header construction, button stack and constraints).
4. `0x1005ea030` (queue cell construction, constraints, explicit badge).
5. `0x1005eb2a4` (explicit badge placement after title layout).
6. `0x10060f1f0` (`CompositionalLayout.layoutAttributesForElementsInRect:`, adds missing section headers).
7. `0x10060ea94` (supplementary header alpha, zPosition and push-up logic, inferred).
8. `0x10060c5d8` (history header construction).
9. `0x10060d7f8` (AutoPlay header construction, constraints and trait handlers).
10. `0x100453dfc` (AutoPlay background gradient and constraints).
11. `0x100705500` and `0x10070584c` (AutoPlay button construction and appearance).
12. `0x100452960`, `0x1004527b8`, `0x100452d34` (interactive movement begin, end, cancel).
13. `0x10031c2d0` and `0x10031c094` (drop and drag delegate setup).

Uncertain across the batch: meaning of the `FUN_1002d3678`, `FUN_1002d47a0` and `FUN_100612b10` helpers; the trait Bool globals (`DAT_10131a360`, `DAT_10131a380`); and most color, spacing and font globals (`DAT_1014d2da0`, `DAT_1014d2da8`, `DAT_1014d2db0`, `DAT_1014d3030`, `DAT_1014d3040`, `DAT_1014d3048`, `DAT_1014d3050`), which are not in this file.
