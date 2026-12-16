# queue-2-p5: Ghidra read notes (Music.app iOS 27.0.1)

Source: /home/user/ghidra-out/batches/small/queue-2-p5.c (2120 lines, all read).
Notes report what the decompile shows. Anything not directly shown is marked "inferred". Hex float constants are decoded to decimals. CarPlay code: none in this batch.

## 0x10060f1f0 NowPlayingQueueViewController.CompositionalLayout::layoutAttributesForElementsInRect:
- Does: Calls super's layoutAttributesForElementsInRect:. If a `dataSource` is set, it scans the returned attributes for a list section-header kind (`UICollectionViewListLayoutElementKindSectionHeader`) whose section matches a section value derived from the snapshot's section identifiers (`thunk_FUN_10087e114(5, ...)`). If no match is found, it builds `IndexPath(item: 0, section: S)` and asks `objc_stub::FUN_101020d20` for attributes, then appends the result to the array. Returns the (possibly extended) array.
- Fields r/w: r `CompositionalLayout::dataSource`. No writes.
- Calls out: `objc_msgSendSuper2` (layoutAttributesForElementsInRect:); `UICollectionViewDiffableDataSource.snapshot()`; `NSDiffableDataSourceSnapshot.sectionIdentifiers`; `IndexPath(item:section:)`; `IndexPath.section` getter; `UICollectionViewLayoutAttributes` metadata (FUN_10060feac); Swift array bridging/append helpers; `FUN_1009a30fc` (element fetch for bridged NSArray); `FUN_10060ea94` (per-match helper); `FUN_10060fe58` (called on entry, unresolved); `FUN_100005760` (generic metadata accessor); `objc_stub::FUN_101024ba0` (attribute element kind, inferred); `objc_stub::FUN_10101d6e0` (attribute indexPath, inferred); `objc_stub::FUN_101020d20` (supplementary attributes lookup, inferred); `objc_stub::FUN_10102cb60`; `thunk_FUN_10087e114`; `SoftwareBreakpoint` trap if count < 1 inside loop.
- Values: none UI. Constant `0x7fffffffffffffff` (Int.max) used in bridging checks.
- Unsure: exact meaning of `thunk_FUN_10087e114(5, ...)` and of the `0` kind argument passed to FUN_101020d20. Purpose "up next header" is inferred from the names.

## 0x10060feac NowPlayingQueueViewController.CompositionalLayout (unnamed) FUN_10060feac
- Does: Lazy metadata accessor; caches `ObjC class UICollectionViewLayoutAttributes` metadata in DAT_10143c5a8.
- Fields r/w: writes cache DAT_10143c5a8 (global).
- Calls out: `_swift_getObjCClassMetadata`.
- Values: none.
- Unsure: none.

## 0x10060fc58 NowPlayingQueueViewController.CompositionalLayout::initWithSection:sectionProvider:configuration:
- Does: Designated init. Zeroes two stored fields, wraps the section-provider closure in an ObjC stack block (copied with `__Block_copy`), then calls super `initWithSection:sectionProvider:configuration:` with that block.
- Fields r/w: w `CompositionalLayout::upNextHeaderMaxY` = 0 (inferred CGFloat); w `CompositionalLayout::dataSource` = 0 (nil).
- Calls out: `FUN_10065e9a8` (block invoke); `FUN_100033874` (retain closure context); `FUN_10002d600` (release context after super init); `__Block_copy`; `__Block_release`; `objc_msgSendSuper2`; `_swift_release_x25`.
- Values: block descriptor flags `0x42000000` (copy/dispose helpers, inferred).
- Unsure: none significant.

## 0x100614354 NowPlayingQueueHeaderView::initWithFrame:
- Does: Builds the queue header view. Creates backdrop and gradient views, two UIButtons (autoplay and transition), a title UILabel, a "subtitle" UIButton (system type, plain configuration), a clear button (hidden), an autoplay button (hidden), a transition button (hidden), and a horizontal UIStackView of four arranged views (clear button, spacer view, autoplay button, transition button). Adds subviews, installs Auto Layout constraints, and wires control handlers. Calls `FUN_100616e60` at the end.
- Fields r/w:
  - w `backdropView`, `gradientView` (alloc + init); `BackdropView::gradientMaskType` set to 1 (old value passed to FUN_100482468).
  - w `subtitleButtonConstraints` = empty array; `buttonsStackView`, `buttonsStackViewSpacerView`, `___lazy_storage___clearButton` = nil then set.
  - w `autoPlayButtonState` = false; `transitionsButtonState` = false.
  - w `autoplayButton`, `transitionButton`, `subtitleButton` (UIButton instances); `titleLabel` (UILabel).
  - w `transitionStyle` = `MPPlaybackUserDefaults.standard.transitionStyleForCatalogPlayback`.
  - w `title` = nil (two-word zero); `playSource` zeroed, with tag byte 0xff (inferred nil); `autoPlayButtonAction`, `clearButtonAction`, `transitionsButtonAction` = nil.
  - w `titleLabelTopConstraint`, `buttonsStackViewTrailingConstraint`, `titleLabelBottomAnchorConstraint`, `subtitleButtonBottomAnchorConstraint` = nil, then set to new constraints.
  - w `subtitleButtonConfiguration` (UIButton.Configuration, plain) with contentInsets zeroed and background = UIBackgroundConfiguration.clear().
  - w `subtitleButtonConstraints` (array of 3 constraints) replaced.
  - r `titleLabel`, `subtitleButton`, `buttonsStackView`, `backdropView`, `gradientView`, `autoplayButton`, `transitionButton` when used for constraints.
- Calls out:
  - Metadata/init helpers: `FUN_100482d88`, `FUN_10048284c` (BackdropView metadata/init, inferred), `FUN_100482468` (gradientMaskType setter path, inferred), `FUN_100612b10` (returns a view, unresolved; used for font setup and in systemLayoutSizeFitting), `FUN_100616e60` (end-of-init update, unresolved), `FUN_1006177e0` (singleton metadata), `FUN_100005760`, `FUN_100005e48`, `FUN_1000f5e60` (release helper), `FUN_1000efde4` (empty array), `FUN_100454ba8`/`FUN_100454fa4` are not used here.
  - UIKit (inferred from stub names and types): `UIButton()`; `UIButton(type: .system)` via `buttonWithType:` with value 1; `UILabel()`; `UIView()`; `UIStackView(arrangedSubviews:)`; `UIFont.preferredFont(forTextStyle:)` (FUN_101023660) with `UIFontTextStyleHeadline` and `UIFontTextStyleFootnote`; `UIFont.systemFont(ofSize:weight:)` (FUN_10102e6a0) with `UIFontWeightRegular`; `NSLayoutConstraint` building via `constraintEqualToAnchor:` and `constraintEqualToConstant:`-style stubs (FUN_101019820, FUN_101019860, FUN_1010198c0); `NSLayoutConstraint.activate` (`activateConstraints:`).
  - Dispatch: `ControlEventHandling.on(_:handler:)` (MusicUtilities) with event `0x40` (UIControlEvents.touchUpInside) for handler closures FUN_100617cd4, FUN_100617d00, FUN_100617d24, FUN_100617d48. Other closure registrations via `objc_stub::FUN_101027040` with closures FUN_100617ccc, FUN_100617cf8, FUN_100617d50.
  - Accessibility: `AccessibilityIdentifier(name:)` (FUN_100cb0544 family) with a 29-character name for the title label and a 32-character name for the subtitle button. `UIView.withAccessibilityIdentifier` (FUN_100cc587c).
  - Trap sites: `SoftwareBreakpoint` on nil views (non-returning).
- Values:
  - Fonts: title label `UIFontTextStyleHeadline`; subtitle label `UIFontTextStyleFootnote`; a label set to `UIFontWeightRegular` (line 484, inferred).
  - Content size: `adjustsFontForContentSizeCategory = true` on title and subtitle label; `maximumContentSizeCategory = UIContentSizeCategory.extraExtraExtraLarge` on title, subtitle-label and clear button.
  - Compression priority: `0x437a0000` = 250.0 on axis 0 (horizontal) for title label and subtitle label. Clear button stub `FUN_101027200` with `0x447a0000` = 1000.0 on axis 0 (inferred: hugging/compression priority).
  - Stack view: `setAxis_(stack, _, 0)` (axis 0, inferred horizontal); `FUN_101025fe0(stack, 3)` (alignment 3, inferred center); `FUN_10102b960(stack, 0x4028000000000000)` = 12.0 (spacing, inferred); `allowsGroupBlending = false` on stack layer.
  - Constraint constants:
    - titleLabel.top to self.top: `0x4030000000000000` = 16.0.
    - titleLabel.bottom to self.bottom: `0xc02e000000000000` = -15.0.
    - subtitleButton.bottom to self.bottom: `0xc026000000000000` = -11.0.
    - subtitleButton.top to titleLabel.bottom: `0x3ff0000000000000` = 1.0.
    - titleLabel.trailing to stack.leading: `0xc024000000000000` = -10.0.
    - stack.trailing to guide: constant = config contentInsets trailing if a configuration is present, else 0 (inferred).
    - Button width: `0x4052000000000000` = 73.0 (applied to autoplay and transition buttons, inferred width).
    - Button height: `0x4043000000000000` = 38.0 (autoplay, inferred height).
    - Also one `0x402e000000000000` = 15.0 (line 619 uses the negative form above).
  - Subtitle button: `UIButton.Configuration.plain()`; contentInsets = NSDirectionalEdgeInsetsZero; background = `UIBackgroundConfiguration.clear()`; `clipsToBounds = true`.
  - Initial hidden state: clear button, autoplay button, transition button all `isHidden = true`.
  - Initial state: `autoPlayButtonState = false`; `transitionsButtonState = false`; `playSource` tag 0xff.
  - Event: `0x40` = UIControlEvents.touchUpInside.
  - Strings (literal contents not in this file): title identifier (length 29, 0x800000010108a070); subtitle identifier (length 32, 0x800000010108a090).
  - `Vx` `0x402e...` appears only once (15.0) and is not used as a constraint constant in the visible code. Unsure which constraint it feeds.
- Unsure:
  - Several `ControlEventHandling.on` and `FUN_101027040` receivers are not resolvable from the decompile (variable reuse). The mapping of closures to buttons is inferred.
  - Constraint pairs for the lazy/autoplay/transition layout (array of 5) are only partly decoded: buttons get width 73 and an autoplay height of 38, and transition height equals autoplay height (inferred).
  - `FUN_100612b10` returns an unnamed view. Its role is unknown.

## 0x100617a9c NowPlayingQueueHeaderView::initWithCoder:
- Does: `required init?(coder:)`. Runs the same stored-property defaults as the frame init (backdrop and gradient views, empty constraints array, nil stack/spacer views, autoplay and transition buttons, `transitionStyle` read from MPPlaybackUserDefaults, nil action closures and constraints). Then traps with a fatal error.
- Fields r/w: writes the same stored properties listed under 0x100614354.
- Calls out: `FUN_100482d88`, `FUN_10048284c`, `objc_stub::init`, `objc_stub::standardUserDefaults`, `MPPlaybackUserDefaults.transitionStyleForCatalogPlayback` getter, `_$ss17_assertionFailure...` with message "Fatal error" and a 37-character message, file `Music/NowPlayingQueueHeaderView.swift`, line 411 (0x19b).
- Values: none UI.
- Unsure: the 37-character message is inferred to be "init(coder:) has not been implemented" from its length; contents not in the file.

## 0x1006177e0 NowPlayingQueueHeaderView (unnamed) FUN_1006177e0
- Does: Lazy singleton-metadata accessor for a class (descriptor `TargetClassDescriptor_10118fcc8`, class name not given), cached in DAT_10143c918.
- Fields r/w: writes cache DAT_10143c918.
- Calls out: `_swift_getSingletonMetadata`.
- Values: none.
- Unsure: which class the descriptor belongs to.

## 0x100616ca4 NowPlayingQueueHeaderView::traitCollectionDidChange:
- Does: Calls super. Compares the previous and current trait values of two traits: a Bool-valued trait (key `DAT_10131a360`) and an enum/value trait (key `DAT_10131a380`). Calls `FUN_100616e60` (layout/update, unresolved) unless both traits are unchanged. Returns 0.
- Fields r/w: none directly.
- Calls out: `objc_msgSendSuper2` (traitCollectionDidChange:); `objc_stub::traitCollection`; `UITraitCollection` subscript getters (Bool and value form); `FUN_10003a688` (trait-collection helper); `FUN_100039dfc`, `FUN_100039e50` (value-trait helpers); `FUN_100616e60`; `FUN_1006177e0`.
- Values: sentinel 2 (no previous collection) and 4 (no previous value) are internal flags. No UI constants.
- Unsure: identity of the two trait keys. Which UI change triggers refresh is inferred.

## 0x100617294 NowPlayingQueueHeaderView::systemLayoutSizeFittingSize:
- Does: Builds a three-item array of candidate views: `FUN_100612b10()` (unnamed view), `autoplayButton`, `transitionButton`. It keeps only views that are not hidden. It counts visible items `n`, computes a width `n*28 + (n-1)*12` (0 if n < 1), and sets `preferredMaxLayoutWidth` on the subtitle button's label and on `titleLabel`. Then calls super `systemLayoutSizeFittingSize:withHorizontalFittingPriority:verticalFittingPriority:`.
- Fields r/w: r `autoplayButton`, `transitionButton`, `subtitleButton`, `titleLabel`.
- Calls out: `_swift_initStackObject`; `FUN_100612b10`; `objc_stub::isHidden`; `objc_stub::layoutMargins` (two calls, decompile unclear); `objc_stub::FUN_10102f000` (titleLabel getter, inferred); `objc_stub::FUN_10102a380` (setPreferredMaxLayoutWidth, inferred); `FUN_1006177e0`; `_objc_msgSendSuper2`; array make-unique/append helpers.
- Values:
  - Per visible item width: 28.0 (`0x403c000000000000` not present; the code uses the integer 28.0 via `*28.0`).
  - Gap between items: 12.0.
  - Extra constant: 10.0.
  - Horizontal fitting priority `0x447a0000` = 1000.0 (UILayoutPriority.required, inferred).
  - Vertical fitting priority `0x42480000` = 50.0 (UILayoutPriority.fittingSizeLevel, inferred).
  - Formula: maxWidth = param_1 - (X + 0.0 + 10.0 + w), where X is the 8-byte pair in param_4 (inferred margin term), w = n*28 + (n-1)*12 or 0.
- Unsure: whether the first candidate `FUN_100612b10()` is a label or a spacer; exact source of `X` (param_4) and the second `layoutMargins` call.

## 0x100705b94 NowPlayingAutoPlayButton (unnamed) FUN_100705b94
- Does: Trivial. Returns a fixed 16-byte pair `{0x101400cf0, 0}` (class-related constant, inferred metadata).
- Fields r/w: none.
- Calls out: none meaningful (`_objc_opt_self` injection).
- Values: none.
- Unsure: which class the constant refers to.

## 0x10070584c NowPlayingAutoPlayButton::FUN_10070584c (unnamed; appearance update, name inferred)
- Does: Updates the button's look. Reads a Bool-valued trait. If that trait is false, it sets a nil image for state 4, tints by selection, sets background to clear when unselected, and sets `cornerCurve = .continuous` and `cornerRadius = 7.0`. If the trait is true, it loads a named image (20-character name, bundle `DAT_1014d3050`), sets it for state 4, tints by selection, sets background clear, and sets `cornerRadius = 0`.
- Fields r/w: r `NowPlayingAutoPlayButton::selectedColor`, `NowPlayingAutoPlayButton::defaultColor`; no writes.
- Calls out: `FUN_10003a688` (trait helper); UITraitCollection Bool subscript; `objc_stub::traitCollection`; `objc_stub::setImage:forState:`; `objc_stub::isSelected`; `objc_stub::setTintColor:`; `objc_stub::clearColor`; `objc_stub::setBackgroundColor:`; `objc_stub::layer`; `objc_stub::setCornerCurve:` with `kCACornerCurveContinuous`; `objc_stub::setCornerRadius:`; `objc_stub::imageNamed:inBundle:compatibleWithTraitCollection:`; `_swift_once` for color/bundle globals (`FUN_1005c444c`, `FUN_1005c45b8`, `FUN_1005f00fc`); `FUN_100705b94`.
- Values:
  - UIControlState 4 (inferred `.selected`) for image.
  - Corner radius `0x401c000000000000` = 7.0 in the non-trait branch; 0 in the trait branch.
  - Corner curve: `kCACornerCurveContinuous`.
  - Tint: selected color when selected, default color otherwise (globals `DAT_1014d2da0` selected, `DAT_1014d2da8` default; values not in file).
  - Background: clear when unselected.
  - Image name length 20 (contents not in file).
- Unsure: when selected, the decompile passes the raw `isSelected` return value to `setBackgroundColor:`, which looks like a decompile artifact. The Bool trait identity (key `DAT_10131a360`) is unresolved.

## 0x100705500 NowPlayingAutoPlayButton::initWithFrame:
- Does: Init. Clears two color fields, calls super `initWithFrame:`, creates a symbol configuration, sets a system image named "infinity" for state 0, sets an extra flag on the button, and sets its `musicAccessibilityIdentifier` to `AccessibilityIdentifier.nowPlayingAutoPlayButton`.
- Fields r/w: w `NowPlayingAutoPlayButton::defaultColor` = nil; w `NowPlayingAutoPlayButton::selectedColor` = nil.
- Calls out: `FUN_100705b94`; `objc_msgSendSuper2` (initWithFrame:); `objc_stub::FUN_101019300` with `UIImageSymbolConfiguration`; `objc_stub::systemImageNamed:withConfiguration:`; `objc_stub::setImage:forState:`; `objc_stub::FUN_101025f00` (flag set, inferred); `AccessibilityIdentifier.nowPlayingAutoPlayButton` accessor; `UIAccessibilityIdentification.musicAccessibilityIdentifier` setter; `_swift_bridgeObjectRetain`.
- Values:
  - SF Symbol name "infinity" (small string, 8 bytes).
  - Symbol point size `0x402e000000000000` = 15.0.
  - Symbol weight argument 7 (inferred `.bold`).
  - Image state 0 (`.normal`).
- Unsure: the decompile reuses the `self` variable for both the symbol configuration and the button, so receivers are ambiguous. `FUN_101025f00(_, 1)` purpose is unknown.

## 0x100705718 NowPlayingAutoPlayButton::traitCollectionDidChange:
- Does: Calls super. If the Bool trait (key `DAT_10131a360`) is new or changed compared with the previous collection, calls the appearance update `FUN_10070584c`.
- Fields r/w: none.
- Calls out: `FUN_100705b94`; `objc_msgSendSuper2`; `FUN_10003a688`; UITraitCollection Bool subscript; `FUN_10070584c`; `objc_stub::traitCollection`.
- Values: sentinel 2 for "no previous collection".
- Unsure: trait identity.

## 0x100b66134 MPModelSong (MusicCore extension)::preferredBylineAttribution(with:from:)
- Does: Returns the song's byline as an optional AttributedString. If a radio station is given and its name stub (`FUN_101017c60`) yields a string, it returns that string as an AttributedString with default attributes. Otherwise it converts each component in the input array, keeps non-empty ones, and joins them with the separator " — " (em dash with spaces). It returns nil when no component is non-empty.
- Fields r/w: none (reads input array and station parameter).
- Calls out: `FUN_100b66518` (component to AttributedString, unresolved); `FUN_100a670d0` (array growth); `FUN_1000f5e60` (release); `AttributedString(stringLiteral:)`; `AttributedString(_:attributes:)`; `AttributeContainer()`; `MusicUtilities.Addable.joined(separator:)`; `_swift_isUniquelyReferenced_nonNull_native`; `objc_stub::FUN_101017c60` (radio station name lookup, inferred).
- Values: separator string 5 bytes `0x20 0xe2 0x80 0x94 0x20` = " — " (space, em dash U+2014, space). No UI constants.
- Unsure: the component type and the radio-station path (inferred to be the station name). `FUN_100b66518` role unresolved.

## 0x100013778 (unnamed) FUN_100013778
- Does: Trivial pass-through. Calls a value-witness helper on its argument and returns the argument.
- Fields r/w: none.
- Calls out: `FUN_100005760` (generic metadata accessor) and a witness call.
- Values: none.
- Unsure: which type.

## 0x10027baa0 (unnamed) FUN_10027baa0
- Does: Trivial. Returns a fixed class constant `0x1013f64b8`.
- Fields r/w: none. Values: none.

## 0x10027db04 (unnamed) FUN_10027db04
- Does: Lazy metadata accessor for `ObjC class NSLayoutConstraint`, cached in DAT_10143fbc0.
- Fields r/w: writes DAT_10143fbc0. Calls out: `_swift_getObjCClassMetadata`. Values: none.

## 0x100cb0544 MusicCore.AccessibilityIdentifier::init(name:)
- Does: Builds an accessibility identifier string: a prefix string from a lazily-initialized global, then "." then the given name. Returns the combined string.
- Fields r/w: reads globals DAT_10145b5d0 (once-token), DAT_10145b5d8/DAT_10145b5e0 (prefix string).
- Calls out: `FUN_100cb1018` (once initializer for prefix); `String.append`; `_swift_bridgeObjectRetain`/`Release`; `_swift_once`.
- Values: separator "." (length 1).
- Unsure: the prefix value (not in this file).

## 0x10027d924 (unnamed) FUN_10027d924
- Does: Trivial. Returns a fixed class constant `0x1013f67c8`. Fields: none. Values: none.

## 0x100cc587c UIView (MusicCore)::withAccessibilityIdentifier(_:)
- Does: Sets `musicAccessibilityIdentifier` on the view (via the UIAccessibilityIdentification extension setter) and returns the view.
- Fields r/w: none directly.
- Calls out: `UIAccessibilityIdentification.musicAccessibilityIdentifier` setter; `_objc_retain`; `_swift_bridgeObjectRetain`.
- Values: none.

## 0x100280a84 (unnamed) FUN_100280a84
- Does: Trivial. Returns a fixed class constant `0x1013f6a00`. Fields: none. Values: none.

## 0x1002808ac NowPlayingQueueRepeatCell::FUN_1002808ac (unnamed; label color update)
- Does: Sets the label's text color from the Bool trait (key `DAT_10131a360`). If the trait is false, the color is `UIColor.secondaryLabel`. If true, it is a custom color built with white 0.45 and alpha 1.0. Then clears the content view layer's compositing filter.
- Fields r/w: r `NowPlayingQueueRepeatCell::label`; `label.textColor` written; `contentView.layer.compositingFilter` written to nil.
- Calls out: `objc_stub::traitCollection`; `FUN_10003a688`; UITraitCollection Bool subscript; `UIColor.secondaryLabel` (objc_stub); `_objc_allocWithZone` for UIColor; `objc_stub::FUN_10101f160` (UIColor init, inferred `init(white:alpha:)`); `objc_stub::setTextColor:`; `objc_stub::contentView`; `objc_stub::layer`; `objc_stub::setCompositingFilter:`; `_swift_unknownObjectRelease`.
- Values: white `0x3fdccccccccccccd` = 0.45; alpha `0x3ff0000000000000` = 1.0.
- Unsure: the custom color is inferred to be UIColor(white:alpha:) from the argument pattern. Trait identity unresolved.

## 0x100d06dd0 UICornerConfiguration (MusicCoreUI extension)::small (lazy global accessor)
- Does: Returns the lazily-initialized static `UICornerConfiguration.small` via once-initializer `FUN_100d07e00`.
- Fields r/w: global `DAT_10145d668` (lazy storage).
- Calls out: `FUN_100d08118` (lazy once helper).
- Values: none in this file (corner values are in the initializer, not shown).

## 0x100044c90 UIView (MusicUtilities)::border setter
- Does: Setter for an optional `Border` property on UIView. Calls a helper, releases the old value, and returns.
- Fields r/w: writes the view's border storage (via helper, unresolved).
- Calls out: `FUN_100044388` (helper); `objc_release`.
- Values: none.

## 0x100011eb4 MusicUtilities.UserDefault::init(wrappedValue:defaults:key:)
- Does: Initializes a UserDefault property wrapper. Allocates two closure contexts, each holding the three captured values (value, defaults, key), then calls `FUN_100011f98` (setup, unresolved) with two closures `FUN_100e3b2b0` and `FUN_10002ac08`.
- Fields r/w: none (stores into new closure contexts).
- Calls out: `_swift_allocObject` (x2); `FUN_100011f98`; `FUN_100e3b2b0`; `FUN_10002ac08`.
- Values: none.
- Unsure: what `FUN_100011f98` does (likely observer or getter/setter registration, inferred).

## 0x1004515e4 (unnamed; owner class not given) FUN_1004515e4
- Does: Creates a serial `DispatchQueue` with label "indexPath response ..." and default QoS/attributes, and stores it in the object. Also sets a flag byte to 0 and writes an empty array and an Optional-nil field.
- Fields r/w: w object field 0 = queue; w byte at +8 = 0; w field at offset from FUN_100454ba8 (Optional nil); w field at a second offset (empty array).
- Calls out: `FUN_100005e48` (OS_dispatch_queue metadata); `FUN_100027454`; `FUN_100454fa4` (attributes option set); `DispatchQoS.unspecified` getter; `DispatchQueue(label:qos:attributes:autoreleaseFrequency:target:)`; `SetAlgebra` init for DispatchQueue.Attributes (empty set); `FUN_1000efde4` (empty array); `FUN_100454ba8`; `FUN_1000efde4`; `FUN_100005760`.
- Values:
  - QoS: `.unspecified`.
  - Attributes: empty set (inferred `[]`).
  - AutoreleaseFrequency: `.inherit`.
  - Label: string literal "indexPath response " followed by more text. The header says length 0x2d (45), so the visible decompile text is truncated. Full label not in file.
- Unsure: owner class and the two field offsets. The queue is likely for index-path responses (inferred from the label).

## 0x100008ed8 (unnamed) FUN_100008ed8
- Does: Lazy witness-table accessor for a String-related conformance (cached in DAT_101425910). Protocol not resolved.
- Fields r/w: writes DAT_101425910. Calls out: `_swift_getWitnessTable`. Values: none.

## 0x10023f58c (unnamed) FUN_10023f58c
- Does: Trivial. Returns a fixed class constant `0x1013f5ca8`. Fields: none. Values: none.

## 0x100320728 (unnamed) FUN_100320728
- Does: Calls a generic conformance/metadata helper `FUN_1000057d4` with `DAT_10142fab0` and `TargetClassDescriptor_1011877d0`.
- Fields r/w: none. Calls out: `FUN_1000057d4`. Values: none.
- Unsure: target type not named.

## 0x100e2e718 UICollectionView (MusicUtilities)::register(_:ofKind:reuseIdentifier:)
- Does: Registers a supplementary-view class for a kind and reuse identifier. Converts the kind and identifier strings to NSString and calls the ObjC registration stub.
- Fields r/w: none.
- Calls out: `_swift_getObjCClassFromMetadata`; `NSString` bridging (x2); `objc_stub::FUN_101024280` (registerClass:forSupplementaryViewOfKind:withReuseIdentifier:, inferred).
- Values: none.

## 0x10031c2d0 CollectionViewDragDropController::FUN_10031c2d0 (unnamed; drop delegate wiring)
- Does: If the controller's enable flag is set (byte +0x58 == 1) and a drop-handler closure (+0x28) is present, it creates or reuses a drop delegate object and installs four closures on it: `canHandleSession` = `thunk_FUN_10031d6a0`, `onPerformDrop` = `FUN_100320a84`, `onDropSessionDidUpdate` = `FUN_100320a90`, `onDropSessionDidExitOrEnd` = `FUN_100320a9c`. It stores the delegate in the controller and updates the collection view's drop delegate when it changed. Otherwise it clears the stored drop delegate and the collection view's drop delegate.
- Fields r/w:
  - r/w `CollectionViewDragDropController::dropDelegate`.
  - r byte `+0x58` (enable flag), r `+0x28` and `+0x30` (closure and context).
  - r `+0x10` (collection view, inferred).
- Calls out: `FUN_100320870` (delegate metadata); `_objc_allocWithZone`; `objc_stub::init`; `FUN_100033874` and `FUN_10002d600` (retain and release of closure contexts); `_swift_allocObject`; `_swift_weakInit`; `_swift_retain_x24`/`_swift_release_x24`; `objc_stub::FUN_101027d00` (collectionView.dropDelegate set, inferred).
- Values: none UI. Byte flag compared with 1.
- Unsure: `+0x10` is inferred as the collection view. The stub `FUN_101027d00` receiver and arguments are inferred.

## 0x10031c094 CollectionViewDragDropController::FUN_10031c094 (unnamed; drag delegate wiring)
- Does: The drag-side counterpart of 0x10031c2d0. If the enable flag (+0x58) is 1 and a drag-items closure (+0x18) is present, it creates or reuses a drag delegate. It installs `dragItemsProvider` = `FUN_100321a70` (captures +0x18/+0x20), `onDragSessionWillBegin` = `FUN_100321a78` and `onDragSessionDidEnd` = `FUN_100321aa8` (weak self). It stores the delegate and updates the collection view's drag delegate. Otherwise it clears both.
- Fields r/w:
  - r/w `CollectionViewDragDropController::dragDelegate`.
  - r byte `+0x58`, r `+0x18` and `+0x20`.
  - r `+0x10` (collection view, inferred).
- Calls out: `FUN_10032084c` (delegate metadata); `_objc_allocWithZone`; `objc_stub::init`; `_swift_allocObject`; `_swift_weakInit`; `_swift_retain_x22`, `_swift_release_x22`, `_swift_retain_x21`, `_swift_release_x21`; `objc_stub::FUN_101027cc0` (collectionView.dragDelegate set, inferred).
- Values: none UI.
- Unsure: same as 0x10031c2d0 for `+0x10` and the stub receivers.

## Summary

Classes covered (from this batch):
- NowPlayingQueueViewController.CompositionalLayout (layout attributes, init).
- NowPlayingQueueHeaderView (init, init(coder:), traits, fitting size).
- NowPlayingAutoPlayButton (init, traits, appearance).
- NowPlayingQueueRepeatCell (label color).
- CollectionViewDragDropController (drop and drag delegate wiring).
- MusicCore: AccessibilityIdentifier, MPModelSong byline, UIView extension, UICornerConfiguration.small.
- MusicUtilities: UserDefault wrapper, UIView.border setter, UICollectionView.register.
- Unnamed helpers: singleton metadata, witness tables, trivial class-constant getters, and a DispatchQueue initializer (owner unknown).

Flows seen:
- Queue layout: the compositional layout adds a section-header attribute when one is missing for the target section (inferred from the header-kind check and IndexPath(item:0, section:S) construction).
- Header construction: backdrop and gradient views pinned to the header, a title label and a subtitle system button, and a horizontal stack of clear, spacer, autoplay and transition buttons (hidden at start), laid out with fixed constants (16, -15, -11, 1, -10, 73, 38, 12).
- Header sizing: visible-button count sets a preferred max width for the labels (28 per item, 12 gaps, 10 extra), then super fitting size with priorities 1000 and 50.
- Trait changes: header and autoplay button refresh their look when a trait changes. The autoplay button sets its cornerRadius to 7.0 or 0 and picks colors by selection.
- Drop and drag: each controller installs delegate closures on demand when enabled (flag at +0x58) and a handler is present.

Most important addresses:
1. 0x100614354 NowPlayingQueueHeaderView::initWithFrame: (full header layout, constants).
2. 0x10060f1f0 CompositionalLayout::layoutAttributesForElementsInRect: (section header attribute logic).
3. 0x10070584c (NowPlayingAutoPlayButton appearance; corner radius 7.0, tint by selection).
4. 0x100617294 NowPlayingQueueHeaderView::systemLayoutSizeFittingSize: (28/12/10 width formula, priorities 1000/50).
5. 0x10031c2d0 CollectionViewDragDropController drop delegate wiring.
6. 0x100b66134 MPModelSong::preferredBylineAttribution(with:from:) (" — " joiner).
