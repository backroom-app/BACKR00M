# queue-2-p4 notes (Music.app iOS 27.0.1, Ghidra decompile)

Source: /home/user/ghidra-out/batches/small/queue-2-p4.c (1042 lines, 11 function blocks).
Class names are not in the function headers (`FUN_<addr>` only); class and method names below come from the `called by:` line and are marked inferred where that is the basis. No CarPlay (MCD*, CPUI*, Car*) functions appear in this file.

## 0x10060c5d8 NowPlayingHistoryHeaderView::initWithFrame: (inferred from caller)
- Does: Frame initializer of the history header (inferred). Creates a BackdropView stored in `gradientView`, a "History" title label, a plain-style "Clear" UIButton with a touchUpInside handler, a second BackdropView-typed view (not stored in a field), and 9 Auto Layout constraints. Calls super `initWithFrame:`. If the MediaPlayer feature flag is on, enables the gradient mask and adds gradientView as a subview. Registers a content-size-category notification observer and calls FUN_10060d494 for trait-based styling.
- Fields r/w:
  - NowPlayingHistoryHeaderView::clearButton: w (zeroed, then set to the new UIButton); r (old value read at 136, then self.clearButton read for constraints and subviews)
  - NowPlayingHistoryHeaderView::sizeCategoryObserver: w (zeroed, then the NotificationObserver)
  - NowPlayingHistoryHeaderView::gradientView: w (BackdropView)
  - NowPlayingHistoryHeaderView::clearButtonAction: w (two words zeroed; closure slot)
  - BackdropView::gradientMaskType: r (old value), w (set to 1), only inside the feature-flag branch
- Calls out:
  - Apple/Swift: UILabel init; UIButton.Configuration.plain(), setTitle, contentInsets getter; UIButton(configuration:primaryAction:); UIFont preferred style (Headline); UIFont system weight Regular (FUN_10102e6a0); UIContentSizeCategory max; NSLayoutConstraint activation (array bridged, activateConstraints:); addSubview; objc_msgSendSuper2 `initWithFrame:`; MusicUtilities.ControlEventHandling.on(_:handler:) (event 0x40); MusicUtilities.NotificationObserver init (name, object, dispatchOnMainThread, usesLocalCenter, handler); MusicCore.AccessibilityIdentifier.name; UIView.withAccessibilityIdentifier; LocalizationValue / localized(table:bundle:locale:comment:); FeatureFlags `isEnabled` for MusicUtilities.Feature.MediaPlayerON; swift_unknownObjectWeakInit (weak self capture).
  - FUN_10060d6dc (class ref, see below); FUN_100005760 and FUN_100005e48 (type/metadata helpers); FUN_100176a0c (feature-flag context, inferred); FUN_100482d88 (BackdropView metatype, inferred); FUN_10048284c (BackdropView alloc/init, inferred); FUN_100482468 (gradientMaskType change handler, inferred); FUN_10060d7e8 (touchUpInside handler, not in file); FUN_10060d7f0 (notification handler, not in file); FUN_10060d494 (trait styling helper, in file).
  - objc_stub (unresolved selectors): FUN_101018980 (anchor), FUN_101019820 and FUN_101019900 (anchor constraint with constant), FUN_101020e20 (layout guide), FUN_10101c620, FUN_10102f000, FUN_101023440, FUN_101029ac0 (arg 1), FUN_101027420 (arg 3), FUN_10102e6a0 (system font), FUN_101023660 (preferred font).
- Values:
  - Title label text: "History" (LocalizationValue literal, localized, no comment). Accessibility identifier string length 36 (inferred from Swift string header 0xd000000000000024; content not in file).
  - Title font: UIFont preferred, UIFontTextStyleHeadline.
  - Title: adjustsFontForContentSizeCategory = true (1); maximumContentSizeCategory = UIContentSizeCategoryExtraExtraExtraLarge; translatesAutoresizingMaskIntoConstraints = false.
  - Clear button title: "Clear" (localized). Accessibility identifier length 42 (inferred). UIButton.Configuration.plain(). Font only when FUN_10102f000 returns nonzero: UIFont system size (extraout_d0, not resolvable here), weight UIFontWeightRegular.
  - Clear button: maximumContentSizeCategory = XXXL; translatesAutoresizingMaskIntoConstraints = false.
  - Control event: touchUpInside = 0x40 (UIControl.Event raw 1<<6).
  - Constraints (9, activated together):
    1. v2.top == self.top
    2. v2.leading == self.leading
    3. v2.trailing == self.trailing
    4. v2.bottom == self.bottom
    5. titleLabel[FUN_101018980] == self[FUN_101018980] (anchor equality, no constant)
    6. titleLabel.leading == guide(FUN_101020e20(self)).leading
    7. titleLabel.trailing (FUN_101019900) with constant -10.0 (0xc024000000000000) against clearButton.leading
    8. clearButton[FUN_101018980] == self[FUN_101018980]
    9. clearButton.trailing (FUN_101019820) against guide.trailing, constant = param_4 (a register argument, not a literal)
  - Gradient: BackdropView::gradientMaskType = 1 (only if MediaPlayer flag on). Flag: MusicUtilities.Feature.MediaPlayerON.
  - Notification observer: object nil, dispatchOnMainThread true, usesLocalCenter true (args 0, 1, 1). Name not resolved; inferred UIContentSizeCategory.didChangeNotification (from field name sizeCategoryObserver).
  - Subview order: v2, titleLabel, clearButton (line 190 call lost its argument; see Unsure).
- Unsure:
  - Class and method name inferred from the `called by:` line and the `objc_msgSendSuper2 "initWithFrame:"` call.
  - Receiver of ControlEventHandling.on (line 180) is not recoverable; probably clearButton (inferred).
  - Line 190 `addSubview_(self)` has no visible argument; probably self.clearButton (inferred, guarded by a nil check).
  - The second BackdropView-typed view (line 171) is not stored in any field.
  - Meaning of the objc_stub calls with literal args (FUN_101029ac0 arg 1, FUN_101027420 arg 3, FUN_10102b740) is unresolved.
  - Stack byte `local_a0.super_class._7_1_ = 2` is set but its purpose is not visible here.
  - Nil checks on self.clearButton trap via SoftwareBreakpoint; these are guards, not behavior.

## 0x10060d700 NowPlayingHistoryHeaderView::init?(coder:) (inferred from caller)
- Does: Required coder initializer, which traps. Zeroes clearButton and sizeCategoryObserver, creates the gradientView BackdropView and zeroes clearButtonAction, then calls assertionFailure/fatalError.
- Fields r/w: NowPlayingHistoryHeaderView::clearButton w (0); ::sizeCategoryObserver w (0); ::gradientView w; ::clearButtonAction w (0, 0).
- Calls out: FUN_100482d88, FUN_10048284c, _objc_allocWithZone, `$ss17_assertionFailure...` with message "Fatal error" (length 11), file "Music/NowPlayingHistoryHeaderView.swift", line 0x27 (39).
- Values: line 39 (0x27); "Fatal error" message string.
- Unsure: Does not return (trap). No super init call.

## 0x10060d6dc NowPlayingHistoryHeaderView class ref (inferred)
- Trivial: returns a constant class-object pointer 0x1013feed0 (`_objc_opt_self` injection). Used as the class receiver for the super calls in the header functions.

## 0x10060d324 NowPlayingHistoryHeaderView::layoutSubviews (inferred from caller)
- Does: Calls super `layoutSubviews`. If the MediaPlayer flag is on, sets a 5 pt tall strip frame below the gradientView's maxY across self's width. Always returns 0.
- Fields r/w: NowPlayingHistoryHeaderView::gradientView r (frame source); BackdropView frame is set (receiver unresolved).
- Calls out: _objc_msgSendSuper2 `layoutSubviews`; FUN_100176a0c; FeatureFlags isEnabled (MediaPlayerON); CGRectGetMaxY; CGRectGetWidth; objc_stub::bounds; objc_stub::setFrame_; FUN_10060d6dc.
- Values:
  - Frame: x = 0, height = 0x4014000000000000 = 5.0. y = maxY of the rect from bounds/gradientView (inferred). Width = CGRectGetWidth(bounds).
- Unsure: The setFrame_ receiver is reused as a local `self` in the decompile (holds the flag bool); the real receiver is probably gradientView (inferred). Flag-off path returns 0 too.

## 0x10060e9b8 (shared helper, no class) Bool associated-object reader
- Does: Reads a Bool stored as an associated object on a view (the flag written by FUN_10060ea94) and returns it as UInt8. Returns 0 if no associated object or the cast fails. Called by applyLayoutAttributes: of the Queue, History and AutoPlay headers (per caller line).
- Fields r/w: none (reads associated object).
- Calls out: `swift_once` guarding DAT_10143c528 with FUN_10060fe7c (lazy key init); `_objc_getAssociatedObject`; `_$ss018_bridgeAnyObjectToB0yypyXlSgF`; `_swift_unknownObjectRelease`; `_swift_dynamicCast` (to Swift.Bool); FUN_100013778 (cleanup on nil path).
- Values: none (association key is DAT_10143c530, set up in FUN_10060fe7c, same key as used by FUN_10060ea94).
- Unsure: Receiver object and key argument are not visible in this decompile (object is the caller's view). Key identity inferred from DAT_10143c530 use in FUN_10060ea94.

## 0x10060d494 NowPlayingHistoryHeaderView trait-styling helper (inferred from callers)
- Does: Applies trait-dependent styling to the history header: a Bool trait read from traitCollection decides the tint and compositing treatment of clearButton and the background color. The background is set only when userInterfaceIdiom != 6 (raw enum value; inferred UIUserInterfaceIdiom.vision).
- Fields r/w: NowPlayingHistoryHeaderView::clearButton r (must be nonnull, else trap); self.backgroundColor w (via setBackgroundColor:); clearButton.tintColor w; clearButton.layer.compositingFilter w.
- Calls out: objc_stub::traitCollection, FUN_10003a688 (trait value helper), `$sSo17UITraitCollectionC5UIKit...ig` (Bool trait subscript getter, trait DAT_10131a360), userInterfaceIdiom, systemBackgroundColor, clearColor, setBackgroundColor:, setTintColor:, layer, setCompositingFilter:, swift_once guarding DAT_10143a550 with FUN_1005c45b8 (lazy tint color DAT_1014d2da8), _swift_unknownObjectRelease.
- Values:
  - Background: trait bool 0 -> UIColor.systemBackgroundColor; trait bool 1 -> UIColor.clearColor. Skipped entirely when idiom == 6.
  - Tint: trait bool 1 -> cached lazy color DAT_1014d2da8; otherwise nil.
  - Compositing filter: set only in the trait-true branch (value not resolvable).
- Unsure:
  - In the trait-false branch the decompile passes the button pointer (IVar3) as the tint operand; this looks like a decompile artifact, so the tint-false behavior is unclear.
  - The compositing filter argument also reuses the layer pointer; the real CA filter value is unresolved.
  - Whether DAT_1014d2da8 is a specific UIColor is inferred from the lazy init.

## 0x10060d7f8 NowPlayingAutoPlayHeaderView::initWithFrame: (inferred from caller)
- Does: Frame initializer of the autoplay header (inferred). Creates two BackdropViews (backdropView, bottomGradientView), a title label "AutoPlay", a subtitle label, and an SF Symbol UIImageView "infinity". Sets properties, calls super initWithFrame:, sets the bottom gradient mask, adds subviews (bottom gradient gated by MediaPlayer flag), builds 10 constraints (one at priority 750), activates them, and registers two trait-change handlers. Returns self.
- Fields r/w:
  - NowPlayingAutoPlayHeaderView::backdropView w
  - NowPlayingAutoPlayHeaderView::bottomGradientView w; BackdropView::gradientMaskType r (old), w (= 1)
  - NowPlayingAutoPlayHeaderView::titleLabel w
  - NowPlayingAutoPlayHeaderView::subtitleLabel w
  - NowPlayingAutoPlayHeaderView::autoplayImageView w
- Calls out:
  - Apple/Swift: UILabel init; UIFont preferred style (Headline, Footnote); UIColor.labelColor, secondaryLabelColor; UIImage.systemImageNamed:withConfiguration:; UIImageSymbolConfiguration (FUN_101019300); UIImageView(image:); layer.setAllowsGroupBlending:; NSLayoutConstraint activate; addSubview; registerForTraitChanges (two calls); objc_msgSendSuper2 `initWithFrame:`; MusicCore.AccessibilityIdentifier.name; LocalizationValue / localized; FeatureFlags isEnabled (MediaPlayerON); swift_getObjectType; traitCollection.
  - FUN_100005760 (type helper); FUN_100039dfc and FUN_100039e50 (trait helpers); FUN_100176a0c (feature flag context); FUN_10027db04 (array type); FUN_10060e618 (not in file); FUN_10060e8d4 (class ref); FUN_10060e8f8 and FUN_10060e91c (trait handlers, not in file); FUN_10069c590 (Bool helper giving the hidden state, inferred); FUN_100482468; FUN_10048284c; FUN_100482d88; FUN_10027db04.
  - objc_stub (unresolved selectors): FUN_101018980 (anchor), FUN_101019300, FUN_1010161a0, FUN_10102b740, FUN_101029ac0, FUN_101023660, FUN_10101cfe0, FUN_101030340, FUN_10101c400, FUN_101019820, FUN_101030420 (priority), FUN_101020e20 (layout guide).
- Fields r/w note: constraint array has 10 entries; the layout guide is FUN_101020e20(self) (inferred).
- Values:
  - backdropView and bottomGradientView: BackdropView (type from FUN_100482d88).
  - Title label: text "AutoPlay" (LocalizationValue literal, localized). Identifier length 37 (inferred). Font UIFontTextStyleHeadline (preferred). adjustsFontForContentSizeCategory = true; maximumContentSizeCategory = XXXL; translatesAutoresizingMaskIntoConstraints = false; FUN_101029ac0(title, 1) (numberOfLines 1, inferred); FUN_10102b740(title, 1) and FUN_1010161a0(title, 1) (args unresolved).
  - Subtitle label: text is a localized string of length 31 (inferred from header 0xd00000000000001f; content not in file). Identifier length 40 (inferred). Font UIFontTextStyleFootnote. Text color UIColor.secondaryLabelColor. adjustsFontForContentSizeCategory = true; maximumContentSizeCategory = XXXL; translatesAutoresizingMaskIntoConstraints = false; FUN_101029ac0(subtitle, 0) (numberOfLines 0, inferred); FUN_10102b740 (1), FUN_1010161a0 (1).
  - Image view: SF Symbol named "infinity" (0x7974696e69666e69). Configuration: point size 15.0 (0x402e000000000000); second argument 7 (unresolved). Tint UIColor.labelColor; contentMode = 4 (UIView.ContentMode raw 4, inferred .center); identifier length 37 (inferred); translatesAutoresizingMaskIntoConstraints = false.
  - Layer: allowsGroupBlending = false.
  - Bottom gradient: gradientMaskType = 1.
  - Constraints (10, priority set on the last one):
    1. imageView.leading == guide.leading
    2. imageView anchor (FUN_10101cfe0) == anchor (FUN_101030340) on the same view, no constant (unresolved pair)
    3. imageView[FUN_101018980] == titleLabel[FUN_101018980]
    4. titleLabel anchor (FUN_10101c400) vs self.top with constant 27.0 (0x403b000000000000); relation unresolved
    5. titleLabel.leading vs imageView.trailing with constant 2.0 (0x4000000000000000); relation unresolved
    6. titleLabel.trailing == guide.trailing
    7. subtitle.leading == guide.leading
    8. subtitle.top vs titleLabel.bottom with constant 1.0 (0x3ff0000000000000); relation unresolved
    9. subtitle.trailing == titleLabel.trailing
    10. subtitle.bottom vs self.bottom with constant -8.0 (0xc020000000000000), priority 750.0 (float 0x443b8000)
  - Gradient flag gate: MusicUtilities.Feature.MediaPlayerON (gates addSubview of bottomGradientView).
  - Trait registration: two registrations; trait definitions DAT_10131a360 (handler FUN_10060e8f8) and DAT_10131a380 (handler FUN_10060e91c). Second registration also reads a Bool trait (DAT_10131a380) and calls setHidden_ with FUN_10069c590(result).
- Unsure:
  - Constraint relations (= vs <= vs >=) for entries 4, 5, 8 are not visible; they come from FUN_101019820 and FUN_101019900.
  - Receiver of the setHidden_ call is unresolved (decompile returns the release result); the hidden target is not named.
  - FUN_10060e618(0) call is not in this file; purpose unknown.
  - Subtitle string content cannot be read from this file.
  - The number and meaning of args on FUN_101029ac0, FUN_10102b740, FUN_1010161a0 are inferred only.

## 0x10060e8d4 NowPlayingAutoPlayHeaderView class ref (inferred)
- Trivial: returns constant class-object pointer 0x1013ff008 (`_objc_opt_self` injection). Used as class receiver for super calls.

## 0x10060e50c NowPlayingAutoPlayHeaderView::layoutSubviews (inferred from caller)
- Does: Calls super `layoutSubviews`, then sets the backdrop frame to self's bounds and places the bottom gradient strip below the backdrop's maxY across self's width. Returns 0.
- Fields r/w: NowPlayingAutoPlayHeaderView::backdropView r; ::bottomGradientView r (frame source) and frame set (receiver unresolved).
- Calls out: FUN_10060e8d4; _objc_msgSendSuper2 `layoutSubviews`; objc_stub::bounds; objc_stub::frame; objc_stub::setFrame_; CGRectGetMaxY; CGRectGetWidth.
- Values: strip height 0x4014000000000000 = 5.0; x = 0; y = maxY(backdropView.frame) (inferred).
- Unsure: setFrame_ receivers and one-arg setFrame_ call (line 838) have arguments lost in the decompile; the backdrop frame is inferred to equal self.bounds.

## 0x10060ea94 CompositionalLayout sticky-header helper (no name; inferred from caller `_TtCC5Music29NowPlayingQueueViewController19CompositionalLayout::layoutAttributesForSupplementaryViewOfKind:atIndexPath:`)
- Does: For a supplementary (section header) view param_5, decides whether it is pinned or pushed off by the next section's header, sets its frame and alpha, sets zIndex, and stores a Bool flag (header minY <= visible minY) as an associated object. Returns nil early if the layout's dataSource is nil or if section identifier 5 is not present in the diffable snapshot. Section identifier 5 is used as the reference section (inferred).
- Fields r/w:
  - CompositionalLayout::dataSource r (diffable data source; nil => return).
  - Associated object on param_5 (key DAT_10143c530) w: NSNumber(Bool), policy 3.
- Calls out: `_$s5UIKit34UICollectionViewDiffableDataSourceC8snapshot...` (snapshot); NSDiffableDataSourceSnapshot.sectionIdentifiers; thunk_FUN_10087e114(5, sections) (lookup, returns found/index); IndexPath init (item:section:) and bridging; `_objc_setAssociatedObject`; objc_stub::FUN_10101d6e0 (indexPath of view, inferred), FUN_101015660 (section-index setter for layout, inferred), FUN_101020d20 (attributes lookup, inferred), FUN_10102cb60 (zIndex setter, inferred); objc_stub::frame, bounds, setFrame:, setAlpha:; CGRectGetMinY, CGRectGetMaxY, CGRectGetHeight; swift_once guarding DAT_10143c528 with FUN_10060fe7c.
- Values:
  - Section identifier literal 5 passed to thunk_FUN_10087e114.
  - Alpha set to 0x3ff0000000000000 = 1.0.
  - zIndex (FUN_10102cb60 arg) = 0x7fffffffffffffff = Int.max (inferred).
  - Associated-object policy 3 (inferred OBJC_ASSOCIATION_COPY_NONATOMIC).
  - Frame adjustments are comparisons of minY/maxY/height only (no literal constants).
- Unsure:
  - The overall pinned/pushed-off behavior is inferred from the minY/maxY comparisons and the neighbor (index-1 / section lVar2) lookup; no UI constant beyond the above.
  - param_1 is a 16-byte register value and param_2 to param_4 are register args; the rect they represent is not named.
  - thunk_FUN_10087e114 returns a found flag and an index; its name is not in this file.
  - The 1-based vs 0-based section comparison is ambiguous in the decompile.

## 0x10060fe58 CompositionalLayout class ref (inferred)
- Trivial: returns constant class-object pointer 0x1013ff168 (`_objc_opt_self` injection). Callers are CompositionalLayout methods; the class is inferred from those callers.

## Summary
- Classes covered (inferred from caller lines): NowPlayingHistoryHeaderView (initWithFrame:, init?(coder:), layoutSubviews, trait helper, class ref); NowPlayingAutoPlayHeaderView (initWithFrame:, layoutSubviews, class ref); NowPlayingQueueViewController.CompositionalLayout (sticky-header helper, class ref); one shared Bool associated-object reader used by three header applyLayoutAttributes: methods.
- Flows seen:
  - History header: construct backdrop, title "History", clear button "Clear" with touchUpInside (0x40), 9 constraints, optional MediaPlayer gradient strip (5 pt), size-category observer, trait-based background/tint.
  - AutoPlay header: backdrop pair, title "AutoPlay", footnote-style subtitle, SF Symbol "infinity" (15 pt), 10 constraints (one at priority 750), 2 trait registrations, 5 pt bottom strip.
  - Queue sticky header: a Bool "header at top" flag is stored per header view (key DAT_10143c530) and read back by the applyLayoutAttributes: callers.
  - Feature gate: MusicUtilities.Feature.MediaPlayerON controls the gradient mask and strip in both headers.
- Most important addresses:
  - 0x10060c5d8 (History header initWithFrame:, full UI construction)
  - 0x10060d7f8 (AutoPlay header initWithFrame:, full UI construction)
  - 0x10060ea94 (queue sticky header helper)
  - 0x10060e9b8 (shared Bool associated-object reader)
  - 0x10060d494 (History trait styling helper)
  - 0x10060d700 (History init?(coder:) trap)
