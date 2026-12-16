# queue-1-p3 read notes

Source: /home/user/ghidra-out/batches/small/queue-1-p3.c (996 lines, read in full).
Scope: NowPlaying queue header/controls/cells in Music.app (iOS 27.0.1). Pseudo-code is Ghidra output; names in parentheses are Ghidra's, not Apple's, unless marked.

## 0x100617594 _TtC5Music25NowPlayingQueueHeaderView::systemLayoutSizeFittingSize:
- Does: Thunk. Returns a CGSize whose width is FUN_100617294(input width) and whose height is the input height unchanged.
- Fields r/w: none.
- Calls out: FUN_100617294.
- Values: none.
- Unsure: what FUN_100617294 computes.

## 0x100617620 NowPlayingQueueHeaderView::.cxx_destruct
- Does: Ivar teardown. Destroys subtitleButtonConfiguration (UIButton.Configuration via its type-metadata witness), releases subtitleButtonConstraints and the bridge object at title+8, destroys playSource, and releases the closure contexts for autoPlayButtonAction, clearButtonAction and transitionsButtonAction.
- Fields r/w: reads subtitleButtonConfiguration, subtitleButtonConstraints, title (+8), playSource, autoPlayButtonAction, clearButtonAction, transitionsButtonAction (all reads, no writes).
- Calls out: _$sSo8UIButtonC5UIKitE13ConfigurationVMa (metadata), _swift_bridgeObjectRelease, FUN_1000f5e60 (playSource destroy, inferred), FUN_10002d600 x3 (closure release, inferred).
- Values: none.
- Unsure: the playSource type.

## 0x10070545c _TtC5Music24NowPlayingAutoPlayButton::isSelected
- Does: Calls the superclass isSelected and returns its Bool.
- Fields r/w: none.
- Calls out: FUN_100705b94 (superclass lookup, inferred), _objc_msgSendSuper2 with selector "isSelected".
- Values: none.
- Unsure: none.

## 0x10070549c _TtC5Music24NowPlayingAutoPlayButton::setSelected:
- Does: Calls super setSelected:(Bool), then calls FUN_10070584c.
- Fields r/w: none directly.
- Calls out: _objc_msgSendSuper2 "setSelected:", FUN_100705b94, FUN_10070584c (inferred: refreshes the selected appearance).
- Values: none.
- Unsure: what FUN_10070584c does.

## 0x100705680 NowPlayingAutoPlayButton::initWithFrame:
- Does: Forwards the frame (origin x/y, size w/h) to FUN_100705500 and returns its result.
- Fields r/w: none.
- Calls out: FUN_100705500 (designated init, inferred).
- Values: none.
- Unsure: none.

## 0x1007056a4 NowPlayingAutoPlayButton::initWithCoder:
- Does: Sets defaultColor and selectedColor to 0 (nil/zero), then hits a Swift fatal error. This is the init(coder:) trap.
- Fields r/w: writes defaultColor, selectedColor.
- Calls out: _$ss17_assertionFailure__4file4line5flagss5NeverOs12StaticStringV_SSAHSus6UInt32VtF with message "Fatal error" (11 chars), file "Music/NowPlayingAutoPlayButton.swift" (length 36), line 41.
- Values: line 41 (0x29). Message is a StaticString, text not decoded.
- Unsure: the message text itself. Non-returning; the trailing SoftwareBreakpoint is dead code.

## 0x1007057e0 NowPlayingAutoPlayButton::traitCollectionDidChange:
- Does: Calls FUN_100705718 with (previous trait collection, self). Nothing else.
- Fields r/w: none.
- Calls out: FUN_100705718. Note 0x100705718 is also the address just after the init(coder:) trap, so it is the next function in the binary.
- Values: none.
- Unsure: FUN_100705718 body (inferred: super.traitCollectionDidChange or a shared appearance refresh).

## 0x100705b48 NowPlayingAutoPlayButton::.cxx_destruct
- Does: Ivar teardown only; no non-trivial ivars released in this function (only the retain/release helpers).
- Fields r/w: none visible.
- Calls out: _objc_release (only).
- Values: none.
- Unsure: none.

## 0x100a65954 MusicCore.Player.NowPlayingConfiguration.queueSectionProperties (lazy static getter)
- Does: Lazy-initialises the static MPPropertySet `queueSectionProperties` with swift_once, then returns the cached value.
- Fields r/w: reads the once-token DAT_1014587c8 and the cached value DAT_1014587d0.
- Calls out: _swift_once with FUN_10000c040 (initializer).
- Values: none.
- Unsure: initializer contents (FUN_10000c040).

## 0x100278844 NowPlayingQueueControlsView::initWithFrame: (Ghidra FUN_100278844)
- Does: Builds the controls view. It creates contentView (UIStackView), backdropView, five UIButtons (autoPlay, shuffle, repeat, useListeningHistory, transitions), sets the state fields, reads transitionStyle from the default MPPlaybackUserDefaults, clears the five action slots, calls super initWithFrame:, and wires button actions with weak-self closures. It then arranges the subviews and adds backdropView and contentView to self.
- Fields r/w: writes contentView, backdropView, autoPlayButton, shuffleButton, repeatButton, useListeningHistoryButton, transitionsButton. Writes shuffleType (0, flag 1), repeatType (0, flag 1), autoPlayState (2), useListeningHistory (2), transitionsActive (2), transitionStyle (from MPPlaybackUserDefaults.standard.transitionStyleForCatalogPlayback). Clears autoPlayButtonAction, shuffleButtonAction, repeatButtonAction, useListeningHistoryButtonAction, transitionsButtonAction (both words zeroed). Reads backdropView, contentView, the five buttons.
- Calls out:
  - UIKit: UIStackView init, UIButton init, setMaximumContentSizeCategory:, setAxis:, addSubview:, setHidden:, setNeedsUpdateConfiguration, configurationByApplyingConfiguration:, standardUserDefaults.
  - MusicCore/MusicUtilities: MPPlaybackUserDefaults.transitionStyleForCatalogPlayback getter, UIFont.preferredFont(forTextStyle:weight:) (MediaCoreUI), ControlEventHandling.on(_:handler:) x5, FeatureFlags isEnabled getter for MusicUtilities.Feature (called twice).
  - Ghidra: FUN_100482d88 and FUN_10048284c (backdropView creation, inferred material/blur view), FUN_100005e48, FUN_1000288a0, FUN_10027baa0 (inferred super/self helpers), FUN_101016b40 (inferred addArrangedSubview:), FUN_101027c40, FUN_10102b960, FUN_101019240, FUN_101019340, FUN_101027040 (inferred setConfigurationUpdateHandler:, receiver ambiguous).
  - Closures: FUN_10027c0c0 / FUN_10027c0c8 (autoPlay), FUN_10027c0ec / FUN_10027c0f4 (shuffle), FUN_10027c118 / FUN_10027c120 (repeat), FUN_10027c144 / FUN_10027c14c (transitions), FUN_10027c170 / FUN_10027c178 (useListeningHistory), block body FUN_100329d28. The shuffle, repeat and useListeningHistory closures capture the block created for the previous button (pvVar8).
- Values:
  - Event mask 0x40 = 64, used in all five ControlEventHandling.on calls (inferred: UIControl.Event.touchUpInside).
  - Spacing 0x402a000000000000 = 13.0 passed to FUN_10102b960 on contentView (inferred setSpacing:).
  - Axis 0 on contentView (inferred UILayoutConstraintAxis.horizontal).
  - Second arg 1 to FUN_101027c40 on contentView (inferred, e.g. alignment/distribution).
  - Max content size category: UIContentSizeCategoryExtraExtraExtraLarge.
  - Font: UIFont.preferredFont(forTextStyle: UIFontTextStyleCallout, weight: UIFontWeightSemibold), then UIImageSymbolConfiguration(font:) combined with a configuration whose enum arg is 2 (inferred symbol scale).
  - State enum values: autoPlayState, useListeningHistory, transitionsActive all set to 2. shuffleType and repeatType set to (0, flag 1).
  - Block ABI flags 0x42000000 are block descriptor flags, not UI values.
- Unsure:
  - Whether the weak-self closures are the configuration-update handlers or the target-action handlers (inferred both, by count).
  - The receiver of FUN_101027040 is ambiguous in the decompile.
  - Feature.<case> name is not decoded (&__s14MusicUtilities7FeatureO0A0ON).
  - Gating: when the feature flag is ON, useListeningHistoryButton is setHidden:1, given its handler, and added to the stack; when OFF, none of those happen. The code does not show the intended visibility semantics.
  - Exact sizes/strings in FUN_100005e48 (font/class lookup) and the arguments to FUN_1000288a0.

## 0x10027be90 NowPlayingQueueControlsView::initWithCoder: (Ghidra FUN_10027be90)
- Does: Same ivar initialisation as the initWithFrame: builder (content stack, backdrop, five buttons, state fields, transitionStyle, action slots), then a Swift fatal error. Coder init is unimplemented.
- Fields r/w: same set as 0x100278844 (contentView, backdropView, five buttons, shuffleType, repeatType, autoPlayState, useListeningHistory, transitionsActive, transitionStyle, five action slots).
- Calls out: UIStackView/UIButton init, MPPlaybackUserDefaults.transitionStyleForCatalogPlayback, _$ss17_assertionFailure__... with file "Music/NowPlayingQueueControlsView.swift" (length 39), line 323 (0x143).
- Values: line 323; state enum values as above (not repeated here: the view-state writes here are the same as 0x100278844: 0 / 1 / 2).
- Unsure: message text (StaticString, not decoded).

## 0x10027b790 NowPlayingQueueControlsView::layoutSubviews (Ghidra FUN_10027b790)
- Does: Calls super layoutSubviews, then sets backdropView frame from bounds, then sets contentView frame from self's frame minus its layout margins horizontally and minus a global constant vertically.
- Fields r/w: reads backdropView, contentView. Writes frames (on backdrop and contentView).
- Calls out: FUN_10027baa0, _objc_msgSendSuper2 "layoutSubviews", objc_stub::bounds, objc_stub::frame, objc_stub::layoutMargins, objc_stub::setFrame:, _CGRectGetWidth, _CGRectGetHeight, __sSo12UIEdgeInsetsV11MediaCoreUIE10horizontal0D8Graphics7CGFloatVvg (UIEdgeInsets.horizontal getter), _swift_once with FUN_100278820 for DAT_10142d0f8.
- Values: contentView height = self.height - DAT_1014d26e0 (global CGFloat, value not decodable); contentView width = self.width - layoutMargins.horizontal. Origin passed as param_2 and 0 (decompile is unclear).
- Unsure: argument order of the objc_stub calls (receiver vs argument), the exact origin, and the value of DAT_1014d26e0.

## 0x10027d078 NowPlayingQueueRemainingSongsCell::initWithFrame: (Ghidra FUN_10027d078)
- Does: Builds the cell. Sets text to empty, creates a UILabel and a UIImageView (SF-style image), sets accessibility identifiers, sets the image tint and label text colours, sets the label font, adds both to contentView, registers a trait-change handler, and builds 7 Auto Layout constraints.
- Fields r/w: writes text (empty string); writes label. Reads label, contentView.
- Calls out:
  - UIKit: UILabel init, UIImage (name-based, FUN_10101d460), UIImageView(image:), UIFont preferredFont(.body) (FUN_101023660 with UIFontTextStyleBody), setFont:, setTextColor:, setTintColor:, setAllowsGroupBlending:, setCompositingFilter:, addSubview:, traitCollection, UIView.registerForTraitChanges.
  - MusicCore: AccessibilityIdentifier.name init, UIView.withAccessibilityIdentifier, UIView.forAutolayout getter, UIAccessibilityIdentification setter.
  - Constraints: NSLayoutConstraint.activate, leading/trailing/centerY anchors, constraint(equalTo:constant:) (FUN_101019820 and FUN_101019860).
  - Ghidra: FUN_10027d924 (inferred: label/ivar helper), FUN_10027db04 (continuation, inferred), FUN_10003a688 (trait value, inferred), FUN_100005760 (array type metadata), thunk_FUN_10027d94c (trait handler).
- Values:
  - text = "" (0xe000000000000000 empty String).
  - UIColor via FUN_10101f160 with 0x3fdccccccccccccd = 0.45 and 0x3ff0000000000000 = 1.0 (inferred white 0.45, alpha 1.0).
  - Layer allowsGroupBlending = false (0).
  - SF symbol/image name string of length 26 (0xd00000000000001a), value not decoded.
  - Accessibility identifiers: length 41 (0xd000000000000029) x2 for label and imageView, and length 35 (0xd000000000000023) for the layer/contentView.
  - Constraint array of 7: image.leading vs cell leading helper (FUN_101020e20, inferred layoutMarginsGuide or contentView); image width == height (inferred square); image height == constant DAT_1014d3030 (value not decoded); image centerY == contentView centerY; label centerY == contentView centerY; label.leading == image.trailing + constant DAT_1014d3040 (value not decoded); label.trailing == cell trailing helper.
  - Tint colour DAT_1014d3050 (global UIColor, not decoded).
  - Trait change registration with an array of 2 entries, DAT_10131a360 as the trait type (inferred UITraitUserInterfaceStyle or similar).
- Unsure:
  - Whether the 0.45 white UIColor is applied (IVar6 is reused; not clearly applied to label or image).
  - Constant values DAT_1014d3030, DAT_1014d3040, DAT_1014d3050 and the strings.
  - Which exact trait the handler responds to, and the body of thunk_FUN_10027d94c.
  - The assertion for this class is in FUN_10027da10 (see next entry).

## 0x10027da10 NowPlayingQueueRemainingSongsCell::initWithCoder: (Ghidra FUN_10027da10)
- Does: Sets text to empty, creates the label and accessibility identifier, then hits a Swift fatal error (coder init unimplemented).
- Fields r/w: writes text, label.
- Calls out: _$ss17_assertionFailure__... with file "Music/NowPlayingQueueRemainingSongsCell.swift" (length 45, 0x2d), line 62 (0x3e); FUN_10027db04 is the continuation after the trap.
- Values: line 62, text empty, accessibility identifier length 41.
- Unsure: message text (not decoded).

## 0x100280478 NowPlayingQueueRepeatCell::initWithFrame: (Ghidra FUN_100280478)
- Does: Builds a single-label cell. Sets text to empty, creates a UILabel, sets accessibility identifier, configures the label, adds it to contentView, and builds 3 constraints (leading, trailing, centerY).
- Fields r/w: writes text, label. Reads label, contentView.
- Calls out:
  - UIKit: UILabel init, setAllowsGroupBlending:, addSubview:, contentView, NSLayoutConstraint.activate, leading/trailing/centerY anchors, constraint(equalTo:).
  - MusicCore: accessibility identifier name init (length 27, 0xd00000000000001b), withAccessibilityIdentifier, forAutolayout.
  - Ghidra: FUN_100280a84 (inferred label setup helper), FUN_1002808ac (inferred helper), FUN_101029ac0 (label config, inferred numberOfLines), FUN_10102c020 (label config, inferred textAlignment), FUN_100005760 and FUN_100005e48 (type metadata), FUN_100280aa8 (trait-change handler), FUN_10003a688 (trait value, inferred).
- Values:
  - text = "" (empty String).
  - Accessibility identifier length 27 (0xd00000000000001b).
  - FUN_101029ac0(label, 0): inferred numberOfLines = 0.
  - FUN_10102c020(label, 1): inferred textAlignment = 1 (center).
  - Constraint array count 3: label.leading == cell leading helper (FUN_101020e20); label.trailing == cell trailing helper; label.centerY == contentView centerY (FUN_101018980).
  - Trait registration array count 1 with DAT_10131a360 as trait type.
- Unsure: the body of FUN_100280a84, FUN_1002808ac, and FUN_100280aa8. The exact trait type.

## 0x100280b2c NowPlayingQueueRepeatCell::initWithCoder: (Ghidra FUN_100280b2c)
- Does: Sets text to empty, creates the label and accessibility identifier, then hits a Swift fatal error (coder init unimplemented).
- Fields r/w: writes text, label.
- Calls out: _$ss17_assertionFailure__... with file "Music/NowPlayingQueueRepeatCell.swift" (length 37, 0x25), line 51 (0x33).
- Values: line 51; accessibility identifier length 27 (0xd00000000000001b).
- Unsure: message text (not decoded).

## Summary
- Classes covered: _TtC5Music25NowPlayingQueueHeaderView (systemLayoutSizeFittingSize:, .cxx_destruct); _TtC5Music24NowPlayingAutoPlayButton (isSelected, setSelected:, initWithFrame:, initWithCoder:, traitCollectionDidChange:, .cxx_destruct); _TtC5Music27NowPlayingQueueControlsView (initWithFrame: builder 0x100278844, initWithCoder: trap 0x10027be90, layoutSubviews 0x10027b790); _TtC5Music33NowPlayingQueueRemainingSongsCell (initWithFrame: builder 0x10027d078, initWithCoder: trap 0x10027da10); _TtC5Music25NowPlayingQueueRepeatCell (initWithFrame: builder 0x100280478, initWithCoder: trap 0x100280b2c); MusicCore.Player.NowPlayingConfiguration.queueSectionProperties (lazy static 0x100a65954).
- Flows seen:
  - Programmatic init builds subviews and constraints; coder init is unimplemented and traps with "Fatal error" in every class here (AutoPlayButton line 41, ControlsView line 323, RemainingSongsCell line 62, RepeatCell line 51).
  - Controls view: a horizontal UIStackView (spacing 13.0, inferred) holds a backdrop plus five buttons (autoPlay, shuffle, repeat, useListeningHistory, transitions). Buttons use touchUpInside (64) with weak-self closures. useListeningHistory is gated by a MusicUtilities feature flag.
  - Layout: controls layoutSubviews sizes contentView to the bounds minus layout margins horizontally and a global constant vertically.
  - Cells: Remaining Songs = icon + label with 7 constraints and trait-change registration; Repeat = single label with 3 constraints.
- 3-6 most important addresses:
  - 0x100278844: NowPlayingQueueControlsView init(frame) builder (the largest flow).
  - 0x10027b790: NowPlayingQueueControlsView layoutSubviews.
  - 0x10027d078: NowPlayingQueueRemainingSongsCell init(frame) builder (7 constraints, icon+label).
  - 0x100280478: NowPlayingQueueRepeatCell init(frame) builder.
  - 0x10070549c: NowPlayingAutoPlayButton setSelected: (calls FUN_10070584c).
  - 0x10027be90: NowPlayingQueueControlsView init(coder:) fatal path (line 323).
