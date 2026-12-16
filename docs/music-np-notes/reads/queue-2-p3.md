# queue-2-p3 notes

Source: /home/user/ghidra-out/batches/small/queue-2-p3.c (841 lines, read in full, 9 functions, file order).
Class: `_TtC5Music19NowPlayingQueueCell` (Swift, Music module). Nested: `TextView` (`_TtCC5Music19NowPlayingQueueCell8TextView`) and `ArtworkContainerView` (`_TtCC5Music19NowPlayingQueueCellP33_30B386DF...ArtworkContainerView`).
Hex float constants below are decoded by hand (0x4024000000000000 = 10.0 etc.).

## 0x1005ea030 NowPlayingQueueCell::FUN_1005ea030
- Does: Body of the cell's `initWithFrame:` path (caller `NowPlayingQueueCell::initWithFrame:`). Zeroes stored properties, creates artworkContainerView, titlesStackView, titleLabel (TextView), subtitleLabel and explicitBadgeLabel, calls `super initWithFrame:`, configures labels, builds and activates 8 Auto Layout constraints, and registers two trait-change handlers. Returns 0.
- Fields r/w:
  - Zeroed on entry: `title` (2 words), `subtitle` (Optional AttributedString set to nil via value witness), `artwork`, `badgeArtworkCatalog`, `isExplicit` (byte 0), `isDisabled` (byte 0), `artworkCachingReference`, `cachedExplicitBadgeLabelWidth`, `lastSeenTitleLabelBounds` (4 doubles), `lastSeenTitleText`, and the 5 constraint slots (`artworkContainerViewTopConstraint`, `artworkContainerViewCenterYConstraint`, `titlesStackViewTopConstraint`, `titlesStackViewCenterYConstraint`, `titlesStackViewTrailingConstraint`).
  - Written: `artworkContainerView`, `titlesStackView`, `titleLabel`, `subtitleLabel`, `explicitBadgeLabel` (new objects). `cachedExplicitBadgeLabelWidth` = width returned by `sizeThatFits:`. The 5 constraint slots are written after creation.
  - `titleLabel` (TextView) `didLayoutSubviews` closure slot: replaced with fn FUN_1005ed5b4 plus a 0x18-byte context holding a weak ref to self. The old closure is released through FUN_10002d600.
- Calls out:
  - `_objc_msgSendSuper2` `initWithFrame:` (super init).
  - Alloc + init: UIStackView (`PTR__OBJC_CLASS___UIStackView`), UILabel x2 (subtitle, explicit badge), TextView via `FUN_10101d960(alloc, 0,0,0,0,0)` (inferred `init(frame:textContainer:)`, class ref from FUN_1005ec37c).
  - MusicUtilities `UIView.forAutolayout` getter; MusicCore `AccessibilityIdentifier(name:)` and `UIView.withAccessibilityIdentifier(_:)` (String constants, see Values).
  - `MusicCore.ExplicitRestrictionsController.shared` then `.symbol` (String, bridged to NSString) becomes explicitBadgeLabel text.
  - `MusicCore.AccessibilityString.explicitBadgeLabel` (String, bridged) becomes accessibility label.
  - `FUN_101023660(UIFont class, UIFontTextStyleBody global)` (inferred `UIFont.preferredFont(forTextStyle:)`).
  - `UIColor.clearColor`, `secondaryLabelColor`.
  - `sizeThatFits:`.
  - Layer: `layer.allowsGroupOpacity` = NO (self.layer); `layer.allowsGroupBlending` = NO (contentView.layer and titlesStackView.layer).
  - `addSubview:` x3 to contentView: artworkContainerView, titlesStackView, explicitBadgeLabel.
  - `FUN_101016b40(titlesStackView, titleLabel)` and `(titlesStackView, subtitleLabel)` (inferred `addArrangedSubview:`). explicitBadgeLabel is not in the stack.
  - Anchors: `topAnchor`, `bottomAnchor`, `leadingAnchor`, `trailingAnchor`; helpers `FUN_101018980` (inferred centerYAnchor), `FUN_101019820` (inferred constraintEqualToAnchor:constant:), `FUN_101019860`, `FUN_101019900` (constant-anchor variants, relations not resolved), `FUN_101020e20(contentView)` and `FUN_101030340(artworkContainerView)` (inferred layout guides), `FUN_10101cfe0`, `FUN_10101c400` (inferred topAnchor), `constraintEqualToAnchor:`.
  - `NSLayoutConstraint.activateConstraints:` with a Swift array of 8 constraints (bridged via FUN_100005e48 and `_bridgeToObjectiveC`).
  - Trait registration: `UIView.registerForTraitChanges(_:handler:)` twice. (1) trait array `[UITraitPreferredContentSizeCategory]`, handler FUN_1005ecec0. (2) trait array holding `FUN_10003a688()` result with `DAT_10131a360`, handler FUN_1005ecee4.
  - Other UI setters via unnamed helpers: FUN_10102ae80, FUN_10102c080 (args = UIEdgeInsetsZero), FUN_10102ed80, FUN_10102ee20, FUN_101028fc0, FUN_101028f20, FUN_10102c6a0, FUN_101027200. Also `setAdjustsFontForContentSizeCategory:`, `setTranslatesAutoresizingMaskIntoConstraints:`, `setUserInteractionEnabled:`, `setHidden:`, `setText:`, `setTextColor:`, `setFont:`, `setAxis:`, `setBackgroundColor:`, `setContentCompressionResistancePriority:forAxis:`.
  - Unnamed helpers: `FUN_1005ece9c(0)` (also in other inits and layout), `FUN_1005ec010(0)` (see its entry), `FUN_1005eaf3c(0)` (body not in this file), `FUN_1005e98c8` via `_swift_once` on DAT_10143bc38.
  - `FUN_100005760` (inferred Swift generic metadata accessor), `FUN_100005e48` (inferred bridging helper), `FUN_10002d600` (inferred closure release).
  - `_swift_allocObject` for the constraint array (0x60 bytes, count 8, elements at +0x20..+0x58) and for the trait arrays (0x30 bytes, count 1).
- Values:
  - artworkContainerView.topAnchor = contentView.topAnchor + 10.0 (0x4024000000000000).
  - titlesStackView.topAnchor vs artworkContainerView.bottomAnchor, constant -3.0 (0xc008000000000000). Inferred topAnchor.
  - titlesStackView.bottomAnchor vs contentView.bottomAnchor, constant -4.0 (0xc010000000000000). Relation not resolved.
  - Constant from global DAT_1014d3030 (value set in FUN_1005e98c8, not in this file) on constraint element 0x28.
  - Compression resistance priority 0x447a0000 (float 1000.0) on axis 1 (vertical) for subtitleLabel, titleLabel and titlesStackView.
  - titlesStackView.axis = 1 (UILayoutConstraintAxisVertical).
  - UIEdgeInsetsZero passed to FUN_10102c080 on titleLabel (inferred textContainerInset or layout insets).
  - FUN_101028f20(x, 4): inferred lineBreakMode 4 (NSLineBreakByTruncatingTail). FUN_101028fc0(x, 0): inferred numberOfLines 0. FUN_10102c6a0(x, 1): unknown flag. All inferred.
  - adjustsFontForContentSizeCategory = YES (1) on titleLabel.
  - titleLabel backgroundColor = clearColor. userInteractionEnabled = NO (0) on titleLabel.
  - explicitBadgeLabel: hidden = YES (1); textColor = secondaryLabelColor; font = preferred font for UIFontTextStyleBody (inferred).
  - sizeThatFits: called with CGSize(+inf, +inf) (0x7ff0000000000000 twice). Width returned in d0 goes to cachedExplicitBadgeLabelWidth.
  - Accessibility identifier string constants (name field, lengths from low byte of the constant):
    - artworkContainerView: 0x1d (29 bytes), ptr 0x8000000101089bb0
    - titleLabel: 0x1b (27 bytes), ptr 0x8000000101089bd0
    - subtitleLabel: 0x1e (30 bytes), ptr 0x8000000101089bf0
    - explicitBadgeLabel: 0x23 (35 bytes), ptr 0x8000000101089c10
    - titlesStackView gets no identifier here.
  - Constraint array (8 elements, in order):
    - [0x20] FUN_10101cfe0(artworkContainer) equal to FUN_101030340(artworkContainer)
    - [0x28] FUN_101019860(FUN_101030340(artworkContainer), DAT_1014d3030)
    - [0x30] artworkContainer.leadingAnchor equal to guide (FUN_101020e20(0)) leadingAnchor
    - [0x38] titlesStackView.leadingAnchor equal to artworkContainer.leadingAnchor
    - [0x40] titlesStackView.bottomAnchor vs contentView.bottomAnchor, constant -4.0
    - [0x48] titlesStackViewTrailingConstraint (titlesStackView.trailingAnchor equal to FUN_101020e20(contentView).trailingAnchor)
    - [0x50] explicitBadgeLabel.topAnchor equal to titleLabel.topAnchor
    - [0x58] explicitBadgeLabel.leadingAnchor equal to titleLabel.leadingAnchor
  - Trait arrays: count 1 each.
- Unsure:
  - Several receivers are lost in the decompile: `setAccessibilityLabel_` (line 195, receiver 0), `setFont_` (line 200, receiver shows as UIFont class), `setTextColor_` (receiver 0), `setBackgroundColor_` (receiver shows as UIColor class). Intended receivers are most likely explicitBadgeLabel and titleLabel (inferred).
  - Unnamed helpers (FUN_10102xxxx, FUN_10101xxxx, FUN_101019820/860/900, FUN_101030340, FUN_101020e20) are not confirmed as the Apple APIs named above.
  - The two guide sources in constraints 0x20 and 0x30 are unresolved.
  - The old trailing constraint read at line 245 is passed to FUN_100005760 with no visible effect.

## 0x1005ed008 NowPlayingQueueCell::FUN_1005ed008
- Does: Body of `initWithCoder:` (caller `NowPlayingQueueCell::initWithCoder:`). Zeroes the same properties and builds the same five views, but never calls super init and sets no constraints. Always ends in a Swift `fatalError` in Music/NowPlayingQueueCell.swift, line 0xd3 (211). Returns nothing.
- Fields r/w: writes/zeroes the same set as 0x1005ea030 (including the 5 constraint slots). Writes artworkContainerView, titlesStackView, titleLabel, subtitleLabel, explicitBadgeLabel.
- Calls out: FUN_1005ece9c(0), FUN_1005ec37c(0), `FUN_10101d960(...)` TextView init (nil result traps at 0x1005ed198), UILabel/UIStackView alloc+init, MusicUtilities `forAutolayout`, `AccessibilityIdentifier(name:)`, `withAccessibilityIdentifier`, `_$ss17_assertionFailure...` (noreturn).
- Values: identifier constants as in 0x1005ea030 (0x1d, 0x1b, 0x1e, 0x23). Fatal error arguments: prefix "Fatal error" (length 0xb), file "Music/NowPlayingQueueCell.swift" (length 0x1f), line 0xd3 (211). Message constant not decoded.
- Unsure: Whether the `fatalError` is intended as a deliberate unsupported-init trap or a generated stub: the code path has no early return, so the trap is unconditional after the views are built.

## 0x1005ec010 NowPlayingQueueCell::FUN_1005ec010
- Lazy metadata guard: if `DAT_10143bb98 == 0`, calls `_swift_getSingletonMetadata(arg, TargetClassDescriptor_10118f10c)` (inferred: NowPlayingQueueCell class metadata). Otherwise returns. Callers include the initWithFrame: and layoutSubviews paths.

## 0x1005eb2a4 NowPlayingQueueCell::FUN_1005eb2a4
- Does: Helper called from `NowPlayingQueueCell::layoutSubviews`. Does nothing unless `isExplicit == 1`. It compares titleLabel's `attributedText` with `lastSeenTitleText` and titleLabel's `bounds` with `lastSeenTitleLabelBounds`, caching new values. If the text or bounds changed, it enumerates the title's text layout through a block, takes the rect it returns, and sets a translation transform on explicitBadgeLabel (inferred: positions the badge after the title's last text rect).
- Fields r/w:
  - r: `isExplicit` (byte), `titleLabel`, `explicitBadgeLabel` (frame read, transform written).
  - r/w: `lastSeenTitleText` (NSAttributedString), `lastSeenTitleLabelBounds` (CGRect).
- Calls out:
  - `NSObject ==` (`_$sSo8NSObjectC10ObjectiveCE2eeoiySbAB_ABtFZ`) on attributed strings. Cast helper FUN_100005e48.
  - `attributedText` and `bounds` getters, `CGRectEqualToRect`, `CGRectGetMaxX`, `CGRectGetMaxY`, `CGRectGetHeight`, `frame` getter, `CGAffineTransformMakeTranslation`, `setTransform:`.
  - Block: `__Block_copy` / `__Block_release`; invoke FUN_1005eb8a8, copy/dispose FUN_1005ed550, closure FUN_1005ed548 (not in this file). Captured stack vars local_b0 (rect), local_b1 (flag), local_90 (no-rect sentinel).
  - `objc_stub::FUN_10101bda0(obj, 0, 4, block)`: unnamed, likely text-layout enumeration (inferred).
  - `FUN_10102ee20(titleLabel)`: unnamed object passed to that enumeration (inferred).
  - `_swift_isEscapingClosureAtFileLocation` (runtime check, no visible effect).
  - `FUN_10002d600`: closure release helper (inferred).
  - `_swift_once` guards: DAT_10143bc38 (FUN_1005e98c8), DAT_10143bc50 (FUN_1005e9910), DAT_10143bc58 (FUN_1005e9934).
- Values:
  - Early exit when `isExplicit != 1`.
  - Block flags 0x42000000 (inferred: HAS_COPY_DISPOSE plus HAS_SIGNATURE).
  - Enumeration options argument = 4 (meaning unresolved).
  - Transform translation:
    - tx = CGRectGetMaxX(rect) + DAT_1014d3048 + dVar13
    - dVar13 = 0 when the block flag bit0 (local_b1 & 1) is set; otherwise dVar13 = DAT_1014d3030 + DAT_1014d3040.
    - ty = CGRectGetMaxY(rect) - CGRectGetHeight(explicitBadgeLabel.frame)
    - The DAT_ globals are set by once-initializers that are not in this file, so their values are not known.
  - `local_90 != 1` means the block returned a rect (inferred).
- Unsure:
  - `setTransform_` receiver: after `_swift_release_x22()` the register is reused, so the receiver is unresolved. Most likely explicitBadgeLabel (inferred).
  - Meaning of local_b1 bit 0 and the block's enumeration semantics.
  - Identity of FUN_10101bda0.

## 0x1005ed4e8 NowPlayingQueueCell::FUN_1005ed4e8
- `.cxx_destruct`: gets metadata via FUN_100005760, calls its value-witness destroy (+0x8 slot) on self, returns self. Destroys stored Swift properties (inferred).

## 0x1005ec37c NowPlayingQueueCell::FUN_1005ec37c
- Returns constant 0x1013fe8a0 (ObjC class object, `_objc_opt_self` injected). Inferred: TextView class, since it is called immediately before the TextView alloc.

## 0x1005eca64 NowPlayingQueueCell.ArtworkContainerView::FUN_1005eca64
- Does: `initWithFrame:` body of the artwork container (caller `ArtworkContainerView::initWithFrame:`). Zeroes cachingReference, artwork and badgeArtworkCatalog. Creates `MusicCoreUI.Artwork` (default init) and `MusicCoreUI.Artwork.View(configuration:)`, stores it in artworkView, sets badgeArtworkView to nil, calls `super initWithFrame:`, and adds artworkView as a subview.
- Fields r/w: w `cachingReference`, `artwork`, `badgeArtworkCatalog` (0); w `artworkView` (new); w `badgeArtworkView` (0); r `artworkView` (for addSubview).
- Calls out: `MusicCoreUI.Artwork.init()` (`__s11MusicCoreUI7ArtworkVACycfC`), `MusicCoreUI.Artwork.View.init(configuration:)`, `_objc_allocWithZone` on Artwork.View metadata, `_objc_msgSendSuper2 initWithFrame:`, `addSubview:`, `___chkstk_darwin` (stack buffer for Artwork metadata), FUN_1005ece9c(0).
- Values: none beyond nil (0) stores.
- Unsure: Contents of the stack-built Artwork configuration are not visible.

## 0x1005ed370 NowPlayingQueueCell.ArtworkContainerView::FUN_1005ed370
- Does: `initWithCoder:` body of the artwork container (caller `ArtworkContainerView::initWithCoder:`). Same zeroing and artworkView creation as 0x1005eca64, but no super init and no addSubview. Always ends in a Swift `fatalError` in Music/NowPlayingQueueCell.swift.
- Fields r/w: w `cachingReference`, `artwork`, `badgeArtworkCatalog` (0); w `artworkView`; w `badgeArtworkView` (0).
- Calls out: chkstk_darwin, `MusicCoreUI.Artwork.init()`, `Artwork.View.init(configuration:)`, `_objc_allocWithZone`, `_assertionFailure`.
- Values: line 0x173 (371) stored on the stack just before the fatal-error call (inferred to be its line argument). File name length 0x1f.
- Unsure: Whether the trap is intended.

## 0x1005ecbe4 NowPlayingQueueCell.ArtworkContainerView::FUN_1005ecbe4
- Does: `layoutSubviews` of the artwork container. Calls super `layoutSubviews`. If `badgeArtworkCatalog` is nil, it sets artworkView's frame from bounds. Otherwise it reads and sets artworkView frames, and if `badgeArtworkView` is non-nil it also sets its frame. Returns 0.
- Fields r/w: r `badgeArtworkCatalog`, `artworkView`, `badgeArtworkView`. No writes to fields.
- Calls out: FUN_1005ece9c(0), `_objc_msgSendSuper2 layoutSubviews`, `bounds`, `frame`, `setFrame:`, `_swift_once` on DAT_10143bc30 (FUN_1005e98ec) and DAT_10143bc38 (FUN_1005e98c8).
- Values: none literal. `setFrame_(0,0,0)` appears on line 815 (argument shape only, CGRect values not shown).
- Unsure: The decompile loses receivers and arguments for several setFrame: calls (lines 813-834), so the exact frame targets are not confirmed.

## Summary

Classes covered:
- `NowPlayingQueueCell`: init(frame:) body, init(coder:) body, layout helper, lazy metadata guard, `.cxx_destruct`, class-ref getter.
- `NowPlayingQueueCell.TextView`: no functions of its own here. Appears only as titleLabel's type (init and `didLayoutSubviews` closure slot).
- `NowPlayingQueueCell.ArtworkContainerView`: initWithFrame:, initWithCoder:, layoutSubviews.

Flows seen:
- Cell construction: zero stored properties, then build artworkContainerView (MusicCoreUI.Artwork.View), titlesStackView (vertical; titleLabel and subtitleLabel arranged), titleLabel (TextView), subtitleLabel, and explicitBadgeLabel (hidden, text from ExplicitRestrictionsController.symbol, placed in contentView). Then super initWithFrame:, 8 constraints activated, and trait-change registration.
- initWithCoder: path: same builds, then an unconditional fatalError for both the cell (line 211) and the artwork container (line 371). These coder inits are not usable.
- Explicit badge positioning: in layout, when `isExplicit` is set, cached title text and bounds are compared, and the badge transform is recomputed from the title's text rect (inferred).
- Artwork container layout: frame handling for artworkView and badgeArtworkView, depending on whether badgeArtworkCatalog is set.
- Trait-change handlers FUN_1005ecec0 and FUN_1005ecee4 are registered here but their bodies are not in this file.

Most important addresses:
- 0x1005ea030 (cell init body: views, constraints, trait registration)
- 0x1005eb2a4 (explicit badge transform in layout)
- 0x1005ed008 (cell initWithCoder: body, traps at line 211)
- 0x1005eca64 (ArtworkContainerView initWithFrame: body)
- 0x1005ecbe4 (ArtworkContainerView layoutSubviews)
