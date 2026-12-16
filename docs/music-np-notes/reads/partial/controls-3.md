# controls-3

Scope note: file is /home/user/ghidra-out/batches/controls-3.c (8515 lines). Read in order. CarPlay (MCD*, CPUI*, Car*) items are skipped and not noted.

Naming: `unaff_x20` is treated as Swift self. Field names below are the Apple offset names as they appear in the decompile.

## 0x100db3bb8 MusicCoreUI.NowPlaying.TrackTitleStackView.Label init/setup (Ghidra name FUN_100db3bb8)
- Does: Configures a Label inside the track title stack. It stores a copy of an attributes struct (param_6) into the Label's inline fields, creates a MarqueeView, stores it in `Label::view`, adds it as a subview of the content view, sets its frame, and records the view in the owning self.
- Fields: r/w `Label::text` (inside `swift_beginAccess`/`endAccess`), w `Label::lineOutsets` (set to UIEdgeInsetsZero), w `Label::view`, w `Label::contentViewKind`, w `Label::text` via FUN_100db42d0.
- Calls out: `_objc_allocWithZone(MarqueeView)`, `objc_stub::init`, `addSubview:`, `contentView`, `bounds`, `setFrame:`, `superview`. Music.app: FUN_10003ba80 (x2), FUN_100db3840, FUN_100db42d0, FUN_100db12fc, FUN_100db1e08, FUN_1000f5e60, FUN_1010263a0/FUN_101026780/FUN_10102c8e0 (objc stubs), FUN_100005e48.
- Values: `lineOutsets` = UIEdgeInsetsZero. Constant 0x12 (=18) passed to `FUN_101026780` on the new view (meaning unknown; likely a property setter enum).
- Unsure: What the frame arguments are (taken from `bounds` of the content view, with params). The meaning of 0x12 and the args of FUN_10102c8e0 (a view-hierarchy attach, inferred).

## 0x100db0960 NowPlayingTrackTitleStackView fading-gradient setter (FUN_100db0960)
- Does: Setter for the fading gradient layer. It removes the old `CAGradientLayer` from its superlayer, stores the new one, and adds it as a sublayer of `self.layer`. A nil argument clears the field and removes the old layer.
- Fields: r/w `NowPlayingTrackTitleStackView::fadingGradientLayer`.
- Calls out: `CAGradientLayer` class check (FUN_100005e48), `objc_stub::removeFromSuperlayer`, `objc_stub::layer`, `objc_stub::addSublayer:`.
- Values: none.
- Unsure: nothing significant.

## 0x100ce7588 (FUN_100ce7588)
- Does: One-line thunk to FUN_10000fd54 (unrelated generic helper).

## 0x10068e1b4 (FUN_10068e1b4)
- Does: Returns a constant class/metadata pointer (0x10143eeb0). Trivial accessor.

## 0x10098fc20 (FUN_10098fc20)
- Does: Returns a constant class/metadata pointer (0x10144f520). Trivial accessor.

## 0x1000efc3c (FUN_1000efc3c)
- Does: Builds a dictionary keyed by EditorialVideoArtworkFlavor (MusicKitInternal) from an array. Non-UI data conversion.
- Calls out: `_$s16MusicKitInternal27EditorialVideoArtworkFlavorVMa`, `_$ss18_DictionaryStorageC8allocate...`, retain/release.
- Values: none for UI.

## 0x1001d1304 (FUN_1001d1304)
- Does: Zeroes a struct: fields [0], [1], [2], [3] set to 0, field [4] set to 2, and bytes from offset 5 (0x378 bytes) cleared with `_bzero`. Generic state initializer.

## 0x100484f30 (FUN_100484f30)
- Does: Returns a constant class/metadata pointer (0x1013fba80). Trivial accessor.

## 0x1006f72c4 (FUN_1006f72c4)
- Does: Lazy singleton-metadata initializer, guarded by DAT_101441d58. One line.

## 0x1001ca2b8 (FUN_1001ca2b8)
- Does: Thunk to FUN_1000057d4 (metadata helper). One line.

## 0x1001d03f0 (FUN_1001d03f0)
- Does: Value-witness `initWithCopy` thunk (`_swift_cvw_initWithCopy`). Generic copy helper. One line.

## 0x100db5b70 MusicCoreUI.PassthroughView metadata accessor (`_$s11MusicCoreUI15PassthroughViewCMa`)
- Does: Returns the class metadata pointer (0x10140bfb8). Trivial.

## 0x100c086f0 MPCPlayerRequestTracklistRange.neighboringItems accessor
- Does: Returns the address of a static MediaPlayer/MusicCore tracklist range symbol. Trivial accessor.

## 0x1005bf74c Music.TintColorObservingView metadata accessor
- Does: Returns the class metadata pointer (0x1013fda98). Trivial.

## 0x100e32750 UIView.constrain(to:padding:) (MusicUtilities extension)
- Does: Builds an array of NSLayoutConstraints with a closure (FUN_100e33d40, via FUN_100e2dcc4) and activates them with `activateConstraints:`.
- Calls out: `objc_stub::activateConstraints:`, `NSArray` bridging, `NSLayoutConstraint` class.
- Values: none readable (constant values are computed inside the closure, not shown in this function).
- Unsure: which edges/insets the closure produces. Not in this function.

## 0x10002749c (FUN_10002749c)
- Does: Lazy witness-table getter (`_swift_getWitnessTable`), stores into `*param_1` once. Generic helper.

## 0x100e2fa58 UIImage.systemName(_:pointSize:weight:) (MusicUtilities extension init)
- Does: Makes a SF Symbol UIImage. It builds a `UIImageSymbolConfiguration` (via FUN_101019300) and calls `systemImageNamed:withConfiguration:`.
- Calls out: `UIImageSymbolConfiguration` class, `systemImageNamed:withConfiguration:`, String bridging to NSString.
- Values: pointSize and weight are parameters, not constants here.
- Unsure: the actual pointSize/weight values used by callers (not in this file).

## 0x1001beafc MusicNowPlayingControlsViewController queue-mode badge mask (FUN_1001beafc)
- Does: Builds `queueModeBadgeMaskLayer`, a CAShapeLayer whose path is a circle plus a rectangle, filled with an even-odd fill rule. The circle is placed on the left or right depending on the layout direction (FUN_101020d80, traitCollection). The rect spans from the circle's minY down.
- Fields: r `MusicNowPlayingControlsViewController::specs` (read at offsets 0x68, 0x110, 0xb0, 0xb8 of the specs struct, names of these offsets not known in this function); w `MusicNowPlayingControlsViewController::queueModeBadgeMaskLayer`.
- Calls out: `CAShapeLayer` init, `CGPathCreateMutable`, `CGMutablePath.addEllipse(in:transform:)`, `CGMutablePath.addRect(_:transform:)`, `CGRectGetMinY`, `setPath:`, `setFillRule:` with `kCAFillRuleEvenOdd`, FUN_1001be738, `traitCollection`.
- Values: circle diameter = specs[0xb0]. Circle origin x = dVar7 and y = specs[0xb8] - specs[0x110]. LTR (layout direction == 1): x = specs[0xb8] - specs[0x110]. Otherwise: x = (specs[0x68] - (specs[0xb0] - specs[0x110])) - specs[0xb8]. Rect: x 0, y = circle minY, width = specs[0x68] + specs[0x110], height = specs[0x68] + |circle minY|. Fill rule even-odd.
- Unsure: which specs offsets are what (names not present). The branch condition is `FUN_101020d80(traitCollection) != 1`, read as an RTL check (inferred).

## 0x1001b33e8 NowPlayingTrackTitleStackView titles stack lazy getter (FUN_1001b33e8)
- Does: Lazily creates the title/subtitle `TrackTitleStackView` (stored in `___lazy_storage___titlesStackView`). It builds two Label Attributes: a title (Headline font) and a subtitle (Subheadline font). Each includes a marquee config.
- Fields: r/w `MusicNowPlayingControlsViewController::___lazy_storage___titlesStackView`. r `MusicNowPlayingControlsViewController::specs` (offsets 0x20, 0x28, 0x30, 0x38 for marquee fadeInsets).
- Calls out: `UIFont` with `UIFontTextStyleHeadline` and `UIFontTextStyleSubheadline`, `labelColor`, `secondaryLabelColor`, `traitCollection`, `UITraitCollection` custom-trait getter (DAT_10131a360), `Label.Attributes` inits (font/color/isHidden/marquee/action), `Marquee(isEnabled:contentGap:fadeInsets:)`, `Action(primary:menu:disabledColor:)`, `TrackTitleStackView.init(titleAttributes:subtitleAttributes:)`. Music.app: FUN_10003a688, FUN_1005c444c/FUN_1005c45b8 (lazy static colors via `_swift_once`).
- Values: contentGap = 32.0 (0x4040000000000000). Marquee isEnabled = true. Title and subtitle use `isHidden` = 0 and marquee = `auStack_170` and `auStack_e0` (same spec for both). Subtitle color = `secondaryLabelColor`. Title color = `labelColor` if the custom trait is false; otherwise a static lazy color (DAT_10143a548, unresolved).
- Unsure: the static colors (FUN_1005c444c / FUN_1005c45b8) are not in this file. The fadeInsets values (specs+0x20..0x38) are not named.

## 0x10023793c (FUN_10023793c)
- Does: Thunk to FUN_1000057d4 (metadata helper). One line.

## 0x1001bec88 MusicNowPlayingControlsViewController shuffle/repeat/queue button update (FUN_1001bec88)
- Does: Updates the transport/queue buttons. If `FUN_10069c590(currentLayoutType)` is false, it hides the shuffle and repeat buttons. If true, it copies shuffle and repeat types from `nowPlaying.tracklist` and unhides each button when its command exists. It then tints the queue button: its tint and background depend on `isSelected`, and on a custom trait (`UITraitCollection` getter with DAT_10131a360).
- Fields: r `MusicNowPlayingControlsViewController::currentLayoutType`, `::shuffleButton`, `::repeatButton`, `::nowPlaying`, `::queueButton`. w `_TtC5Music23NowPlayingShuffleButton::shuffleType`, `_TtC5Music22NowPlayingRepeatButton::repeatType`.
- Calls out: `setHidden:`, `tracklist`, `shuffleType`, `repeatType`, `shuffleCommand`, `repeatCommand`, `isSelected`, `setTintColor:`, `setBackgroundColor:`, `clearColor`, `blackColor`, `systemBackgroundColor`, `UIColor.MusicCoreUI.Tint.normal` (`__sSo7UIColorC11MusicCoreUIE0B4TintO6normal`), and a lazy static color (DAT_10143a550).
- Values: none numeric. Color logic: trait-false path: tint = selected ? systemBackgroundColor : Tint.normal; background = selected ? Tint.normal : clearColor. Trait-true path: tint = selected ? blackColor : static color (DAT_10143a550); background = selected ? static color : blackColor.
- Unsure: the static color at DAT_10143a550 and the custom trait's meaning (not in this file).

## 0x1002398d4 (FUN_1002398d4)
- Does: Thunk to FUN_1000057d4 (enum-descriptor helper). One line.

## 0x1008e527c (FUN_1008e527c)
- Does: Returns a constant class/metadata pointer (0x101405020). Trivial accessor.

## 0x1001bb7bc MusicNowPlayingControlsViewController mediaControls lazy getter (FUN_1001bb7bc)
- Does: Lazily creates and caches an `MPMediaControls` object in `___lazy_storage___mediaControls`.
- Fields: r/w `MusicNowPlayingControlsViewController::___lazy_storage___mediaControls`.
- Calls out: `MPMediaControls` alloc/init.
- Values: none.

## 0x100238348 Reactions.Control setup with ReactionsStackView (FUN_100238348)
- Does: Builds the reactions control. It wraps a `MusicCoreUI.Reactions.StackView` (model with reaction, count, userImage, isVibrant, hasMaterial) in a SwiftUI `UIHostingConfiguration` (margins zero). It sets the control's contentView, accessibilityLabel "Reaction button" (localized, comment "Accessibility Label"), and clearColor background, and adds a UIAction with `addAction:forControlEvents:0x40` (touchUpInside).
- Fields: r/w `Reactions.Control::contentView`, `::context`, `::controller`, `::reactionsStackView`. r `controller` (self).
- Calls out: `SwiftUI.UIHostingConfiguration` (`makeContentView`, `margins`, `content`), `SwiftUI.Font.title`, `SwiftUI.Font.callout`, `SwiftUI.Edge.Set.all`, `Reactions.StackView.Specs(maxItemCount:platterLength:stackSpacing:fontSize:placeholderReactionFont:sizingMode:)`, `Reactions.StackView.Model`, `setAccessibilityLabel:`, `setUserInteractionEnabled:`, `clearColor`, `setBackgroundColor:`, `addAction:forControlEvents:`, `addSubview:`, `initWithFrame:` (via objc_msgSendSuper2). Music.app: FUN_10023793c, FUN_100239664, FUN_10023bb34, FUN_10023bb94, FUN_10023bd64, FUN_10023be14, FUN_100238174, FUN_10023cb90, FUN_10023cda4 (closures).
- Values:
  - Specs.maxItemCount = 3.
  - Specs.stackSpacing = 5.0 (0x4014000000000000).
  - Title branch (cVar3 != 1): platterLength = 32.0 (0x4040000000000000), fontSize = 20.0 (0x4034000000000000), font = SwiftUI.Font.title.
  - Callout branch (cVar3 == 1): platterLength = 28.0 (0x403c000000000000), fontSize = 14.0 (0x402c000000000000), font = SwiftUI.Font.callout.
  - sizingMode flag = (cVar3 != 1).
  - UIHostingConfiguration margins: all edges = 0.
  - UIControlEvents touchUpInside = 0x40.
  - Constant 0x12 passed to FUN_101026780 (same as above; meaning unknown).
- Unsure: the sizingMode enum case names. Whether cVar3 is a size class or a layout flag (not stated).

## 0x1001a1cdc MusicNowPlayingControlsViewController music haptics (FUN_1001a1cdc)
- Does: Sets up or tears down the music haptics subscription, gated by `_AXDeviceSupportsHapticMusic`. It registers a block with `musicHapticsManager` (FUN_101016f00), stores the token in `musicHapticsToken`, and on teardown sets `hapticsState` to 3 and calls FUN_1001a857c(nowPlaying).
- Fields: r `MusicNowPlayingControlsViewController::musicHapticsManager`, `::musicHapticsToken`, `::nowPlaying`. w `::musicHapticsToken`, `::hapticsState` (value 3).
- Calls out: `_AXDeviceSupportsHapticMusic`, `FUN_101021bc0` (query), `FUN_1010247a0` (unregister), `FUN_10102c460(self,1)` (start), `FUN_101016f00` (register with block), `__Block_copy`/`__Block_release`, FUN_10102f9e0 (teardown on self).
- Values: block flags 0x42000000 (ObjC block ABI, not a UI value). Block invoke FUN_1001a1ef4; block copy helper FUN_1001d1238.
- Unsure: what haptics events are (inferred: music-driven haptics). Not visible here.

## 0x10000aa08 Whitetail.Binding metadata accessor (`_$s14MusicUtilities9WhitetailO7BindingCMa`)
- Does: Returns the class metadata pointer (0x101464d70). Trivial.

## 0x1001986ec MusicNowPlayingControlsViewController artwork setter (FUN_1001986ec)
- Does: Sets the artwork view (`artworkView`). It swaps in the new view and removes the old one from the superview. It sets the NowPlayingContentView's motion-background and clipping flags, and installs the layout and artwork-did-change handlers. A "smart transition" path applies when `shouldShowSmartTransition` is set and the artwork is `outgoingArtwork`. It also sets the accessibility identifier string "artworkView".
- Fields: r/w `MusicNowPlayingControlsViewController::artworkView`, `::artworkDidChangeHandler`, `::nowPlayingShouldShowMotionBackground`, `::shouldShowSmartTransition`, `::outgoingArtwork`, `::contentView` (weak). w `NowPlayingContentView::nowPlayingShouldShowMotionBackground`, `NowPlayingContentView::layoutHandler`, `NowPlayingContentView::artworkDidChangeHandler`. r `NowPlayingContentView::containerView`.
- Calls out: `setClipsToBounds:`, `superview`, `removeFromSuperview`, `view`, `FUN_101019940` (constraints for the view), `FUN_10101a9c0` (activate/deactivate constraints, inferred), `FUN_101015e00` (set accessibility identifier, inferred), `_swift_unknownObjectWeakInit`, `_swift_unknownObjectWeakLoadStrong`. Music.app: FUN_1001ca6a4 and FUN_1001ca6ac (layout/artwork-change closures), FUN_100198e4c, FUN_1001b4204, FUN_1001c62d0, FUN_1001ca5cc.
- Values: none numeric. Identifier "artworkView" (0x566b726f77747261 / 0xeb00000000776569 as ASCII).
- Unsure: which constraints FUN_101019940 returns (not in this file). Whether the first branch removes or adds the view (inferred: when a new artwork view is set, the old one is removed).

## 0x100230f40 Reactions.Controller reaction-picker Combine pipeline (FUN_100230f40)
- Does: Sets up the reaction picker. It creates a `_GroupActivities_UIKit.ReactionPickerView` with `reactions`, subscribes to its `$selected` publisher, then chains receive(on: main), dropFirst(1), removeDuplicates and sink into the controller. It resets the controller's entry-context and state fields to zero or 0xff.
- Fields: w `Reactions.Controller::currentEntryContext` (Optional, reset to nil), the controller's state bytes at offsets +0x10, +0x18 (= 0xff), +0x20, +0x28, +0x38, +0x40, and +0x30 (stores the picker view). r/w +0x28 (AnyCancellable).
- Calls out: `ReactionPickerView.init(reactions:)`, `$selected` publisher, Combine `receive(on:options:)`, `dropFirst`, `removeDuplicates`, `sink(receiveValue:)`, `DispatchQueue.main`, `DispatchQueue.SchedulerOptions`. Music.app: FUN_10023bb2c (sink closure), FUN_100195794, FUN_100027454, FUN_10002d750.
- Values: none numeric.
- Unsure: what the picker's values are (not in this file).

## 0x100114864 (FUN_100114864)
- Does: Generic value-witness helper (`initWithCopy`-style) around FUN_100005760. Trivial.

## 0x100239664 (FUN_100239664)
- Does: Thunk to FUN_1000057d4 (class-descriptor helper). One line.

## 0x1001b3830 Lyrics button state images lazy getter (FUN_1001b3830)
- Does: Lazily builds and caches a two-element array of SF Symbol UIImages (`lyricsButtonStateImages`) for the lyrics button states.
- Fields: r/w `MusicNowPlayingControlsViewController::___lazy_storage___lyricsButtonStateImages`.
- Calls out: `UIImage.systemImageNamed:` (ObjC `+systemImageNamed:`), a configuration step (FUN_1001b37b4, FUN_10101d580), `_swift_initStackObject`, array storage (FUN_1000f0908).
- Values: symbol names decoded from the string constants: "quote.bubble" (0x75622e65746f7571 / 0xec000000656c6262) and, inferred from its 17-byte length, "quote.bubble.fill" (0xd000000000000011 / 0x800000010107db00). Index fields: array storage count 2, with "4" stored at +0x18 and +0x30 (meaning unknown, perhaps a symbol weight or case index).
- Unsure: the meaning of the state values (1 and 2 in the array) and what FUN_1001b37b4 configures.

## 0x100d04ae8 UIView.MusicCoreUI.safeAreaBarRegions getter (`_$sSo6UIViewC11MusicCoreUIE18safeAreaBarRegionsAbCE04SafefgH0Vvg`)
- Does: Returns a `SafeAreaBarRegions` value by calling FUN_100d067a8 with the constant 0x4048000000000000.
- Values: 0x4048000000000000 = 48.0 (passed as a value to FUN_100d067a8, meaning unknown).
- Unsure: the meaning of the 48.0 argument.

## 0x1001a26c8 MusicNowPlayingControlsViewController target-view resolver (FUN_1001a26c8)
- Does: Returns the view to use for the controller's content. If the controller has no parent, or its parent is not presented/being dismissed, it returns `view`. Otherwise it returns `view.window` (falling back to `view`).
- Calls out: `parentViewController`, `isBeingDismissed`, `view`, `window`, FUN_10101f9e0.
- Values: none.
- Unsure: the exact role of FUN_10101f9e0 (inferred: presentation check).

## 0x1001bf054 MusicNowPlayingControlsViewController updateLyricsButton (FUN_1001bf054)
- Does: Updates the lyrics button. It sets the button's transform to a vertical translation (1.0 if selected, else 0.0). It enables the button if the playing item `supportsLyrics` or the remote server is likely reachable (from `ICEnvironmentMonitor.sharedMonitor`), otherwise it disables it. It colors the button by selected state and the custom trait. It logs an os_log message for each path.
- Fields: r `MusicNowPlayingControlsViewController::nowPlaying`, `::lyricsButton` (read, and setTransform/setEnabled/tint/background written via objc stubs).
- Calls out: `tracklist`, `playingItem`, `MPCPlayerResponseItem.supportsLyrics`, FUN_101030220 / FUN_10101f7c0 (remote-reachability inference), `CGAffineTransformMakeTranslation`, `setTransform:`, `setEnabled:`, `setTintColor:`, `setBackgroundColor:`, `clearColor`, `blackColor`, `systemBackgroundColor`, `UIColor.MusicCoreUI.Tint.normal`, FUN_101023d00 (disabled-tint UIColor, unresolved), `os_log` ("updateLyricsButton disabling/enabling lyrics button; isRemoteServerLikelyReachable=%d").
- Values:
  - Translation: ty = 1.0 when selected, 0.0 when not. tx = 0.
  - Enabled, custom-trait false: tint = selected ? systemBackgroundColor : Tint.normal; background = selected ? Tint.normal : clearColor.
  - Enabled, custom-trait true: tint = selected ? blackColor : static color (DAT_10143a550); background = selected ? static color : blackColor.
  - Disabled, custom-trait false: tint = FUN_101023d00(UIColor) (unresolved); background = clearColor.
  - Disabled, custom-trait true: tint = static color (DAT_10143a510, FUN_1005c44a8); background = blackColor.
- Unsure: the static colors and FUN_101023d00 result; what the custom trait (DAT_10131a360) is.

## 0x1005c4cb4 Now Playing controls layout metrics calculator (FUN_1005c4cb4)
- Does: Computes the full layout metrics struct for the controls and writes it into a 0x34-double (416-byte) buffer at param_1. This is the same size as `MusicNowPlayingControlsViewController::specs` (0x1a0 bytes). The size category (param_10, a byte, most likely `currentLayoutType`; inferred) picks one of four metric sets. The inputs are the content frame (param_2..param_5) and the safe-area top/bottom (param_11). The font sizes come from scaled Headline and Subheadline fonts, and a `preferredContentSizeCategory` check decides accessibility variants.
- Fields: none directly (writes the output buffer).
- Calls out: `MusicUtilities.Int.seconds` (`_$sSi14MusicUtilitiesE7secondsSdvg`, takes an Int and returns a Double; its formula is not in this file, so only inputs are recorded), `UIFont` text styles Headline / Subheadline with FUN_101015860 (scaled size at the ExtraExtraExtraLarge reference category), `preferredContentSizeCategory`, `isAccessibilityCategory`, `safeAreaBarRegions.top` / `.bottom`, `CGRectGetMinY`, `CGRectGetMaxY`.
- Values by layout type (param_10):
  - Type 0: local_140 (a horizontal inset in index 0x28) = 12.0 if param_6 <= 20 else 7.0. local_170 = 32.0 if param_5 <= 754 else 40.0. local_150 = 6.0 if param_8 != 0 else 2.0. local_158 = 22.0, local_160 = 13.0, local_168 = 36.0, local_178 = 110.0, local_148 = 32.0, dVar7 = 200.0. Bottom-spacing metric dVar8 = 32.0.
  - Type 1: local_150 = 6.0 or 2.0 (param_8 check), local_158 = 23.0, local_140 = 7.0, local_160 = 12.0, local_148 = 32.0, local_168 = 86.0, local_178 = 95.0, local_170 = 40.0, dVar7 = 140.0. dVar8 = param_9 + Int.seconds(14), or 38.0 when param_9 <= 0.
  - Type 2: local_140 = 12.0, local_150 = 6.0, local_160 = 14.0, local_158 = 36.0, local_170 = 40.0, local_168 = 50.0, local_178 = 130.0, local_148 = 32.0, dVar7 = 200.0. dVar8 = 78.0 (or max with param_9).
  - Type 3 and above: local_140 = 12.0, local_150 = 6.0, local_160 = 14.0, local_148 = 25.0, local_158 = 16.0, local_168 = 32.0, local_178 = 110.0, local_170 = 40.0, dVar7 = 140.0. dVar8 = 52.0 (or max with param_9).
  - Table DAT_10110d660[param_10] supplies a per-type minimum; dVar29 = max(table, param_7).
  - Outputs (index: value):
    - [0] = max(8.0, safe-area-top minY), [1] = dVar29, [2] = max(8.0, frame gap between safe-area bottom and maxY), [3] = dVar8.
    - [4] = 0, [5] = 24, [6] = 0, [7] = 24.
    - [8] = 0, [9] = 12, [10] = 0, [11] = 12.
    - [0xc..0x10] = Int.seconds(24), Int.seconds(38), Int.seconds(266), Int.seconds(72), Int.seconds(230).
    - [0x11] = 33.0 if accessibility category else 20.0. [0x12] = 60.0. [0x13] = 4.0.
    - [0x14] = 32.0, [0x15] = 32.0. [0x16] = 20.0, [0x17] = 2.0. [0x18] = 32.0, [0x19] = 32.0.
    - [0x1a] = dVar7 (200/140). [0x1b] = local_178 (110/95/130).
    - [0x1c] = 50.0 if not accessibility, else local_170 (32/40).
    - [0x1d] = Int.seconds(8), [0x1e] = Int.seconds(2), [0x1f] = Int.seconds(4).
    - [0x20] = local_160 (13/12/14). [0x21] = Int.seconds(48). [0x22] = 9.0.
    - [0x23] = Int.seconds(41). [0x24] = local_150 (2/6). [0x25] = 17.0.
    - [0x26] = Int.seconds(35). [0x27] = local_168 (36/86/50/32).
    - [0x28] = local_140 (12/7). [0x29] = local_158 (22/23/36/16).
    - [0x2a] = Int.seconds(44). [0x2b] = Int.seconds(10). [0x2c] = Int.seconds(16).
    - [0x2d] = local_148 (32/25). [0x2e] = Int.seconds(4). [0x2f] = Int.seconds(66).
    - [0x30] = Int.seconds(16). [0x31] = Int.seconds(16).
    - [0x32] = scaled Headline size, [0x33] = scaled Subheadline size.
- Unsure: the formula of `Int.seconds` (it converts integers to Doubles; the numbers above are the inputs). The meanings of the output index names (not in this file). DAT_10110d660 values not in this file. The layout type enum case names.

## 0x1001a25ac MusicNowPlayingControlsViewController setter for specs (FUN_1001a25ac)
- Does: Writes a new 0x1a0-byte (416-byte, 52 doubles) layout-spec struct into `specs`. If the struct changed (equality check FUN_1005c493c) and `specsUpdateRequiresLayout` is set, it calls `view.setNeedsLayout`.
- Fields: r/w `MusicNowPlayingControlsViewController::specs`, r `MusicNowPlayingControlsViewController::specsUpdateRequiresLayout`.
- Calls out: `memcpy` (0x1a0 bytes), FUN_1001d03f0 (copy), FUN_100199ee8 (release), FUN_1005c493c (equality), `view`, `setNeedsLayout`.
- Values: struct size 0x1a0 = 416 bytes.
- Unsure: the equality and the specs field names (not in this file).

## 0x1001c3058 MusicNowPlayingControlsViewController applyTheme / refresh colors (FUN_1001c3058)
- Does: Re-applies the controls' colors and states after a layout or theme change. It gathers the transport views and sets tints, text colors and background colors for the time control, volume slider, shuffle/repeat buttons, queue button, queue mode badge, route label and SharePlay control. It switches on the custom trait (DAT_10131a360): trait-false and trait-true branches set different colors. It also sets Core Animation compositing filters on the transport images, then calls the lyrics and shuffle/repeat/queue updaters (FUN_1001bf054, FUN_1001bec88) and setNeedsUpdateConfiguration on two views.
- Fields: r `MusicNowPlayingControlsViewController::queueButton`, `::volumeSlider`, `::queueModeBadgeView`, `::routeLabel`, `::repeatButton`, `::shuffleButton`, `::timeControl`, `::smartTransitionIndicatorView`, `::lyricsButton`, `::leftButton`, `::playPauseStopButton`, `::rightButton`, `::playingItemAudioTraitButton`, `::reactionButton`, `::routeSharePlayTogetherControl`, `::nowPlaying`. Writes through Ghidra-named class offsets: `PlayerTimeControl::liveLabelTextColor`, `::elapsedTrackColor`, `::trackingTintColor`, `::timeLabelTextColor`, `::liveLabel`, `::slider`; `VolumeSlider::elapsedTrackColor`, `::remainingTrackColor`, `::trackingColor`; `NowPlayingShuffleButton::selectedColor`, `::defaultColor`, `::selectedBackgroundColor`; `NowPlayingRepeatButton::selectedColor`, `::defaultColor`, `::selectedBackgroundColor`; `NowPlayingRouteSharePlayTogetherControl::routeButton`, `::style`.
- Calls out: `setTintColor:`, `setTextColor:`, `setBackgroundColor:`, `setAllowsGroupBlending:`, `setCompositingFilter:` (kCAFilterPlusL in the trait-true path, nil in the trait-false path), `tintColor`, `labelColor`, `whiteColor`, `traitCollection`, `setNeedsUpdateConfiguration`, `ReactionsStackView.model` setter (vtable +0x150, takes the trait bool; inferred), FUN_1001ab39c, FUN_1001af068, FUN_1001af864, FUN_1001cc608, FUN_100309c1c, FUN_100307f9c, FUN_1008e5108, FUN_10003a02c, FUN_10003a3b8, FUN_10048ce80 / FUN_10048cf0c (route colors), FUN_1005c4504 / FUN_1005c45b8 / FUN_1005c444c / FUN_1005c4614 / FUN_1005c4670 (lazy static colors).
- Values:
  - Route/SharePlay text and tint: style == 1 uses static color DAT_1014d2bb0, else DAT_1014d2ba8.
  - Trait-false path: volume slider and time control tint = clear/tint values from FUN_10102e700/660; queue badge background = static color DAT_1014d2dc8; shuffle and repeat `selectedColor` = view tintColor; `defaultColor` = 0.
  - Trait-true path: time control tracking tint = whiteColor, live label text color = static DAT_1014d2da0, time label = DAT_1014d2dd8; volume slider tracking = whiteColor; shuffle/repeat `selectedColor` = whiteColor; `defaultColor` = DAT_1014d2da8; background DAT_1014d2dd0.
  - No layout numbers here.
- Unsure: the exact role of each static color (lazy globals not in this file), and what the ReactionsStackView model setter flag does.

## 0x100198294 MusicNowPlayingControlsViewController allowsMotion setter (FUN_100198294)
- Does: Stores the `allowsMotion` flag. When it changes, it updates the artwork view's state (`NowPlayingArtworkView::state`, bytes [2], [1], [0] packed into one value sent to FUN_1006f4304), then notifies the delegate through FUN_1006c47fc with the new flag.
- Fields: r/w `MusicNowPlayingControlsViewController::allowsMotion`; r `MusicNowPlayingControlsViewController::splaweArtworkView` (the decompile's name for the artwork view field; spelling as produced by Ghidra); r weak `MusicNowPlayingControlsViewController::delegate`; w `NowPlayingArtworkView::state`.
- Calls out: FUN_1006f4304, FUN_1006c47fc, `_swift_unknownObjectWeakLoadStrong`, `_swift_unknownObjectRelease`.
- Values: none numeric.

## 0x10000aa64 MusicSwiftCollections._HashTable.Storage init (`_$s21MusicSwiftCollections10_HashTableVyA2C7StorageCcfC`)
- Does: Empty function (returns immediately). No-op.

## 0x100cde080 UIViewController.MusicCore observeForPresentedViewControllers (`_$sSo16UIViewControllerC9MusicCoreE34observeForPresentedViewControllers...`)
- Does: Allocates a presentation-observer closure object that captures three values and passes it to FUN_100cdf100 (subscription). It returns the subscription. Generic observation helper.
- Values: none.

## 0x100008098 MusicUtilities.Whitetail.Binding init(needsInitialConfiguration:configurationBlock:) (`_$s14MusicUtilities9WhitetailO7BindingC_25needsInitialConfiguration18configurationBlock...`)
- Does: Generic binding helper. It stores two values at self+0x10 and +0x18, sets a uint at +0x20 and a bool at +0x24, and builds an array at +0x28 of trigger objects, each wired to a closure (thunk_FUN_100dfa8cc) with weak self. If `needsInitialConfiguration` is true it runs the configuration block now on the main thread, or dispatches it async to main if not already on main. Otherwise it releases the block.
- Values: none numeric.
- Unsure: the trigger protocol (not in this file). Not UI-specific.

## 0x1001ca320 (FUN_1001ca320)
- Does: Returns a constant class/metadata pointer (0x1013f4c90). Trivial accessor.

## 0x1001ca5cc (FUN_1001ca5cc)
- Does: Lazy witness-table getter (`_swift_getWitnessTable`) stored once. Generic helper.

## 0x1001b37b4 MusicNowPlayingControlsViewController bottomButtonsConfiguration lazy getter (FUN_1001b37b4)
- Does: Lazily creates and caches the `UIImageSymbolConfiguration` used by the bottom buttons (`bottomButtonsConfiguration`).
- Fields: r/w `MusicNowPlayingControlsViewController::___lazy_storage___bottomButtonsConfiguration`.
- Calls out: `UIImageSymbolConfiguration` via FUN_101019300.
- Values: point size = 0x4034000000000000 = 20.0. Symbol weight = 6 (inferred: UIImage.SymbolWeight ordering puts 6 at semibold).
- Unsure: the weight name is inferred from the enum raw value only.

## 0x100237840 (FUN_100237840)
- Does: Thunk to FUN_1000057d4 (class-descriptor helper). One line.

## 0x100198184 MusicNowPlayingControlsViewController presented-controller handling (FUN_100198184)
- Does: If a view controller is presented, it traverses the presented controller's view hierarchy (FUN_1001d1320 closure through `traverseViewHierarchy`). If it finds a target, it calls FUN_1001cac1c. Otherwise it calls FUN_100776d20. Both paths run after a one-time `_swift_once` (DAT_101424a60).
- Calls out: `presentedViewController`, `traverseViewHierarchy`, FUN_1001cac1c, FUN_100776d20.
- Values: none.
- Unsure: what the traversed-for target is. Not visible here.

## 0x100b4fa8c MPModelPlaylist.MusicCore.hasJoinedCollaboration (`_$sSo15MPModelPlaylistC9MusicCoreE22hasJoinedCollaborationSbvg`)
- Does: Returns true when the playlist collaboration status (FUN_101018e60) is 3 or 4. (`status - 3 < 2`.)
- Values: status cases 3 and 4 count as joined (inferred from the arithmetic).

## 0x1001bc234 current-playlist lookup with observer (FUN_1001bc234)
- Does: Gets the current item (FUN_1001bc048). If it is an `MPModelPlaylist`, it registers a block through `objc_stub::FUN_101022cc0` that writes back into a local. It returns that value (or 0).
- Calls out: `_swift_dynamicCastObjCClass(MPModelPlaylist)`, FUN_101022cc0, `__Block_copy`, closure FUN_1001cec70.
- Values: none.

## 0x1001bc048 current section model-object lookup (FUN_1001bc048)
- Does: Builds an IndexPath from the collection view (`FUN_101023240`), reads its section (`section`), finds the section (`sectionAtIndex:`), then `metadataObject`, then FUN_10101c540 and FUN_101017700 to get the model object (returned if found).
- Fields: none directly.
- Calls out: `IndexPath._unconditionallyBridgeFromObjectiveC`, `IndexPath.section`, `sectionAtIndex:`, `metadataObject`.
- Values: none numeric.

## 0x1001bb318 playingItemNavigationStyle go-to-menu action (FUN_1001bb318)
- Does: Builds the "go to" menu action for the title stack. It switches on `playingItemNavigationStyle` (cases 0, 1, 2, and default). Case 0 and case 2 create a `UIAction` (title "", icon nil) whose handler is a closure; case 1 stores the raw value. It stores a menu into `goToMenu`, then writes the Action (primary, menu, disabledColor) into the title stack's Label attributes at +0x48, +0x50, +0x58 via the title stack's vtable setter.
- Fields: r `MusicNowPlayingControlsViewController::playingItemNavigationStyle` (accessed with `swift_beginAccess`), w `::goToMenu`. r `::___lazy_storage___titlesStackView` through FUN_1001b33e8.
- Calls out: `Label.Attributes.Action(primary:menu:disabledColor:)` (`...Action...primary4menu13disabledColor`), `UIAction(title:subtitle:image:...handler:)`, `UIMenu`, FUN_100068894 / FUN_100068cb4 / FUN_10000803c / FUN_100008748 (menu helpers), `swift_once` (DAT_10142f748).
- Values: none numeric.
- Unsure: which navigation style is which (only the case numbers 0, 1, 2 are visible), and the action titles (empty strings here).

## 0x1001d101c (FUN_1001d101c)
- Does: Value-witness copy/assign thunk through FUN_100005760. Generic helper.

## 0x1003d5784 now-playing context resolver (FUN_1003d5784)
- Does: Resolves the playing context for a section. If no section index is passed, it zeroes the output struct and sets byte [5] to 0xff. Otherwise it finds the section's innermost model object; if it is an `MPModelRadioStation` with type 4 and subtype 2, it calls FUN_1003d65d0 and returns 0. Otherwise it calls FUN_1003d5920 and FUN_10030463c, then FUN_1003d7bdc.
- Calls out: `sectionAtIndex:`, `metadataObject`, `innermostModelObject`, `MPModelRadioStation`, `type`, `subtype`, FUN_1010208e0.
- Values: radio-station type 4, subtype 2 (these are MediaPlayer model codes, read as they appear).
- Unsure: what FUN_1003d65d0 / FUN_1003d7bdc do (not in this file).

## 0x10077736c Resign-active container removal (FUN_10077736c)
- Does: Logs "Resign active container=%{public}s" (default log level) and removes the matching container from an array held by param_2 (`+0x20`), then releases it. It is a lifecycle helper with no layout values.
- Calls out: os_log, `describing:` (String), FUN_100855040, FUN_10007dc7c, FUN_100008748.

## 0x10041f850 (FUN_10041f850)
- Does: Thin wrapper that calls FUN_1004204f0 with the UIView class metadata (`UIView`). Generic helper.

## 0x1001a27a8 MusicNowPlayingControlsViewController layoutControls (FUN_1001a27a8)
- Does: The main layout pass for the Now Playing controls. It computes frames for the time control, volume slider, shuffle/repeat/reaction buttons, title stack, route label, SharePlay control, artwork and the transport row. It branches on `currentLayoutType` (0, 1, 2, and 3+ are separate paths) and on `mode` (cases 1, 2, 3, 4 are tested). It reads the view's bounds, `safeAreaBarRegions` (left/top/bottom), the effective layout direction (`effectiveUserInterfaceLayoutDirection`, a 1 value flips the horizontal order) and the display scale. Results go into a 0x3a8-byte output frame struct (about 116 doubles, `param_1`), not into `specs`. It then applies frames to views (`setFrame:`) and to the artwork (`bounds`).
- Fields: r `MusicNowPlayingControlsViewController::currentLayoutType` (byte), `::mode` (byte), `::shouldUseCollapsedModeInCompactExtended` (bool), `::areControlsHidden` (bool), `::singIndicatorView`, `::smartTransitionIndicatorView`, `::attributionView`, `::artworkView`, `::deferArtworkModeUpdates`, `::nowPlayingShouldShowMotionBackground`, `::timeControl`, `::volumeSlider`, `::reactionButton`, `::routeLabel`, `::routeSharePlayTogetherControl`, `::playingItemAudioTraitButton`, `::splaweArtworkView` (Ghidra spelling), `::___lazy_storage___titlesStackView`, `::___lazy_storage___favoriteSystemButton`, `::___lazy_storage___contextSystemButton`. r `NowPlayingContentView::isBeingDonated`, `::pauseArtworkUpdates`. r `PlayerTimeControl::slider`, `::elapsedTimeLabel`, `::liveLabel`. Writes frames to the output struct only.
- Calls out: `effectiveUserInterfaceLayoutDirection`, `traitCollection`, `displayScale`, `bounds`, `frame`, `sizeThatFits:`, `setFrame:`, `convertRect:toCoordinateSpace:`, `isHidden`, `ascender`, `MediaCoreUI.CGRect` helpers (`centering(alongAxes:in:)`, `centering(alongAxes:bounds:scale:)`, `applyingLayoutDirection(in:bounds:)`), `MediaCoreUI.UIEdgeInsets.edges(_:inset:)`, `MusicUtilities.CGSize.uniform(_:)`, `MusicUtilities.UIView.untransformedFrame`, `MusicUtilities.UIView.untransformedConvert(_:from:)`, `SliderView.Specs.barHeight`, `FeatureFlags.isEnabled` (MusicUtilities.Feature key, read twice), `UIFont` with `UIFontWeightSemibold` / `UIFontWeightRegular` (FUN_10102e6a0), FUN_1001b33e8 (titles stack), FUN_1001af068 / FUN_1001af864 (transport buttons), FUN_10102e7a0 (time/volume sizing), FUN_1009a25ec (array access), FUN_10030893c, FUN_10030514c, FUN_1000288a0, FUN_100046b80, FUN_1001a26c8, FUN_10003eb48, FUN_101014f40, FUN_101020dc0, FUN_101025340, FUN_10101a160.
- Values:
  - Height threshold 600.0 (`600 < height`, used as a "large" flag, bVar1). Aspect threshold 2.0 (`width / height < 2.0`, bVar13). Later threshold 800.0 (`height <= 800.0`).
  - Fallback 34.0 (0x4041000000000000) used as a size when the spacing sum exceeds the bound (`x*3 + 2*y > bound`).
  - Vertical divisor 4.75 in the layout-type-1 path: `top + (available - (...)) / 4.75`.
  - Centering uses 0.5 multipliers (`(size - a) * 0.5`).
  - Literal offsets: 30.0, 40.0 (in a vertical sum), 52.0 (in the type 3+ path: `x - y + -52.0`), and 8.0 as a minimum gap in the safe-area calculation (`max(8, ...)` in the metrics function is the same idea).
  - The layout-type-3 path uses `specs` [0x1a] and [0x1b] as max/min heights for a slider.
  - Mode checks: `uVar23 < 5`, `(1 << mode) & 0x19`; mode 3 with `shouldUseCollapsedModeInCompactExtended` true takes the collapsed path.
- Unsure: which `specs` offset maps to which control (the decompile has no names for them, only indexes [0x0]..[0x2e]). The output struct field meanings. The meaning of the 4.75 divisor. The exact mode enum case names.

## 0x1001a84ec MusicNowPlayingControlsViewController motion-background update (FUN_1001a84ec)
- Does: Computes whether the artwork should show the motion background from `mode` and `shouldUseCollapsedModeInCompactExtended`, then calls FUN_100198294 (allowsMotion setter) with that flag. If an artwork view exists it first calls FUN_1001b3a10 and FUN_1001bdf30.
- Fields: r `MusicNowPlayingControlsViewController::artworkView`, `::mode`, `::shouldUseCollapsedModeInCompactExtended`.
- Values: mode 3 → allows motion unless `shouldUseCollapsedModeInCompactExtended` is set. Modes where `(mode & 0xfb) == 0` (0 and 4) → allows motion. Other modes → no motion.
- Unsure: the mode case names.

## 0x1001b4204 MusicNowPlayingControlsViewController deferred top-views update (FUN_1001b4204)
- Does: If the content view is loaded and mode is 2 or the layout type is not 1, it either runs FUN_1001cacb8 (top-views update) with a static array (`__ss20__StaticArrayStorage`), or, if an animation is running (`animationData` non-nil), logs "Currently animating, defering top views move" and sets `needsTopViewsUpdate` = 1. In the mode 3 case it also calls FUN_1001722c0(1).
- Fields: r weak `MusicNowPlayingControlsViewController::contentView`, `::mode`, `::currentLayoutType`, `::shouldUseCollapsedModeInCompactExtended`, `::animationData`; w `::needsTopViewsUpdate` (= 1).
- Calls out: os_log ("Currently animating, defering top views move"), FUN_1001cacb8, FUN_1001722c0, FUN_1000f2288.
- Values: none numeric.

## 0x1006bdd14 NowPlayingViewController artwork-frame sync (FUN_1006bdd14)
- Does: Syncs the artwork frame into the lyrics view controller. It converts the artwork view's frame to the controller's coordinate space, stores it in `artworkFrame` (4 doubles), and calls FUN_100289448 if the frame changed and the view is loaded. For mode 1 it also adjusts the synced-lyrics scroll offset by `height - (bottom)`, using `NowPlayingViewController::mode` (the struct at offset 0 of self).
- Fields: r `NowPlayingViewController::mode` (struct), `MusicNowPlayingLyricsViewController::syncedLyricsViewController`, `::artworkFrame` (w), `MusicNowPlayingControlsViewController::artworkView` (r).
- Calls out: `frame`, `convertRect:toCoordinateSpace:`, `isViewLoaded`, `CGRectEqualToRect`, `CGRectGetHeight`, FUN_1001cf898 / FUN_1001cf940 / FUN_1006b19a8 (state helpers), FUN_100289448.
- Values: none numeric.

## 0x1001d12e8 (FUN_1001d12e8)
- Does: Returns `mode - 1` if `mode > 1` (mode is a byte at +0x20), else 0. Small enum-to-index helper.

## 0x1001be738 MusicNowPlayingControlsViewController queue-mode badge update (FUN_1001be738)
- Does: Updates the queue mode badge (`queueModeBadgeView`) and its mask layer based on the playing item and tracklist. The image is chosen as: `repeatType == 1` → "repeat.1"; otherwise `shuffleType == 0` with `repeatType == 2` → "repeat"; `shuffleType != 0` → "shuffle"; otherwise no image (badge hidden, content mode 1). When the trait flag is set it uses "infinity" with a symbol configuration (weight 3) instead. A symbol configuration with point size 10.0 (0x4024000000000000) and weight 7 is built first. The badge is shown when the queue button is not selected (or always when the trait flag is set). The mask layer is set on the queue button's layer only while the badge is visible.
- Fields: r `MusicNowPlayingControlsViewController::nowPlaying`, `::currentLayoutType`, `::queueModeBadgeView`, `::queueButton`, `::queueModeBadgeMaskLayer`. Read through `objc_stub::tracklist`, `playingItem`, `repeatType`, `shuffleType`, `isSelected`, `isHidden`.
- Calls out: `UIImage.systemImageNamed:` and `systemImageNamed:withConfiguration:`, `setImage:`, `setContentMode:`, `setHidden:`, `layer`, FUN_101029220 (mask set), FUN_10069c590, FUN_10101f8e0, FUN_101016780, FUN_101020580, FUN_10101d580, FUN_101019300 (symbol configuration).
- Values: symbol configuration point size 10.0 (0x4024000000000000) with weight 7. Symbol names decoded from the constants: "repeat.1", "repeat", "shuffle", and "infinity" (with weight 3). `setContentMode:` raw values 1 and 4 (enum case names not shown).
- Unsure: the meaning of the raw content-mode values and the exact weight enum names.

## 0x1001aec18 accessibility image for audio badge (FUN_1001aec18)
- Does: Returns a UIImage for the audio badge by switching on a byte. Case 0 → image named "apple.haptics.and.music.note" (shown as a C literal in the decompile). Case 1 → image name "music.note.slash" (pointer string "d.music.note.slash" as shown; the leading "d." is a decompile artifact of the length-prefixed constant, inferred). Case 2 → image from the C string `s_Hi_Res_Lossless` (name not decoded further). Cases 3 and 4 → localized images through `DAT_10143bd90` and the strings "detail.label.dolby.atmos" / "detail.label.dolby.audio" (inferred from the pointer labels). Cases 5 and 6 → image built with `FUN_10101d460` and a localized prefix. Case 7 → nil. Default → "d.exclamationmark.triangle" (inferred name with the same artifact).
- Calls out: `UIImage.systemImageNamed:` (`_systemImageNamed:`), `FUN_10101d460`, `swift_once` (DAT_10143bd90).
- Values: none numeric.
- Unsure: the exact strings for the cases marked inferred, and the leading "d." artifacts.

## 0x1001ad730 audio trait state (FUN_1001ad730)
- Does: Returns the current audio-trait byte for the badge. It checks the trait collection's user-interface idiom, the tracklist's playing item and duration, and the haptics state (`hapticsState`, a value other than 3), and returns `hapticsState` or the stored `_playingItemAudioTrait`.
- Fields: r `MusicNowPlayingControlsViewController::nowPlaying`, `::musicHapticsManager`, `::hapticsState`, `::_playingItemAudioTrait`.
- Calls out: `currentTraitCollection`, `userInterfaceIdiom`, `tracklist`, `playingItem`, `duration`, FUN_101030220, FUN_10101f7c0, FUN_101021bc0.
- Values: haptics state 3 is excluded.

## 0x1001d1240 / 0x1001d1294 (FUN_1001d1240, FUN_1001d1294)
- Does: Lazy witness-table getters for the `AttributeScopes.UIKitAttributes` FontAttribute and ForegroundColorAttribute attributed-string keys. Generic helpers.

## 0x100cbcde8 / 0x100cbcc3c / 0x100cbcf94 AccessibilityIdentifier accessors (`nowPlayingAudioBadgeDolbyButton`, `nowPlayingAudioBadgeLosslessButton`, `nowPlayingAudioBadgeSpatialButton`)
- Does: Lazy `swift_once` accessors that return the static accessibility identifier strings for the audio-badge buttons. The identifier text is not in this file.

## 0x1001aedec audio badge accessibility label (FUN_1001aedec)
- Does: Returns a localized accessibility label by switching on a byte. Case 0 is a 19-byte string literal (0xd000000000000013 with 0x800000010107dc00, not decoded). Case 1 is "Music Haptics" (0x614820636973754d / 0xed00007363697470). Case 2 is "Haptics Paused" (0x2073636974706148 / 0xee00646573756150). Case 5 is a 18-byte literal (0x1000000000000012 with 0x800000010107dc20, not decoded). Case 6 is "Lossless" (0x7373656c73736f4c). Case 7 returns without a value. Case 8 and above is "Spatial Audio" (0x206c616974617053 / 0xed00006f69647541). Cases 3 and 4 return without a value. The result is passed to `LocalizationValue` and `localized(table:bundle:locale:comment:)`.
- Calls out: `Locale.current`, `LocalizationValue(stringLiteral:)`, `String.localized(table:bundle:locale:comment:)`.
- Unsure: the decoded strings are partial. Only the case split is confident.

## Summary
(To be completed after reading the remaining chunks.)
