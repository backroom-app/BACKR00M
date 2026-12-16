# Port units: status (one line each; the coordinator updates this)

Done (parse only): P10 artwork view (custom background factory must be set), P21/P22 route and attribution, P33 headers/footer, P5 mini gestures, P7 layout (its alternate paths 0x1006b2d8c/2fd8/324c are P30), P1 mount/session, P3 bottom player, P8 background, P9 content view, P15 show/hide, P17 audio badge, P18 transport, P19 shuffle/repeat, P20 transitions, P23 title stack, P25 time control, P27 bottom scrubber, P28 volume (stub: no slider code exported), P31 backdrop, P34/P35 queue layout and empty state, P33 queue cell (file landed)
Running: P4, P6, P11, P12, P13, P14, P16, P24, P26, P29, P30, P32, P36, P37, P38; reader: palette-transition-2
Blocked: P2 open/close (needs UIKitCore's _UISheetAnimationController; Ghidra analysis of UIKitCore running); P39 static lyrics (not exported)

Next, in order
1. When all running units land: one integration pass (Opus): name check across files (types defined once, properties used = properties defined), resolve the cross-unit needs listed in each unit's report (WIRING.md), apply WIRING.md.
2. P2 from UIKitCore's sheet animator + palette reads.
3. First real compile: IPA job on GitHub Actions; fix its errors.

## Integration notes from wave 2 reports
- P6: `nowPlaying` is never set (sink 0x1006c804c is an empty `unread_` stub) and `isViewTransitioning` never goes back to false. Calls to other units use `fn_<addr>` names; rename to the owners' names. Expects `ModeData`/`AnimationData` from P29/P30. May clash with P4 on `MusicNPNotificationObserver` / `MusicNPArtworkCachingReference`. Settings go through the source by Apple's numeric keys: map to `FileDefaults`.
- P24: gesture numbers are not Apple's (Gliss lives in MusicCore). `MusicNPGlissCoordinator` is not wired: the controls VC must call `install(on:)` / `coordinate(_:)`.
- P26: `MusicNPSliderView` is a stand-in; release seeks only when `timeDidChangeHandler` is nil.
- P32: needs P33's `MusicNPNowPlayingQueueCell` (`reuseIdentifier`, `configure(with: MediaItem)`), `MusicNPNowPlayingQueueHeaderView`, `MusicNPNowPlayingAutoPlayHeaderView`.
- P36/P37: P37 must give `MusicNPSyncedLyricsViewController` `init()`, `lyrics: Lyrics?` (Equatable), `isBackgrounded`. P37 needs P38's line layer and text content layer names (in P37's report: lineLayer, targetFrame(forScrollState:), setFocused, startScrolling, progress).
- P14: the frame calculation 0x1001a27a8 (1896 lines) is NOT ported: Ghidra lost the CGRect helpers' return values. Needs a re-export with those helpers' return types set to CGRect, then one Opus port. Until then nothing in the controls is laid out unless a source gives the frames. P13 must declare `specs`, `pendingLayoutFrames`, `lazy titlesStackView`, `artworkTopOffset: CGFloat?`, and must not define `viewDidLayoutSubviews`.
- P30: P6 types the controls VC as `MusicNPNowPlayingControlsViewController`, but the class is `MusicNPMusicNowPlayingControlsViewController`: rename one side. Needs `ModeData(viewController:containerView:constraints:)`, `AnimationData.mode/.completionBlocks`, `CustomMarginView.overrideLeadingMargin`. Panel saved under two FileDefaults keys it named itself.
- P11: defines `MusicNPMotionData`. P6 must declare the motion fields listed in P11's file header area (currentMotionData, observedMotionData, motionKeyframeObserver, previousMotionVideoArtwork, artworkTransitionData, morphingMotionArtwork(+Container), motionArtworkManager, two morphing-guide constraint arrays) and pipe `$currentNowPlayingMotionData` into `currentMotionDataDidChange(_:)`. P8 reads `state.isShowing`, not an Apple field. `largeCornerRadius` 10 is a placeholder.
- P12: Metal shader recovered from default.metallib (exact). Who creates the Mask (0x1006b3ec4, 0x1006b5290, 0x1006a4ae4, 0x1001c14c8) is not ported. Check on device: MDLMesh plane may lie in XZ.
- P13: P15 uses `.regularExtended`/`.compactExtended` but P7's `MusicNPLayoutType` has `layout0..3`; P31 subclasses a `final` `MusicNPPassthroughView`; P18 button should adopt `MusicNPHitRectInsetting`; P21 route button should adopt `MusicNPRouteButtonConfiguring`; P13 added a placeholder `MusicNPPlayingItemNavigationStyle`.
- P29: P6 needs optional `controlsViewController`, `mode: Mode` with `.queue(MusicNPNowPlayingViewControllerQueueModeData)` / `.lyrics(...)` / `.regular`, `animationData: MusicNPNowPlayingViewControllerAnimationData?`. Saves the panel under `AMRMusicNPNowPlayingPanel`; P30 saves it under two other keys: pick one. Opacity delay table DAT_101114a40 and two gradient heights are 0 placeholders.
- P38: lyric line springs confirmed from the binary (on 1/322/24, off 2/300/50). Not ported: TextLayer layout and progress (0x100e6fef4, 0x100e6e6c4, need TextLayer/TextContainer/Word). Still missing for P37: `MusicNPSBSTextContentLayer`, `targetFrame(forScrollState:)`, `startScrolling(with:)`, `animator`.

Wave 2 finished Dec 16. All units but P2, P39 and the P14 frame calculation are written (parse only).
