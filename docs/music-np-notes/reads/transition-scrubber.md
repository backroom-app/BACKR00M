# transition-scrubber

Source: /home/user/ghidra-out/batches/transition-scrubber.c (3902 lines, read in full). Functions: 88.
Notation: r = read, w = written. Values are decoded from hex bit patterns where they appear. "inferred" marks guesses.

## 0x10014c114 Renderer::mtkView:drawableSizeWillChange:
- Does: Debug-logs "mtkView(_:drawableSizeWillChange:)" through the os.Logger and does nothing else.
- Fields: none.
- Calls out: os_log_impl, os_log_type_enabled, Logger accessors.
- Values: none.
- Unsure: none.

## 0x10014c968 Renderer::drawInMTKView:
- Does: Forwards the draw callback to FUN_10014c118, which is the per-frame wrapper.
- Fields: none.
- Calls out: FUN_10014c118.
- Values: none.
- Unsure: none.

## 0x10014c9d0 Renderer::init
- Does: Unimplemented initializer; reports the error and traps.
- Values: none.

## 0x10014ca00 Renderer::.cxx_destruct
- Does: Releases the completionHandler closure, commandQueue and pipelineState.
- Fields: r completionHandler, commandQueue, pipelineState.

## 0x1003072e0 PlayerTimeControl::init
- Does: Calls FUN_100305170, the full subview and constraint builder.
- Calls out: FUN_100305170.

## 0x100307304 PlayerTimeControl::initWithCoder:
- Does: Calls FUN_100309cf8, the coder-path setup, which does not build the subviews.
- Calls out: FUN_100309cf8.

## 0x1003073a8 PlayerTimeControl::dealloc
- Does: Cancels scrubAnnouncementTask if one exists, then calls super dealloc.
- Fields: r scrubAnnouncementTask.
- Calls out: Swift Task.cancel, objc_msgSendSuper2("dealloc").

## 0x100307434 PlayerTimeControl::.cxx_destruct
- Does: Releases scrubbingDidChangeHandler, timeDidChangeHandler, backgroundObserver, foregroundObserver, scrubAnnouncementContinuation, scrubAnnouncementTask and the lazy timeObserver.
- Fields: r scrubbingDidChangeHandler, timeDidChangeHandler, backgroundObserver, foregroundObserver, scrubAnnouncementContinuation, scrubAnnouncementTask, ___lazy_storage___timeObserver.

## 0x1003077f8 PlayerTimeControl::liveLabel (getter)
- Does: Returns the liveLabel field.
- Fields: r liveLabel.

## 0x1003078b4 PlayerTimeControl::isHidden
- Does: Calls super's isHidden through FUN_100307e60.
- Calls out: FUN_100307e60.

## 0x1003078c0 PlayerTimeControl::setHidden:
- Does: Calls super setHidden, then FUN_100307914 to update the time observer's automaticallyUpdates.
- Calls out: FUN_100307914.

## 0x1003079f8 PlayerTimeControl::alpha
- Does: Returns super alpha.

## 0x100307a3c PlayerTimeControl::setAlpha:
- Does: Calls super setAlpha, then FUN_100307a94.
- Calls out: FUN_100307a94.

## 0x100307c4c PlayerTimeControl::layoutSubviews
- Does: Calls FUN_100307b78 (pill and erase layout).
- Calls out: FUN_100307b78.

## 0x100307c94 PlayerTimeControl::traitCollectionDidChange:
- Does: Calls super, then FUN_1003087cc (re-applies fonts and the intrinsic size).
- Calls out: FUN_1003087cc.

## 0x100307db0 PlayerTimeControl::didMoveToSuperview
- Does: Calls FUN_100307d08, which updates the time observer's automaticallyUpdates.
- Calls out: FUN_100307d08.

## 0x100307df8 PlayerTimeControl::tintColorDidChange
- Does: Calls super, then FUN_100307f9c (label colors).
- Calls out: FUN_100307f9c.

## 0x100307e54 PlayerTimeControl::isEnabled
- Does: Returns super isEnabled through FUN_100307e60.
- Calls out: FUN_100307e60.

## 0x100307ea4 PlayerTimeControl::setEnabled:
- Does: Calls super setEnabled. If the enabled state changed, it calls the slider's vtable slot 0x600 (meaning unknown).
- Fields: r slider.
- Unsure: slot 0x600 is unidentified.

## 0x100308df8 PlayerTimeControl::accessibilityTotalDuration
- Does: Returns the observer's duration (+0x50) unless the observer snapshot state (+0x68) is 2 (null), in which case it returns 0.
- Calls out: FUN_10030893c, _swift_beginAccess.
- Values: snapshot state 2 = null (inferred from the log text "Null Snapshot" in FUN_100c2b378).

## 0x100308e68 PlayerTimeControl::accessibilityElapsedDuration
- Does: Forwards to FUN_100308ea4.
- Calls out: FUN_100308ea4.

## 0x100308fe4 PlayerTimeControl::accessibilityUpdateWithElapsedDuration:
- Does: If timeDidChangeHandler is set, calls it with (elapsed, _tracking).
- Fields: r timeDidChangeHandler, _tracking.

## 0x10030908c PlayerTimeControl::accessibilityIsLiveContent
- Does: Returns bit 0 of the observer snapshot flags (+0x68).
- Calls out: FUN_10030893c.

## 0x1003090e4 PlayerTimeControl.LiveTrack::layerClass
- Does: Returns CAGradientLayer as the layer class.

## 0x100309120 PlayerTimeControl.LiveTrack::initWithFrame:
- Does: Sets erasedPercentage to 0.25, sets the backgroundColor field, calls super, then configures the gradient layer's start and end points and calls FUN_1003094b0 to set colors and locations.
- Fields: w erasedPercentage, _backgroundColor.
- Calls out: UIColor, CAGradientLayer.layer, setStartPoint:, setEndPoint:, FUN_1003094b0.
- Values: erasedPercentage = 0.25 (0x3fd0...). startPoint = (0.0, 0.5). endPoint = (1.0, 0.5).

## 0x100309234 PlayerTimeControl.LiveTrack::initWithCoder:
- Does: Sets erasedPercentage to 0.25 and backgroundColor to a UIColor, then hits assertionFailure "Fatal error" at PlayerTimeControl.swift line 29. Coder init is unsupported.
- Values: erasedPercentage = 0.25.

## 0x1003092e0 PlayerTimeControl.LiveTrack::backgroundColor (getter)
- Does: Returns _backgroundColor.

## 0x1003092f0 PlayerTimeControl.LiveTrack::setBackgroundColor:
- Does: Calls FUN_10030934c, which stores the color (nil becomes a UIColor from FUN_10102e660) and rebuilds the gradient if the color changed.
- Calls out: FUN_10030934c.

## 0x10030972c PlayerTimeControl.LiveTrack::.cxx_destruct
- Does: Empty.

## 0x10030973c PlayerTimeControl::initWithFrame:
- Does: Traps "init(frame:)" as an unimplemented initializer.

## 0x1003098e0 PlayerTimeControl.TimeLabel::textColor (getter)
- Does: Returns multipliedTextColor.

## 0x1003098f0 PlayerTimeControl.TimeLabel::setTextColor:
- Does: Stores the color, then calls FUN_10030a00c, which re-resolves it against the trait collection and sets the layer color.
- Calls out: FUN_10030a00c.

## 0x100309a2c PlayerTimeControl.TimeLabel::traitCollectionDidChange:
- Does: Calls FUN_10030994c, which re-resolves the color and calls super.
- Calls out: FUN_10030994c.

## 0x100309a98 PlayerTimeControl.TimeLabel::initWithFrame:
- Does: Clears multipliedTextColor, then calls super with FUN_100309bf8's class.
- Calls out: FUN_100309bf8.

## 0x100309b14 PlayerTimeControl.TimeLabel::initWithCoder:
- Does: Clears multipliedTextColor, then calls super initWithCoder.

## 0x100309be8 PlayerTimeControl.TimeLabel::.cxx_destruct
- Does: Empty.

## 0x1006c2fe4 MorphingMotionArtworkContainer::layoutSubviews
- Does: Calls FUN_1006c2c20, which holds the morph layout logic.
- Calls out: FUN_1006c2c20.

## 0x1006c302c MorphingMotionArtworkContainer::initWithFrame:
- Does: Sets state to nil and calls super initWithFrame.
- Fields: w state.

## 0x1006c30a8 MorphingMotionArtworkContainer::initWithCoder:
- Does: Sets state to nil and calls super initWithCoder.
- Fields: w state.

## 0x1006c312c MorphingMotionArtworkContainer::.cxx_destruct
- Does: Releases state.
- Fields: r state.

## 0x100927160 NowPlayingBottomScrubber::init
- Does: Calls FUN_100926f6c, the real builder.
- Calls out: FUN_100926f6c.

## 0x100927184 NowPlayingBottomScrubber::initWithCoder:
- Does: Creates a plain UIView into trackingView, clears the timeObserver, then traps "Fatal error" at NowPlayingBottomScrubber.swift line 36. Coder init is unsupported.
- Fields: w trackingView, ___lazy_storage___timeObserver.

## 0x1009273cc NowPlayingBottomScrubber::layoutSubviews
- Does: Calls FUN_1009272c4, which sets the trackingView frame.
- Calls out: FUN_1009272c4.

## 0x100927414 NowPlayingBottomScrubber::isHidden
- Does: Returns super isHidden.

## 0x100927454 NowPlayingBottomScrubber::setHidden:
- Does: Calls super setHidden, then FUN_1009274d8 to update automaticallyUpdates.
- Calls out: FUN_1009274d8.

## 0x100927598 NowPlayingBottomScrubber::alpha
- Does: Returns super alpha.

## 0x1009275d8 NowPlayingBottomScrubber::setAlpha:
- Does: Calls super setAlpha, then FUN_100927668 to update automaticallyUpdates.
- Calls out: FUN_100927668.

## 0x100927730 NowPlayingBottomScrubber::didMoveToSuperview
- Does: Calls super, then FUN_100927224 to ensure the observer exists, then sets automaticallyUpdates = (superview != nil && alpha > 0 && !isHidden).
- Calls out: FUN_100927224, PlaybackTimeObserver.automaticallyUpdates setter, superview.

## 0x1009277f4 NowPlayingBottomScrubber::intrinsicContentSize
- Does: Returns the intrinsic size: width 1.0 and height depending on displayScale.
- Values: width = 1.0. height = 2.5 if displayScale > 1.0, else 3.0.
- Unsure: the 2.5 vs 3.0 split is read from the code, but the reason for it (hairline vs pixel) is inferred.

## 0x100927858 NowPlayingBottomScrubber::sizeThatFits:
- Does: Returns the input width and the same height rule as intrinsicContentSize (2.5 on scale > 1, else 3.0).
- Values: height 2.5 / 3.0 as above.

## 0x1009278c0 NowPlayingBottomScrubber::initWithFrame:
- Does: Traps "init(frame:)" as an unimplemented initializer.

## 0x1009278f0 NowPlayingBottomScrubber::.cxx_destruct
- Does: Releases the lazy timeObserver.
- Fields: r ___lazy_storage___timeObserver.

## 0x10014c118 FUN_10014c118 (renderer wrapper)
- Does: Calls FUN_10014c3c8 (the per-frame encode) and logs an error via os.Logger on failure.
- Calls out: FUN_10014c3c8, os_log (error), swift_errorRetain/Release.
- Unsure: the exact error handling is partly inferred from the symbols called.

## 0x100305170 FUN_100305170 (PlayerTimeControl init builder)
- Does: Builds the whole control. It sets up the colors, the slider, the time labels, the live label and live track, the formatters, the gesture recognizer, the observation tracking and an announcement task. It then adds five subviews and sets up the constraints.
- Fields: w elapsedTrackColor, remainingTrackColor, slider, elapsedTimeLabel, remainingTimeLabel, liveLabel, liveTrack, trackingTintColor, liveLabelTextColor, timeLabelTextColor, _tracking (=0), backgroundObserver (=nil), foregroundObserver (=nil), scrubAnnouncementContinuation (AsyncStream), scrubAnnouncementTask, lastScrubbedSecond (=0, flag 1), elapsedTimeFormatter, remainingTimeFormatter, timeLabelFont (=nil), ___lazy_storage___timeObserver (=nil), scrubbingDidChangeHandler (=nil), timeDidChangeHandler (=nil).
- r: slider, elapsedTimeLabel, remainingTimeLabel, liveLabel, liveTrack, trackingTintColor, scrubbingDidChangeHandler.
- Calls out: UIView/UIControl init, setMaximumContentSizeCategory:, setTintColor:, setSemanticContentAttribute:, addGestureRecognizer:, addSubview: (5 times), NSLayoutConstraint.activateConstraints:, constraintEqualToAnchor:, leadingAnchor, trailingAnchor, topAnchor, bottomAnchor, setTranslatesAutoresizingMaskIntoConstraints:, UIColor.whiteColor, colorWithAlphaComponent:, AVTimeFormatter init + FUN_10102bd60 (mode arg 1 for elapsed, 2 for remaining), Swift AsyncStream (unbounded buffering), Task creation, Observation.withObservationTracking, FUN_1003087cc, FUN_1003085c4, FUN_100309bf8, FUN_10030760c, FUN_100307808, FUN_1003094b0 (through FUN_100307808).
- Values:
  - elapsedTrackColor = white with alpha 0.45 (0x3fdccccccccccccd).
  - maximumContentSizeCategory = UIContentSizeCategoryAccessibilityLarge.
  - semanticContentAttribute = 1 (inferred: UISemanticContentAttributePlayback).
  - Constraints: 15 total, built into a single NSArray and activated together. The constant 22.0 (0x4036000000000000) is used on two bottom-to-anchor constraints (likely the time labels sit 22 pt above the bottom of the control; inferred).
  - AVTimeFormatter mode for elapsed = 1, for remaining = 2 (inferred to be elapsed vs remaining style).
- Subview order (inferred from the array): slider, elapsedTimeLabel, remainingTimeLabel, liveLabel, liveTrack.
- Unsure: which vtable slots (0x1c0, 0x1d8, 0x238, 0x2a0, 0x2b8, 0x2c8) are used for the gesture recognizer, anchors and the slider. The two closures FUN_10030a134 and FUN_10030a13c, registered at slider vtable 0x2a0 and 0x2b8 with a weak self, are not in this file. The exact constraint layout (which label to which edge) is not fully resolved.

## 0x100309cf8 FUN_100309cf8 (initWithCoder builder)
- Does: Same field setup as FUN_100305170 (colors, slider, labels, live label, live track, formatters, flags), then traps "Fatal error" at PlayerTimeControl.swift line 108. Coder init is unsupported.
- Fields: w elapsedTrackColor, remainingTrackColor, slider, elapsedTimeLabel, remainingTimeLabel, liveLabel, liveTrack, trackingTintColor, liveLabelTextColor, timeLabelTextColor, _tracking, scrubAnnouncementContinuation, scrubAnnouncementTask, lastScrubbedSecond, elapsedTimeFormatter, remainingTimeFormatter, timeLabelFont, ___lazy_storage___timeObserver.
- Values: 0.45 white alpha; formatter modes 1 and 2.

## 0x100307e60 FUN_100307e60 (super getter helper)
- Does: Calls objc_msgSendSuper2 with the SEL passed in (isHidden or isEnabled).

## 0x100307914 FUN_100307914 (setHidden helper)
- Does: Reads isHidden before and after calling super setHidden. If it changed, it sets the observer's automaticallyUpdates to superview != nil && alpha > 0 && !isHidden && !_tracking. Otherwise it leaves it alone.
- Fields: r _tracking.
- Calls out: PlaybackTimeObserver.automaticallyUpdates setter.

## 0x100307a94 FUN_100307a94 (setAlpha helper)
- Does: If alpha changed, it sets the observer's automaticallyUpdates = superview != nil && alpha > 0 && !isHidden && !_tracking.
- Fields: r _tracking.

## 0x100307b78 FUN_100307b78 (PlayerTimeControl layoutSubviews body)
- Does: Calls super layoutSubviews. Sets liveTrack.layer.cornerRadius to half its height, then computes the erase percentage as (liveLabel.width + 8) / max(1, liveTrack.width) and passes it to FUN_100309420.
- Fields: r liveTrack, liveLabel.
- Calls out: CALayer.cornerRadius, CGRectGetHeight, CGRectGetWidth, FUN_100309420.
- Values: padding 8.0 added to the label width; denominator minimum 1.0; cornerRadius = height * 0.5 (pill).

## 0x1003087cc FUN_1003087cc (fonts and layout refresh)
- Does: Builds the time label font from a UIFontMetrics scaled value of 12.0 with weight semibold, and applies it to elapsedTimeLabel and remainingTimeLabel. Sets the liveLabel font to MediaCoreUI preferredFont(forTextStyle: footnote, weight: bold). Then invalidates the intrinsic content size and calls setNeedsLayout.
- Fields: w timeLabelFont. r elapsedTimeLabel, remainingTimeLabel, liveLabel.
- Calls out: UIFontMetrics, UIFont.systemFont(ofSize:weight:), MediaCoreUI UIFont.preferredFont(forTextStyle:weight:), setFont:, invalidateIntrinsicContentSize, setNeedsLayout, traitCollection.
- Values: base size 12.0 scaled by UIFontMetrics (traitCollection); time font weight = semibold; liveLabel = footnote, bold.

## 0x100307d08 FUN_100307d08 (didMoveToSuperview body)
- Does: Calls super didMoveToSuperview. Sets the observer's automaticallyUpdates = superview != nil && alpha > 0 && !isHidden && !_tracking.
- Fields: r _tracking.

## 0x100307f9c FUN_100307f9c (label color refresh)
- Does: Sets elapsedTimeLabel's color to labelColor if _tracking, else to tintColor when timeLabelTextColor is nil. Sets remainingTimeLabel's color the same way. If neither applies, remaining gets nil.
- Fields: r _tracking, timeLabelTextColor.
- Calls out: UIColor.labelColor, tintColor, setTextColor:.

## 0x10030893c FUN_10030893c (lazy observer getter)
- Does: Lazily creates a MusicCore PlaybackTimeObserver (name string length 20, view arg) into ___lazy_storage___timeObserver, and returns it.
- Fields: r/w ___lazy_storage___timeObserver.

## 0x100308ea4 FUN_100308ea4 (elapsed accessor)
- Does: If _tracking, returns the slider's value (vtable 0x238). Otherwise returns the observer's effective elapsed value, or Date.timeIntervalSinceReferenceDate if the snapshot is null.
- Fields: r _tracking, slider, observer snapshot.
- Unsure: the Date fallback looks odd and is quoted as read.

## 0x1003098bc FUN_1003098bc (LiveTrack class getter)
- Does: Returns the class object for the LiveTrack view.

## 0x1003094b0 FUN_1003094b0 (gradient rebuild)
- Does: Rebuilds the gradient layer for liveTrack. p = erasedPercentage * 0.5. Colors are [bg, clear, clear, bg]. Locations are [0.0, 0.5 - p, 0.5 + p, 1.0].
- Fields: r erasedPercentage, _backgroundColor.
- Calls out: CGColor, UIColor.clearColor, setColors:, setLocations:, NSNumber bridging.
- Values: color stops are background, clear, clear, background. Location stops are 0.0, 0.5 - p, 0.5 + p, 1.0. Initial p = 0.25 * 0.5 = 0.125, so the stops are 0, 0.375, 0.625, 1.0 (inferred from erasedPercentage).

## 0x10030934c FUN_10030934c (LiveTrack background setter)
- Does: Stores the new background color (nil becomes FUN_10102e660's color). If it differs from the old value (ObjC ==), it calls FUN_1003094b0.
- Fields: w _backgroundColor.
- Calls out: FUN_1003094b0.

## 0x10030a00c FUN_10030a00c (TimeLabel color apply)
- Does: Stores multipliedTextColor. If non-nil, it resolves the color against the trait collection and sets its CGColor on the layer through FUN_1010274c0. If nil, it sets nil.
- Fields: w/r multipliedTextColor.
- Calls out: layer, resolvedColorWithTraitCollection:, CGColor, FUN_1010274c0.

## 0x10030994c FUN_10030994c (TimeLabel trait change body)
- Does: Calls super traitCollectionDidChange, then re-resolves multipliedTextColor against the trait collection and sets it on the layer.
- Fields: r multipliedTextColor.

## 0x100309bf8 FUN_100309bf8 (TimeLabel class getter)
- Does: Returns the TimeLabel class object.

## 0x1006c2c20 FUN_1006c2c20 (MorphingMotionArtworkContainer layout)
- Does: Calls super layoutSubviews. Reads the container's frame, then compares it with state's stored values (x at +0x30, y at +0x38, and a flag at +0x40). If state is unchanged, it returns early. Otherwise, it either updates the stored values directly (when not in an animation and the flag is not 1), or updates state through the Observation registrar. If in a UIKit animation context, it calls FUN_10101d8c0 then runs withAnimation(.easeInOut(duration:)) around FUN_1006c7c74.
- Fields: r/w MorphingMotionArtworkState (x +0x30, y +0x38, flag +0x40), state.
- Calls out: super layoutSubviews, frame, SwiftUI withAnimation, Animation.easeInOut(duration:), Observation registrar withMutation, FUN_1010155c0, FUN_10101d8c0, FUN_1006c55bc, FUN_1006c7c5c, FUN_1006c7c74.
- Values: easeInOut duration is passed as a Double that is not visible in this file.
- Unsure: the state field names other than the offsets are not given. The two sub-branches are inferred to be "animated" and "non-animated" from the calls. The easeInOut duration value is unknown.

## 0x100926f6c FUN_100926f6c (NowPlayingBottomScrubber builder)
- Does: Creates the trackingView (a UIView), sets it non-interactive and clear, creates a dynamic-provider UIColor and applies it as the trackingView's background, then adds the trackingView as a subview.
- Fields: w trackingView, ___lazy_storage___timeObserver (=nil).
- Calls out: UIView init, setUserInteractionEnabled:(NO), UIColor.clearColor, UIColor.initWithDynamicProvider: (block FUN_100927100), setBackgroundColor:, addSubview:, __Block_copy.
- Unsure: the dynamic color's light and dark values are inside FUN_100927100, which is not in this file.

## 0x1009272c4 FUN_1009272c4 (scrubber trackingView frame)
- Does: Calls super layoutSubviews, makes sure the observer exists, reads effectiveElapsed, and sets the trackingView frame. If there is no elapsed value, the fraction is 1.0. Otherwise the fraction is 1 - elapsed. The new frame's width is bounds.width * fraction, and it is applied with applyingLayoutDirection.
- Fields: r trackingView.
- Calls out: super layoutSubviews, FUN_100927224, PlaybackTimeObserver.effectiveElapsed getter, CGRect helper FUN_100046b80, CGRectGetWidth, applyingLayoutDirection, setFrame:.
- Values: fraction = 1.0 when no elapsed value exists, otherwise 1.0 - elapsed.
- Unsure: the x and y of the frame are inside FUN_100046b80 and not visible here. Inferred: the trackingView is an overlay over the unplayed part of the scrubber, anchored at the left edge.

## 0x1009274d8 FUN_1009274d8 (scrubber setHidden helper)
- Does: If the hidden state changed, it sets the observer's automaticallyUpdates to superview != nil && alpha > 0 && !isHidden.
- Calls out: FUN_100927224, superview, alpha.

## 0x100927668 FUN_100927668 (scrubber setAlpha helper)
- Does: If the alpha changed, it sets the observer's automaticallyUpdates to superview != nil && alpha > 0 && !isHidden.
- Calls out: FUN_100927224.

## 0x100927224 FUN_100927224 (lazy observer for the scrubber)
- Does: Lazily creates a MusicCore PlaybackTimeObserver (name string length 22) with a view argument, stores it in ___lazy_storage___timeObserver, and returns it.
- Fields: r/w ___lazy_storage___timeObserver.

## 0x100c2be68 _$s9MusicCore20PlaybackTimeObserverC20automaticallyUpdatesSbvs (setter)
- Does: Stores the new automaticallyUpdates Bool at +0x20. If it changed, it calls FUN_100c2b378 to update the display link.
- Fields: w PlaybackTimeObserver +0x20 (automaticallyUpdates).
- Calls out: FUN_100c2b378, _swift_beginAccess.

## 0x10014c3c8 FUN_10014c3c8 (renderer per-frame encode)
- Does: Encodes one frame of the artwork transition with Metal. It takes the renderer's commandQueue and pipelineState, and it creates a command buffer and render encoder. It computes a progress value t from the elapsed media time, writes a 24-byte uniform block, draws the mesh submesh as indexed triangles, presents the drawable and commits. When t reaches 1.0, it calls completionHandler.
- Fields: r commandQueue, pipelineState, mesh, startTime, style, randomSeed, uniforms, completionHandler. w uniforms (+0x8, +0x10, +0x14).
- Calls out: Metal command queue and command buffer, MTLRenderCommandEncoder, setRenderPipelineState (FUN_10102aa20), setVertexBuffer (FUN_10102c760), setVertexBytes (FUN_1010283c0, 24 bytes, index 0), drawIndexedPrimitives (FUN_10101b620), endEncoding (FUN_10101bac0), presentDrawable (FUN_1010238a0), commit (objc_stub::commit), CACurrentMediaTime, UIAnimationDragCoefficient, NEON fminnm, autorelease pool push and pop, FUN_1009a28b4 and FUN_1009a28a0 (array bridge), FUN_10101d6c0/d880/d6a0 (submesh buffer, count, type), FUN_10101a540 (drawable), FUN_10102e340 (submeshes), FUN_10102fe80 (mesh buffers).
- Values:
  - Duration: t = clamp((now - startTime) / (UIAnimationDragCoefficient * 3.0), 0, 1). The transition takes 3.0 seconds times the drag coefficient (normally 1.0).
  - Style: if style == 1, the envelope input is 1 - t. Otherwise it is t.
  - Envelope: e = 4.8 * min(v, 1 - v), where v is the style-adjusted t. uniforms +0x10 = min(e, 0.6) (0x3f19999a = 0.6).
  - uniforms +0x8 = v + randomSeed (randomSeed is a renderer float). uniforms +0x14 = v * 1.3.
  - Draw primitive: 3 (MTLPrimitiveTypeTriangle, inferred from the value 3).
  - Error codes (x1 byte): 0 = no command queue, 1 = no pipeline, 2 = pipeline state nil, 3 = no submesh. These are set via swift_allocError.
  - Completion: when t >= 1.0 the completionHandler closure is called once.
- Unsure: the exact meaning of FUN_101016300(DAT_1014d3728, t) (probably a debug or timing hook) and the purpose of the 0x1c00 task flags are unknown. The uniform struct's field names are not given.

## 0x100dcfdb0 _$s11MusicCoreUI10SliderViewCMa (metadata accessor)
- Does: Returns the SliderView class metadata.

## 0x100307808 FUN_100307808 (LiveTrack creator)
- Does: Creates the LiveTrack view with accessibility id "liveTrack", sets backgroundColor to FUN_10102e660's color, and hides it.
- Values: hidden = true.
- Calls out: FUN_1003098bc, UIView init, setBackgroundColor:, setHidden:.

## 0x10030760c FUN_10030760c (liveLabel creator)
- Does: Creates the UILabel with accessibility id "liveLabel", sets its text to the localized string "Live" uppercased, sets font to preferredFont(footnote, bold), and hides it.
- Values: text "Live" (localizedUppercase), font = footnote bold, hidden = true.
- Calls out: Locale.current, String.localized, localizedUppercase, setText:, setFont:, setHidden:.

## 0x100cfd7bc _$s11MusicCoreUI...Tint.normal accessor
- Does: Returns the MusicCoreUI tint normal UIColor, initialized once with swift_once.
- Calls out: swift_once.

## 0x1003085c4 FUN_1003085c4 (time labels and observer refresh)
- Does: Computes the elapsed fraction (from the slider when _tracking, otherwise from effectiveElapsed) and the duration. It sets the slider's value (vtable 0x2c8) when not tracking, then calls FUN_1003080bc with the elapsed seconds (fraction * duration), the remaining value (duration - fraction * duration, clamped at 0) and the slider state. It finally sets automaticallyUpdates = superview != nil && alpha > 0 && !isHidden && !_tracking.
- Fields: r _tracking, slider, observer duration (+0x50), snapshot state (+0x68).
- Calls out: FUN_1003080bc, effectiveElapsed getter, slider vtable 0x238 and 0x2c8, PlaybackTimeObserver.automaticallyUpdates setter.
- Values: remaining is clamped at 0.0. Elapsed seconds are cast to Int.

## 0x100309420 FUN_100309420 (erasedPercentage setter)
- Does: Clamps the input to [0, 1] (fminnm with 1.0, then max 0). It stores the value in erasedPercentage. If the new value is 0 or 1 (or nearly equal to the old one), it calls FUN_1003094b0 to rebuild the gradient.
- Fields: w erasedPercentage.
- Calls out: FUN_1003094b0, ApproximatelyEquatable ==.
- Values: clamp range [0.0, 1.0].

## 0x100c2c104 _$s9MusicCore20PlaybackTimeObserverCMa (metadata accessor)
- Does: Returns the PlaybackTimeObserver singleton metadata, initializing it once.

## 0x100c2aad4 _$s9MusicCore20PlaybackTimeObserverC4name4viewACSS_So6UIViewCtcfc (init name:view:)
- Does: Initializes the observer. Sets defaults (automaticallyUpdates = true at +0x20, snapshot state +0x68 = 2 (null), and others to zero). Creates an Observation registrar. Creates a UIUpdateLink at frame rate 30.0 through MusicUtilities addAction, sets it disabled, and stores it at +0x78.
- Fields: w +0x20 (automaticallyUpdates = 1), +0x28, +0x30 (= 1), +0x38..+0x90 (zeroed), +0x68 (= 2), +0x70 (= 0), +0x78 (display link), +0x10 (name), +0x18 (view).
- Calls out: Observation registrar init, UIUpdateLink.addAction(withFrameRate:handler:), setEnabled:(NO).
- Values: frame rate = 30.0 (0x403e000000000000). Initial snapshot state = 2 (null). automaticallyUpdates = true.

## 0x100c2bf90 _$s9MusicCore20PlaybackTimeObserverC016effectiveElapsedD0SdSgvg (effectiveElapsed getter)
- Does: Reads the effective elapsed Double? through an Observation access and returns it (Optional, with a nil flag in the high byte).
- Fields: r +0x28.
- Calls out: Observation access, swift_getKeyPath.

## 0x100c2b378 FUN_100c2b378 (display link update)
- Does: Logs state (isBackgrounded, automaticallyUpdates, snapshot, isLiveContent, rate null, should-pause), then sets the display link's enabled state to !shouldPause. shouldPause is derived from automaticallyUpdates == 1 and !isBackgrounded (+0x70), plus snapshot checks (live content bit 0x... and rate null).
- Fields: r automaticallyUpdates (+0x20), isBackgrounded (+0x70), snapshot (+0x38..+0x68), display link (+0x78).
- Calls out: os.Logger debug, objc_stub::setEnabled:.
- Values: display link enabled = !shouldPause.
- Unsure: the exact boolean composition of shouldPause is partly inferred from the log labels.


## Summary

How the artwork moves and morphs between mini player and Now Playing:
- The per-frame artwork transition is in ArtworkSmartTransition.Renderer (FUN_10014c3c8 via FUN_10014c118 and drawInMTKView:). It is a Metal pass over a mesh with a 24-byte uniform block. A progress value t runs over 3.0 seconds times UIAnimationDragCoefficient. The envelope 4.8 * min(v, 1-v) is clipped to 0.6, and style 1 reverses t. The shader gets v + randomSeed and v * 1.3 as extra inputs (uniform semantics inferred).
- The MorphingMotionArtworkContainer lays out and animates its frame (state x, y, flag). It switches between a direct update and a SwiftUI withAnimation(.easeInOut) update. The actual layout source for the artwork (mini player and Now Playing frames) is not in this file.

How the scrubber looks and reacts to touch:
- PlayerTimeControl is a control with a MusicCoreUI.SliderView, two time labels (semibold 12.0 scaled by UIFontMetrics), a "Live" pill (LiveTrack, footnote bold, hidden by default, cornerRadius = height/2, with a 0.25 erase band whose width is (liveLabel.width + 8) / liveTrack.width), and five subviews with constraints using a 22.0 constant.
- The slider value and _tracking drive the display. While _tracking is true, the displayed elapsed time and fraction come from the slider. While false, they come from the PlaybackTimeObserver, and the slider is updated to match. Touch gesture registration uses a gesture recognizer from the slider (exact vtable slot not resolved). The closures for scrub begin and end are not in this file.
- NowPlayingBottomScrubber is a thin bar: intrinsic height 2.5 pt on scale > 1 (3.0 otherwise), width 1.0. It is non-interactive. A trackingView overlay width is bounds.width * (1 - effectiveElapsed), which is inferred to shade the unplayed part. Its observer runs only while visible, with alpha > 0, and while not hidden.
- PlaybackTimeObserver drives updates through a UIUpdateLink at 30.0 fps. It pauses when backgrounded, when automaticallyUpdates is off, or per snapshot state.

Most important functions:
1. 0x100305170 FUN_100305170 - PlayerTimeControl's full build: subviews, constraints, colors, formatters, observation and announcement task.
2. 0x10014c3c8 FUN_10014c3c8 - Renderer per-frame Metal encode, timing, envelope and uniforms.
3. 0x1009272c4 FUN_1009272c4 - NowPlayingBottomScrubber trackingView frame from effectiveElapsed.
4. 0x1003085c4 FUN_1003085c4 - time labels, slider sync and observer refresh.
5. 0x100307b78 FUN_100307b78 - LiveTrack pill corner radius and erase percentage from label width.
6. 0x1003094b0 FUN_1003094b0 - LiveTrack gradient colors and locations.
7. 0x1006c2c20 FUN_1006c2c20 - MorphingMotionArtworkContainer layout and animation switch.
8. 0x100c2aad4 PlaybackTimeObserver init(name:view:) - 30.0 fps display link and null-snapshot defaults.
9. 0x100c2b378 FUN_100c2b378 - display link enable logic.
10. 0x1003087cc FUN_1003087cc - font setup for time and live labels.
