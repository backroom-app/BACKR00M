# queue-3

Source: /home/user/ghidra-out/batches/queue-3.c (5976 lines, 82 functions). Read in full. Names with `_TtC5Music...::field` are Apple's real ivar names as they appear in the decompile. "Unsure" marks anything not read with confidence.

## 0x1002ed3bc NowPlayingQueueViewController header sizing/config (FUN_1002ed3bc)
- Does: Configures a section header view (History / Queue / kind 3 / AutoPlay) and self-sizes it. It lazily creates a `headerSizingView` (or `autoPlayHeaderSizingView` for kind 4), fills its title and buttons, then measures it at a fixed width.
- Fields: r `NowPlayingQueueViewController::headerSizingView`, `autoPlayHeaderSizingView`, `needsEmptyState`, `_playerResponse`, `dataSource`. w `headerSizingView`, `autoPlayHeaderSizingView` (lazy create). r/w on `NowPlayingQueueHeaderView::title`, `playSource`, `buttonsStackViewTrailingConstraint`, `titleLabel`, `subtitleButton`. r `NowPlayingQueueHeaderView::autoplayButton`, `transitionButton`.
- Calls out: UIKit `init`, `addSubview:`, `setHidden:`, `setFrame:`, `layoutMargins`, `layoutIfNeeded`, `setConstant:` (constraint), `UIButton.Configuration` contentInsets, `UITraitCollection` subscript, `CGRectGetWidth`. Swift `String.localized` / `LocalizationValue`, `UICollectionViewDiffableDataSource.snapshot()`, `NSDiffableDataSourceSnapshot.sectionIdentifiers`. Music.app FUN_100039dfc, FUN_100039e50, FUN_1002d3678 (self's collection view accessor), FUN_1006177e0 (header class cast), FUN_10060e8d4 (AutoPlay header class), FUN_1002dd0bc, FUN_1002dc8d8, FUN_1002d3604/FUN_1002d3628 (swift_once inits), FUN_10069c590 (Bool trait helper), FUN_1001d101c and FUN_1000f5e60 (playSource get/destroy), FUN_100612dc4/FUN_100612eb0/FUN_100612b10 (header button helpers).
- Values: sizing view height `0x4059000000000000` = 100.0 pt (set on the sizing view frame). Final measure uses `0x7ff0000000000000` = +infinity as the fitting height (self-sizing, inferred `systemLayoutSizeFitting`). Width = `CGRectGetWidth(view.frame)`.
  - `param_5` = header kind: 0 = header with string "History" (`0x79726f74736948`); 2 = header with string "Queue" (`0x6575657551`); 3 = header with a 27-char localized key (`0xd00000000000001b`) and empty-state branch gated on `needsEmptyState` and a trait; 4 = AutoPlay header (uses `autoPlayHeaderSizingView`). Kind 1 and kinds >= 5 do not build a header (kind 1 returns early; >= 5 goes to a swift_once thunk).
  - Kind 0 and 2 hide the AutoPlay button, and hide transition button (`isHidden`) to decide trailing constant 0 or the contentInsets value from `UIButton.Configuration`.
  - Kind 4 sets `layoutMargins` on the AutoPlay sizing view.
- Unsure: exact meaning of kind 3 (title key unknown; plausibly the "Up Next" header, inferred). Meaning of the 27-char key and of the 0x800000010107fe30 string. What FUN_10102e7a0 does with `(+inf)` (inferred: fitting-size).

## 0x100454940 `_objc_opt_self` class-ref getter (FUN_100454940)
- Does: Returns a static class reference (`0x1013fb3d8`). Trivial.

## 0x10004015c ApplicationCapabilities.Controller `_capabilities` getter
- Does: Reads the `_capabilities` published property under `swift_beginAccess` and returns a Combine publisher via `projectedValue`. Trivial.
- Fields: r `ApplicationCapabilities.Controller::_capabilities`.

## 0x1002e5220 NowPlayingQueueViewController data source setup (FUN_1002e5220)
- Does: Creates the `UICollectionViewDiffableDataSource` for the queue. It wires a cell provider, a supplementary (header) provider, and two extra closures stored at `DAT_101435168` and `DAT_101435170` on the data source, each holding a weak-self closure.
- Fields: w `NowPlayingQueueViewController::dataSource`.
- Calls out: `UICollectionViewDiffableDataSource.init(collectionView:cellProvider:)` (closure FUN_100300e7c); `supplementaryViewProvider` setter (closure FUN_100300e84); two closures FUN_100300e8c and FUN_100300e94 (stored into the data source); FUN_1004530c4; FUN_1002d3678 (collection view accessor); FUN_10002d600 (retain/assign of closure). `_swift_unknownObjectWeakInit`.
- Values: none beyond closure-context sizes (0x18).
- Unsure: which of the two extra closures is the section-header provider vs. the cell-reconfigure provider.

## 0x10000aa68 MusicUtilities.Whitetail.Binding init (needsInitialConfiguration, trigger array)
- Does: Builds a binding object whose trigger list holds two items at offsets 0x10 (count 1) and 0x18 (count 2) with a configuration block. Generic framework plumbing.

## 0x100031130 ApplicationCapabilities.NotificationNames.subscriptionDidChange getter
- Does: Lazy `swift_once` getter for a notification name. Trivial.

## 0x100e2e668 UICollectionReusableView.reuseIdentifier (static)
- Does: Returns the reuse identifier string produced by `String(describing:)` of the class type. Trivial.

## 0x1000324ec ApplicationCapabilities.Controller.shared getter
- Does: `swift_once` getter for the shared controller singleton. Trivial.

## 0x100dfa4e4 MusicUtilities.Whitetail.Binding init (notification trigger)
- Does: Same binding init as above but with a `NotificationTrigger` (type metadata at `__s14MusicUtilities19NotificationTriggerVN`) and a notification name. Trivial plumbing.

## 0x10032082c thunk (FUN_10032082c)
- Does: Thunk that calls FUN_1000057d4 with a static descriptor. Trivial.

## 0x100e2e6a8 UICollectionView.register(_:reuseIdentifier:) (MusicUtilities extension)
- Does: Registers a cell class under a reuse identifier by bridging the Swift String to NSString and calling the ObjC register.
- Calls out: `objc_stub::FUN_101024220` (register ObjC call), `_swift_getObjCClassFromMetadata`, `String._bridgeToObjectiveC`.

## 0x1002fffa4 witness-table lazy getter (FUN_1002fffa4)
- Does: Lazily creates and caches a protocol witness table. Trivial.

## 0x1002da8d8 queue action (FUN_1002da8d8)
- Does: If `_playerResponse` passes check FUN_1002fa7e0, it builds a closure with weak self, `DAT_10143d770` once-init (FUN_10062cee0) and an action config (enum 7, flags 0x101) and calls FUN_10062d584 then FUN_100114818. Otherwise calls FUN_10062e090(7, 3).
- Fields: r `NowPlayingQueueViewController::_playerResponse`.
- Calls out: FUN_1002fa7e0, FUN_100301b20 (callback), FUN_10062d584, FUN_10062e090, FUN_100114818.
- Values: enum/config values 7, 3, flags `0x101`, `local_70 = 1`.
- Unsure: what this presents (inferred: a "clear queue" or playback-related action, from the enum 7 and the `_playerResponse` gate). The exact action identity is not readable here.

## 0x1002d47a0 section-change notifier (FUN_1002d47a0)
- Does: If the target section differs from `currentSection`, `currentSection` is 0, `didAppearOnce` is set, and a delegate is present, it calls FUN_1006bd460(4, 1) to notify the delegate. Otherwise it returns.
- Fields: r `NowPlayingQueueViewController::currentSection`, `didAppearOnce`, `delegate` (weak).
- Calls out: `swift_unknownObjectWeakLoadStrong`, `swift_unknownObjectRelease`, FUN_1006bd460(4, 1).
- Values: section compared as a byte; 0 = the first (queue/History-type) section is "current" (inferred).

## 0x100454234 `_objc_opt_self` class-ref getter (FUN_100454234)
- Does: Returns a static class reference (`0x1013fb308`). Trivial.

## 0x1002e1510 AutoPlay background visibility (FUN_1002e1510)
- Does: Sets `AutoPlayBackgroundView::backgroundView` hidden or shown. It inspects `_playerResponse` tracklist (empty vs. non-empty, comparing 16-byte blocks) and a trait; if the queue is empty or the trait matches, the background is shown, otherwise hidden.
- Fields: r `NowPlayingQueueViewController::_playerResponse`; r `AutoPlayBackgroundView::backgroundView`.
- Calls out: FUN_1002dc8d8 (tracklist), FUN_100301738, FUN_1000f5e60, UITraitCollection subscript, `objc_stub::setHidden:`, `objc_stub::traitCollection`, `FUN_100039dfc/FUN_100039e50`, FUN_10069c590.
- Values: none concrete.
- Unsure: the exact condition (empty tracklist vs. trait) and whether the bool trait is accessibility-related.

## 0x1002d56f0 emptyStateLabel lazy getter (FUN_1002d56f0)
- Does: Lazily creates the empty-state `UILabel`. It sets attributed text from `FUN_1002d4d00(FUN_1002d53c0())`, strips a `{{symbol}}` placeholder from the accessibility label, then styles the label.
- Fields: w `NowPlayingQueueViewController::___lazy_storage___emptyStateLabel`; r the same.
- Calls out: `UILabel.init`, `setAttributedText:`, `setAccessibilityLabel:`, `setTextColor:`, `layer.setCompositingFilter:`, `UIColor.whiteColor`, `colorWithAlphaComponent:`. `String.replacingOccurrences(of:with:)` (literal `"{{symbol}}"` -> `""`). FUN_101029ac0, FUN_10102c020, FUN_100008ed8.
- Values: text color white, alpha `0x3fdccccccccccccd` = 0.45. Compositing filter `kCAFilterPlusL` (`*PTR__kCAFilterPlusL`), i.e. "plus lighter" blend (inferred). `FUN_10102c020(0, 1)` unsure.
- Unsure: exact label wording (the attributed text comes from FUN_1002d4d00 and is not in this batch).

## 0x1002d36dc collection view lazy getter (FUN_1002d36dc)
- Does: Creates the queue's `UICollectionView` (inferred: the `___lazy_storage___collectionView` backing). It sets a clear background, registers a reuse identifier, sets an accessibility identifier, and configures scrolling.
- Fields: w `NowPlayingQueueViewController::___lazy_storage___collectionView` (inferred from FUN_1002dadf0 usage).
- Calls out: `UICollectionView.init` (block at FUN_10065e9a8 via `__Block_copy`), FUN_100301cb0 (closure), `setBackgroundColor:` (UIColor.clearColor), `setContentInsetAdjustmentBehavior:`, `layer.setAllowsGroupBlending:`, FUN_10101eb40, FUN_10101e2e0, FUN_101015d40, FUN_101015ae0, FUN_10102ff00, FUN_10102c7c0, FUN_10102a5c0, FUN_101026320, FUN_101024240, `MusicCore.AccessibilityIdentifier(name:)` with `0xd000000000000010` (string at 0x8000000101080400), `UIView.withAccessibilityIdentifier`.
- Values: `setContentInsetAdjustmentBehavior_(2)` (UIScrollView.ContentInsetAdjustmentBehavior 2 = never, inferred). `FUN_10102c7c0(view, 0x4040000000000000)` = 32.0 (unsure: likely a bottom/inset value). `FUN_101015d40(view, 0xf)` unsure. `setAllowsGroupBlending:NO`.
- Unsure: which numeric args map to which properties (Ghidra shows arguments without names).

## 0x1002dadf0 empty-state layout (FUN_1002dadf0)
- Does: Lays out the empty-state label. It updates attributed text and accessibility label, centres the label in the collection view (`CGRect` centering along both axes, value 3), and, if a section of kind 3 or 5 exists in the snapshot, offsets the label relative to `upNextSectionMinY` and the collection view's content offset, clamped to the section's min Y. Then sets `contentSize`.
- Fields: r `NowPlayingQueueViewController::dataSource`, `upNextSectionMinY`, `___lazy_storage___collectionView`, `___lazy_storage___emptyStateLabel`. r `NowPlayingQueueViewController::___lazy_storage___emptyStateLabel`.
- Calls out: FUN_1002d56f0 (label), FUN_1002d3678, FUN_1002d53c0/FUN_1002d4d00/FUN_1002d520c (attributed text), FUN_100046b80 and `CGRect.centering(along:bounds:scale:)` (centering, axes=3 "both", inferred), `CGRectGetMaxY`, `CGRectGetMinY`, `objc_stub::sizeThatFits:`, `objc_stub::displayScale`, `collectionViewLayout`, `contentOffset`, `contentSize`, FUN_101020d20, FUN_101020dc0, FUN_101020e20, FUN_10101a140 (layout attributes), FUN_1002dc178 (reload/ refresh at end), `thunk_FUN_10087e114` (section lookup with kind 3 or 5).
- Values: section kind to find = 5, or 3 when the bool trait (key `DAT_10131a380`) is true. Offset constant `DAT_10142ef00` (value not readable here). Zero check `0.0 <= dVar19` selects offset branch. `CGRect` scale argument 3.
- Unsure: what kinds 3 and 5 mean (inferred: "Up Next" and a fallback empty section). The meaning of the bool trait. Whether the centred label is the only visible item when empty.

## 0x1001b4994 Now Playing controls vertical offset (FUN_1001b4994)
- Does: Applies a vertical `CGAffineTransform` translation to five controls (titles stack, reaction button, favorite system button, context system button, artwork view) of `MusicNowPlayingControlsViewController`, based on the artwork top offset clamped against a computed bound from `specs` and `currentLayoutType`. Also handles the attribution view and the superview comparisons.
- Fields: r `MusicNowPlayingControlsViewController::artworkTopOffset`, `specs` (+0x78), `currentLayoutType`, `artworkView`, `attributionView`, `reactionButton`, `___lazy_storage___titlesStackView`, `___lazy_storage___favoriteSystemButton`, `___lazy_storage___contextSystemButton`, `contentLayoutGuidePlaceholderView`.
- Calls out: `CGAffineTransformMakeTranslation`, `setTransform:`, `CGRectGetHeight`, `superview`, `view`, FUN_1001b33e8, FUN_1001af864, FUN_1001af068, FUN_10007c4cc (array-like indexed access), FUN_100005e48, `==` on UIView.
- Values: lookup table at `DAT_1010f7c00` indexed by `currentLayoutType * 8`. Stack-object tag counts 5 and 11. Translation is `(0, dVar14)`.
- Unsure: exact layout-type table values (not readable), and the sign convention. The math is inferred to keep the artwork below the top offset and clamp against content height.

## 0x1000f3d7c thunk (FUN_1000f3d7c)
- Does: Calls FUN_10000fd54 with a static descriptor. Trivial.

## 0x1005e9f10 NowPlayingQueueCell explicit badge (FUN_1005e9f10)
- Does: Shows or hides the explicit badge when `isExplicit` changes. When shown, it sets the title-stack trailing constraint to minus the cached badge width plus a spacing constant. When hidden, it sets the constraint to 0. Then `setNeedsLayout`.
- Fields: r/w `NowPlayingQueueCell::isExplicit`, `explicitBadgeLabel`, `titlesStackViewTrailingConstraint`, `cachedExplicitBadgeLabelWidth` (r).
- Calls out: `setHidden:`, `setConstant:`, `setNeedsLayout`, `swift_once` (FUN_1005e9934).
- Values: constant = `-(cachedExplicitBadgeLabelWidth + DAT_1014d3048)` when explicit; 0 otherwise. `DAT_1014d3048` spacing value unreadable here.

## 0x1005eb8ec NowPlayingQueueCell subtitle (FUN_1005eb8ec)
- Does: Renders the cell's subtitle (`NowPlayingQueueCell::subtitle`, an optional AttributedString). A nil subtitle clears and hides the label. Otherwise it builds an attributed string with a paragraph style, a footnote font, and a color, then sets it on `subtitleLabel` and shows it.
- Fields: r `NowPlayingQueueCell::subtitle`, `subtitleLabel`. w `subtitleLabel.text`, `attributedText`, `isHidden`.
- Calls out: `UIFont.preferredFont(forTextStyle:)` (`UIFontTextStyleFootnote`), `NSMutableParagraphStyle` setters (FUN_1010282c0 line spacing, FUN_101028f20 alignment, FUN_1010269c0 base writing direction), `secondaryLabelColor`, `UIColor(white:alpha:)` (FUN_10101f160), `layer.setCompositingFilter:`, FUN_1005ed480/FUN_1005ed4e8 (optional copy/destroy), FUN_1000efb08 (attribute dictionary), `NSAttributedString(AttributedString)`, `setAttributedText:`, `length`, FUN_101026640, FUN_101026... trait helpers.
- Values: paragraph alignment `4` (NSTextAlignment natural, inferred). Color white `0x3fdccccccccccccd` = 0.45 with alpha `0x3ff0000000000000` = 1.0 when the trait is true. Compositing filter `kCAFilterPlusL` when trait true, else nil. Font style footnote (text style name). Paragraph line spacing from `DAT_1014d3038` (value unreadable here) when `param_1 & 1 == 0`.
- Unsure: the bool trait (key `DAT_10131a360`): true selects the white-0.45 + plusL look, false selects secondaryLabel.

## 0x1005e99f0 NowPlayingQueueCell title (FUN_1005e99f0)
- Does: Renders the cell title. An empty title hides `titleLabel`. A non-empty title is compared with the current attributed text; if equal it is kept, otherwise a new attributed string is built with a paragraph style, a body font and label color, then set and shown.
- Fields: r `NowPlayingQueueCell::title`, `titleLabel`. w `titleLabel.attributedText`, `isHidden`.
- Calls out: `UIFont` (FUN_101015880 with `UIFontTextStyleBody`), `labelColor`, `NSMutableParagraphStyle` (FUN_1010282c0, FUN_1010269c0), `attributedText`, `FUN_10102e040`, `_stringCompareWithSmolCheck`, `NSAttributedString` init (FUN_10101eda0), FUN_1000efb08, FUN_1000f6048, FUN_1005ed674.
- Values: text style `UIFontTextStyleBody`. Paragraph spacing `DAT_1014d3038`. Color `labelColor`. Filter none.

## 0x1002ffac4 generic thunk (FUN_1002ffac4)
- Does: Generic witness copy helper. Trivial.

## 0x10056ba08 AppIntents entity identifier on a view (FUN_10056ba08)
- Does: Sets `UIView.appEntityIdentifier` from a Siri entity identifier. If the provider has no value it sets nil. Otherwise it uses the Siri entity provider for the item (`MusicKitInternal` Siri provider) and sets the identifier.
- Calls out: `EntityIdentifier` metadata, `__sSo6UIViewC17_AppIntents_UIKitE19appEntityIdentifier...vs` (setter), `_MusicKitInternal_AppIntents...SiriEntityIdentifierProvider.entityIdentifier(for:)`, FUN_10000ab18, FUN_10002aba4, FUN_100008748, FUN_10056bb94, FUN_1000f5e60.
- Values: none concrete.

## 0x1005e9e14 NowPlayingQueueCell artwork (FUN_1005e9e14)
- Does: Passes the cell's `artwork` to the artwork container view's `artwork` and rebuilds the MusicCoreUI `Artwork.View` typed configuration through `Artwork.with(...)` with closure FUN_1005ed718.
- Fields: r `NowPlayingQueueCell::artwork`, `artworkContainerView`. w `ArtworkContainerView::artwork`.
- Calls out: `Artwork.with(_:)`, `Artwork.View.typedConfiguration` setter.

## 0x100454964 thunk (FUN_100454964)
- Does: Calls FUN_1000057d4 with a static descriptor. Trivial.

## 0x10056a218 MusicKit Siri/AppIntents entity conversion (FUN_10056a218)
- Does: Converts an `MPModelObject` (the queue item) into a MusicKit Siri entity. It walks a chain of `swift_dynamicCastObjCClass` checks over `MPModel*` classes (Album, Artist, Composer, Curator, Genre, Movie, Playlist, RecordLabel, Song, RadioStation, TVEpisode, TVSeason, TVShow, Video) and fills the output (`local_78`) with the matching MusicKit `Siri...Representable` entity plus witness table. Unmatched objects go to the fallback at LAB_10056b3f8 which zeroes the output.
- Calls out: `swift_dynamicCastObjCClass`, `MPModelSong/Album/...` class refs, `__s29_MusicKitInternal_MediaPlayer...LegacyModelObjectConvertible`, `FUN_10056bbfc` (entity witness), `FUN_10002aba4` (boxing), `FUN_1000f5e60`.
- Values: none concrete; this is a type-switch.
- Unsure: which branch is the "queue item" case for normal songs (inferred: Song/Album/Video are the common ones).

## 0x1004518c8 queue item model accessor (FUN_1004518c8)
- Does: Returns the model object for the queue's snapshot identifier. For identifier enum case 2 through 4 it returns nil. For case 0 it returns the lazily-resolved object (`SnapshotIdentifier.Lazy.object`) or none. Otherwise it uses `_playerResponse.tracklist` and `itemAtIndexPath` (row 0), then `metadataObject`, then `innermostModelObject`.
- Fields: r `NowPlayingQueueViewController::_playerResponse`.
- Calls out: FUN_100454964, `_swift_getEnumCaseMultiPayload`, `SnapshotIdentifier.Lazy.object` getter (0x100b5bab8), `objc_stub::tracklist`, FUN_10101b300, `itemAtIndexPath:`, `metadataObject`, `innermostModelObject`.
- Values: enum case tags 0..4 (2-4 are nil cases). Index path with item 0.

## 0x1005ec50c NowPlayingQueueCell badge artwork (FUN_1005ec50c)
- Does: Maintains the cell's badge artwork view. If `ArtworkContainerView::badgeArtworkCatalog` is set, it creates the badge `Artwork.View` (or updates it), adds it as a subview and sets needs-layout. Otherwise it removes the existing badge view and clears the reference.
- Fields: r `ArtworkContainerView::badgeArtworkCatalog`. r/w `ArtworkContainerView::badgeArtworkView`.
- Calls out: `Artwork.with(...)` (closure FUN_1005ed5bc), `Artwork.View.init(configuration:)`, `UIContentView.configuration` setter, `addSubview:`, `removeFromSuperview`, `setNeedsLayout`, FUN_1005ed5c4, FUN_1005ed620, FUN_1005ed674.

## 0x100451a10 "can add to library" gate (FUN_100451a10)
- Does: Returns a Bool. For an eligible item it checks that the item conforms to `LibraryAddable` and an `ApplicationCapabilities` flag (`ApplicationCapabilities.shared`); for a tracklist item it checks that `itemAtIndexPath` resolves and `FUN_101018a20` matches. Returns 1 when the item is addable, else 0.
- Calls out: `ApplicationCapabilities.shared` (FUN_10002aecc), `_swift_conformsToProtocol2` (`LibraryAddable`), `innermostModelObject`, `tracklist`, FUN_1010189e0, FUN_101018a20, FUN_10101b300, `swift_once` (FUN_100009860) and a `*DAT_1014d28b8 + 0x210` virtual call.
- Values: none concrete.
- Unsure: which capability flag the virtual call reads.

## 0x1003003a0 thunk (FUN_1003003a0)
- Does: Calls `_swift_cvw_destroy`. Trivial.

## 0x100859728 thunk (FUN_100859728)
- Does: Calls FUN_10085a234. Trivial.

## 0x10002aecc thunk (FUN_10002aecc)
- Does: Calls `_swift_cvw_destroy`. Trivial.

## 0x1009a2b14 thunk (FUN_1009a2b14)
- Does: Calls FUN_100030f60 with `MPModelSong` class. Trivial.

## 0x100b5bab8 SnapshotIdentifier.Lazy.object getter
- Does: For a case-1 lazy identifier, returns `dataSource.itemAtIndexPath` (indexed via the stored index path); otherwise returns `sectionAtIndex` (for the section case). Trivial-to-small.
- Calls out: `objc_stub::itemAtIndexPath:`, `objc_stub::sectionAtIndex:`, `IndexPath._bridgeToObjectiveC`.

## 0x100c493b0 OrderedSet(uniqueElements:) (generic)
- Does: Returns its two arguments as the `OrderedSet` payload. Trivial.

## 0x100c29088 PlaybackIntentDescriptor metadata accessor
- Does: `FUN_1000057d4` wrapper for descriptor metadata. Trivial.

## 0x1001e0a64 (FUN_1001e0a64)
- Does: Returns the argument unchanged (both branches). Trivial.

## 0x100859518 thunk (FUN_100859518)
- Does: Calls FUN_10085afec. Trivial.

## 0x100734844 music picker sheet presenter (FUN_100734844)
- Does: Presents a Music picker sheet (inferred: add-to-playlist style) for a set of source tracks. It creates `MusicPickerSheetContainerView`, stores `sourceTracks`, wires its `PickerDataSource` completion and dismissed handlers, sets the sheet's user-interface style trait override from the window, adds it as a subview, and schedules work on the main queue via `DispatchQueue.main.async`.
- Fields: w `MusicPickerSheetContainerView::sourceTracks`, `completionHandler`, `dismissedHandler`, `dataSource`. w `PickerDataSource::completionHandler`, `dismissedHandler`.
- Calls out: `UIView.init`, `addSubview:`, `window.traitCollection.userInterfaceStyle`, `UIView.traitOverrides`, `UIMutableTraits.userInterfaceStyle` setter, `DispatchQueue.main.async(group:qos:flags:execute:)`, `Combine.Published` key paths, FUN_10002d600 (closure assign), FUN_100734e78 (dismissed callback), FUN_100734ee4 (dispatch block), FUN_100735074, FUN_10004cdc0, `Set` algebra on WorkItemFlags.
- Values: `DispatchQoS.unspecified`. Dispatch block context size 0x18.
- Unsure: whether this is "Add to playlist" specifically; the sheet type name is from `MusicPickerSheetContainerView`.

## 0x10002d1e4 ApplicationCapabilities.shared getter (copy)
- Does: Reads the shared `ApplicationCapabilities.Controller` published properties and copies them into a struct. Trivial.

## 0x10030055c small enum helper (FUN_10030055c)
- Does: Returns `param_1` if `< 4`, else 0. Trivial.

## 0x1002ee974 play-from-queue-item intent (FUN_1002ee974)
- Does: Plays the queue item at an index path. It resolves the item identifier from the diffable data source, gets its model object (FUN_1004518c8), then builds a `MPModelLibraryRequest` (`deviceMediaLibrary`), sets its item kind (Song, TV episode or movie via `showAllTVShows` setting) and an empty property set, builds an identifier array, makes an `MPCModelPlaybackIntentTracklistToken` and `MPCPlaybackIntent` tagged with the `MusicUI.Metrics.FeatureName.nowPlaying` raw value, and dispatches a `PlaybackIntentDescriptor` (intentType with replace options). Then calls a completion closure with the outcome (0 = dispatched, 1 = not).
- Fields: r `NowPlayingQueueViewController::dataSource`, `_playerResponse`-like tracklist. Passes `NSUserDefaults.showAllTVShows`.
- Calls out: `UICollectionViewDiffableDataSource.itemIdentifier(for:)`, FUN_100301d98, FUN_1004518c8, `MPModelLibraryRequest.init`, `setItemKind`, `setItemProperties`, `MPMediaLibrary.deviceMediaLibrary`, `MPModelSong/TVEpisode/Movie`, `kindWithVariants:`, `identifiers`, `MPCModelPlaybackIntentTracklistToken.init`, `setRequest:`, `MPCPlaybackIntent` setters, `setPlayActivityFeatureName:`, `FeatureName.rawValue`, `PlaybackIntentDescriptor(intentType:...)`.
- Values: item kind variant 3 for Song, 2 or 3 for TV episode and movie (3 when `showAllTVShows`). Intent flags `FUN_10102c340(intent, 3)`, `FUN_10101c320 | 4` on the request. Intent call args `(…, 3, 0, 0, 1, 0, 1)` (shuffle/repeat/forceSharePlay not decoded; unsure).
- Unsure: meanings of the trailing intent-call arguments and of the two intent setter values.

## 0x100114a24 `_swift_makeBoxUnique` helper (FUN_100114a24)
- Does: Makes a boxed value unique when the box flag is set. Trivial.

## 0x100455014 snapshot identifier equality (FUN_100455014)
- Does: Compares two `SnapshotIdentifier` values for diffable data source identity. Cases 0/1 use the playlist-entry or content-item identifier strings; cases 2/3 compare raw values; case 4 is equal to anything. Returns a Bool.
- Calls out: FUN_100455520 (copy), FUN_1004555d0, FUN_100455638, FUN_10045557c, `SnapshotIdentifier.==`, `String` comparison with `_stringCompareWithSmolCheck`, `objc_stub::contentItemIdentifier`, `tracklist`, FUN_10101b300, `itemAtIndexPath:`.
- Values: enum tags 0..4.
- Unsure: exact mapping of tags 2/3 and which are the "AutoPlay" or "History" items.

## 0x1002ee16c "show album" gate (FUN_1002ee16c)
- Does: Returns a Bool that decides whether a queue item shows its album action. It reads the item from the data source, requires a window scene, and for `MPModelSong` items checks the album exists, that it is not an orphan music video, and that FUN_1004bcadc(0) passes. Then it checks the album's catalog identifier (`bestIdentifier(for: .catalog)`).
- Calls out: `UICollectionViewDiffableDataSource.itemIdentifier(for:)`, `objc_stub::window`, `windowScene`, `album`, `orphanMusicVideo`, FUN_1004bcadc, `MPIdentifierSet.Purpose.Options.catalog`, `MPModelObject.bestIdentifier(for:)`.
- Values: none concrete.
- Unsure: which action this gate enables (inferred: "Go to Album" in the context menu).

## 0x100c900a8 GroupActivitiesManager.hasJoined getter
- Does: Returns whether the group-activities session is in the `.joined` state. Returns false when no session exists. It compares the session state with the `joined` case.
- Fields: r `GroupActivitiesManager::session`.
- Calls out: `GroupActivities.Session.state`, `FUN_100112ac4`, `FUN_100027454`, equality helpers.

## 0x100c8e06c GroupActivitiesManager.participantsCount getter
- Does: Reads a Combine published participants count via key-path. Trivial.

## 0x10007eaac Actions.MetricsReportingContext metadata
- Does: Singleton metadata accessor. Trivial.

## 0x10003c36c MetricsReportingController.shared accessor
- Does: `swift_once` accessor for the shared controller. Trivial.

## 0x1000806fc MetricsEvent.Page init
- Does: Initializes a metrics page event (page identifier, type, URL, details, search term, display, external ref URL, attenuation-available flag). It writes each field to the struct layout.
- Fields: w `MetricsEvent.Page` fields (offsets 0x18..0x2c).
- Calls out: FUN_100042938 (copy of the details dictionary).
- Values: none concrete.

## 0x100930f74 metrics page name (FUN_100930f74)
- Does: Returns the metrics page name for the current screen. If a presented view controller is of class type FUN_1006c0270 it returns "Now Playing" (inferred). Otherwise it returns a capitalized name for the selected tab index (FUN_100061fec), e.g. a short name whose byte length depends on the tab index.
- Fields: r `self + 0x28` (the tab-bar controller).
- Calls out: `presentedViewController`, `selectedTab`, FUN_100061fec (tab index), `String.capitalized`, FUN_100008ed8.
- Values: "Now Playing" literal `0x79616c5020776f4e` + `0xeb00000000676e69` (9 chars). Tab-name length table chosen by index (0..6).
- Unsure: which tab maps to which name (names are only partially decodable).

## 0x1002ff628 thunk (FUN_1002ff628)
- Does: Generic witness helper. Trivial.

## 0x100223e98 context-menu preview builder (FUN_100223e98)
- Does: Builds a context-menu preview for a `MusicKit.GenericItem` (the `Music/ContextMenuPreview+MusicX.swift` file). It switches on the item case (album, artist, composer, creditArtist, curator, editorialItem, genre, musicMovie, musicVideo, playlist, playlistFolder, radioShow, recordLabel, socialProfile, song, station, tvEpisode, tvSeason, tvShow, uploadedAudio, uploadedVideo, other) and calls the matching FUN_1002xxxxx preview function. Composer is handled by a fatal-error path (unreachable case).
- Calls out: FUN_100225394 (album), FUN_100225970 (artist), FUN_100225f48 (curator), FUN_100226734 (creditArtist), FUN_100226d0c (editorial), FUN_1002273e4 (genre), FUN_100227b30 (movie), FUN_100228110 (music video), FUN_1002286fc (playlist), FUN_100228cd0 (playlist folder), FUN_100228fd8 (radio show), FUN_100229754 (record label), FUN_100229e18 (social profile), FUN_10022a3f4 (song), FUN_10022a9dc (station), FUN_10022b0cc (TV episode), FUN_10022b698 (TV season), FUN_10022bd54 (TV show), FUN_10022c494 (uploaded audio), FUN_10022ca70 (uploaded video), `_assertionFailure`.
- Values: none concrete.

## 0x100304bec window scene lookup (FUN_100304bec)
- Does: Finds the `UIScene` whose activation-state byte equals the argument, from the set of connected window scenes, and returns the scene and its session (or nil).
- Calls out: `objc_stub::FUN_1010196e0` (connected scenes), `UIScene` type, FUN_1002c0200, FUN_1003041c0, `Set` bridge, `swift_unknownObjectRetain`.
- Values: match on byte at scene offset 0x10.
- Unsure: which activation state is passed by callers.

## 0x1000664e4 thunk (FUN_1000664e4)
- Does: Calls a protocol method on a static value. Trivial.

## 0x100452110 footer separator visibility (FUN_100452110)
- Does: Shows or hides the footer separator line of `NowPlayingQueueFooterView`. It combines a Bool trait (`DAT_10131a380` key) with `accessibilityContrast` on the footer view.
- Fields: r `PlayingHeaderView::footer`, w `NowPlayingQueueFooterView::separator.isHidden`.
- Calls out: `traitCollection`, `accessibilityContrast`, `setHidden:`.
- Values: `accessibilityContrast != 1` gates the separator (1 = high). Final hidden value = `(…) ^ 1` path.
- Unsure: which trait the Bool is, and the exact visibility rule.

## 0x100454fa4 witness-table lazy getter (FUN_100454fa4)
- Does: Lazily caches a witness table. Trivial.

## 0x10045269c collection-view clipping and interactive-move completion (FUN_10045269c)
- Does: Sets the collection view's `clipsToBounds` from the `hasInteractiveMovement` flag when a trait value equals 3. It also runs and clears the pending `interactiveMovementCompletionHandlers` once when interactive movement ends.
- Fields: r `NowPlayingQueueViewController.CollectionView::hasInteractiveMovement`; r/w `interactiveMovementCompletionHandlers`.
- Calls out: `setClipsToBounds:`, `swift_beginAccess`, `traitCollection`, `swift_bridgeObjectRelease`.
- Values: trait enum value 3 gates the clipping update. `clipsToBounds = !hasInteractiveMovement`.

## 0x100d97c20 Gradient.vertical(colors:locations:interpolations:) (MusicCoreUI)
- Does: Calls FUN_100d97c48 with two 0.5 arguments (`0x3fe0000000000000`). Gradient helper.
- Values: 0.5, 0.5.
- Unsure: which property these two 0.5s set (inferred: the start/end point).

## 0x100d96fb4 Gradient.View init(configuration:) (MusicCoreUI)
- Does: Initializes a Gradient view from its typed configuration (copies 8 words into the view's `typedConfiguration`), calls `super.initWithFrame:` with zero frame, casts `layer` to `CAGradientLayer`, and applies the configuration.
- Fields: w `Gradient.View::typedConfiguration`.
- Calls out: `_objc_msgSendSuper2 initWithFrame:`, `layer`, `_swift_dynamicCastObjCClassUnconditional`, FUN_100d96c40, FUN_100d96ca8, FUN_100d96c78.
- Values: frame `(0,0,0,0)`.

## 0x100d97f68 Gradient.View metadata
- Does: Returns the class-ref metadata for `Gradient.View`. Trivial.

## 0x100454740 NowPlayingQueueFooterView top padding constraint (FUN_100454740)
- Does: Lazily creates the top-padding constraint: `separator.topAnchor == self.topAnchor`.
- Fields: r/w `NowPlayingQueueFooterView::___lazy_storage___topPaddingConstraint`; r `separator`.
- Calls out: `topAnchor`, `constraintEqualToAnchor:`.
- Values: none beyond the equality constraint.

## 0x1004547f4 NowPlayingQueueFooterView bottom padding constraint (FUN_1004547f4)
- Does: Lazily creates the bottom-padding constraint: `separator.bottomAnchor == self.bottomAnchor`, then sets its priority.
- Fields: r/w `NowPlayingQueueFooterView::___lazy_storage___bottomPaddingConstraint`; r `separator`.
- Calls out: `bottomAnchor`, `constraintEqualToAnchor:`, FUN_101030420 (set priority).
- Values: priority `0x443b8000` = 750.0 (UILayoutPriority, float).

## 0x100cce720 AccessibilityString.explicitBadgeLabel getter
- Does: `swift_once` accessor for the explicit badge accessibility string. Trivial.

## 0x1005eaf3c cell layout for content size and accessibility (FUN_1005eaf3c)
- Does: Adjusts the cell for the preferred content size category. For accessibility sizes it switches the title and subtitle label layout axis, sets font-metric scaling (max scale 2.0) on the badge, caches the explicit badge width, re-runs the subtitle layout, and activates a set of constraints: artwork and title-stack top constraints in the accessibility case, and center-Y constraints otherwise.
- Fields: r `NowPlayingQueueCell::titleLabel`, `subtitleLabel`, `explicitBadgeLabel`, `artworkContainerViewTopConstraint`, `titlesStackViewTopConstraint`, `artworkContainerViewCenterYConstraint`, `titlesStackViewCenterYConstraint`. w `cachedExplicitBadgeLabelWidth`.
- Calls out: `UIContentSizeCategory.isAccessibilityCategory`, `preferredContentSizeCategory`, `FUN_10102ed80` (titleLabel), `FUN_1010293a0`, `FUN_101029ac0`, `UIFontMetrics(forTextStyle:)` (FUN_10101ab80), FUN_101025400 (scaledValue / maximum scale), FUN_10102b960, `sizeThatFits:`, `NSLayoutConstraint.activate` (FUN_10101a9c0 for the first pair, `activateConstraints:` for the second, see below), FUN_1005eb8ec.
- Values: accessibility axis value `3`, normal `1`. Font-metric maximum scale `0x4000000000000000` = 2.0. `sizeThatFits` with `+inf` both dimensions.
- Constraint choice (inferred from control flow): normal size deactivates the top pair and activates the center-Y pair; accessibility size deactivates the center-Y pair and activates the top pair.
- Unsure: what the axis values 1 and 3 mean (plausibly UILayoutConstraintAxis or stack alignment).

## 0x1005ece9c class-ref getter (FUN_1005ece9c)
- Does: Returns a static class reference (`0x1013fe970`). Trivial.

## 0x100cd1a6c ExplicitRestrictionsController.shared getter
- Does: `swift_once` accessor for the shared singleton. Trivial.

## 0x100176a0c witness-table lazy getter (FUN_100176a0c)
- Does: Caches the witness table for `MusicUtilities.Feature` flags. Trivial.

## 0x100482468 BackdropView gradient mask (FUN_100482468)
- Does: Sets `BackdropView::gradientMaskType`-driven gradient layer. If the mask type changes, it rebuilds the gradient: type 0 clears `gradientLayer`; type 1 and type 2 create a `CAGradientLayer` with two color stops (black with alpha 0 and opaque black, in opposite order for the two types), a timing function and a locations array, then set it on the backdrop layer as its mask.
- Fields: r `BackdropView::gradientMaskType` (byte). w `BackdropView::gradientLayer`. r `layer` (cast to `CABackdropLayer`).
- Calls out: `UIColor.blackColor`, `colorWithAlphaComponent:` (alpha 0), `cgColor` (FUN_1010189a0), `CAGradientLayer.init`, `CAMediaTimingFunction` init (FUN_10101dee0), `setColors:`, `CABackdropLayer` mask setter (FUN_101029220), FUN_1000f3d54 (NSNumber location), FUN_101028b00 (timing functions).
- Values: `CAMediaTimingFunction` args `(0, 0x3e4ccccd=0.2, 0x3f800000=1.0, 0x3f4ccccd=0.8)` as floats (control points, unsure of exact mapping). Colors: black alpha 0 and black opaque. Locations array count 4 (values unreadable here). Gradient type 0 = none, 1 and 2 = two orderings.
- Unsure: which control point is which; the mapping of type 1 vs type 2 orientation.

## 0x10060e618 NowPlayingAutoPlayHeaderView appearance (FUN_10060e618)
- Does: Updates the AutoPlay header's appearance for the current Bool trait. It sets the view background to `systemBackgroundColor` (cleared when the trait is true), skipped on idiom 6, and sets the compositing filter on `subtitleLabel` and `autoplayImageView` layers to `kCAFilterPlusL` when the trait is true, else nil.
- Fields: r `NowPlayingAutoPlayHeaderView::subtitleLabel`, `autoplayImageView`.
- Calls out: `userInterfaceIdiom`, `systemBackgroundColor`, `setBackgroundColor:`, `layer.setCompositingFilter:`, `_swift_initStackObject`.
- Values: idiom 6 skips the background set. Filter `kCAFilterPlusL` when trait true.

## 0x10069c590 Bool trait helper (FUN_10069c590)
- Does: Returns `(v & 0xfe) == 2`, i.e. true for trait values 2 and 3. Used as a bool trait predicate in many places.
- Unsure: which UITraitCollection trait this enum decodes (not identified in this batch).

## 0x1009a30fc UICollectionViewLayoutAttributes thunk (FUN_1009a30fc)
- Does: Calls FUN_100030f60 with the layout-attributes class. Trivial.

## 0x100612b10 NowPlayingQueueHeaderView clearButton lazy getter (FUN_100612b10)
- Does: Lazily creates the header's clear button via FUN_100612b70.
- Fields: r/w `NowPlayingQueueHeaderView::___lazy_storage___clearButton`.

## 0x100616e60 NowPlayingQueueHeaderView appearance (FUN_100616e60)
- Does: Refreshes the header's buttons and background for the current Bool trait. Sets the tint color for the clear button (`UIColor.MusicCoreUI.Tint.normal`, or a static tint when the trait is true), sets the header background (`systemBackgroundColor`, cleared when trait true, skipped on idiom 6), updates the autoplay and transition button configurations, toggles `buttonsStackViewSpacerView` hidden, and sets the compositing filter on four button layers (`kCAFilterPlusL` when trait true).
- Fields: r `NowPlayingQueueHeaderView::autoplayButton`, `transitionButton`, `subtitleButton`, `buttonsStackViewSpacerView`, `___lazy_storage___clearButton`.
- Calls out: `setTintColor:`, `setNeedsUpdateConfiguration`, `setHidden:`, `setBackgroundColor:`, `layer.setCompositingFilter:`, `UIColor.whiteColor`, `colorWithAlphaComponent:` (`0x3fdccccccccccccd` = 0.45), `FUN_1009a3110` (layer index 0..3).
- Values: white alpha 0.45 for tint when the trait is true; plusL compositing filter when true.

## 0x1009a3110 thunk (FUN_1009a3110)
- Does: Calls FUN_100030f60 with the UIButton class. Trivial.

## 0x100cbc58c AccessibilityIdentifier.nowPlayingAutoPlayButton getter
- Does: `swift_once` accessor. Trivial.

## 0x100b66518 song byline attribution (FUN_100b66518)
- Does: Builds the byline attributed string for a song. In the default case it uses the song's name and the literal `"By "` (`0x207942`) before the name, localized as an attributed string. In the artist case it uses the artist name directly. With no name it returns an empty attributed string.
- Calls out: `AttributedString.localized(...)`, `LocalizationValue` string interpolation, `AttributeContainer`, `AttributedString(_:attributes:)`, `MPModelSong.artist` / `name`, FUN_100b669e0, FUN_100b693e0, FUN_100b69428, FUN_10101ce80, FUN_10102d3c0, FUN_101019100.
- Values: `"By "` literal (`0x207942`, 3 bytes). `AttributedString.FormattingOptions` set.
- Unsure: exact branch for the default case (which field supplies the name).

## 0x100df878c Array.joined(separator:) (generic)
- Does: Generic `joined(separator:)` over an array of `AdditiveIdentityProvider` values. Trivial.

## 0x100a670d0 thunk (FUN_100a670d0)
- Does: Calls FUN_100a6763c. Trivial.

---

## Summary

**Queue structure.** The queue is a `UICollectionView` (FUN_1002d36dc) driven by a `UICollectionViewDiffableDataSource` (FUN_1002e5220) with a cell provider and a supplementary (header) provider. Section headers are built by FUN_1002ed3bc and kinds are: 0 = "History", 2 = "Queue", 3 = a header with a localized 27-char title (sets the empty-state header; inferred "Up Next"), and 4 = AutoPlay (uses `autoPlayHeaderSizingView`). Kinds 1 and >=5 do not build a header. Snapshot section kinds 3 and 5 are used to locate the "Up Next" section (FUN_1002dadf0, FUN_1002ed3bc). An empty-state label (FUN_1002d56f0) is centred in the collection view and offset relative to the Up Next section minimum Y (FUN_1002dadf0). `currentSection` (0 = first section) gates a delegate notification (FUN_1002d47a0).

**Controls.** The header (`NowPlayingQueueHeaderView`) has: `title`, `subtitleButton`, `playSource`, `autoplayButton`, `transitionButton`, a `clearButton` (lazy), a `buttonsStackView` with trailing constraint and spacer view. The AutoPlay header (`NowPlayingAutoPlayHeaderView`) has `subtitleLabel` and `autoplayImageView`. There are no shuffle or repeat controls in this batch. Shuffle and repeat appear only as arguments to `PlaybackIntentDescriptor` (FUN_1002ee974), not as UI. History is the "History" section (kind 0). AutoPlay is kind 4, with `AutoPlayBackgroundView` shown when the tracklist is empty (FUN_1002e1510).

**Reordering and swipe.** `CollectionView::hasInteractiveMovement` and `interactiveMovementCompletionHandlers` implement interactive reordering. Clipping is turned off while moving (FUN_10045269c). Pending completion handlers run once when movement ends. No swipe-action code is in this batch.

**Most important functions (by address):**
1. `0x1002ed3bc` header sizing/config for History, Queue, kind 3, and AutoPlay headers.
2. `0x1002e5220` diffable data source creation (cell and supplementary providers).
3. `0x1002d36dc` queue collection view creation and configuration.
4. `0x1002dadf0` empty-state layout against the Up Next section.
5. `0x1002ee974` play-from-queue-item intent (builds the playback intent descriptor).
6. `0x1004518c8` queue item model accessor (tracklist row 0 and snapshot identifiers).
7. `0x100455014` snapshot identifier equality (diffable identity).
8. `0x10045269c` interactive movement clipping and completion handlers.
9. `0x1005eaf3c` cell accessibility-size layout (constraint switching).
10. `0x100616e60` header button and background appearance.
