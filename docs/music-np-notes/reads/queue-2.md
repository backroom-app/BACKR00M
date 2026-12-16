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

<!--END-->
