# controls-3-p1 notes

Source: /home/user/ghidra-out/batches/small/controls-3-p1.c (1612 lines, 29 functions, read in full).
Scope: NowPlaying controls, title label, artwork swap, Reactions bar/controller, haptics. CarPlay skipped (none present). Notes only; "inferred" marks guesses.

## 0x100db3bb8 TrackTitleStackView.Label::FUN_100db3bb8 (class inferred)
- Does: Configures a NowPlaying TrackTitleStackView.Label: resets `text` and `lineOutsets`, copies a 0x60-byte attributes block into the label's fields, creates a `MarqueeView` into `view`, sets `contentViewKind`, writes the text, then adds the marquee view as a subview of the superview's contentView and sets its frame to contentView.bounds (inferred from the call pattern).
- Fields r/w (Apple names): w `Label.text` (inside `_swift_beginAccess`/`_swift_endAccess`, via FUN_100db42d0 from param_5); w `Label.lineOutsets` (set to `UIEdgeInsetsZero`); w `Label.view` (MarqueeView); w `Label.contentViewKind` plus a flag byte at +8; w self+0x10..+0x68 (attribute block copied from param_6, names not recoverable); r `Label.view`; r `contentView` (of self).
- Calls out: `_objc_allocWithZone(MarqueeView)`, `objc_stub::init`, FUN_10003ba80 (x2), FUN_100db3840, FUN_100db42d0, `_swift_beginAccess`/`_swift_endAccess`, `objc_stub::FUN_1010263a0`, FUN_100db12fc, FUN_100db1e08, `objc_stub::superview`, `objc_stub::contentView`, FUN_100005e48 (UIView class lookup), `__sSo8NSObjectC10ObjectiveCE2eeoi` (object identity compare), `objc_stub::addSubview_`, `objc_stub::bounds`, `objc_stub::setFrame_`, `objc_stub::FUN_101026780(view, 0x12)`, `objc_stub::FUN_10102c8e0(self, view)`, FUN_1000f5e60 (cleanup), SoftwareBreakpoint traps on nil contentView.
- Values: `0x12` (18) passed to FUN_101026780 (meaning unknown). No numeric UI constants. `UIEdgeInsetsZero` global used for lineOutsets.
- Unsure: the 0x60-byte struct copy from param_6 (field names unknown); exact meaning of 0x12; whether the nil-contentView trap path is reachable in practice.

## 0x100db0960 NowPlayingTrackTitleStackView::FUN_100db0960 (class inferred)
- Does: Setter for `fadingGradientLayer`. Removes the previous gradient layer from its superlayer when it changes, stores the new CAGradientLayer (or nil), and adds it as a sublayer of self.layer.
- Fields r/w (Apple names): r/w `NowPlayingTrackTitleStackView::fadingGradientLayer`.
- Calls out: `objc_stub::removeFromSuperlayer`, `objc_stub::layer`, `objc_stub::addSublayer_`, FUN_100005e48 (CAGradientLayer class lookup), `__sSo8NSObjectC10ObjectiveCE2eeoi` (identity compare), SoftwareBreakpoint trap at end.
- Values: none.
- Unsure: "fading" meaning (inferred from the name: edge-fade gradient for the title).

## 0x100ce7588 (class unknown)::FUN_100ce7588
- Trivial: thunk that forwards to FUN_10000fd54(param_1, DAT_10145c7d0, DAT_1013646d8).

## 0x10068e1b4 (class unknown)::FUN_10068e1b4
- Trivial: returns the ObjC class/metadata reference 0x10143eeb0 (`_objc_opt_self` accessor).

## 0x10098fc20 (class unknown)::FUN_10098fc20
- Trivial: returns the ObjC class/metadata reference 0x10144f520 (`_objc_opt_self` accessor).

## 0x1000efc3c (class unknown)::FUN_1000efc3c
- Does: Builds a Swift `Dictionary` storage from an input array (count at +0x10): allocates `_DictionaryStorage` with that capacity, loops over the elements, hashes each key through FUN_1005bdf38, marks the bitmap bit, copies the key with the `EditorialVideoArtworkFlavor` metadata witness and stores the value word. Returns the storage, or the empty-dictionary singleton when the count is 0.
- Fields r/w: none named.
- Calls out: FUN_100005760, FUN_1005bdf38, `__ss18_DictionaryStorageC8allocate8capacity`, `__s16MusicKitInternal27EditorialVideoArtworkFlavorVMa`, `_swift_retain_x20`/`_swift_retain_x8`/`_swift_release_x20`, SoftwareBreakpoint trap on a failed key check.
- Values: none.
- Unsure: the key and value element types (inferred: EditorialVideoArtworkFlavor-keyed dictionary).

## 0x1001d1304 (class unknown)::FUN_1001d1304
- Does: Zero-initializes a struct at param_1 (qwords 0..3 = 0), sets word +0x20 to 2, then `bzero`s 0x378 bytes from +0x28.
- Values: `2` at +0x20 (meaning unknown); size 0x378 (888 bytes).
- Unsure: struct type and what the `2` encodes.

## 0x100484f30 (class unknown)::FUN_100484f30
- Trivial: returns the ObjC class reference 0x1013fba80 (`_objc_opt_self` accessor).

## 0x1006f72c4 (class unknown)::FUN_1006f72c4
- Trivial: if DAT_101441d58 is zero, calls `_swift_getSingletonMetadata(param_1, TargetClassDescriptor_1011928b0)`; otherwise returns.

## 0x1001ca2b8 (class unknown)::FUN_1001ca2b8
- Trivial: thunk to FUN_1000057d4(param_1, DAT_101427428, TargetStructDescriptor_101182bf0).

## 0x1001d03f0 (class unknown)::FUN_1001d03f0
- Trivial: value-witness copy; calls `_swift_cvw_initWithCopy(param_2, param_1)` and returns param_2.

## 0x100db5b70 PassthroughView::__s11MusicCoreUI15PassthroughViewCMa
- Trivial: metadata accessor, returns 0x10140bfb8 (`_objc_opt_self`).

## 0x100c086f0 MPCPlayerRequestTracklistRange::neighboringItems (getter)
- Trivial: returns the address of the static `neighboringItems` storage. No logic.

## 0x1005bf74c TintColorObservingView::__s5Music22TintColorObservingViewCMa
- Trivial: metadata accessor, returns 0x1013fda98 (`_objc_opt_self`).

## 0x100e32750 UIView (MusicUtilities)::constrain(to:padding:)
- Does: Builds an array of NSLayoutConstraint from a static array via FUN_100e2dcc4 with closure FUN_100e33d40, bridges it to NSArray, and activates it with `NSLayoutConstraint.activate`. The `padding` argument is not used in this body (the caller FUN_10019a094 is outside this file).
- Fields r/w: none named.
- Calls out: FUN_100e33778 (static array storage), FUN_100e2dcc4, FUN_100e33d40, `_$sSa10FoundationE19_bridgeToObjectiveC...` (NSArray bridge), `objc_stub::activateConstraints_`, FUN_100005e48 (NSLayoutConstraint class lookup), `_swift_bridgeObjectRelease`, `_objc_opt_self`.
- Values: none in this body.
- Unsure: contents of the static array and the closure (not in this file).

## 0x10002749c (class unknown)::FUN_10002749c
- Trivial: lazily caches a witness table: if `*param_1 == 0`, stores `_swift_getWitnessTable(param_4, FUN_100005e48(0xff))` there.

## 0x100e2fa58 UIImage (MusicUtilities)::init(systemName:pointSize:weight:)
- Does: Makes a `UIImage` with `systemImageNamed:withConfiguration:`. Builds a `UIImageSymbolConfiguration` from pointSize and weight via `objc_stub::FUN_101019300`, and bridges the name String to NSString.
- Fields r/w: none.
- Calls out: `_swift_getObjCClassFromMetadata`, `_$sSS10FoundationE19_bridgeToObjectiveCSo8NSStringCyF`, `objc_stub::FUN_101019300` (UIImageSymbolConfiguration init), `objc_stub::systemImageNamed_withConfiguration_`, `_swift_bridgeObjectRelease`.
- Values: none in this body; pointSize and weight are passed through.
- Unsure: none beyond the stubs.

## 0x1001beafc MusicNowPlayingControlsViewController::FUN_1001beafc (class inferred)
- Does: Builds `queueModeBadgeMaskLayer`: a `CAShapeLayer` whose path is an ellipse plus a rectangle, filled with the even-odd rule, so the badge area is cut out as a mask. The x-position of the ellipse depends on a layout-direction check (inferred).
- Fields r/w (Apple names): r `MusicNowPlayingControlsViewController::specs` (+0x68, +0xb0, +0xb8, +0x110); w `MusicNowPlayingControlsViewController::queueModeBadgeMaskLayer`.
- Calls out: `_objc_allocWithZone(CAShapeLayer)`, `objc_stub::init`, `_CGPathCreateMutable`, `_CGRectGetMinY` (x2), `addEllipse(in:transform:)`, `addRect(_:transform:)`, `objc_stub::traitCollection`, `objc_stub::FUN_101020d80` (layout-direction check, inferred), `objc_stub::FUN_101029e00` (setPath, inferred), `objc_stub::FUN_1010281e0` (setFillRule, inferred), `_kCAFillRuleEvenOdd`, FUN_1001be738(0) (unnamed).
- Values: ellipse diameter = specs+0xb0 (dVar8); ellipse y = specs+0xb8 - specs+0x110; x = specs+0xb8 - specs+0x110 when the direction check returns 1, else (specs+0x68 - (specs+0xb0 - specs+0x110)) - specs+0xb8; rect origin x = 0, width = specs+0x68 + specs+0x110, height = specs+0x68 + |min-y term|; transform identity (a=1, d=1); fill rule `kCAFillRuleEvenOdd`.
- Unsure: the meaning of the direction-check branch (inferred: RTL versus LTR); the exact height formula, since the decompile reuses dVar7 twice.

## 0x1001b33e8 MusicNowPlayingControlsViewController::FUN_1001b33e8 (class inferred; lazy getter)
- Does: Lazy getter for `___lazy_storage___titlesStackView`. If nil, builds the title and subtitle `Label.Attributes` (font, color, marquee, action) and creates `TrackTitleStackView(titleAttributes:subtitleAttributes:)`, then stores it.
- Fields r/w (Apple names): w `MusicNowPlayingControlsViewController::___lazy_storage___titlesStackView`; r `MusicNowPlayingControlsViewController::specs` (+0x20, +0x28, +0x30, +0x38 used for marquee fadeInsets).
- Calls out: `objc_stub::FUN_101023660` (UIFont.preferredFont(forTextStyle:), inferred), `UIFontTextStyleHeadline`, `UIFontTextStyleSubheadline`, `objc_stub::traitCollection`, FUN_10003a688, a `UITraitCollection` subscript (`DAT_10131a360` trait, inferred), `objc_stub::labelColor`, `objc_stub::secondaryLabelColor`, `_swift_once` on DAT_10143a548 (FUN_1005c444c) and DAT_10143a550 (FUN_1005c45b8), `Label.Attributes.init(font:color:isHidden:marquee:action:)`, `Label.Attributes.Marquee.init(isEnabled:contentGap:fadeInsets:)`, `Label.Attributes.Action.init(primary:menu:disabledColor:)`, `TrackTitleStackView.init(titleAttributes:subtitleAttributes:)`, `_objc_allocWithZone`.
- Values: marquee `contentGap` = 32.0 (0x4040000000000000); marquee `isEnabled` = true; `isHidden` = false; title font = UIFont text style Headline; subtitle font = UIFont text style Subheadline; title color = labelColor when the trait check is false, else a once-initialized color (DAT_10143a548); subtitle color = secondaryLabelColor; action `disabledColor` = secondaryLabelColor; `primary` and `menu` nil.
- Unsure: which trait DAT_10131a360 represents; the once-initialized colors; whether the first label's color branch is the one used in the subtitle path.

## 0x10023793c (class unknown)::FUN_10023793c
- Trivial: thunk to FUN_1000057d4(param_1, DAT_101429ec0, TargetStructDescriptor_101183e24).

## 0x1001bec88 MusicNowPlayingControlsViewController::FUN_1001bec88 (class inferred)
- Does: Refreshes the control states. If the current layout type fails the check (FUN_10069c590), it hides the shuffle and repeat buttons. Otherwise it reads shuffle/repeat state from the tracklist and updates the buttons. Then it sets the queue button's tint and background colors from its selected state and a trait check.
- Fields r/w (Apple names): r `MusicNowPlayingControlsViewController::currentLayoutType`, `::nowPlaying`, `::shuffleButton`, `::repeatButton`, `::queueButton`; r/w `NowPlayingShuffleButton::shuffleType` and `NowPlayingRepeatButton::repeatType` (the write goes to the object returned by `tracklist`, per the code; the Ghidra labels look inconsistent, so this is inferred); r `shuffleCommand`, `repeatCommand` (via tracklist).
- Calls out: FUN_10069c590, `objc_stub::setHidden_` (x4), `objc_stub::tracklist`, `objc_stub::shuffleType`, `objc_stub::repeatType`, `objc_stub::shuffleCommand`, `objc_stub::repeatCommand`, `_swift_unknownObjectRelease`, FUN_10003a02c and FUN_10003a3b8 (change handlers, if the value changed), FUN_10003a688 and a UITraitCollection subscript (trait `DAT_10131a360`), `objc_stub::isSelected`, `objc_stub::setTintColor_`, `objc_stub::setBackgroundColor_`, `objc_stub::systemBackgroundColor`, `objc_stub::clearColor`, `objc_stub::blackColor`, `__sSo7UIColorC11MusicCoreUIE0B4TintO6normal` (MusicCoreUI Tint.normal), `_swift_once` (DAT_10143a550, FUN_1005c45b8), `objc_stub::traitCollection`.
- Values: hidden = true for shuffle and repeat when the layout check fails; otherwise hidden = (command == nil). Trait false: tint = selected ? systemBackgroundColor : Tint.normal; background = selected ? Tint.normal : clearColor. Trait true: tint = selected ? blackColor : once-initialized color (FUN_1005c45b8); background = selected ? once-initialized color : blackColor. No numeric constants.
- Unsure: the trait behind DAT_10131a360 (inferred: a dark-mode or contrast trait); the exact color in the trait-true unselected tint branch (the code path looks partly reassigned); which object owns the shuffleType/repeatType writes.

## 0x1002398d4 (class unknown)::FUN_1002398d4
- Trivial: thunk to FUN_1000057d4(param_1, DAT_101429f98, TargetEnumDescriptor_101183e84).

## 0x1008e527c (class unknown)::FUN_1008e527c
- Trivial: returns the ObjC class reference 0x101405020.

## 0x1001bb7bc MusicNowPlayingControlsViewController::FUN_1001bb7bc (class inferred; lazy getter)
- Does: Lazy getter for `___lazy_storage___mediaControls`. Creates `MPMediaControls()` with `init` on first use and stores it.
- Fields r/w: r/w `MusicNowPlayingControlsViewController::___lazy_storage___mediaControls`.
- Calls out: `_objc_allocWithZone(MPMediaControls)`, `objc_stub::init`.
- Values: none.

## 0x100238348 MusicCoreUI.Reactions.Control::FUN_100238348 (class inferred; init-like)
- Does: Builds the Reactions control view. Creates a `Reactions.StackView.Model` from the input, builds the `Specs` object, wraps `Reactions.StackView` in a SwiftUI `UIHostingConfiguration` (margins 0), makes the content view, and sets the accessibility label. It also disables user interaction on the content view, sets a clear background, and adds a `UIAction` for control event 0x40.
- Fields r/w (Apple names): w `MusicCoreUI.Reactions.Control::contentView`, `::controller`, `::context`, `::reactionsStackView`; r/w `context` (via FUN_10023bb34/FUN_10023bb94 copy and destroy helpers).
- Calls out: `objc_msgSendSuper2("initWithFrame:")`, FUN_100238174 (unnamed; supplies the reaction string and image args), FUN_10023793c, FUN_10023bb34, FUN_10023bb94, FUN_10023be14, FUN_10023bd64, FUN_10023cb90 (SwiftUI content closure), FUN_10023cda4 (action closure), FUN_100239664, `Reactions.StackView.Model.init(reaction:count:userImage:isVibrant:hasMaterial:)`, `Reactions.StackView.Specs.init(...)`, `Reactions.StackView.init(model:specs:)`, `SwiftUI.UIHostingConfiguration` (`init(content:)`, `margins(_:_:)`, `makeContentView()`), `SwiftUI.Font.title3` / `Font.callout`, `SwiftUI.Edge.Set.all`, `Locale.current`, `String.localized(table:bundle:locale:comment:)`, `UIAction.init(title:...)`, `objc_stub::addAction_forControlEvents_`, `objc_stub::setAccessibilityLabel_`, `objc_stub::setUserInteractionEnabled_`, `objc_stub::setBackgroundColor_`, `objc_stub::clearColor`, `objc_stub::FUN_101026780` (arg 0x12), `objc_stub::addSubview_`, `_swift_allocObject`, `_swift_unknownObjectWeakInit`.
- Values: accessibility label "Reaction button" (localized, comment "Accessibility Label"); control event mask 0x40 (touchUpInside, inferred); margins `.all` = 0; Specs numbers: when the font is title3, 32.0 and 20.0; when it is callout, 28.0 and 14.0; a constant 5.0 (0x4014000000000000) and sizing-mode case 3; flag `isCallout` drives the font choice (inferred); clear background; user interaction disabled on the content view; `0x12` to FUN_101026780.
- Unsure: the Specs parameter order (the decompile does not map every argument by name); the meaning of FUN_100238174's return; the reason for the 0x12 argument.

## 0x1001a1cdc MusicNowPlayingControlsViewController::FUN_1001a1cdc (class inferred; haptics)
- Does: Syncs the Music haptics token with the haptics manager. Returns early unless `_AXDeviceSupportsHapticMusic()`. If the manager's state says off and a token exists, it stops and clears the token, sets `hapticsState`, and calls FUN_1001a857c(nowPlaying). If the manager says on and no token exists, it enables the manager, builds a block (weak self) and registers it to get a token.
- Fields r/w (Apple names): r `MusicNowPlayingControlsViewController::musicHapticsManager`; r/w `::musicHapticsToken`; w `::hapticsState` (= 3); r `::nowPlaying`.
- Calls out: `_AXDeviceSupportsHapticMusic`, FUN_101021bc0 (manager state, inferred), FUN_1010247a0 (stop, inferred), FUN_1001a857c, FUN_10102c460(manager, 1) (enable, inferred), FUN_101016f00 (register block, inferred), FUN_1001d1238 and FUN_1001a1ef4 (block invoke/copy helpers), `__Block_copy`, `__Block_release`, `_swift_allocObject`, `_swift_unknownObjectWeakInit`, `_swift_unknownObjectRetain`/`Release`, FUN_10102f9e0 (end-of-function update, inferred).
- Values: `hapticsState` = 3 (enum case, unknown meaning); FUN_10102c460 arg = 1; block flags word 0x42000000.
- Unsure: meanings of the manager state and the `hapticsState` cases.

## 0x10000aa08 Whitetail.Binding::__s14MusicUtilities9WhitetailO7BindingCMa
- Trivial: metadata accessor, returns 0x101464d70 (`_objc_opt_self`).

## 0x1001986ec MusicNowPlayingControlsViewController::FUN_1001986ec (class inferred; artwork setter)
- Does: Swaps the `artworkView` (NowPlayingContentView). It sets the motion-background flag and clipsToBounds, installs layout and artwork-change handlers with weak self, and calls the artwork protocol methods. Then it removes the previous artwork view from its superview (deactivating its constraints) unless the smart-transition rule applies, sets the accessibility identifier "artworkView", and calls two helpers.
- Fields r/w (Apple names): r/w `MusicNowPlayingControlsViewController::artworkView`; r `::nowPlayingShouldShowMotionBackground`, `::shouldShowSmartTransition`, `::outgoingArtwork`, `::artworkDidChangeHandler`, `::contentView` (weak), `::view`; w `NowPlayingContentView::nowPlayingShouldShowMotionBackground`; r `NowPlayingContentView::containerView`; w `NowPlayingContentView::layoutHandler`, `::artworkDidChangeHandler`.
- Calls out: FUN_10006052c, FUN_1001c62d0, FUN_1001ca5cc (protocol conformance), FUN_100033874, FUN_10002d600 (closure release), `objc_stub::setClipsToBounds_`, `objc_stub::superview`, `objc_stub::view`, `objc_stub::removeFromSuperview`, `objc_stub::FUN_101019940` (constraints getter), `objc_stub::FUN_10101a9c0` (deactivate, inferred), FUN_100198e4c, FUN_1001b4204, `objc_stub::FUN_101015e00` (setAccessibilityIdentifier, inferred), `_swift_unknownObjectWeakLoadStrong`, `_swift_unknownObjectWeakInit`, `_swift_allocObject`, FUN_1001ca6a4 and FUN_1001ca6ac (closure thunks).
- Values: accessibility identifier "artworkView" (from the bytes 0x566b726f77747261 and 0xeb00000000776569); no numeric UI constants. Vtable slots 0x108 and 0x110 are called on the artwork object.
- Unsure: what the protocol slots do; the smart-transition conditions (inferred: a cross-fade when the artwork changes).

## 0x100230f40 MusicCoreUI.Reactions.Controller::FUN_100230f40 (class inferred; setup)
- Does: Initializes the Reactions controller. It clears its fields, creates a `ReactionPickerView(reactions:)`, and subscribes to the picker's `$selectedReaction` publisher with `receive(on: DispatchQueue.main)`, `removeDuplicates`, `dropFirst(1)`, and a `sink` with weak self. It stores the AnyCancellable.
- Fields r/w (Apple names): w `Reactions.Controller::currentEntryContext` (set to nil via enum-tag call); w `Reactions.Controller` fields at +0x10 (0), +0x18 (0xff = nil tag, inferred), +0x20, +0x28 (AnyCancellable, released on overwrite), +0x30 (ReactionPickerView), +0x38, +0x40 (0).
- Calls out: `_$s22_GroupActivities_UIKit18ReactionPickerViewC...` (init(reactions:) and `$selectedReaction` getter), `_objc_allocWithZone`, `__sSo17OS_dispatch_queueC8DispatchE4mainABvgZ` (DispatchQueue.main), `receive(on:options:)`, `dropFirst(_:)`, `removeDuplicates()`, `sink(receiveValue:)`, FUN_100027454 (publisher metadata), FUN_10002d750, FUN_100195794 (removeDuplicates equality, inferred), FUN_10023bb2c (sink closure), FUN_100005760, FUN_100005e48 (OS_dispatch_queue class lookup), `_swift_allocObject`, `_swift_weakInit`, `_swift_release_x21`, `_swift_release_x8`.
- Values: `dropFirst(1)`; receive on main queue; enum tags 1,1 (nil single-payload, inferred) when clearing `currentEntryContext`.
- Unsure: the element type of `reactions`; the exact `removeDuplicates` predicate.

## Summary

Classes covered: `MusicNowPlayingControlsViewController` (controls, artwork, haptics, queue badge), `NowPlayingTrackTitleStackView` and its `Label` (title/subtitle marquee), `NowPlayingContentView` (artwork), `MusicCoreUI.Reactions` (Control, Controller, StackView model/specs), `MusicUtilities` extensions (UIView.constrain, UIImage.systemName), plus metadata accessors and thunks (trivial, one line each).

Flows seen:
- Now-playing controls refresh: FUN_1001bec88 (hide or show shuffle/repeat from layout type and tracklist, tint queue button from selected and trait).
- Title label construction: FUN_1001b33e8 (attributes with Headline/Subheadline fonts, marquee contentGap 32.0) feeds FUN_100db3bb8 (Label setup).
- Artwork swap: FUN_1001986ec (motion background, handlers, constraints, accessibility identifier "artworkView").
- Reactions bar: FUN_100238348 (control init with SwiftUI UIHostingConfiguration and "Reaction button" label) and FUN_100230f40 (picker to Combine pipeline to controller).
- Queue mode badge mask: FUN_1001beafc (CAShapeLayer, even-odd fill, geometry from specs).
- Haptics sync: FUN_1001a1cdc (manager on/off, token, hapticsState = 3).

Most important addresses:
1. 0x1001bec88 (FUN_1001bec88): control state and color refresh.
2. 0x1001986ec (FUN_1001986ec): artwork view swap.
3. 0x100238348 (FUN_100238348): Reactions control init, "Reaction button", font sizes 32/20 or 28/14.
4. 0x100230f40 (FUN_100230f40): reaction picker Combine pipeline.
5. 0x1001b33e8 (FUN_1001b33e8): title/subtitle attributes, marquee contentGap 32.0.
6. 0x100db3bb8 (FUN_100db3bb8): TrackTitleStackView.Label setup.
7. 0x1001beafc (FUN_1001beafc): queue mode badge mask geometry.
