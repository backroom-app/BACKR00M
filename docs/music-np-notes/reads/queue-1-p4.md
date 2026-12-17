# queue-1-p4 notes

Source: /home/user/ghidra-out/batches/small/queue-1-p4.c (431 lines, 7 functions, read in full). Ghidra output, Music.app iOS 27.0.1. Values below are from the decompile; hex double bit patterns converted to decimals.

## 0x100280c30 NowPlayingQueueAddCell::initWithFrame: (FUN_100280c30)
- Does: Designated init for the queue "add" cell. Calls super initWithFrame:, then builds a background view (with a 0.5pt border and a corner configuration), a "plus" SF Symbol image view, and a localized body-text label, arranges them in contentView, and activates 9 Auto Layout constraints. Returns 0 (self).
- Fields r/w: none read or written directly through Swift field offsets. Writes only to its own locals and to the constraint array.
- Calls out:
  - Super: `_objc_msgSendSuper2` with `initWithFrame:` (called on the super struct at register0x8 - 0x90).
  - Accessibility: `MusicCore.AccessibilityIdentifier.name(String)` twice (raw literals 0xd000000000000018 and 0xd00000000000001e, each with a second word 0x800000010107f580 / 0x800000010107f5a0 / 0x800000010107f5c0 pointing to string data, not decoded); `UIAccessibilityIdentification.musicAccessibilityIdentifier` setter; `UIView.withAccessibilityIdentifier`.
  - Background view: `UIView(MusicUtilities).forAutolayout`, `UIView(MusicUtilities).border` setter, `UIView.cornerConfiguration` setter (`UIKit.UICornerConfiguration`, `MusicCoreUI.small` getter, via `FUN_100281820`-style metadata helpers).
  - Colors: `UIColor.labelColor`, `colorWithAlphaComponent:`, `setBackgroundColor:`, `setTintColor:`, `setTextColor:`.
  - Image: `UIImage systemImageNamed:` with string "plus"; `UIImageView initWithImage:`; `setPreferredSymbolConfiguration:`; `UIImageSymbolConfiguration` built via `FUN_101019240`.
  - Font: `MediaCoreUI.UIFont.preferredFont(forTextStyle:weight:)` with `UIFontTextStyleTitle3` and `UIFontWeightSemibold` (for the symbol); `UIFont` via `FUN_101023660` with `UIFontTextStyleBody` (for the label); `setFont:`.
  - Label text: `String.LocalizationValue(stringLiteral:)` (literal length 0x12 = 18 bytes), `Locale.current`, `String.localized(table:bundle:locale:comment:)` with table/bundle/comment nil; `setText:`.
  - Layers: `layer` then `setAllowsGroupBlending:` and `setAllowsGroupOpacity:` on the cell's layer.
  - Container: `contentView` (`objc_stub::contentView`) twice; `addSubview:` (background into contentView; a second addSubview whose argument Ghidra dropped, see Unsure).
  - `FUN_100281728(0)` (see next function).
  - Constraints: `FUN_100005760` (generic array/metadata helper), `_swift_allocObject` (size 0x68), `NSLayoutConstraint` via `FUN_100005e48`, `constraintEqualToAnchor:`, `FUN_101019820` (constraint with constant), `FUN_101019860` (uses global DAT_1014d3030 after `_swift_once(DAT_10143bc38, FUN_1005e98c8)`), `leadingAnchor`, `trailingAnchor`, `Array._bridgeToObjectiveC` (NSArray), `NSLayoutConstraint.activateConstraints:`.
  - Other: `_swift_release_x24`, `_swift_bridgeObjectRelease`, `_objc_allocWithZone` (UIView, UILabel, UIImageView), `init`.
- Values:
  - Background `labelColor` alpha: 0x3fb47ae147ae147b = 0.08.
  - Border: `UIView.border` (`Border` struct) with width 0x3fe0000000000000 = 0.5, color = `labelColor` at alpha 0.08 (the HashTable init receives 0.5 and the alpha-0.08 color).
  - Corner: `UICornerConfiguration.small` (MusicCoreUI).
  - Symbol: system image "plus"; font text style Title3, weight Semibold.
  - Label: text style Body; text color and tint use `labelColor` (alpha 1, no alpha applied).
  - Layer: `allowsGroupBlending = false`, `allowsGroupOpacity = false`.
  - Constraint constants: one `constraintEqualToAnchor`-with-constant call uses 0x4028000000000000 = 12.0 (leading of label equals trailing of background plus 12.0, see below).
  - Array count stored at constraint-array offset +0x10 = 9 (9 constraints). Capacity word 0x13 (19) as stored by Ghidra; not a visible value.
- Constraints (order as stored at +0x20 .. +0x60; anchor helper names are unnamed in the decompile):
  1. background.leading == (FUN_101020e20(0)).leading (inferred: the container's leading)
  2. FUN_101030340(background) == FUN_10101cfe0(background) (anchor pair, names unknown)
  3. FUN_101019860(FUN_10101cfe0(background), DAT_1014d3030) (single-anchor constraint with a global constant; global set by once-init FUN_1005e98c8; unknown value)
  4. FUN_101018980(background) == FUN_101018980(contentView) (anchor pair, unnamed)
  5. FUN_101018980(0) == FUN_101018980(background) (anchor pair, unnamed; receiver 0 in decompile)
  6. FUN_101018960(0) == FUN_101018960(background) (anchor pair, unnamed)
  7. FUN_101018980(label) == FUN_101018980(contentView) (anchor pair, unnamed)
  8. label.leading == background.trailing with constant 12.0 (FUN_101019820(leading, 12.0, trailing))
  9. label.trailing == (FUN_101020e20(0)).trailing (inferred: container trailing)
- Unsure:
  - Which view is which: the first UIView (forAutolayout) is treated as the background/border view (IVar3); the label and image view are the other two. Exact wiring between the image view and the background is inferred from `addSubview:` at the image step.
  - Line 130 `addSubview:(contentView, contentView)` looks like a Ghidra artifact (argument lost); the intended child is most likely the label, inferred.
  - Anchor helper names (`FUN_101018980`, `FUN_101018960`, `FUN_101030340`, `FUN_10101cfe0`, `FUN_101020e20`) are unnamed; which anchors (top/bottom/centerY/etc.) is unknown.
  - Constant DAT_1014d3030 value unknown.
  - Accessibility identifier strings are not decoded.

## 0x100281728 (FUN_100281728) NowPlayingQueueAddCell: contentView layer compositing reset
- Does: Sets `contentView.layer.compositingFilter = nil` after reading a trait value from `traitCollection`. Called from initWithFrame: and traitCollectionDidChange:.
- Fields r/w: none directly.
- Calls out: `contentView` (objc_stub), `layer`, `traitCollection`, `FUN_10003a688` (converts traitCollection), `UITraitCollection` subscript getter `_$sSo17UITraitCollectionC5UIKitEy...luig` (trait key `DAT_10131a360`), `setCompositingFilter:`, `_swift_unknownObjectRelease`.
- Values: compositingFilter = nil (0).
- Unsure: trait key identity (DAT_10131a360) unknown; the trait read result is discarded (no visible branch on it). The "SoftwareBreakpoint" branch is a dead/unreachable guard, ignored.

## 0x100281820 (FUN_100281820) helper
- Does: Returns a constant 16-byte value (0x1013f6af8), unnamed.
- Trivial: returns a fixed pointer-sized value; type unknown.

## 0x100c08708 MPCPlayerRequestTracklistRange.upNextPlayingItems getter (static)
- Does: Trivial static accessor; returns the address of the static storage `__sSo30MPCPlayerRequestTracklistRange...upNextPlayingItemsABvpZ`.
- Calls out: none.

## 0x1002fa454 (FUN_1002fa454) NowPlayingQueueViewController wrapper
- Does: Thin wrapper; calls FUN_1000057d4 with param_1, DAT_10142ece0 and TargetClassDescriptor_101186978, then returns. Callers include dealloc, viewWillDisappear:, viewDidDisappear:, viewSafeAreaInsetsDidChange.
- Fields r/w: none.
- Calls out: FUN_1000057d4 (unnamed; inferred to be a helper taking a class descriptor, e.g. a cast or teardown).
- Values: none.
- Unsure: the purpose of FUN_1000057d4 is not visible in this batch.

## 0x100301d98 (FUN_100301d98) destroy-and-return helper
- Does: Calls `param_2` with 0 to obtain a Swift metadata pointer, then calls the value-witness slot at +8 (destroy) on `param_1` with that metadata, and returns `param_1`. Callers include `.cxx_destruct` of NowPlayingQueueViewController and several FUN_ handlers.
- Fields r/w: none.
- Calls out: the metadata accessor passed as `param_2` (indirect call); VWT destroy slot (inferred).
- Values: none.
- Unsure: which stored property this destroys is decided by the caller, not visible here.

## 0x1002fc680 NowPlayingQueueViewController: stored-property initialization (initWithCoder:)
- Does: Initializes the controller's stored properties to defaults (nil/zero/empty), creates the prefetching controller, history request controller, and haptic feedback generator, reads a persisted UserDefault flag, then ends in a `_assertionFailure` call ("Fatal error", file "Music/NowPlayingQueueViewController.swift", line 378 (0x17a)). The code after that call is an unreachable SoftwareBreakpoint trap.
- Fields r/w (Apple names; all written, none read):
  - `updateContext`: initialized via FUN_1004515e4 (unnamed; inferred setup).
  - `prefetchingController`: strong ref set to a new instance of an unnamed ObjC class (`objc_allocWithZone` then `init`), after FUN_10023f58c(0).
  - `___lazy_storage___collectionView` = nil.
  - `delegate`: weak (unknown object) set to nil via `_swift_unknownObjectWeakInit`; second word = 0.
  - `bottomContentInset` = 0 (Double).
  - `playerResponseSubscription` = nil.
  - `_playerResponse`: set to the result of a vtable call (+0x1b0) on the global at DAT_1014d28b8, after `_swift_once(DAT_101430cf8, FUN_100009860)`. Type unknown (inferred: a shared player-response object).
  - `historyRequestController`: new `MPRequestResponseController` (alloc/init).
  - `_historyResponse` = nil.
  - `dataSource` = nil.
  - `bindings` = empty Swift array (`__swiftEmptyArrayStorage`).
  - `useListeningHistoryObserver` = nil.
  - `sharedListeningCancellable` = nil.
  - `applicationCapabilitiesSubscription` = nil.
  - `headerSizingView` = nil.
  - `autoPlayHeaderSizingView` = nil.
  - `dragDropController` = nil.
  - `upNextSectionMinY` = 0 (Double).
  - `sharedListeningParticipantsCount` = 0.
  - `didAppearOnce` = false (0).
  - `didScrollToUpNext` = false (0).
  - `previousContentSize` = (0, 0) (CGSize).
  - `feedbackGenerator`: new `UIImpactFeedbackGenerator` via `objc_stub::FUN_10101edc0(obj, 3)` (inferred initWithStyle:; style 3 = UIImpactFeedbackStyle.soft, inferred from UIKit enum ordering).
  - `currentSection` = 3 (enum raw value, Int8; case unknown).
  - `wantsPlayingItemHeader` = false.
  - `needsEmptyState` = false.
  - `___lazy_storage___emptyStateLabel` = nil.
  - `_hasSeenSharedListeningQueueItemRemoveAlert`: 64-byte value filled from `MusicUtilities.UserDefault.wrappedValue` (defaults: `standardUserDefaults`, key: 42-byte string literal at 0x800000010107fe00, default value byte = 2). Type of the stored value unknown.
  - `lastSeenBounds` = CGRect zero (4 doubles).
  - `initialDraggingOffset` = CGPoint (0, 0).
  - `shouldPlayHapticFeedback` = false.
  - `onEndContextMenuInteraction` = nil closure (two words zero).
  - `canPresentTooltip` = true (1).
- Calls out:
  - `FUN_1004515e4`, `FUN_10023f58c`, `FUN_100005760` (type metadata), `FUN_100008ed8`, `FUN_100009860` (via swift_once).
  - `_swift_unknownObjectWeakInit`, `_swift_once`, `_objc_allocWithZone`, `_objc_opt_self`, `objc_stub::init`, `objc_stub::standardUserDefaults`, `objc_stub::FUN_10101edc0`.
  - `_$s14MusicUtilities11UserDefaultV12wrappedValue8defaults3key...` (UserDefault wrapped-value init, with `NSUserDefaults`).
  - `_$ss17_assertionFailure__4file4line5flags...` (fatal error path).
- Values:
  - Haptic: UIImpactFeedbackGenerator style 3 (inferred soft).
  - Assertion: file string length 0x29 (41) = "Music/NowPlayingQueueViewController.swift"; line 0x17a = 378; flags 2.
  - Default value for the UserDefault flag: 2 (byte). Key string length 0x2a = 42 bytes (not decoded).
  - Assertion prefix "Fatal error" (length 0xb = 11); message length 0x25 = 37 bytes (not decoded).
  - canPresentTooltip = true.
- Unsure:
  - The `_assertionFailure` path: the decompile shows initialization running first and then an unconditional fatal assertion. Whether this is a `fatalError` in an `init(coder:)` path or a Ghidra artifact is unknown. The 37-byte message is not decoded; possibly "init(coder:) has not been implemented" (inferred, unverified).
  - Types of `_playerResponse`, `updateContext`, and `prefetchingController` are not visible.
  - Meaning of `currentSection = 3`.

## Summary
- Classes covered:
  - `_TtC5Music22NowPlayingQueueAddCell` (initWithFrame:, plus traitCollectionDidChange: as a caller of FUN_100281728).
  - `_TtC5Music29NowPlayingQueueViewController` (initWithCoder: path via FUN_1002fc680; dealloc/.cxx_destruct/viewWillDisappear:/viewDidDisappear: as callers of helpers).
  - `MPCPlayerRequestTracklistRange` (static `upNextPlayingItems` getter, trivial).
- Flows seen:
  - Queue add cell construction: background view (labelColor alpha 0.08, 0.5pt border, UICornerConfiguration.small), "plus" SF Symbol (Title3 semibold), localized Body label, 9 Auto Layout constraints with 12.0 leading gap between background and label.
  - Queue view controller storage init: default values for prefetching, history, feedback (soft impact), persisted flag, and a fatal assertion at the end of the function.
  - Trait-driven reset of contentView.layer.compositingFilter to nil.
- Most important addresses:
  1. 0x100280c30 (NowPlayingQueueAddCell::initWithFrame:, cell layout and constraints).
  2. 0x1002fc680 (NowPlayingQueueViewController stored-property init, UserDefault flag, assertion at line 378).
  3. 0x100281728 (contentView compositingFilter reset, called from init and traitCollectionDidChange:).
  4. 0x100301d98 (destroy helper used by .cxx_destruct).
  5. 0x1002fa454 (wrapper used by dealloc and disappear handlers; target FUN_1000057d4 unknown).
