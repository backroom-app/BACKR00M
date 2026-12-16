# Views-NowPlaying

Folder `Backroom/Views/NowPlaying`: 61 files, 112 types, 987 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Shared (66), Views-Shared (58), Backend-Playback (26), Core-Comments (13), Core-Models (11), Backend-State (9), Core-NowPlaying (8), Debug (8), Views-Onboarding (8), Backend-Work (7), Backend-Artwork (6), Backend-Clean (5), Core-Playback (5), Views-Album (5), Backend-Search (4), Core-Clean (4), Views-Library (4), Backend-Library (3), Views-MCUIHost (3), Backend-Lyrics (2), Backend-Settings (2), Core-Library (2), Core-SongState (2), Views-Artist (2), App (1), Backend-AudioFiles (1), Backend-Comments (1), Backend-History (1), Backend-Support (1), Core-Artwork (1), Views-Lyrics (1), Views-Settings (1), Vitrine (1).

Its types are used from: App (15), Views-MCUIHost (7), Views-Library (6), Debug (4), Backend-Playback (2), Views-Lyrics (2), Views-Album (1), Views-History (1), Views-QueueTab (1), Views-Search (1), Views-Shared (1), Views-Social (1), Views-Stats (1).

## Files

- `Views/NowPlaying/AirPlayRoutePicker.swift`: AirPlayRoutePicker, AirPlayRoutePicker.Coordinator
- `Views/NowPlaying/AnimatedArtworkBackground.swift`: AnimatedArtworkBackground
- `Views/NowPlaying/AppleBackdropView.swift`: AppleBackdropView, AppleBackdropView.Coordinator, BackdropTextures
- `Views/NowPlaying/ArtMorphController.swift`: ArtMorphController
- `Views/NowPlaying/BackdropBlurMask.swift`: BackdropBlurMask
- `Views/NowPlaying/BackdropEngine+ArtworkBlur.swift`: BackdropRenderer (extension)
- `Views/NowPlaying/BackdropEngine+Draw.swift`: BackdropRenderer (extension)
- `Views/NowPlaying/BackdropEngine+DrawFrame.swift`: BackdropRenderer (extension), BackdropRenderer.DrawFrame
- `Views/NowPlaying/BackdropEngine.swift`: BackdropRenderer, BackdropUniforms, MaskedBlurParams
- `Views/NowPlaying/BackdropLUT.swift`: BackdropBlob, BackdropLUT
- `Views/NowPlaying/BackdropRenderer+Analysis.swift`: BackdropRenderer (extension)
- `Views/NowPlaying/BackdropTimingFunction.swift`: BackdropTimingFunction
- `Views/NowPlaying/BackdropTuning.swift`: BackdropTuning, BackdropTuning.BackdropTreatmentError
- `Views/NowPlaying/ChoreographedBackdrop.swift`: ChoreographedBackdrop
- `Views/NowPlaying/CleanSongSheet.swift`: CleanSongSheet
- `Views/NowPlaying/FlightVideo.swift`: AMRFlightCover, FlightFramePump, FlightVideoPrewarm, FlightVideoView
- `Views/NowPlaying/GlassMorph.swift`: GlassMorph
- `Views/NowPlaying/LNPopupSkipInstaller.swift`: LNPopupSkipGate, PopupCloseProbe, SkipAnchorView, SkipDragRecognizer, SkipSwipeAnchor, SkipSwipeAnchor.Coordinator, SkipTapTarget, SwipeArmDirection, SwipePreview
- `Views/NowPlaying/ListFadeMask.swift`: ListFadeMask
- `Views/NowPlaying/MarqueeText.swift`: MarqueeText, MarqueeWidthKey
- `Views/NowPlaying/MusicVideoScreen.swift`: MusicVideoScreen
- `Views/NowPlaying/NativeBackdrop.swift`: AppleEffectOverlay, AppleEffectOverlay.V, BackdropDump, NativeBackdrop, NativeBackdropView
- `Views/NowPlaying/NativeMorphDriver.swift`: NativeMorphDriver
- `Views/NowPlaying/NativeNowPlaying.swift`: EnvironmentValues (extension), MiniPlayerSlot, MiniPlayerSlotController, NativeMiniPlayer, NativeMiniPlayerAccessory, NativeMorph, NativeMorphState, NativeNowPlayingPresenter, NativePlayerStyle, NativeTransitionPhase, NowPlayingAnimationController, NowPlayingScreen
- `Views/NowPlaying/NowPlayingHost.swift`: LaunchSwitch, NowPlayingHost, NowPlayingHostMount
- `Views/NowPlaying/NowPlayingProgressBars.swift`: PlaybackBarRow, ProgressBarView
- `Views/NowPlaying/NowPlayingView+Art.swift`: NowPlayingView (extension)
- `Views/NowPlaying/NowPlayingView+ArtFlight.swift`: NowPlayingView (extension)
- `Views/NowPlaying/NowPlayingView+BottomRow.swift`: NowPlayingView (extension)
- `Views/NowPlaying/NowPlayingView+DragBar.swift`: NowPlayingView (extension)
- `Views/NowPlaying/NowPlayingView+Layout.swift`: NowPlayingView (extension)
- `Views/NowPlaying/NowPlayingView+Panes.swift`: NowPlayingView (extension)
- `Views/NowPlaying/NowPlayingView+SongSwap.swift`: NowPlayingView (extension)
- `Views/NowPlaying/NowPlayingView+Title.swift`: NowPlayingView (extension)
- `Views/NowPlaying/NowPlayingView+TitleActions.swift`: NowPlayingView (extension)
- `Views/NowPlaying/NowPlayingView+Transport.swift`: NowPlayingView (extension)
- `Views/NowPlaying/NowPlayingView+Volume.swift`: NowPlayingView (extension)
- `Views/NowPlaying/NowPlayingView.swift`: NowPlayingView
- `Views/NowPlaying/PanacheDirect.swift`: PanacheDirect, PanacheField, PanacheUniformBuffer
- `Views/NowPlaying/PlaybackMenuContent.swift`: AccessoryCircle, DotMenuButton, DotMenuButton.Coordinator, MenuSlidersView, MiniBarMenu, PlayerDotMenuButton, SliderMenuBuilder, SpeedPitchMenuContent, TapMenuButton, TapMenuButton.Coordinator, TrackInfoPresenter
- `Views/NowPlaying/PopupBar.swift`: MiniBarLoading, MiniBarSlide, PopupBarMinimizationWatch, PopupBarProgressSink, PopupBarTransport
- `Views/NowPlaying/PopupTransition+ContentView.swift`: PopupTransitionProgress (extension)
- `Views/NowPlaying/PopupTransition+EarlyAnnounce.swift`: PopupTransitionProgress (extension)
- `Views/NowPlaying/PopupTransition+FlightLog.swift`: PopupTransitionProgress (extension)
- `Views/NowPlaying/PopupTransition+Morph.swift`: PopupTransitionProgress (extension)
- `Views/NowPlaying/PopupTransition+Tick.swift`: PopupTransitionProgress (extension)
- `Views/NowPlaying/PopupTransition.swift`: PopupTransitionProgress
- `Views/NowPlaying/PressStyles.swift`: DimPressStyle, PlayCirclePressStyle, PlayerGlass, View (extension)
- `Views/NowPlaying/QueueListView.swift`: LibraryState (extension), QueueHeaderOverlay, QueueHeaderOverlay (extension), QueueTab
- `Views/NowPlaying/SharedGlassController+Apply.swift`: SharedGlassController (extension)
- `Views/NowPlaying/SharedGlassController+BarLift.swift`: SharedGlassController (extension)
- `Views/NowPlaying/SharedGlassController+Clip.swift`: SharedGlassController (extension)
- `Views/NowPlaying/SharedGlassController+Debug.swift`: SharedGlassController (extension)
- `Views/NowPlaying/SharedGlassController.swift`: SharedGlassController, UIView (extension)
- `Views/NowPlaying/SongComments.swift`: SongComment, SongCommentFocus, SongCommentMoment, SongCommentReplyTarget, SongCommentSamples, SongCommentSort, SongComments
- `Views/NowPlaying/SongCommentsViews.swift`: SongCommentAvatar, SongCommentBubble, SongCommentBubbleLane, SongCommentCountButton, SongCommentMatchPicker, SongCommentRow, SongCommentTail, SongCommentTimeButton, SongCommentVersionSwipe, SongCommentsPane, View (extension)
- `Views/NowPlaying/TrackDestination.swift`: TrackDestination, TrackDestination.LookUp, TrackJumpPage
- `Views/NowPlaying/TrackInfoPopoverView.swift`: TrackInfoPopoverView
- `Views/NowPlaying/TransitionFrameCapture.swift`: TransitionFrameCapture
- `Views/NowPlaying/TransitionVisibility.swift`: HiddenDuringTransition, HiddenPastDismissLanding, View (extension)
- `Views/NowPlaying/UpNextList.swift`: UpNextList, UpNextRow, View (extension)

## Types

### AMRFlightCover (class)

Declared: `Views/NowPlaying/FlightVideo.swift:65`

Used by: no other file.

Uses: Covers, FlightFramePump, FlightVideoPrewarm, FlightVideoView, FrameVideoSource, MusicBackend, PopupTransitionProgress, Work

- `static func startFramePump(on layer: CALayer) -> FlightFramePump?` (Views/NowPlaying/FlightVideo.swift:67)
- `static func stopFramePump(_ pump: FlightFramePump?)` (Views/NowPlaying/FlightVideo.swift:76)
- `static func coverFrameImage() -> UIImage?` (Views/NowPlaying/FlightVideo.swift:80)
- `static func isFullBleedNow() -> Bool` (Views/NowPlaying/FlightVideo.swift:97)
- `static func flightBoxColor() -> UIColor?` (Views/NowPlaying/FlightVideo.swift:103)
- `static func isPlayingNow() -> Bool` (Views/NowPlaying/FlightVideo.swift:118)
- `static func playZoom() -> CGFloat` (Views/NowPlaying/FlightVideo.swift:122)

### AccessoryCircle (enum)

Declared: `Views/NowPlaying/PlaybackMenuContent.swift:52`

Used by 1 files: `Views/MCUIHost/BackroomAccessories.swift` 2

Uses: AddToPlaylist, Design, Design.Control, Design.TextSize, DotMenuButton, FavoriteSymbol, LibraryState, MediaItem, MenuSlidersView, MiniBarMenu, ModSettings, MusicBackend, PlaybackCoordinator, PlayerDotMenuButton, SearchService.Section, ShareKit, SliderMenuBuilder, SpeedPitchMenuContent, TapMenuButton, TrackInfoPopoverView, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View

- `static let diameter: CGFloat` (Views/NowPlaying/PlaybackMenuContent.swift:53)

### AirPlayRoutePicker (struct)

Declared: `Views/NowPlaying/AirPlayRoutePicker.swift:7`

Used by 1 files: `Views/NowPlaying/NowPlayingView+BottomRow.swift` 1

Uses: Work

- `var pressed: Bool` (Views/NowPlaying/AirPlayRoutePicker.swift:9)
- `func makeCoordinator() -> Coordinator` (Views/NowPlaying/AirPlayRoutePicker.swift:18)
- `func makeUIView(context: Context) -> AVRoutePickerView` (Views/NowPlaying/AirPlayRoutePicker.swift:20)
- `func updateUIView(_ uiView: AVRoutePickerView, context: Context)` (Views/NowPlaying/AirPlayRoutePicker.swift:39)

### AirPlayRoutePicker.Coordinator (class)

Declared: `Views/NowPlaying/AirPlayRoutePicker.swift:11`

Used by: not traced (another type has the same name).

Uses: Work

- `var pressed: Binding<Bool>` (Views/NowPlaying/AirPlayRoutePicker.swift:12)
- `init(pressed: Binding<Bool>)` (Views/NowPlaying/AirPlayRoutePicker.swift:13)
- `func down()` (Views/NowPlaying/AirPlayRoutePicker.swift:14)
- `func up()` (Views/NowPlaying/AirPlayRoutePicker.swift:15)

### AnimatedArtworkBackground (struct)

Declared: `Views/NowPlaying/AnimatedArtworkBackground.swift:14`

Used by 1 files: `Views/NowPlaying/ChoreographedBackdrop.swift` 1

Uses: AppleBackdropView, NativeBackdrop, NativeBackdropView, TrailingSwipeMarker.View

- `let artworkURL: URL?` (Views/NowPlaying/AnimatedArtworkBackground.swift:16)
- `var fallbackName: String` (Views/NowPlaying/AnimatedArtworkBackground.swift:17)
- `var audioFileURL: URL?` (Views/NowPlaying/AnimatedArtworkBackground.swift:19)
- `var isPlaying: Bool` (Views/NowPlaying/AnimatedArtworkBackground.swift:20)
- `var isActive: Bool` (Views/NowPlaying/AnimatedArtworkBackground.swift:25)
- `var isShown: Bool` (Views/NowPlaying/AnimatedArtworkBackground.swift:26)
- `var body: some View` (Views/NowPlaying/AnimatedArtworkBackground.swift:28)

### AppleBackdropView (struct)

Declared: `Views/NowPlaying/AppleBackdropView.swift:26`

Used by 3 files: `Views/MCUIHost/MCUIFeed.swift` 1, `Views/NowPlaying/AnimatedArtworkBackground.swift` 1, `Views/NowPlaying/NativeBackdrop.swift` 1

Uses: ArtworkLoader, AudioEnvelope, BackdropRenderer, BackdropTextures, BackdropTuning, ImageKey, ImagePayload, ImageStore, Work

- `let artworkURL: URL?` (Views/NowPlaying/AppleBackdropView.swift:27)
- `var fallbackName: String` (Views/NowPlaying/AppleBackdropView.swift:28)
- `var audioFileURL: URL?` (Views/NowPlaying/AppleBackdropView.swift:29)
- `var isPlaying: Bool` (Views/NowPlaying/AppleBackdropView.swift:30)
- `var isActive: Bool` (Views/NowPlaying/AppleBackdropView.swift:39)
- `var isShown: Bool` (Views/NowPlaying/AppleBackdropView.swift:40)
- `func makeUIView(context: Context) -> MTKView` (Views/NowPlaying/AppleBackdropView.swift:42)
- `func updateUIView(_ view: MTKView, context: Context)` (Views/NowPlaying/AppleBackdropView.swift:89)
- `func makeCoordinator() -> Coordinator` (Views/NowPlaying/AppleBackdropView.swift:103)

### AppleBackdropView.Coordinator (class)

Declared: `Views/NowPlaying/AppleBackdropView.swift:114`

Used by: not traced (another type has the same name).

Uses: ArtworkLoader, AudioEnvelope, BackdropRenderer, BackdropTextures, BackdropTuning, ImageKey, ImagePayload, ImageStore, Work

- `var renderer: BackdropRenderer?` (Views/NowPlaying/AppleBackdropView.swift:115)
- `weak var view: MTKView?` (Views/NowPlaying/AppleBackdropView.swift:116)
- `var shown` (Views/NowPlaying/AppleBackdropView.swift:125)
- `func buildRenderer(pixelFormat: MTLPixelFormat, displayScale: Float)` (Views/NowPlaying/AppleBackdropView.swift:140)
- `func attach(renderer: BackdropRenderer)` (Views/NowPlaying/AppleBackdropView.swift:168)
- `func artworkChanged(url: URL?, fallback: String)` (Views/NowPlaying/AppleBackdropView.swift:174)
- `static func loadImage(url: URL?, fallback: String, key: String) async -> UIImage?` (Views/NowPlaying/AppleBackdropView.swift:204)
- `func playbackChanged(fileURL: URL?, isPlaying: Bool)` (Views/NowPlaying/AppleBackdropView.swift:220)
- `func installPinchGesture(on view: MTKView)` (Views/NowPlaying/AppleBackdropView.swift:246)
- `func onPinch(_ g: UIPinchGestureRecognizer)` (Views/NowPlaying/AppleBackdropView.swift:252)

### AppleEffectOverlay (struct)

Declared: `Views/NowPlaying/NativeBackdrop.swift:372`

Used by: no other file.

Uses: AppleBackdropView, BackdropDump, Design, LaunchHooks, NativeBackdrop, NativeBackdropView, PrivateSymbol, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `func makeUIView(context: Context) -> V` (Views/NowPlaying/NativeBackdrop.swift:388)
- `func updateUIView(_ v: V, context: Context)` (Views/NowPlaying/NativeBackdrop.swift:389)

### AppleEffectOverlay.V (class)

Declared: `Views/NowPlaying/NativeBackdrop.swift:373`

Used by: no other file.

Uses: AppleBackdropView, BackdropDump, Design, LaunchHooks, NativeBackdrop, NativeBackdropView, PrivateSymbol, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `var fx: CALayer?` (Views/NowPlaying/NativeBackdrop.swift:374)
- `override init(frame: CGRect)` (Views/NowPlaying/NativeBackdrop.swift:375)
- `required init?(coder: NSCoder)` (Views/NowPlaying/NativeBackdrop.swift:385)
- `override func layoutSubviews()` (Views/NowPlaying/NativeBackdrop.swift:386)

### ArtMorphController (class)

Declared: `Views/NowPlaying/ArtMorphController.swift:9`

Used by 6 files: `Views/NowPlaying/NativeMorphDriver.swift` 2, `Views/NowPlaying/PopupTransition+EarlyAnnounce.swift` 3, `Views/NowPlaying/PopupTransition+Morph.swift` 3, `Views/NowPlaying/PopupTransition+Tick.swift` 7, `Views/NowPlaying/PopupTransition.swift` 6, `Views/NowPlaying/SharedGlassController+Apply.swift` 1

Uses: GlassMorph, PopupTransitionProgress

- `static let shared` (Views/NowPlaying/ArtMorphController.swift:10)
- `static let tracedNPArtFrame` (Views/NowPlaying/ArtMorphController.swift:15)
- `private(set) var overlayWindow: UIWindow?` (Views/NowPlaying/ArtMorphController.swift:32)
- `var isCarrying: Bool` (Views/NowPlaying/ArtMorphController.swift:46)
- `var debugFrame: CGRect?` (Views/NowPlaying/ArtMorphController.swift:49)
- `func begin(image: UIImage, from start: CGRect, to end: CGRect, startRadiusOverride: CGFloat, endRadiusOverride: CGFloat, opening: Bool, startProgress: CGFloat)` (Views/NowPlaying/ArtMorphController.swift:53)
- `func apply(progress p: CGFloat)` (Views/NowPlaying/ArtMorphController.swift:104)
- `func contain(inside box: CGRect, inset: CGFloat)` (Views/NowPlaying/ArtMorphController.swift:161)
- `func endMorph()` (Views/NowPlaying/ArtMorphController.swift:198)

### BackdropBlob (enum)

Declared: `Views/NowPlaying/BackdropLUT.swift:45`

Used by 1 files: `Views/NowPlaying/BackdropBlurMask.swift` 1

Uses: BackdropLUT

- `static func inflate(_ data: Data) -> Data?` (Views/NowPlaying/BackdropLUT.swift:56)

### BackdropBlurMask (enum)

Declared: `Views/NowPlaying/BackdropBlurMask.swift:34`

Used by 1 files: `Views/NowPlaying/BackdropEngine.swift` 3

Uses: BackdropBlob

- `static let width` (Views/NowPlaying/BackdropBlurMask.swift:35)
- `static let height` (Views/NowPlaying/BackdropBlurMask.swift:36)
- `static var bytes: Data?` (Views/NowPlaying/BackdropBlurMask.swift:40)

### BackdropDump (enum)

Declared: `Views/NowPlaying/NativeBackdrop.swift:126`

Used by: no other file.

Uses: AppleBackdropView, AppleEffectOverlay, AppleEffectOverlay.V, Design, LaunchHooks, NativeBackdrop, NativeBackdropView, PrivateSymbol, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `static func run()` (Views/NowPlaying/NativeBackdrop.swift:127)
- `static func logSpectrum() async` (Views/NowPlaying/NativeBackdrop.swift:280)
- `static func poke()` (Views/NowPlaying/NativeBackdrop.swift:304)

### BackdropLUT (enum)

Declared: `Views/NowPlaying/BackdropLUT.swift:69`

Used by: no other file.

Uses: BackdropBlob

- `static let size` (Views/NowPlaying/BackdropLUT.swift:71)
- `static let pixelFormatIsSRGB` (Views/NowPlaying/BackdropLUT.swift:76)
- `static var rawRGBA: Data?` (Views/NowPlaying/BackdropLUT.swift:81)

### BackdropRenderer (class)

Declared: `Views/NowPlaying/BackdropEngine.swift:52`; extended: `Views/NowPlaying/BackdropEngine+ArtworkBlur.swift:6`, `Views/NowPlaying/BackdropEngine+Draw.swift:6`, `Views/NowPlaying/BackdropEngine+DrawFrame.swift:6`, `Views/NowPlaying/BackdropRenderer+Analysis.swift:4`

Used by 1 files: `Views/NowPlaying/AppleBackdropView.swift` 3

Uses: AudioEnvelope, BackdropBlurMask, BackdropTextures, BackdropTuning, BackdropTuning.BackdropTreatmentError, BackdropUniforms, LaunchHooks, Locked, MaskedBlurParams, PanacheDirect, PanacheField, PanacheUniformBuffer, Work

- `func prepareArtwork(key: String, image: UIImage?)` (Views/NowPlaying/BackdropEngine+ArtworkBlur.swift:38)
- `func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize)` (Views/NowPlaying/BackdropEngine+Draw.swift:9)
- `func draw(in view: MTKView)` (Views/NowPlaying/BackdropEngine+Draw.swift:24)
- `func drawLocked(in view: MTKView, visible: Bool) -> DrawFrame?` (Views/NowPlaying/BackdropEngine+DrawFrame.swift:18)
- `let device: MTLDevice` (Views/NowPlaying/BackdropEngine.swift:53)
- `let queue: MTLCommandQueue` (Views/NowPlaying/BackdropEngine.swift:54)
- `let pipeline: MTLRenderPipelineState` (Views/NowPlaying/BackdropEngine.swift:55)
- `let sampler: MTLSamplerState` (Views/NowPlaying/BackdropEngine.swift:56)
- `let grayTexture: MTLTexture` (Views/NowPlaying/BackdropEngine.swift:58)
- `let maskTexture: MTLTexture?` (Views/NowPlaying/BackdropEngine.swift:60)
- `var maskedBlurPipeline: MTLRenderPipelineState?` (Views/NowPlaying/BackdropEngine.swift:61)
- `var layerPipeline: MTLRenderPipelineState?` (Views/NowPlaying/BackdropEngine.swift:63)
- `var layerDepthState: MTLDepthStencilState?` (Views/NowPlaying/BackdropEngine.swift:70)
- `var rtOld: MTLTexture?` (Views/NowPlaying/BackdropEngine.swift:72)
- `var rtNew: MTLTexture?` (Views/NowPlaying/BackdropEngine.swift:73)
- `var rtDepth: MTLTexture?` (Views/NowPlaying/BackdropEngine.swift:74)
- `let lock` (Views/NowPlaying/BackdropEngine.swift:78)
- `var viewAspect: Float` (Views/NowPlaying/BackdropEngine.swift:79)
- `var drawableW: Int` (Views/NowPlaying/BackdropEngine.swift:80)
- `var drawableH: Int` (Views/NowPlaying/BackdropEngine.swift:81)
- `var engineTime: Double` (Views/NowPlaying/BackdropEngine.swift:83)
- `var transition: Float` (Views/NowPlaying/BackdropEngine.swift:84)
- `var texNew: [MTLTexture]` (Views/NowPlaying/BackdropEngine.swift:85)
- `var envelope: AudioEnvelope?` (Views/NowPlaying/BackdropEngine.swift:86)
- `var playbackT: Double` (Views/NowPlaying/BackdropEngine.swift:87)
- `var playbackActive` (Views/NowPlaying/BackdropEngine.swift:88)
- `var pinchMix: Float` (Views/NowPlaying/BackdropEngine.swift:89)
- `var pinchTarget: Float` (Views/NowPlaying/BackdropEngine.swift:90)
- `var pinchPipeline: MTLRenderPipelineState?` (Views/NowPlaying/BackdropEngine.swift:91)
- `var panacheDirectPipeline: MTLRenderPipelineState?` (Views/NowPlaying/BackdropEngine.swift:95)
- `var panacheProbeFrames` (Views/NowPlaying/BackdropEngine.swift:97)
- `var liveProbeFrames` (Views/NowPlaying/BackdropEngine.swift:101)
- `var liveProbeLines` (Views/NowPlaying/BackdropEngine.swift:102)
- `var liveProbeTex: MTLTexture?` (Views/NowPlaying/BackdropEngine.swift:103)
- `var probeLinesWritten` (Views/NowPlaying/BackdropEngine.swift:106)
- `var overrideTick` (Views/NowPlaying/BackdropEngine.swift:108)
- `var overrideSeen` (Views/NowPlaying/BackdropEngine.swift:109)
- `var lastOverrideStamp: Date?` (Views/NowPlaying/BackdropEngine.swift:110)
- `static let unifOverrideFile` (Views/NowPlaying/BackdropEngine.swift:115)
- `var palette: [SIMD4<Float>]` (Views/NowPlaying/BackdropEngine.swift:120)
- `let paletteByKey` (Views/NowPlaying/BackdropEngine.swift:121)
- `var artworkVerticalDelta: Float` (Views/NowPlaying/BackdropEngine.swift:129)
- `let verticalDeltaByKey` (Views/NowPlaying/BackdropEngine.swift:130)
- `var requestedKey` (Views/NowPlaying/BackdropEngine.swift:131)
- `var texOld: [MTLTexture]` (Views/NowPlaying/BackdropEngine.swift:133)
- `var artworkLuminance: Float` (Views/NowPlaying/BackdropEngine.swift:135)
- `var treatmentIntensity: Float` (Views/NowPlaying/BackdropEngine.swift:138)
- `var treatmentTarget: Float` (Views/NowPlaying/BackdropEngine.swift:139)
- `let luminanceByKey` (Views/NowPlaying/BackdropEngine.swift:143)
- `var lighteningScrim: Float` (Views/NowPlaying/BackdropEngine.swift:145)
- `var darkeningScrim: Float` (Views/NowPlaying/BackdropEngine.swift:146)
- `var artworkMean: SIMD4<Float>` (Views/NowPlaying/BackdropEngine.swift:149)
- `let meanByKey` (Views/NowPlaying/BackdropEngine.swift:151)
- `nonisolated(unsafe) static var didLogFirstDraw` (Views/NowPlaying/BackdropEngine.swift:153)
- `nonisolated(unsafe) static var didLogFirstGeometryDraw` (Views/NowPlaying/BackdropEngine.swift:154)
- `nonisolated(unsafe) static var didLogPanacheDraw` (Views/NowPlaying/BackdropEngine.swift:155)
- `init?(device: MTLDevice, pixelFormat: MTLPixelFormat, displayScale: Float)` (Views/NowPlaying/BackdropEngine.swift:164)
- `static func isVisible(_ view: MTKView) -> Bool` (Views/NowPlaying/BackdropEngine.swift:293)
- `func ensureRenderTargets(w: Int, h: Int)` (Views/NowPlaying/BackdropEngine.swift:304)
- `func makeOffscreen(_ usage: MTLTextureUsage, w: Int, h: Int) -> MTLTexture?` (Views/NowPlaying/BackdropEngine.swift:317)
- `func setAudioEnvelope(_ e: AudioEnvelope?)` (Views/NowPlaying/BackdropEngine.swift:326)
- `func syncPlayback(playing: Bool, time: Double? = nil)` (Views/NowPlaying/BackdropEngine.swift:337)
- `func setPinchTarget(_ v: Float)` (Views/NowPlaying/BackdropEngine.swift:347)
- `func finishCrossfade()` (Views/NowPlaying/BackdropEngine.swift:353)
- `nonisolated static func rgbToHSV(_ c: SIMD4<Float>) -> (x: Double, y: Double, z: Double)` (Views/NowPlaying/BackdropRenderer+Analysis.swift:27)
- `nonisolated static func hsvToRGB(h: Double, s: Double, v: Double) -> SIMD3<Float>` (Views/NowPlaying/BackdropRenderer+Analysis.swift:42)
- `nonisolated(unsafe) static var decodedLuma: Float` (Views/NowPlaying/BackdropRenderer+Analysis.swift:71)
- `nonisolated(unsafe) static var decodedLumDriver: Float` (Views/NowPlaying/BackdropRenderer+Analysis.swift:72)
- `nonisolated static func computeDecodedLuminance(pixels: [UInt8], w: Int, h: Int)` (Views/NowPlaying/BackdropRenderer+Analysis.swift:74)
- `nonisolated static func reportLiveProbe(texture: MTLTexture, width: Int, height: Int)` (Views/NowPlaying/BackdropRenderer+Analysis.swift:101)
- `nonisolated static func reportProbe(probe: MTLTexture, ovrSig: String, dom: SIMD4<Float>, coverSat: Float, flip: Bool)` (Views/NowPlaying/BackdropRenderer+Analysis.swift:131)
- `nonisolated static func extractPalette(from image: UIImage?) -> [SIMD4<Float>]` (Views/NowPlaying/BackdropRenderer+Analysis.swift:171)

### BackdropRenderer.DrawFrame (struct)

Declared: `Views/NowPlaying/BackdropEngine+DrawFrame.swift:7`

Used by: no other file.

Uses: BackdropTuning, BackdropUniforms, LaunchHooks, PanacheField, PanacheUniformBuffer

- `let u: BackdropUniforms` (Views/NowPlaying/BackdropEngine+DrawFrame.swift:8)
- `let pbuf: PanacheUniformBuffer` (Views/NowPlaying/BackdropEngine+DrawFrame.swift:9)
- `let instrumenting: Bool` (Views/NowPlaying/BackdropEngine+DrawFrame.swift:10)
- `let ovrSig: String` (Views/NowPlaying/BackdropEngine+DrawFrame.swift:11)
- `let dom: SIMD4<Float>` (Views/NowPlaying/BackdropEngine+DrawFrame.swift:12)
- `let coverSat: Float` (Views/NowPlaying/BackdropEngine+DrawFrame.swift:13)
- `let new: [MTLTexture]` (Views/NowPlaying/BackdropEngine+DrawFrame.swift:14)
- `let old: [MTLTexture]` (Views/NowPlaying/BackdropEngine+DrawFrame.swift:15)

### BackdropTextures (enum)

Declared: `Views/NowPlaying/AppleBackdropView.swift:4`

Used by 1 files: `Views/NowPlaying/BackdropEngine+ArtworkBlur.swift` 2

Uses: AppleBackdropView, ArtworkLoader, AudioEnvelope, BackdropRenderer, BackdropTuning, ImageKey, ImagePayload, ImageStore, Work

- `static func cached(_ name: String) -> [MTLTexture]?` (Views/NowPlaying/AppleBackdropView.swift:14)
- `static func put(_ textures: [MTLTexture], for name: String)` (Views/NowPlaying/AppleBackdropView.swift:18)

### BackdropTimingFunction (enum)

Declared: `Views/NowPlaying/BackdropTimingFunction.swift:6`

Used by 1 files: `Views/NowPlaying/BackdropTuning.swift` 1

Cases: linear, easeIn, easeOut, easeInEaseOut, smoothstep, custom

- `func eased(_ x: Float) -> Float` (Views/NowPlaying/BackdropTimingFunction.swift:39)

### BackdropTuning (enum)

Declared: `Views/NowPlaying/BackdropTuning.swift:8`

Used by 5 files: `App/BackroomApp.swift` 1, `Views/NowPlaying/AppleBackdropView.swift` 1, `Views/NowPlaying/BackdropEngine+ArtworkBlur.swift` 30, `Views/NowPlaying/BackdropEngine+Draw.swift` 1, `Views/NowPlaying/BackdropEngine+DrawFrame.swift` 35

Uses: BackdropTimingFunction, LaunchHooks

- `nonisolated(unsafe) static var panacheEnabled` (Views/NowPlaying/BackdropTuning.swift:15)
- `nonisolated(unsafe) static var panacheZeroInertLayerParams` (Views/NowPlaying/BackdropTuning.swift:18)
- `nonisolated(unsafe) static var panacheBgSpeed: Float` (Views/NowPlaying/BackdropTuning.swift:19)
- `nonisolated(unsafe) static var panacheBgFrequency: Float` (Views/NowPlaying/BackdropTuning.swift:20)
- `nonisolated(unsafe) static var panacheBgAmplitude: Float` (Views/NowPlaying/BackdropTuning.swift:21)
- `nonisolated(unsafe) static var panacheBgOffset: Float` (Views/NowPlaying/BackdropTuning.swift:22)
- `nonisolated(unsafe) static var panacheTopFade: Float` (Views/NowPlaying/BackdropTuning.swift:23)
- `nonisolated(unsafe) static var panacheTopFadeOffset: Float` (Views/NowPlaying/BackdropTuning.swift:24)
- `nonisolated(unsafe) static var panacheTopFadePower: Float` (Views/NowPlaying/BackdropTuning.swift:25)
- `nonisolated(unsafe) static var layerPeriods: [Float]` (Views/NowPlaying/BackdropTuning.swift:43)
- `nonisolated(unsafe) static var layerZooms: [Float]` (Views/NowPlaying/BackdropTuning.swift:74)
- `nonisolated(unsafe) static var layerWeights: [Float]` (Views/NowPlaying/BackdropTuning.swift:79)
- `nonisolated(unsafe) static var saturation: Float` (Views/NowPlaying/BackdropTuning.swift:93)
- `nonisolated(unsafe) static var whiteScrim: Float` (Views/NowPlaying/BackdropTuning.swift:102)
- `nonisolated(unsafe) static var blackScrim: Float` (Views/NowPlaying/BackdropTuning.swift:103)
- `nonisolated(unsafe) static var useSwappedWashReading: Bool` (Views/NowPlaying/BackdropTuning.swift:107)
- `nonisolated(unsafe) static var additiveComposite: Bool` (Views/NowPlaying/BackdropTuning.swift:113)
- `nonisolated(unsafe) static var additiveWeights: [Float]` (Views/NowPlaying/BackdropTuning.swift:114)
- `nonisolated(unsafe) static var fixedDt: Double` (Views/NowPlaying/BackdropTuning.swift:116)
- `nonisolated(unsafe) static var downsample: Float` (Views/NowPlaying/BackdropTuning.swift:117)
- `nonisolated(unsafe) static var blurAmountPortrait: Float` (Views/NowPlaying/BackdropTuning.swift:140)
- `nonisolated(unsafe) static var blurAmountLandscape: Float` (Views/NowPlaying/BackdropTuning.swift:141)
- `nonisolated(unsafe) static var blurNorm: Float` (Views/NowPlaying/BackdropTuning.swift:142)
- `static func blurSigma(rasterWidth: Int, rasterHeight: Int) -> Float` (Views/NowPlaying/BackdropTuning.swift:144)
- `nonisolated(unsafe) static var layerBlurRadii: [Float]` (Views/NowPlaying/BackdropTuning.swift:149)
- `nonisolated(unsafe) static var crossfadeDuration: Double` (Views/NowPlaying/BackdropTuning.swift:151)
- `nonisolated(unsafe) static var panPeriod: Float` (Views/NowPlaying/BackdropTuning.swift:153)
- `nonisolated(unsafe) static let panDisabled` (Views/NowPlaying/BackdropTuning.swift:168)
- `nonisolated(unsafe) static let bleedReferenceFill: Bool` (Views/NowPlaying/BackdropTuning.swift:194)
- `nonisolated(unsafe) static var layerCenters: [SIMD2<Float>]` (Views/NowPlaying/BackdropTuning.swift:216)
- `nonisolated(unsafe) static var layerDriftPhase: [Float]` (Views/NowPlaying/BackdropTuning.swift:224)
- `nonisolated(unsafe) static var layerDriftAmplitude: Float` (Views/NowPlaying/BackdropTuning.swift:225)
- `nonisolated(unsafe) static var spectrumPower: SIMD4<Float>` (Views/NowPlaying/BackdropTuning.swift:233)
- `nonisolated(unsafe) static var useLUT: Bool` (Views/NowPlaying/BackdropTuning.swift:248)
- `nonisolated(unsafe) static var blurMaskEnabled: Bool` (Views/NowPlaying/BackdropTuning.swift:260)
- `nonisolated(unsafe) static var blurMaskInverted: Bool` (Views/NowPlaying/BackdropTuning.swift:264)
- `nonisolated(unsafe) static var blurMaskMixScale: Float` (Views/NowPlaying/BackdropTuning.swift:266)
- `nonisolated(unsafe) static var variableBlurExtraScale: Float` (Views/NowPlaying/BackdropTuning.swift:281)
- `nonisolated(unsafe) static var paletteMinShare: Double` (Views/NowPlaying/BackdropTuning.swift:292)
- `nonisolated(unsafe) static var paletteVividMix: Float` (Views/NowPlaying/BackdropTuning.swift:302)
- `nonisolated(unsafe) static var paletteChromaFloor: Float` (Views/NowPlaying/BackdropTuning.swift:308)
- `nonisolated(unsafe) static var paletteChromaMaxBoost: Float` (Views/NowPlaying/BackdropTuning.swift:310)
- `nonisolated(unsafe) static var treatmentEnabled: Bool` (Views/NowPlaying/BackdropTuning.swift:320)
- `nonisolated(unsafe) static var treatmentIntensity: Float` (Views/NowPlaying/BackdropTuning.swift:323)
- `nonisolated(unsafe) static var treatmentVibrancy: Float` (Views/NowPlaying/BackdropTuning.swift:360)
- `nonisolated(unsafe) static var treatmentCurve: Float` (Views/NowPlaying/BackdropTuning.swift:379)
- `nonisolated(unsafe) static var treatmentRamp: Float` (Views/NowPlaying/BackdropTuning.swift:383)
- `static func treatmentIntensityTarget(forLuminance lum: Float) -> Float` (Views/NowPlaying/BackdropTuning.swift:395)
- `nonisolated(unsafe) static var crossfadeTimingFunction: BackdropTimingFunction` (Views/NowPlaying/BackdropTuning.swift:426)
- `nonisolated(unsafe) static var scrimMaxOpacity: Float` (Views/NowPlaying/BackdropTuning.swift:445)
- `nonisolated(unsafe) static var scrimVignette: Float` (Views/NowPlaying/BackdropTuning.swift:451)
- `nonisolated(unsafe) static var scrimLightensDarkArtwork: Bool` (Views/NowPlaying/BackdropTuning.swift:461)
- `nonisolated(unsafe) static var treatmentMonochrome: Float` (Views/NowPlaying/BackdropTuning.swift:483)
- `nonisolated(unsafe) static var treatmentMapRange: Float` (Views/NowPlaying/BackdropTuning.swift:510)
- `nonisolated(unsafe) static var treatmentColorRange: SIMD2<Float>` (Views/NowPlaying/BackdropTuning.swift:522)
- `static func scrimOpacities(forLuminance lum: Float) -> (lighten: Float, darken: Float)` (Views/NowPlaying/BackdropTuning.swift:524)
- `static func validateArtworkAnalysis(width: Int, height: Int, luminance: Double) throws -> Float` (Views/NowPlaying/BackdropTuning.swift:570)

### BackdropTuning.BackdropTreatmentError (enum)

Declared: `Views/NowPlaying/BackdropTuning.swift:551`

Used by 1 files: `Views/NowPlaying/BackdropEngine+ArtworkBlur.swift` 2

Uses: BackdropTimingFunction, LaunchHooks

Cases: noImage, invalidImageSize, impossibleAverageLuminance

- `var description: String` (Views/NowPlaying/BackdropTuning.swift:557)

### BackdropUniforms (struct)

Declared: `Views/NowPlaying/BackdropEngine.swift:13`

Used by 2 files: `Views/NowPlaying/BackdropEngine+Draw.swift` 5, `Views/NowPlaying/BackdropEngine+DrawFrame.swift` 2

Uses: AudioEnvelope, BackdropBlurMask, BackdropRenderer, Locked, MaskedBlurParams, PanacheDirect

- `var time: Float` (Views/NowPlaying/BackdropEngine.swift:14)
- `var pan: SIMD2<Float>` (Views/NowPlaying/BackdropEngine.swift:15)
- `var transition: Float` (Views/NowPlaying/BackdropEngine.swift:16)
- `var saturation: Float` (Views/NowPlaying/BackdropEngine.swift:17)
- `var whiteScrim: Float` (Views/NowPlaying/BackdropEngine.swift:18)
- `var blackScrim: Float` (Views/NowPlaying/BackdropEngine.swift:19)
- `var spectrum: SIMD4<Float>` (Views/NowPlaying/BackdropEngine.swift:20)
- `var layerPeriod: SIMD4<Float>` (Views/NowPlaying/BackdropEngine.swift:21)
- `var layerZoom: SIMD4<Float>` (Views/NowPlaying/BackdropEngine.swift:22)
- `var layerWeight: SIMD4<Float>` (Views/NowPlaying/BackdropEngine.swift:23)
- `var aspect: Float` (Views/NowPlaying/BackdropEngine.swift:24)
- `var addMode: Float` (Views/NowPlaying/BackdropEngine.swift:25)
- `var pinchMix: Float` (Views/NowPlaying/BackdropEngine.swift:26)
- `var pinchRect: SIMD4<Float>` (Views/NowPlaying/BackdropEngine.swift:27)
- `var layerCenterA: SIMD4<Float>` (Views/NowPlaying/BackdropEngine.swift:28)
- `var layerCenterB: SIMD4<Float>` (Views/NowPlaying/BackdropEngine.swift:29)
- `var useLUT: Float` (Views/NowPlaying/BackdropEngine.swift:30)
- `var treatmentIntensity: Float` (Views/NowPlaying/BackdropEngine.swift:32)
- `var treatmentVibrancy: Float` (Views/NowPlaying/BackdropEngine.swift:33)
- `var treatmentCurve: Float` (Views/NowPlaying/BackdropEngine.swift:34)
- `var lighteningScrim: Float` (Views/NowPlaying/BackdropEngine.swift:36)
- `var darkeningScrim: Float` (Views/NowPlaying/BackdropEngine.swift:37)
- `var scrimVignette: Float` (Views/NowPlaying/BackdropEngine.swift:38)
- `var artworkMean: SIMD4<Float>` (Views/NowPlaying/BackdropEngine.swift:40)
- `var treatmentMonochrome: Float` (Views/NowPlaying/BackdropEngine.swift:41)
- `var treatmentMapRange: Float` (Views/NowPlaying/BackdropEngine.swift:42)
- `var colorRangeLo: Float` (Views/NowPlaying/BackdropEngine.swift:44)
- `var colorRangeHi: Float` (Views/NowPlaying/BackdropEngine.swift:45)

### ChoreographedBackdrop (struct)

Declared: `Views/NowPlaying/ChoreographedBackdrop.swift:12`

Used by 2 files: `Views/NowPlaying/NowPlayingView.swift` 1, `Views/NowPlaying/PopupTransition+Tick.swift` 1

Uses: AnimatedArtworkBackground, PopupTransitionProgress, TrailingSwipeMarker.View

- `let artworkURL: URL?` (Views/NowPlaying/ChoreographedBackdrop.swift:13)
- `let fallbackName: String` (Views/NowPlaying/ChoreographedBackdrop.swift:14)
- `let audioFileURL: URL?` (Views/NowPlaying/ChoreographedBackdrop.swift:15)
- `let isPlaying: Bool` (Views/NowPlaying/ChoreographedBackdrop.swift:16)
- `let isOpen: Bool` (Views/NowPlaying/ChoreographedBackdrop.swift:17)
- `var body: some View` (Views/NowPlaying/ChoreographedBackdrop.swift:21)
- `static func openBlurOpacity(_ p: CGFloat) -> CGFloat` (Views/NowPlaying/ChoreographedBackdrop.swift:89)
- `static func dismissBlurOpacity(_ p: CGFloat) -> CGFloat` (Views/NowPlaying/ChoreographedBackdrop.swift:111)

### CleanSongSheet (struct)

Declared: `Views/NowPlaying/CleanSongSheet.swift:3`

Used by 1 files: `Views/NowPlaying/NowPlayingView.swift` 1

Uses: CleanAccess, CleanJobs, CleanLibrary, CleanRecord, CleanRun, CleanStep, CleanStepState, CleanText, Design, Design.Space, DownloadRing, ExplicitBadge, LibraryState, MediaItem, MusicBackend, SheetBottomStack, SongLength, TrailingSwipeMarker.View, UnlockSheet

- `let track: MediaItem` (Views/NowPlaying/CleanSongSheet.swift:4)
- `var body: some View` (Views/NowPlaying/CleanSongSheet.swift:13)

### DimPressStyle (struct)

Declared: `Views/NowPlaying/PressStyles.swift:35`

Used by 1 files: `Views/NowPlaying/NowPlayingView+BottomRow.swift` 3

Uses: Design, PlayCirclePressStyle, PlayerGlass, TrailingSwipeMarker.View

- `static let pressedOpacity` (Views/NowPlaying/PressStyles.swift:36)
- `func makeBody(configuration: Configuration) -> some View` (Views/NowPlaying/PressStyles.swift:37)

### DotMenuButton (struct)

Declared: `Views/NowPlaying/PlaybackMenuContent.swift:56`

Used by 2 files: `Views/MCUIHost/BackroomAccessories.swift` 1, `Views/NowPlaying/NowPlayingView+TitleActions.swift` 1

Uses: AccessoryCircle, AddToPlaylist, Design, Design.Control, Design.TextSize, FavoriteSymbol, LibraryState, MediaItem, MenuSlidersView, MiniBarMenu, ModSettings, MusicBackend, PlaybackCoordinator, PlayerDotMenuButton, SearchService.Section, ShareKit, SliderMenuBuilder, SpeedPitchMenuContent, TapMenuButton, TrackInfoPopoverView, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View

- `var favorited: Bool` (Views/NowPlaying/PlaybackMenuContent.swift:57)
- `var enabled: Bool` (Views/NowPlaying/PlaybackMenuContent.swift:58)
- `var onToggleFavorite: () -> Void` (Views/NowPlaying/PlaybackMenuContent.swift:59)
- `var onAddToPlaylist: () -> Void` (Views/NowPlaying/PlaybackMenuContent.swift:60)
- `var onTrackInfo: () -> Void` (Views/NowPlaying/PlaybackMenuContent.swift:61)
- `var plain` (Views/NowPlaying/PlaybackMenuContent.swift:63)
- `var track: MediaItem?` (Views/NowPlaying/PlaybackMenuContent.swift:65)
- `var navRows: (() -> [UIMenuElement])?` (Views/NowPlaying/PlaybackMenuContent.swift:67)
- `func makeUIView(context: Context) -> UIButton` (Views/NowPlaying/PlaybackMenuContent.swift:69)
- `func updateUIView(_ button: UIButton, context: Context)` (Views/NowPlaying/PlaybackMenuContent.swift:90)
- `func makeCoordinator() -> Coordinator` (Views/NowPlaying/PlaybackMenuContent.swift:101)

### DotMenuButton.Coordinator (class)

Declared: `Views/NowPlaying/PlaybackMenuContent.swift:110`

Used by: not traced (another type has the same name).

Uses: AccessoryCircle, AddToPlaylist, Design, Design.Control, Design.TextSize, FavoriteSymbol, LibraryState, MediaItem, MenuSlidersView, MiniBarMenu, ModSettings, MusicBackend, PlaybackCoordinator, PlayerDotMenuButton, SearchService.Section, ShareKit, SliderMenuBuilder, SpeedPitchMenuContent, TapMenuButton, TrackInfoPopoverView, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View

- `var favorited: Bool` (Views/NowPlaying/PlaybackMenuContent.swift:111)
- `var onToggleFavorite: () -> Void` (Views/NowPlaying/PlaybackMenuContent.swift:112)
- `var onAddToPlaylist: () -> Void` (Views/NowPlaying/PlaybackMenuContent.swift:113)
- `var onTrackInfo: () -> Void` (Views/NowPlaying/PlaybackMenuContent.swift:114)
- `var track: MediaItem?` (Views/NowPlaying/PlaybackMenuContent.swift:115)
- `var navRows: (() -> [UIMenuElement])?` (Views/NowPlaying/PlaybackMenuContent.swift:116)
- `init(favorited: Bool, onToggleFavorite: () -> Void, onAddToPlaylist: () -> Void, onTrackInfo: () -> Void)` (Views/NowPlaying/PlaybackMenuContent.swift:117)
- `func children() -> [UIMenuElement]` (Views/NowPlaying/PlaybackMenuContent.swift:123)

### FlightFramePump (class)

Declared: `Views/NowPlaying/FlightVideo.swift:139`

Used by: no other file.

Uses: AMRFlightCover, Covers, FlightVideoPrewarm, FlightVideoView, FrameVideoSource, MusicBackend, PopupTransitionProgress, Work

- `init(layer: CALayer, source: FrameVideoSource)` (Views/NowPlaying/FlightVideo.swift:144)
- `func stop()` (Views/NowPlaying/FlightVideo.swift:162)

### FlightVideoPrewarm (class)

Declared: `Views/NowPlaying/FlightVideo.swift:8`

Used by: no other file.

Uses: AMRFlightCover, Covers, FlightFramePump, FlightVideoView, FrameVideoSource, MusicBackend, PopupTransitionProgress, Work

- `static let shared` (Views/NowPlaying/FlightVideo.swift:9)
- `func prepare(_ url: URL?)` (Views/NowPlaying/FlightVideo.swift:15)
- `func player(for url: URL) -> AVPlayer` (Views/NowPlaying/FlightVideo.swift:37)

### FlightVideoView (class)

Declared: `Views/NowPlaying/FlightVideo.swift:44`

Used by 1 files: `Views/NowPlaying/NativeMorphDriver.swift` 2

Uses: AMRFlightCover, Covers, FlightFramePump, FlightVideoPrewarm, FrameVideoSource, MusicBackend, PopupTransitionProgress, Work

- `override class var layerClass: AnyClass` (Views/NowPlaying/FlightVideo.swift:45)
- `init(url: URL, startAt: CMTime? = nil)` (Views/NowPlaying/FlightVideo.swift:49)
- `required init?(coder: NSCoder)` (Views/NowPlaying/FlightVideo.swift:59)

### GlassMorph (enum)

Declared: `Views/NowPlaying/GlassMorph.swift:24`

Used by 4 files: `Views/NowPlaying/ArtMorphController.swift` 2, `Views/NowPlaying/NativeMorphDriver.swift` 2, `Views/NowPlaying/SharedGlassController+Apply.swift` 13, `Views/NowPlaying/SharedGlassController+Debug.swift` 2

Uses: Design

- `static func shaped(_ p: CGFloat, dismissing: Bool) -> CGFloat` (Views/NowPlaying/GlassMorph.swift:25)
- `static func radius(_ p: CGFloat, dismissing: Bool) -> CGFloat` (Views/NowPlaying/GlassMorph.swift:39)
- `static func radius(shaped s: CGFloat) -> CGFloat` (Views/NowPlaying/GlassMorph.swift:44)
- `static let dismissBoxBarHeights: CGFloat` (Views/NowPlaying/GlassMorph.swift:64)
- `static let dismissOvershoot: CGFloat` (Views/NowPlaying/GlassMorph.swift:114)
- `static let dismissOvershootTail: CGFloat` (Views/NowPlaying/GlassMorph.swift:119)
- `static let widthCollapseDoneScreenH: CGFloat` (Views/NowPlaying/GlassMorph.swift:136)
- `static func landing(_ p: CGFloat) -> CGFloat` (Views/NowPlaying/GlassMorph.swift:144)
- `static let dismissSettleEnd: CGFloat` (Views/NowPlaying/GlassMorph.swift:159)
- `static func settleX(_ p: CGFloat) -> CGFloat` (Views/NowPlaying/GlassMorph.swift:164)
- `static func stretch(_ p: CGFloat) -> CGFloat` (Views/NowPlaying/GlassMorph.swift:178)
- `static let dismissThrow: CGFloat` (Views/NowPlaying/GlassMorph.swift:190)
- `static func barThrow(_ p: CGFloat) -> CGFloat` (Views/NowPlaying/GlassMorph.swift:207)
- `static func widthKick(_ p: CGFloat) -> CGFloat` (Views/NowPlaying/GlassMorph.swift:216)
- `static func boxMix(_ p: CGFloat) -> CGFloat` (Views/NowPlaying/GlassMorph.swift:232)
- `static func overreach(_ p: CGFloat) -> CGFloat` (Views/NowPlaying/GlassMorph.swift:272)
- `static let containerRim: CGFloat` (Views/NowPlaying/GlassMorph.swift:290)
- `static let artContainMargin: CGFloat` (Views/NowPlaying/GlassMorph.swift:299)

### HiddenDuringTransition (struct)

Declared: `Views/NowPlaying/TransitionVisibility.swift:6`

Used by: no other file.

Uses: HiddenPastDismissLanding, PopupTransitionProgress, TrailingSwipeMarker.View

- `func body(content: Content) -> some View` (Views/NowPlaying/TransitionVisibility.swift:9)

### HiddenPastDismissLanding (struct)

Declared: `Views/NowPlaying/TransitionVisibility.swift:33`

Used by: no other file.

Uses: HiddenDuringTransition, PopupTransitionProgress, TrailingSwipeMarker.View

- `func body(content: Content) -> some View` (Views/NowPlaying/TransitionVisibility.swift:36)

### LNPopupSkipGate (class)

Declared: `Views/NowPlaying/LNPopupSkipInstaller.swift:26`

Used by 5 files: `App/ContentView.swift` 1, `Debug/LaunchHooks.swift` 1, `Views/NowPlaying/NativeNowPlaying.swift` 6, `Views/NowPlaying/NowPlayingHost.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 2

Uses: AppRouter, PopupCloseProbe, SkipAnchorView, SkipDragRecognizer, SkipSwipeAnchor, SkipSwipeZone, SkipTapTarget, SongComments, SongShown, SwipeArmDirection, SwipePreview, TouchLog

- `var isEnabled` (Views/NowPlaying/LNPopupSkipInstaller.swift:27)
- `var tapRects: [SkipTapTarget: CGRect]` (Views/NowPlaying/LNPopupSkipInstaller.swift:28)
- `var scrubberTop: CGFloat?` (Views/NowPlaying/LNPopupSkipInstaller.swift:29)
- `func passesThrough(_ windowPoint: CGPoint) -> Bool` (Views/NowPlaying/LNPopupSkipInstaller.swift:31)
- `static let swipeBandBottom: CGFloat` (Views/NowPlaying/LNPopupSkipInstaller.swift:35)
- `static let artBandBottom: CGFloat` (Views/NowPlaying/LNPopupSkipInstaller.swift:37)
- `static let titleBandRight: CGFloat` (Views/NowPlaying/LNPopupSkipInstaller.swift:40)
- `var dragX: CGFloat` (Views/NowPlaying/LNPopupSkipInstaller.swift:42)
- `var dragging` (Views/NowPlaying/LNPopupSkipInstaller.swift:43)
- `var dragDirection: SwipeArmDirection?` (Views/NowPlaying/LNPopupSkipInstaller.swift:46)
- `var lastArmedDirection: SwipeArmDirection?` (Views/NowPlaying/LNPopupSkipInstaller.swift:50)
- `var commitToken` (Views/NowPlaying/LNPopupSkipInstaller.swift:52)
- `static let armDistance: CGFloat` (Views/NowPlaying/LNPopupSkipInstaller.swift:55)
- `static let slideDistance: CGFloat` (Views/NowPlaying/LNPopupSkipInstaller.swift:57)

### LaunchSwitch (struct)

Declared: `Views/NowPlaying/NowPlayingHost.swift:3`

Used by: no other file.

Uses: LNPopupSkipGate, MCUIMount, NowPlayingHost, NowPlayingHostMount, PlaybackCoordinator, TrailingSwipeMarker.View

- `let environmentKey: String?` (Views/NowPlaying/NowPlayingHost.swift:4)
- `let defaultsKey: String` (Views/NowPlaying/NowPlayingHost.swift:5)
- `func read() -> String?` (Views/NowPlaying/NowPlayingHost.swift:7)

### ListFadeMask (struct)

Declared: `Views/NowPlaying/ListFadeMask.swift:9`

Used by 6 files: `Views/Lyrics/LyricsPane.swift` 1, `Views/Lyrics/LyricsPopovers.swift` 1, `Views/NowPlaying/QueueListView.swift` 3, `Views/NowPlaying/SongCommentsViews.swift` 1, `Views/QueueTab/DuplicatesView.swift` 1, `Views/Search/SearchView+ResultsList.swift` 1

Uses: Design, TrailingSwipeMarker.View

- `let atTop: Bool` (Views/NowPlaying/ListFadeMask.swift:10)
- `let atBottom: Bool` (Views/NowPlaying/ListFadeMask.swift:11)
- `var body: some View` (Views/NowPlaying/ListFadeMask.swift:13)

### MarqueeText (struct)

Declared: `Views/NowPlaying/MarqueeText.swift:12`

Used by 2 files: `Views/Library/LibraryListsView.swift` 1, `Views/NowPlaying/NowPlayingView+Title.swift` 4

Uses: Design, MarqueeWidthKey, TrailingFade, TrailingSwipeMarker.View

- `let text: String` (Views/NowPlaying/MarqueeText.swift:13)
- `let size: CGFloat` (Views/NowPlaying/MarqueeText.swift:14)
- `let weight: Font.Weight` (Views/NowPlaying/MarqueeText.swift:15)
- `let color: Color` (Views/NowPlaying/MarqueeText.swift:16)
- `var restInset: CGFloat` (Views/NowPlaying/MarqueeText.swift:17)
- `var visibleWidth: CGFloat` (Views/NowPlaying/MarqueeText.swift:18)
- `var delay: TimeInterval` (Views/NowPlaying/MarqueeText.swift:19)
- `var repeatDelay: TimeInterval?` (Views/NowPlaying/MarqueeText.swift:20)
- `var edgeFade: CGFloat` (Views/NowPlaying/MarqueeText.swift:23)
- `var resetTrigger: Bool` (Views/NowPlaying/MarqueeText.swift:24)
- `var body: some View` (Views/NowPlaying/MarqueeText.swift:33)

### MarqueeWidthKey (struct)

Declared: `Views/NowPlaying/MarqueeText.swift:108`

Used by 1 files: `Views/Library/LibraryListsView.swift` 1

Uses: Design, MarqueeText, TrailingFade, TrailingSwipeMarker.View

- `static let defaultValue: CGFloat` (Views/NowPlaying/MarqueeText.swift:109)
- `static func reduce(value: inout CGFloat, nextValue: () -> CGFloat)` (Views/NowPlaying/MarqueeText.swift:110)

### MaskedBlurParams (struct)

Declared: `Views/NowPlaying/BackdropEngine.swift:7`

Used by 1 files: `Views/NowPlaying/BackdropEngine+ArtworkBlur.swift` 2

Uses: AudioEnvelope, BackdropBlurMask, BackdropRenderer, BackdropUniforms, Locked, PanacheDirect

- `var invert: Float` (Views/NowPlaying/BackdropEngine.swift:8)
- `var mixScale: Float` (Views/NowPlaying/BackdropEngine.swift:9)

### MenuSlidersView (class)

Declared: `Views/NowPlaying/PlaybackMenuContent.swift:323`

Used by: no other file.

Uses: AccessoryCircle, AddToPlaylist, Design, Design.Control, Design.TextSize, DotMenuButton, FavoriteSymbol, LibraryState, MediaItem, MiniBarMenu, ModSettings, MusicBackend, PlaybackCoordinator, PlayerDotMenuButton, SearchService.Section, ShareKit, SliderMenuBuilder, SpeedPitchMenuContent, TapMenuButton, TrackInfoPopoverView, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View

- `override init(frame: CGRect)` (Views/NowPlaying/PlaybackMenuContent.swift:332)
- `required init?(coder: NSCoder)` (Views/NowPlaying/PlaybackMenuContent.swift:372)

### MiniBarLoading (enum)

Declared: `Views/NowPlaying/PopupBar.swift:65`

Used by 1 files: `App/ContentView.swift` 1

Uses: Design, Design.Control, Design.Space, MediaItem, MiniBarSlide, PlaybackClock, PlaybackCoordinator, PlaybackRules, PopupBarMinimizationWatch, PopupBarProgressSink, PopupBarTransport, TouchLog, TrailingSwipeMarker.View

- `static func install(on bar: LNPopupBar)` (Views/NowPlaying/PopupBar.swift:68)

### MiniBarMenu (class)

Declared: `Views/NowPlaying/PlaybackMenuContent.swift:261`

Used by 2 files: `App/ContentView.swift` 1, `Views/MCUIHost/BackroomController.swift` 2

Uses: AccessoryCircle, AddToPlaylist, Design, Design.Control, Design.TextSize, DotMenuButton, FavoriteSymbol, LibraryState, MediaItem, MenuSlidersView, ModSettings, MusicBackend, PlaybackCoordinator, PlayerDotMenuButton, SearchService.Section, ShareKit, SliderMenuBuilder, SpeedPitchMenuContent, TapMenuButton, TrackInfoPopoverView, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View

- `static let shared` (Views/NowPlaying/PlaybackMenuContent.swift:262)
- `init(player: PlaybackCoordinator)` (Views/NowPlaying/PlaybackMenuContent.swift:266)
- `static func install(on bar: UIView)` (Views/NowPlaying/PlaybackMenuContent.swift:270)
- `func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configurationForMenuAtLocation location: CGPoint) -> UIContextMenuConfiguration?` (Views/NowPlaying/PlaybackMenuContent.swift:275)

### MiniBarSlide (enum)

Declared: `Views/NowPlaying/PopupBar.swift:83`

Used by 2 files: `App/ContentView.swift` 1, `Backend/Playback/StartPlayback.swift` 1

Uses: Design, Design.Control, Design.Space, MediaItem, MiniBarLoading, PlaybackClock, PlaybackCoordinator, PlaybackRules, PopupBarMinimizationWatch, PopupBarProgressSink, PopupBarTransport, TouchLog, TrailingSwipeMarker.View

- `static func install(on bar: LNPopupBar)` (Views/NowPlaying/PopupBar.swift:86)
- `static func arm(for item: MediaItem, in list: [MediaItem], player: PlaybackCoordinator)` (Views/NowPlaying/PopupBar.swift:90)

### MiniPlayerSlot (struct)

Declared: `Views/NowPlaying/NativeNowPlaying.swift:505`

Used by: no other file.

Uses: AlbumPresentation, ContentView, Design, Design.Control, Design.Space, Design.TextSize, LNPopupSkipGate, LibraryState, MiniPlayerSlotController, NativeMiniPlayer, NativeMiniPlayerAccessory, NativeMorph, NativeMorphState, NativeNowPlayingPresenter, NativePlayerStyle, NativeTransitionPhase, NowPlayingAnimationController, NowPlayingHost, NowPlayingScreen, NowPlayingView, PlayHistory, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

- `let player: PlaybackCoordinator` (Views/NowPlaying/NativeNowPlaying.swift:506)
- `let skipGate: LNPopupSkipGate` (Views/NowPlaying/NativeNowPlaying.swift:507)
- `func makeUIViewController(context: Context) -> MiniPlayerSlotController` (Views/NowPlaying/NativeNowPlaying.swift:509)
- `func updateUIViewController(_ vc: MiniPlayerSlotController, context: Context)` (Views/NowPlaying/NativeNowPlaying.swift:514)

### MiniPlayerSlotController (class)

Declared: `Views/NowPlaying/NativeNowPlaying.swift:517`

Used by: no other file.

Uses: AlbumPresentation, ContentView, Design, Design.Control, Design.Space, Design.TextSize, LNPopupSkipGate, LibraryState, MiniPlayerSlot, NativeMiniPlayer, NativeMiniPlayerAccessory, NativeMorph, NativeMorphState, NativeNowPlayingPresenter, NativePlayerStyle, NativeTransitionPhase, NowPlayingAnimationController, NowPlayingHost, NowPlayingScreen, NowPlayingView, PlayHistory, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

- `override func viewDidLayoutSubviews()` (Views/NowPlaying/NativeNowPlaying.swift:518)

### MusicVideoScreen (enum)

Declared: `Views/NowPlaying/MusicVideoScreen.swift:8`

Used by 2 files: `Views/NowPlaying/NowPlayingView+ArtFlight.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 1

Uses: TopController

- `static func open(_ player: AVPlayer)` (Views/NowPlaying/MusicVideoScreen.swift:11)
- `static func follow(_ player: AVPlayer?)` (Views/NowPlaying/MusicVideoScreen.swift:22)

### NativeBackdrop (enum)

Declared: `Views/NowPlaying/NativeBackdrop.swift:11`

Used by 2 files: `Backend/Playback/PlaybackCoordinator+Preload.swift` 1, `Views/NowPlaying/AnimatedArtworkBackground.swift` 1

Uses: AppleBackdropView, AppleEffectOverlay, AppleEffectOverlay.V, BackdropDump, Design, LaunchHooks, NativeBackdropView, PrivateSymbol, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `static let available: Bool` (Views/NowPlaying/NativeBackdrop.swift:12)
- `static let hasIntensity: Bool` (Views/NowPlaying/NativeBackdrop.swift:25)
- `static func make(_ image: UIImage?) -> AnyView` (Views/NowPlaying/NativeBackdrop.swift:41)

### NativeBackdropView (struct)

Declared: `Views/NowPlaying/NativeBackdrop.swift:67`

Used by 1 files: `Views/NowPlaying/AnimatedArtworkBackground.swift` 1

Uses: AppleBackdropView, AppleEffectOverlay, AppleEffectOverlay.V, BackdropDump, Design, LaunchHooks, NativeBackdrop, PrivateSymbol, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `let artworkURL: URL?` (Views/NowPlaying/NativeBackdrop.swift:68)
- `let fallbackName: String` (Views/NowPlaying/NativeBackdrop.swift:69)
- `var body: some View` (Views/NowPlaying/NativeBackdrop.swift:72)

### NativeMiniPlayer (struct)

Declared: `Views/NowPlaying/NativeNowPlaying.swift:36`

Used by: no other file.

Uses: AlbumPresentation, ContentView, Design, Design.Control, Design.Space, Design.TextSize, LNPopupSkipGate, LibraryState, MiniPlayerSlot, MiniPlayerSlotController, NativeMiniPlayerAccessory, NativeMorph, NativeMorphState, NativeNowPlayingPresenter, NativePlayerStyle, NativeTransitionPhase, NowPlayingAnimationController, NowPlayingHost, NowPlayingScreen, NowPlayingView, PlayHistory, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

- `var player: PlaybackCoordinator` (Views/NowPlaying/NativeNowPlaying.swift:37)
- `var onExpand: () -> Void` (Views/NowPlaying/NativeNowPlaying.swift:38)
- `let morph: NativeMorph` (Views/NowPlaying/NativeNowPlaying.swift:39)
- `static let artSide: CGFloat` (Views/NowPlaying/NativeNowPlaying.swift:45)
- `static let buttonFont` (Views/NowPlaying/NativeNowPlaying.swift:48)
- `var body: some View` (Views/NowPlaying/NativeNowPlaying.swift:50)

### NativeMiniPlayerAccessory (struct)

Declared: `Views/NowPlaying/NativeNowPlaying.swift:105`

Used by 1 files: `App/ContentView.swift` 1

Uses: AlbumPresentation, ContentView, Design, Design.Control, Design.Space, Design.TextSize, LNPopupSkipGate, LibraryState, MiniPlayerSlot, MiniPlayerSlotController, NativeMiniPlayer, NativeMorph, NativeMorphState, NativeNowPlayingPresenter, NativePlayerStyle, NativeTransitionPhase, NowPlayingAnimationController, NowPlayingHost, NowPlayingScreen, NowPlayingView, PlayHistory, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

- `let enabled: Bool` (Views/NowPlaying/NativeNowPlaying.swift:106)
- `var player: PlaybackCoordinator` (Views/NowPlaying/NativeNowPlaying.swift:107)
- `let skipGate: LNPopupSkipGate` (Views/NowPlaying/NativeNowPlaying.swift:108)
- `func body(content: Content) -> some View` (Views/NowPlaying/NativeNowPlaying.swift:110)

### NativeMorph (struct)

Declared: `Views/NowPlaying/NativeNowPlaying.swift:23`

Used by 1 files: `Views/NowPlaying/NowPlayingView+Art.swift` 2

Uses: AlbumPresentation, ContentView, Design, Design.Control, Design.Space, Design.TextSize, LNPopupSkipGate, LibraryState, MiniPlayerSlot, MiniPlayerSlotController, NativeMiniPlayer, NativeMiniPlayerAccessory, NativeMorphState, NativeNowPlayingPresenter, NativePlayerStyle, NativeTransitionPhase, NowPlayingAnimationController, NowPlayingHost, NowPlayingScreen, NowPlayingView, PlayHistory, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

- `static let artID` (Views/NowPlaying/NativeNowPlaying.swift:24)
- `let namespace: Namespace.ID` (Views/NowPlaying/NativeNowPlaying.swift:25)
- `let state: NativeMorphState` (Views/NowPlaying/NativeNowPlaying.swift:26)

### NativeMorphDriver (class)

Declared: `Views/NowPlaying/NativeMorphDriver.swift:34`

Used by 4 files: `Views/NowPlaying/PopupTransition+EarlyAnnounce.swift` 1, `Views/NowPlaying/PopupTransition+Morph.swift` 4, `Views/NowPlaying/PopupTransition+Tick.swift` 4, `Views/NowPlaying/SharedGlassController+Apply.swift` 1

Uses: ArtMorphController, Covers, Design, Design.Shared, FlightVideoView, GlassMorph, LaunchHooks, MusicBackend, PopupTransitionProgress, SharedGlassController

- `static var artActiveThisFlight: Bool` (Views/NowPlaying/NativeMorphDriver.swift:93)
- `static var glassActiveThisFlight: Bool` (Views/NowPlaying/NativeMorphDriver.swift:94)
- `static var activeThisFlight: Bool` (Views/NowPlaying/NativeMorphDriver.swift:97)
- `static func isEnabled() -> Bool` (Views/NowPlaying/NativeMorphDriver.swift:112)
- `nonisolated(unsafe) static let zoomOpenEnabled: Bool` (Views/NowPlaying/NativeMorphDriver.swift:155)
- `static func prepareCancelOpen()` (Views/NowPlaying/NativeMorphDriver.swift:303)
- `static func setFlightVelocity(_ velocity: CGFloat)` (Views/NowPlaying/NativeMorphDriver.swift:309)
- `static func setFlightDuration(_ duration: TimeInterval)` (Views/NowPlaying/NativeMorphDriver.swift:313)
- `static func noteAnnounce(opening: Bool, nativeArt: Bool, nativeGlass: Bool)` (Views/NowPlaying/NativeMorphDriver.swift:322)
- `static func begin(opening: Bool, interactive: Bool)` (Views/NowPlaying/NativeMorphDriver.swift:329)
- `static func animate()` (Views/NowPlaying/NativeMorphDriver.swift:496)
- `static func finish(completed: Bool)` (Views/NowPlaying/NativeMorphDriver.swift:587)
- `static func retireArtOverlay()` (Views/NowPlaying/NativeMorphDriver.swift:658)
- `static func retireStaleOverlay(maxAge: CFTimeInterval = 3)` (Views/NowPlaying/NativeMorphDriver.swift:677)
- `static let closeTopDuration: TimeInterval` (Views/NowPlaying/NativeMorphDriver.swift:755)
- `static let closeTopBounce: CGFloat` (Views/NowPlaying/NativeMorphDriver.swift:756)
- `static let closeSizeDuration: TimeInterval` (Views/NowPlaying/NativeMorphDriver.swift:757)
- `static let closeSizeBounce: CGFloat` (Views/NowPlaying/NativeMorphDriver.swift:758)

### NativeMorphState (class)

Declared: `Views/NowPlaying/NativeNowPlaying.swift:13`

Used by: no other file.

Uses: AlbumPresentation, ContentView, Design, Design.Control, Design.Space, Design.TextSize, LNPopupSkipGate, LibraryState, MiniPlayerSlot, MiniPlayerSlotController, NativeMiniPlayer, NativeMiniPlayerAccessory, NativeMorph, NativeNowPlayingPresenter, NativePlayerStyle, NativeTransitionPhase, NowPlayingAnimationController, NowPlayingHost, NowPlayingScreen, NowPlayingView, PlayHistory, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

- `var style: NativePlayerStyle` (Views/NowPlaying/NativeNowPlaying.swift:14)
- `var phase: NativeTransitionPhase` (Views/NowPlaying/NativeNowPlaying.swift:15)
- `var miniHeight: CGFloat` (Views/NowPlaying/NativeNowPlaying.swift:17)
- `var backdropRuns: Bool` (Views/NowPlaying/NativeNowPlaying.swift:19)

### NativeNowPlayingPresenter (class)

Declared: `Views/NowPlaying/NativeNowPlaying.swift:288`

Used by 2 files: `Debug/LaunchHooks.swift` 2, `Views/Library/LibraryJump.swift` 1

Uses: AlbumPresentation, ContentView, Design, Design.Control, Design.Space, Design.TextSize, LNPopupSkipGate, LibraryState, MiniPlayerSlot, MiniPlayerSlotController, NativeMiniPlayer, NativeMiniPlayerAccessory, NativeMorph, NativeMorphState, NativePlayerStyle, NativeTransitionPhase, NowPlayingAnimationController, NowPlayingHost, NowPlayingScreen, NowPlayingView, PlayHistory, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

- `static let shared` (Views/NowPlaying/NativeNowPlaying.swift:290)
- `var miniPlayerView: UIView?` (Views/NowPlaying/NativeNowPlaying.swift:296)
- `let morph` (Views/NowPlaying/NativeNowPlaying.swift:298)
- `func installSlot(_ vc: UIViewController, player: PlaybackCoordinator, skipGate: LNPopupSkipGate)` (Views/NowPlaying/NativeNowPlaying.swift:300)
- `func moveHostIntoSheet()` (Views/NowPlaying/NativeNowPlaying.swift:335)
- `func dropSafeArea()` (Views/NowPlaying/NativeNowPlaying.swift:342)
- `func expand(player: PlaybackCoordinator, skipGate: LNPopupSkipGate)` (Views/NowPlaying/NativeNowPlaying.swift:349)
- `func hideAccessoryBackground()` (Views/NowPlaying/NativeNowPlaying.swift:400)
- `func restoreAccessoryBackground()` (Views/NowPlaying/NativeNowPlaying.swift:414)
- `func collapse()` (Views/NowPlaying/NativeNowPlaying.swift:446)
- `func presentationControllerWillDismiss(_ pc: UIPresentationController)` (Views/NowPlaying/NativeNowPlaying.swift:456)
- `func presentationControllerDidDismiss(_ pc: UIPresentationController)` (Views/NowPlaying/NativeNowPlaying.swift:475)
- `func finishCollapse()` (Views/NowPlaying/NativeNowPlaying.swift:479)
- `func animationController(forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController) -> UIViewControllerAnimatedTransitioning?` (Views/NowPlaying/NativeNowPlaying.swift:486)
- `func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning?` (Views/NowPlaying/NativeNowPlaying.swift:494)

### NativePlayerStyle (enum)

Declared: `Views/NowPlaying/NativeNowPlaying.swift:5`

Used by: no other file.

Uses: AlbumPresentation, ContentView, Design, Design.Control, Design.Space, Design.TextSize, LNPopupSkipGate, LibraryState, MiniPlayerSlot, MiniPlayerSlotController, NativeMiniPlayer, NativeMiniPlayerAccessory, NativeMorph, NativeMorphState, NativeNowPlayingPresenter, NativeTransitionPhase, NowPlayingAnimationController, NowPlayingHost, NowPlayingScreen, NowPlayingView, PlayHistory, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

Cases: mini, fullScreen

### NativeTransitionPhase (enum)

Declared: `Views/NowPlaying/NativeNowPlaying.swift:8`

Used by: no other file.

Uses: AlbumPresentation, ContentView, Design, Design.Control, Design.Space, Design.TextSize, LNPopupSkipGate, LibraryState, MiniPlayerSlot, MiniPlayerSlotController, NativeMiniPlayer, NativeMiniPlayerAccessory, NativeMorph, NativeMorphState, NativeNowPlayingPresenter, NativePlayerStyle, NowPlayingAnimationController, NowPlayingHost, NowPlayingScreen, NowPlayingView, PlayHistory, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

Cases: expanding, expandingAfterCancelledDismissal, expanded, dismissingInteractively

### NowPlayingAnimationController (class)

Declared: `Views/NowPlaying/NativeNowPlaying.swift:244`

Used by: no other file.

Uses: AlbumPresentation, ContentView, Design, Design.Control, Design.Space, Design.TextSize, LNPopupSkipGate, LibraryState, MiniPlayerSlot, MiniPlayerSlotController, NativeMiniPlayer, NativeMiniPlayerAccessory, NativeMorph, NativeMorphState, NativeNowPlayingPresenter, NativePlayerStyle, NativeTransitionPhase, NowPlayingHost, NowPlayingScreen, NowPlayingView, PlayHistory, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

- `var morph: NativeMorphState?` (Views/NowPlaying/NativeNowPlaying.swift:245)
- `override func interruptibleAnimator(using ctx: UIViewControllerContextTransitioning) -> UIViewImplicitlyAnimating` (Views/NowPlaying/NativeNowPlaying.swift:250)

### NowPlayingHost (enum)

Declared: `Views/NowPlaying/NowPlayingHost.swift:16`

Used by 3 files: `App/ContentView.swift` 5, `Views/Library/LibraryJump.swift` 2, `Views/NowPlaying/NativeNowPlaying.swift` 1

Uses: LNPopupSkipGate, LaunchSwitch, MCUIMount, NowPlayingHostMount, PlaybackCoordinator, TrailingSwipeMarker.View

Cases: lnPopup, native, mcui

- `static let current: NowPlayingHost` (Views/NowPlaying/NowPlayingHost.swift:19)

### NowPlayingHostMount (struct)

Declared: `Views/NowPlaying/NowPlayingHost.swift:40`

Used by 1 files: `App/ContentView.swift` 1

Uses: LNPopupSkipGate, LaunchSwitch, MCUIMount, NowPlayingHost, PlaybackCoordinator, TrailingSwipeMarker.View

- `let host: NowPlayingHost` (Views/NowPlaying/NowPlayingHost.swift:41)
- `let player: PlaybackCoordinator` (Views/NowPlaying/NowPlayingHost.swift:42)
- `let skipGate: LNPopupSkipGate` (Views/NowPlaying/NowPlayingHost.swift:43)
- `func body(content: Content) -> some View` (Views/NowPlaying/NowPlayingHost.swift:45)

### NowPlayingScreen (struct)

Declared: `Views/NowPlaying/NativeNowPlaying.swift:123`

Used by 1 files: `App/ContentView.swift` 1

Uses: AlbumPresentation, ContentView, Design, Design.Control, Design.Space, Design.TextSize, LNPopupSkipGate, LibraryState, MiniPlayerSlot, MiniPlayerSlotController, NativeMiniPlayer, NativeMiniPlayerAccessory, NativeMorph, NativeMorphState, NativeNowPlayingPresenter, NativePlayerStyle, NativeTransitionPhase, NowPlayingAnimationController, NowPlayingHost, NowPlayingView, PlayHistory, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

- `var player: PlaybackCoordinator` (Views/NowPlaying/NativeNowPlaying.swift:124)
- `let isOpen: Bool` (Views/NowPlaying/NativeNowPlaying.swift:125)
- `let skipGate: LNPopupSkipGate` (Views/NowPlaying/NativeNowPlaying.swift:126)
- `let onDismiss: () -> Void` (Views/NowPlaying/NativeNowPlaying.swift:127)
- `var morphState: NativeMorphState?` (Views/NowPlaying/NativeNowPlaying.swift:129)
- `var onExpand: () -> Void` (Views/NowPlaying/NativeNowPlaying.swift:130)
- `var body: some View` (Views/NowPlaying/NativeNowPlaying.swift:134)

### NowPlayingView (struct)

Declared: `Views/NowPlaying/NowPlayingView.swift:12`; extended: `Views/NowPlaying/NowPlayingView+Art.swift:7`, `Views/NowPlaying/NowPlayingView+ArtFlight.swift:7`, `Views/NowPlaying/NowPlayingView+BottomRow.swift:7`, `Views/NowPlaying/NowPlayingView+DragBar.swift:7`, `Views/NowPlaying/NowPlayingView+Layout.swift:7`, `Views/NowPlaying/NowPlayingView+Panes.swift:7`, `Views/NowPlaying/NowPlayingView+SongSwap.swift:7`, `Views/NowPlaying/NowPlayingView+Title.swift:7`, `Views/NowPlaying/NowPlayingView+TitleActions.swift:7`, `Views/NowPlaying/NowPlayingView+Transport.swift:7`, `Views/NowPlaying/NowPlayingView+Volume.swift:7`

Used by 1 files: `Views/NowPlaying/NativeNowPlaying.swift` 1

Uses: AddToPlaylist, AirPlayRoutePicker, AppRouter, ArtistMenuTip, ArtworkView, BigIcon, CenteredIconTipStyle, ChoreographedBackdrop, CleanLibrary, CleanSongSheet, Covers, Design, Design.Control, Design.Space, DimPressStyle, DotMenuButton, ExplicitBadge, FavoriteSymbol, FrameVideoSource, FrameVideoView, IconBox, LNPopupSkipGate, LibraryState, LyricsService, MarqueeText, MediaItem, ModSettings, MusicBackend, MusicVideoScreen, NativeMorph, NowPlayingClose, NowPlayingPlacement, NowPlayingSwipeTip, PictureAddress, PlayCirclePressStyle, PlayHistoryEntry, PlaybackBarRow, PlaybackClock, PopupTransitionProgress, ProgressBarView, QueueHeaderOverlay, SkipSwipeAnchor, SongCommentCountButton, SongComments, SongLoading, SongShown, SongSwipeBar, SwipePreview, TallCoverKey, TapMenuButton, TrackInfoPopoverView, TrackNavMenuRows, TrailingSwipeMarker.View, VitrineNowPlayingHost

- `var queueArtShift: CGSize` (Views/NowPlaying/NowPlayingView+Art.swift:8)
- `var fullBleedActive: Bool` (Views/NowPlaying/NowPlayingView+Art.swift:9)
- `func publishArtEndpoint()` (Views/NowPlaying/NowPlayingView+Art.swift:22)
- `var nativeMorphActive: Bool` (Views/NowPlaying/NowPlayingView+Art.swift:38)
- `var artScaleFactor: CGFloat` (Views/NowPlaying/NowPlayingView+Art.swift:43)
- `var artSlot: some View` (Views/NowPlaying/NowPlayingView+Art.swift:48)
- `var nativeArtSource: some View` (Views/NowPlaying/NowPlayingView+Art.swift:94)
- `var nativeArtFollower: some View` (Views/NowPlaying/NowPlayingView+Art.swift:105)
- `var artFlight: some View` (Views/NowPlaying/NowPlayingView+ArtFlight.swift:11)
- `func bottomRow(compact: Bool = false) -> some View` (Views/NowPlaying/NowPlayingView+BottomRow.swift:106)
- `var dragBar: some View` (Views/NowPlaying/NowPlayingView+DragBar.swift:19)
- `var portraitStack: some View` (Views/NowPlaying/NowPlayingView+Layout.swift:9)
- `var landscapeStack: some View` (Views/NowPlaying/NowPlayingView+Layout.swift:85)
- `var tallCoverLayer: some View` (Views/NowPlaying/NowPlayingView+Layout.swift:140)
- `var songComments: SongComments` (Views/NowPlaying/NowPlayingView+Panes.swift:8)
- `var commentsKey: String` (Views/NowPlaying/NowPlayingView+Panes.swift:9)
- `var commentsOpen: Bool` (Views/NowPlaying/NowPlayingView+Panes.swift:10)
- `func showPane(_ pane: QueueTab)` (Views/NowPlaying/NowPlayingView+Panes.swift:17)
- `func openComment(_ id: String)` (Views/NowPlaying/NowPlayingView+Panes.swift:26)
- `var lyricsOpacity: Double` (Views/NowPlaying/NowPlayingView+Panes.swift:42)
- `func prefetchLyrics()` (Views/NowPlaying/NowPlayingView+Panes.swift:53)
- `var dragMode: Bool` (Views/NowPlaying/NowPlayingView+SongSwap.swift:9)
- `var incomingKey: String` (Views/NowPlaying/NowPlayingView+SongSwap.swift:15)
- `var shownTextKey: String` (Views/NowPlaying/NowPlayingView+SongSwap.swift:21)
- `var barSlide: CGFloat` (Views/NowPlaying/NowPlayingView+SongSwap.swift:29)
- `var barFade: Double` (Views/NowPlaying/NowPlayingView+SongSwap.swift:34)
- `var incomingBar: some View` (Views/NowPlaying/NowPlayingView+SongSwap.swift:39)
- `func dropCommitPose()` (Views/NowPlaying/NowPlayingView+SongSwap.swift:52)
- `func performTextSwap()` (Views/NowPlaying/NowPlayingView+SongSwap.swift:61)
- `static let textWindowWidth: CGFloat` (Views/NowPlaying/NowPlayingView+Title.swift:10)
- `static let swipeTextGap: CGFloat` (Views/NowPlaying/NowPlayingView+Title.swift:14)
- `func titleRow(compact: Bool = false) -> some View` (Views/NowPlaying/NowPlayingView+Title.swift:155)
- `func artistMenuRows() -> [UIMenuElement]` (Views/NowPlaying/NowPlayingView+TitleActions.swift:9)
- `func artistMenuRows(albumSymbol: String) -> [UIMenuElement]` (Views/NowPlaying/NowPlayingView+TitleActions.swift:12)
- `var titleActions: some View` (Views/NowPlaying/NowPlayingView+TitleActions.swift:29)
- `func transportRow(compact: Bool = false) -> some View` (Views/NowPlaying/NowPlayingView+Transport.swift:16)
- `func volumeRow(compact: Bool = false) -> some View` (Views/NowPlaying/NowPlayingView+Volume.swift:22)
- `let song: Song` (Views/NowPlaying/NowPlayingView.swift:13)
- `let artists: String` (Views/NowPlaying/NowPlayingView.swift:14)
- `var artworkURL: URL?` (Views/NowPlaying/NowPlayingView.swift:16)
- `var artworkDimmed` (Views/NowPlaying/NowPlayingView.swift:17)
- `var audioFileURL: URL?` (Views/NowPlaying/NowPlayingView.swift:20)
- `var isPlaying: Bool` (Views/NowPlaying/NowPlayingView.swift:23)
- `var onTogglePlay: () -> Void` (Views/NowPlaying/NowPlayingView.swift:24)
- `var onNext: () -> Void` (Views/NowPlaying/NowPlayingView.swift:25)
- `var onPrevious: () -> Void` (Views/NowPlaying/NowPlayingView.swift:26)
- `var onDismiss: () -> Void` (Views/NowPlaying/NowPlayingView.swift:30)
- `var skipGate` (Views/NowPlaying/NowPlayingView.swift:34)
- `var swipeNext: SwipePreview?` (Views/NowPlaying/NowPlayingView.swift:37)
- `var swipePrevious: SwipePreview?` (Views/NowPlaying/NowPlayingView.swift:38)
- `var songID: String?` (Views/NowPlaying/NowPlayingView.swift:40)
- `var currentTrack: MediaItem?` (Views/NowPlaying/NowPlayingView.swift:43)
- `var videoPlayer: AVPlayer?` (Views/NowPlaying/NowPlayingView.swift:47)
- `let clock: PlaybackClock` (Views/NowPlaying/NowPlayingView.swift:51)
- `var backdropAudioURL: URL?` (Views/NowPlaying/NowPlayingView.swift:53)
- `var duration: TimeInterval` (Views/NowPlaying/NowPlayingView.swift:57)
- `var onScrub: (TimeInterval) -> Void` (Views/NowPlaying/NowPlayingView.swift:60)
- `var onLiveScrub: ((TimeInterval) -> Void)?` (Views/NowPlaying/NowPlayingView.swift:61)
- `var volumeProgress: Binding<CGFloat>` (Views/NowPlaying/NowPlayingView.swift:63)
- `let isOpen: Bool` (Views/NowPlaying/NowPlayingView.swift:64)
- `var repeatOne: Bool` (Views/NowPlaying/NowPlayingView.swift:69)
- `var queueSourceLabel: String?` (Views/NowPlaying/NowPlayingView.swift:71)
- `var onPlayUpNext: (Int) -> Void` (Views/NowPlaying/NowPlayingView.swift:72)
- `var history: [PlayHistoryEntry]` (Views/NowPlaying/NowPlayingView.swift:74)
- `var onClearHistory: () -> Void` (Views/NowPlaying/NowPlayingView.swift:76)
- `var onPlayHistory: (MediaItem) -> Void` (Views/NowPlaying/NowPlayingView.swift:78)
- `var player` (Views/NowPlaying/NowPlayingView.swift:82)
- `var infoTrackItem: MediaItem?` (Views/NowPlaying/NowPlayingView.swift:84)
- `var cleanTrack: MediaItem?` (Views/NowPlaying/NowPlayingView.swift:85)
- `var volExpanded` (Views/NowPlaying/NowPlayingView.swift:87)
- `var showQueue` (Views/NowPlaying/NowPlayingView.swift:88)
- `var coversAtRestClosed: Bool` (Views/NowPlaying/NowPlayingView.swift:92)
- `var npTips` (Views/NowPlaying/NowPlayingView.swift:94)
- `var showVitrineFullscreen` (Views/NowPlaying/NowPlayingView.swift:100)
- `var lastArtFrame: CGRect` (Views/NowPlaying/NowPlayingView.swift:109)
- `var tallCoverURL: URL?` (Views/NowPlaying/NowPlayingView.swift:112)
- `var airplayPressed` (Views/NowPlaying/NowPlayingView.swift:113)
- `var tallExiting` (Views/NowPlaying/NowPlayingView.swift:115)
- `var volumeDrag: CGFloat?` (Views/NowPlaying/NowPlayingView.swift:119)
- `var volumePushedAt` (Views/NowPlaying/NowPlayingView.swift:120)
- `var modSettings` (Views/NowPlaying/NowPlayingView.swift:121)
- `static let commentsArtLift: CGFloat` (Views/NowPlaying/NowPlayingView.swift:122)
- `static let commentsTitleLift: CGFloat` (Views/NowPlaying/NowPlayingView.swift:123)
- `static let commentsBubbleRoom: CGFloat` (Views/NowPlaying/NowPlayingView.swift:124)
- `static let commentsOpenDrop: CGFloat` (Views/NowPlaying/NowPlayingView.swift:125)
- `static let space` (Views/NowPlaying/NowPlayingView.swift:126)
- `var paneBottom: CGFloat` (Views/NowPlaying/NowPlayingView.swift:127)
- `var artRest: CGRect` (Views/NowPlaying/NowPlayingView.swift:128)
- `var queueArtSlot: CGRect?` (Views/NowPlaying/NowPlayingView.swift:129)
- `var queueTab: QueueTab` (Views/NowPlaying/NowPlayingView.swift:132)
- `var transition` (Views/NowPlaying/NowPlayingView.swift:133)
- `var dragBarReleaseP: CGFloat` (Views/NowPlaying/NowPlayingView.swift:135)
- `var nativeMorph` (Views/NowPlaying/NowPlayingView.swift:139)
- `var reduceMotion` (Views/NowPlaying/NowPlayingView.swift:140)
- `var isLandscapeNP: Bool` (Views/NowPlaying/NowPlayingView.swift:144)
- `var queueCollapsed` (Views/NowPlaying/NowPlayingView.swift:147)
- `var shownTitle` (Views/NowPlaying/NowPlayingView.swift:153)
- `var shownArtists` (Views/NowPlaying/NowPlayingView.swift:154)
- `var oldSlide: CGFloat` (Views/NowPlaying/NowPlayingView.swift:158)
- `var commitPreview: SwipePreview?` (Views/NowPlaying/NowPlayingView.swift:163)
- `var commitInFlight` (Views/NowPlaying/NowPlayingView.swift:165)
- `var poseWaitsForLoad` (Views/NowPlaying/NowPlayingView.swift:166)
- `var barRowWidth: CGFloat` (Views/NowPlaying/NowPlayingView.swift:167)
- `var restClock` (Views/NowPlaying/NowPlayingView.swift:168)
- `var retreating` (Views/NowPlaying/NowPlayingView.swift:173)
- `var songFavorited: Bool` (Views/NowPlaying/NowPlayingView.swift:175)
- `var currentShown: SongShown?` (Views/NowPlaying/NowPlayingView.swift:180)
- `let spring` (Views/NowPlaying/NowPlayingView.swift:184)
- `var pulsePrev` (Views/NowPlaying/NowPlayingView.swift:193)
- `var pulsePlay` (Views/NowPlaying/NowPlayingView.swift:194)
- `var pulseNext` (Views/NowPlaying/NowPlayingView.swift:195)
- `var shadowLanded` (Views/NowPlaying/NowPlayingView.swift:199)
- `var shadowTask: Task<Void, Never>?` (Views/NowPlaying/NowPlayingView.swift:200)
- `static let coverSwap` (Views/NowPlaying/NowPlayingView.swift:204)
- `var body: some View` (Views/NowPlaying/NowPlayingView.swift:206)

### PanacheDirect (enum)

Declared: `Views/NowPlaying/PanacheDirect.swift:133`

Used by 1 files: `Views/NowPlaying/BackdropEngine.swift` 1

Uses: PanacheField, PanacheUniformBuffer

- `static let compositeFragmentName` (Views/NowPlaying/PanacheDirect.swift:142)
- `static func functions(device: MTLDevice) -> (vertex: MTLFunction, fragment: MTLFunction)?` (Views/NowPlaying/PanacheDirect.swift:148)

### PanacheField (enum)

Declared: `Views/NowPlaying/PanacheDirect.swift:25`

Used by 1 files: `Views/NowPlaying/BackdropEngine+DrawFrame.swift` 133

Uses: PanacheDirect, PanacheUniformBuffer

- `static let time` (Views/NowPlaying/PanacheDirect.swift:27)
- `static let background` (Views/NowPlaying/PanacheDirect.swift:28)
- `static let resolution` (Views/NowPlaying/PanacheDirect.swift:29)
- `static let color` (Views/NowPlaying/PanacheDirect.swift:30)
- `static let color0` (Views/NowPlaying/PanacheDirect.swift:31)
- `static let color1` (Views/NowPlaying/PanacheDirect.swift:32)
- `static let color2` (Views/NowPlaying/PanacheDirect.swift:33)
- `static let color3` (Views/NowPlaying/PanacheDirect.swift:34)
- `static let color4` (Views/NowPlaying/PanacheDirect.swift:35)
- `static let grain` (Views/NowPlaying/PanacheDirect.swift:36)
- `static let topFade` (Views/NowPlaying/PanacheDirect.swift:37)
- `static let topFadeOffset` (Views/NowPlaying/PanacheDirect.swift:38)
- `static let topFadePower` (Views/NowPlaying/PanacheDirect.swift:39)
- `static let saturation` (Views/NowPlaying/PanacheDirect.swift:40)
- `static let contrast` (Views/NowPlaying/PanacheDirect.swift:41)
- `static let sphere` (Views/NowPlaying/PanacheDirect.swift:42)
- `static let scale` (Views/NowPlaying/PanacheDirect.swift:43)
- `static let offset` (Views/NowPlaying/PanacheDirect.swift:44)
- `static let softness` (Views/NowPlaying/PanacheDirect.swift:45)
- `static let rimLight` (Views/NowPlaying/PanacheDirect.swift:46)
- `static let rimLightSigma` (Views/NowPlaying/PanacheDirect.swift:47)
- `static let rimLightPower` (Views/NowPlaying/PanacheDirect.swift:48)
- `static let rimLightWidthStart` (Views/NowPlaying/PanacheDirect.swift:49)
- `static let rimLightWidthEnd` (Views/NowPlaying/PanacheDirect.swift:50)
- `static let rimLightSpreadStart` (Views/NowPlaying/PanacheDirect.swift:51)
- `static let rimLightSpreadEnd` (Views/NowPlaying/PanacheDirect.swift:52)
- `static let colorDist0` (Views/NowPlaying/PanacheDirect.swift:53)
- `static let colorDist1` (Views/NowPlaying/PanacheDirect.swift:54)
- `static let colorDist2` (Views/NowPlaying/PanacheDirect.swift:55)
- `static let colorDist3` (Views/NowPlaying/PanacheDirect.swift:56)
- `static let colorDist4` (Views/NowPlaying/PanacheDirect.swift:57)
- `static let colorDist5` (Views/NowPlaying/PanacheDirect.swift:58)
- `static let amplitude` (Views/NowPlaying/PanacheDirect.swift:59)
- `static let frequency` (Views/NowPlaying/PanacheDirect.swift:60)
- `static let waveOffset` (Views/NowPlaying/PanacheDirect.swift:61)
- `static let speed` (Views/NowPlaying/PanacheDirect.swift:62)
- `static let spread` (Views/NowPlaying/PanacheDirect.swift:63)
- `static let power` (Views/NowPlaying/PanacheDirect.swift:64)
- `static let bgcolor0` (Views/NowPlaying/PanacheDirect.swift:65)
- `static let bgcolor1` (Views/NowPlaying/PanacheDirect.swift:66)
- `static let bgcolor2` (Views/NowPlaying/PanacheDirect.swift:67)
- `static let bgcolor3` (Views/NowPlaying/PanacheDirect.swift:68)
- `static let bgamplitude` (Views/NowPlaying/PanacheDirect.swift:69)
- `static let bgfrequency` (Views/NowPlaying/PanacheDirect.swift:70)
- `static let bgoffset` (Views/NowPlaying/PanacheDirect.swift:71)
- `static let bgspeed` (Views/NowPlaying/PanacheDirect.swift:72)
- `static let bghighlight` (Views/NowPlaying/PanacheDirect.swift:73)
- `static let bghighlightPower` (Views/NowPlaying/PanacheDirect.swift:74)
- `static let refinementColor` (Views/NowPlaying/PanacheDirect.swift:75)
- `static let progress` (Views/NowPlaying/PanacheDirect.swift:76)
- `static let startSigma` (Views/NowPlaying/PanacheDirect.swift:77)
- `static let startPower` (Views/NowPlaying/PanacheDirect.swift:78)
- `static let endSigma` (Views/NowPlaying/PanacheDirect.swift:79)
- `static let endPower` (Views/NowPlaying/PanacheDirect.swift:80)
- `static let fadePower` (Views/NowPlaying/PanacheDirect.swift:81)
- `static let palette0` (Views/NowPlaying/PanacheDirect.swift:82)
- `static let palette1` (Views/NowPlaying/PanacheDirect.swift:83)
- `static let palette2` (Views/NowPlaying/PanacheDirect.swift:84)
- `static let palette3` (Views/NowPlaying/PanacheDirect.swift:85)
- `static let palette4` (Views/NowPlaying/PanacheDirect.swift:86)
- `static let palette5` (Views/NowPlaying/PanacheDirect.swift:87)
- `static let backgroundStart` (Views/NowPlaying/PanacheDirect.swift:88)
- `static let backgroundEnd` (Views/NowPlaying/PanacheDirect.swift:89)
- `static let backgroundBottom` (Views/NowPlaying/PanacheDirect.swift:90)
- `static let heroSphere` (Views/NowPlaying/PanacheDirect.swift:91)
- `static let heroScale` (Views/NowPlaying/PanacheDirect.swift:92)
- `static let heroOffset` (Views/NowPlaying/PanacheDirect.swift:93)
- `static let heroRimLight` (Views/NowPlaying/PanacheDirect.swift:94)
- `static let heroRimPower` (Views/NowPlaying/PanacheDirect.swift:95)
- `static let heroHalo` (Views/NowPlaying/PanacheDirect.swift:96)
- `static let heroSigma` (Views/NowPlaying/PanacheDirect.swift:97)
- `static let heroPower` (Views/NowPlaying/PanacheDirect.swift:98)
- `static let blendWave` (Views/NowPlaying/PanacheDirect.swift:99)
- `static let blendOrb` (Views/NowPlaying/PanacheDirect.swift:100)
- `static let blendHero` (Views/NowPlaying/PanacheDirect.swift:101)
- `static let blendBackground` (Views/NowPlaying/PanacheDirect.swift:102)
- `static let blendFadedBackground` (Views/NowPlaying/PanacheDirect.swift:103)
- `static let blendRefinement` (Views/NowPlaying/PanacheDirect.swift:104)

### PanacheUniformBuffer (struct)

Declared: `Views/NowPlaying/PanacheDirect.swift:109`

Used by 2 files: `Views/NowPlaying/BackdropEngine+Draw.swift` 2, `Views/NowPlaying/BackdropEngine+DrawFrame.swift` 5

Uses: PanacheDirect, PanacheField

- `private(set) var bytes` (Views/NowPlaying/PanacheDirect.swift:110)
- `static let size` (Views/NowPlaying/PanacheDirect.swift:112)
- `mutating func set(_ v: Float, _ offset: Int)` (Views/NowPlaying/PanacheDirect.swift:114)
- `mutating func set(_ v: SIMD4<Float>, _ offset: Int)` (Views/NowPlaying/PanacheDirect.swift:124)
- `func withBlockBytes<R>(_ body: (UnsafeRawBufferPointer) -> R) -> R` (Views/NowPlaying/PanacheDirect.swift:128)

### PlayCirclePressStyle (struct)

Declared: `Views/NowPlaying/PressStyles.swift:8`

Used by 1 files: `Views/NowPlaying/NowPlayingView+Transport.swift` 1

Uses: Design, DimPressStyle, PlayerGlass, TrailingSwipeMarker.View

- `static let pressedCircle: CGFloat` (Views/NowPlaying/PressStyles.swift:11)
- `static let restCircle: CGFloat` (Views/NowPlaying/PressStyles.swift:12)
- `static let pressedGlyphScale: CGFloat` (Views/NowPlaying/PressStyles.swift:14)
- `static let pressedOpacity: Double` (Views/NowPlaying/PressStyles.swift:16)
- `func makeBody(configuration: Configuration) -> some View` (Views/NowPlaying/PressStyles.swift:18)

### PlaybackBarRow (struct)

Declared: `Views/NowPlaying/NowPlayingProgressBars.swift:179`

Used by 2 files: `Views/NowPlaying/NowPlayingView+Layout.swift` 2, `Views/NowPlaying/NowPlayingView+SongSwap.swift` 1

Uses: AudioEnvelope, Design, Design.Control, Design.TextSize, Palette, PlaybackClock, ProgressBarView, ScrubSnap, SongCommentBubble, SongCommentBubbleLane, SongCommentTail, SongCommentVersionSwipe, SongComments, SongLength, SongLoudness, TrailingSwipeMarker.View, WaveformBars, Work

- `var clock: PlaybackClock` (Views/NowPlaying/NowPlayingProgressBars.swift:180)
- `let duration: TimeInterval` (Views/NowPlaying/NowPlayingProgressBars.swift:181)
- `let isPlaying: Bool` (Views/NowPlaying/NowPlayingProgressBars.swift:182)
- `let onScrub: (TimeInterval) -> Void` (Views/NowPlaying/NowPlayingProgressBars.swift:183)
- `var onLiveScrub: ((TimeInterval) -> Void)?` (Views/NowPlaying/NowPlayingProgressBars.swift:184)
- `var audioFileURL: URL?` (Views/NowPlaying/NowPlayingProgressBars.swift:185)
- `var songKey: String` (Views/NowPlaying/NowPlayingProgressBars.swift:186)
- `var showsComments` (Views/NowPlaying/NowPlayingProgressBars.swift:187)
- `var hidesCommentBubble` (Views/NowPlaying/NowPlayingProgressBars.swift:188)
- `var onOpenComment: (String) -> Void` (Views/NowPlaying/NowPlayingProgressBars.swift:189)
- `static let commentWaveHeight: CGFloat` (Views/NowPlaying/NowPlayingProgressBars.swift:216)
- `static let commentWaveExpandedHeight: CGFloat` (Views/NowPlaying/NowPlayingProgressBars.swift:217)
- `var body: some View` (Views/NowPlaying/NowPlayingProgressBars.swift:223)

### PlayerDotMenuButton (struct)

Declared: `Views/NowPlaying/PlaybackMenuContent.swift:199`

Used by 1 files: `Views/NowPlaying/QueueListView.swift` 1

Uses: AccessoryCircle, AddToPlaylist, Design, Design.Control, Design.TextSize, DotMenuButton, FavoriteSymbol, LibraryState, MediaItem, MenuSlidersView, MiniBarMenu, ModSettings, MusicBackend, PlaybackCoordinator, SearchService.Section, ShareKit, SliderMenuBuilder, SpeedPitchMenuContent, TapMenuButton, TrackInfoPopoverView, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View

- `let track: MediaItem?` (Views/NowPlaying/PlaybackMenuContent.swift:201)
- `var favorited: Bool` (Views/NowPlaying/PlaybackMenuContent.swift:204)
- `var onToggleFavorite: (() -> Void)?` (Views/NowPlaying/PlaybackMenuContent.swift:205)
- `var onAddToPlaylist: ((MediaItem) -> Void)?` (Views/NowPlaying/PlaybackMenuContent.swift:206)
- `var navRows: (() -> [UIMenuElement])?` (Views/NowPlaying/PlaybackMenuContent.swift:207)
- `var body: some View` (Views/NowPlaying/PlaybackMenuContent.swift:211)

### PlayerGlass (struct)

Declared: `Views/NowPlaying/PressStyles.swift:44`

Used by: no other file.

Uses: Design, DimPressStyle, PlayCirclePressStyle, TrailingSwipeMarker.View

- `let shape: S` (Views/NowPlaying/PressStyles.swift:45)
- `let on: Bool` (Views/NowPlaying/PressStyles.swift:46)
- `func body(content: Content) -> some View` (Views/NowPlaying/PressStyles.swift:48)

### PopupBarMinimizationWatch (class)

Declared: `Views/NowPlaying/PopupBar.swift:107`

Used by 1 files: `App/ContentView.swift` 1

Uses: Design, Design.Control, Design.Space, MediaItem, MiniBarLoading, MiniBarSlide, PlaybackClock, PlaybackCoordinator, PlaybackRules, PopupBarProgressSink, PopupBarTransport, TouchLog, TrailingSwipeMarker.View

- `var minimized` (Views/NowPlaying/PopupBar.swift:108)
- `var currentBar: LNPopupBar?` (Views/NowPlaying/PopupBar.swift:112)
- `func watch(_ bar: LNPopupBar)` (Views/NowPlaying/PopupBar.swift:115)

### PopupBarProgressSink (struct)

Declared: `Views/NowPlaying/PopupBar.swift:143`

Used by 1 files: `App/ContentView.swift` 1

Uses: Design, Design.Control, Design.Space, MediaItem, MiniBarLoading, MiniBarSlide, PlaybackClock, PlaybackCoordinator, PlaybackRules, PopupBarMinimizationWatch, PopupBarTransport, TouchLog, TrailingSwipeMarker.View

- `var clock: PlaybackClock` (Views/NowPlaying/PopupBar.swift:144)
- `let duration: TimeInterval` (Views/NowPlaying/PopupBar.swift:145)
- `var body: some View` (Views/NowPlaying/PopupBar.swift:147)

### PopupBarTransport (struct)

Declared: `Views/NowPlaying/PopupBar.swift:15`

Used by 1 files: `App/ContentView.swift` 1

Uses: Design, Design.Control, Design.Space, MediaItem, MiniBarLoading, MiniBarSlide, PlaybackClock, PlaybackCoordinator, PlaybackRules, PopupBarMinimizationWatch, PopupBarProgressSink, TouchLog, TrailingSwipeMarker.View

- `let minimized: PopupBarMinimizationWatch` (Views/NowPlaying/PopupBar.swift:16)
- `var player: PlaybackCoordinator` (Views/NowPlaying/PopupBar.swift:17)
- `var body: some ToolbarContent` (Views/NowPlaying/PopupBar.swift:19)

### PopupCloseProbe (class)

Declared: `Views/NowPlaying/LNPopupSkipInstaller.swift:233`

Used by 1 files: `App/ContentView.swift` 1

Uses: AppRouter, LNPopupSkipGate, SkipAnchorView, SkipDragRecognizer, SkipSwipeAnchor, SkipSwipeZone, SkipTapTarget, SongComments, SongShown, SwipeArmDirection, SwipePreview, TouchLog

- `static let shared` (Views/NowPlaying/LNPopupSkipInstaller.swift:234)
- `func watch(_ contentView: LNPopupContentView)` (Views/NowPlaying/LNPopupSkipInstaller.swift:237)

### PopupTransitionProgress (class)

Declared: `Views/NowPlaying/PopupTransition.swift:55`; extended: `Views/NowPlaying/PopupTransition+ContentView.swift:8`, `Views/NowPlaying/PopupTransition+EarlyAnnounce.swift:8`, `Views/NowPlaying/PopupTransition+FlightLog.swift:7`, `Views/NowPlaying/PopupTransition+Morph.swift:8`, `Views/NowPlaying/PopupTransition+Tick.swift:8`

Used by 15 files: `App/ContentView.swift` 6, `Views/NowPlaying/ArtMorphController.swift` 5, `Views/NowPlaying/ChoreographedBackdrop.swift` 1, `Views/NowPlaying/FlightVideo.swift` 1, `Views/NowPlaying/NativeMorphDriver.swift` 13, `Views/NowPlaying/NowPlayingView+Art.swift` 2, `Views/NowPlaying/NowPlayingView.swift` 1, `Views/NowPlaying/SharedGlassController+Apply.swift` 4, `Views/NowPlaying/SharedGlassController+BarLift.swift` 5, `Views/NowPlaying/SharedGlassController+Clip.swift` 4, `Views/NowPlaying/SharedGlassController+Debug.swift` 2, `Views/NowPlaying/SharedGlassController.swift` 14, `Views/NowPlaying/TransitionFrameCapture.swift` 5, `Views/NowPlaying/TransitionVisibility.swift` 2, `Views/Stats/StatsPageDots.swift` 1

Uses: ArtMorphController, ArtworkLoader, ChoreographedBackdrop, Design, Design.Shared, LaunchHooks, MusicBackend, NativeMorphDriver, SharedGlassController, TransitionFrameCapture

- `nonisolated func attach(contentView: UIView)` (Views/NowPlaying/PopupTransition+ContentView.swift:12)
- `func normalizeContentViewBackground()` (Views/NowPlaying/PopupTransition+ContentView.swift:77)
- `func wireEarlyAnnounce()` (Views/NowPlaying/PopupTransition+EarlyAnnounce.swift:16)
- `func hideBarChromeForFlight()` (Views/NowPlaying/PopupTransition+EarlyAnnounce.swift:226)
- `static func flog(_ line: String)` (Views/NowPlaying/PopupTransition+FlightLog.swift:8)
- `nonisolated static func flogFurniture(_ text: String)` (Views/NowPlaying/PopupTransition+FlightLog.swift:29)
- `func dumpFlightFurniture(_ tag: String)` (Views/NowPlaying/PopupTransition+FlightLog.swift:53)
- `func prepareCancelOpen()` (Views/NowPlaying/PopupTransition+Morph.swift:13)
- `func loadFullArt(from url: URL?)` (Views/NowPlaying/PopupTransition+Morph.swift:64)
- `func beginMorph(opening: Bool, startP: CGFloat, startFrameOverride: CGRect? = nil)` (Views/NowPlaying/PopupTransition+Morph.swift:80)
- `func currentP() -> CGFloat` (Views/NowPlaying/PopupTransition+Tick.swift:9)
- `func wakeTick()` (Views/NowPlaying/PopupTransition+Tick.swift:19)
- `func tick()` (Views/NowPlaying/PopupTransition+Tick.swift:25)
- `static let shared` (Views/NowPlaying/PopupTransition.swift:56)
- `var progress: CGFloat` (Views/NowPlaying/PopupTransition.swift:59)
- `var transitioning` (Views/NowPlaying/PopupTransition.swift:63)
- `var isDismissing` (Views/NowPlaying/PopupTransition.swift:67)
- `private(set) var coverAnimated` (Views/NowPlaying/PopupTransition.swift:72)
- `func setCoverAnimated(_ on: Bool)` (Views/NowPlaying/PopupTransition.swift:73)
- `var interactiveDragActive` (Views/NowPlaying/PopupTransition.swift:83)
- `var freezeDismissingDrag` (Views/NowPlaying/PopupTransition.swift:91)
- `var announcedAt: CFTimeInterval` (Views/NowPlaying/PopupTransition.swift:97)
- `var artInFlight` (Views/NowPlaying/PopupTransition.swift:106)
- `var dismissHoldingArt` (Views/NowPlaying/PopupTransition.swift:116)
- `var barFadeStartP: CGFloat` (Views/NowPlaying/PopupTransition.swift:121)
- `var cancelOpenFlight` (Views/NowPlaying/PopupTransition.swift:127)
- `var cancelPrepared` (Views/NowPlaying/PopupTransition.swift:132)
- `var shapeDismissing: Bool` (Views/NowPlaying/PopupTransition.swift:137)
- `var morphImage: UIImage?` (Views/NowPlaying/PopupTransition.swift:140)
- `var lastBarArtFrame: CGRect` (Views/NowPlaying/PopupTransition.swift:143)
- `var barArtProvider: (() -> (frame: CGRect, image: UIImage?)?)?` (Views/NowPlaying/PopupTransition.swift:148)
- `var _npArtFrame: CGRect` (Views/NowPlaying/PopupTransition.swift:159)
- `var isAtRest` (Views/NowPlaying/PopupTransition.swift:163)
- `var pendingNPArtFrame: CGRect?` (Views/NowPlaying/PopupTransition.swift:164)
- `var npArtSettleTask: Task<Void, Never>?` (Views/NowPlaying/PopupTransition.swift:165)
- `var latestNPArtPush: CGRect?` (Views/NowPlaying/PopupTransition.swift:171)
- `var npArtSide: CGFloat?` (Views/NowPlaying/PopupTransition.swift:177)
- `var npArtFrame: CGRect` (Views/NowPlaying/PopupTransition.swift:179)
- `var debugLogging` (Views/NowPlaying/PopupTransition.swift:252)
- `var loggedSheetW: CGFloat` (Views/NowPlaying/PopupTransition.swift:255)
- `var loggedSheetX: CGFloat` (Views/NowPlaying/PopupTransition.swift:256)
- `var loggedBoxH: CGFloat` (Views/NowPlaying/PopupTransition.swift:259)
- `var loggedBoxBottom: CGFloat` (Views/NowPlaying/PopupTransition.swift:260)
- `var captureFrames` (Views/NowPlaying/PopupTransition.swift:265)
- `var captureConfigured` (Views/NowPlaying/PopupTransition.swift:266)
- `nonisolated static let logFileURL` (Views/NowPlaying/PopupTransition.swift:271)
- `nonisolated static let furnitureFileURL` (Views/NowPlaying/PopupTransition.swift:278)
- `var barViewProvider: (() -> LNPopupBar?)?` (Views/NowPlaying/PopupTransition.swift:286)
- `var lastDockBarFrame: CGRect?` (Views/NowPlaying/PopupTransition.swift:291)
- `var displayLink: CADisplayLink?` (Views/NowPlaying/PopupTransition.swift:293)
- `weak var contentView: UIView?` (Views/NowPlaying/PopupTransition.swift:294)
- `var heldContentView: UIView?` (Views/NowPlaying/PopupTransition.swift:302)
- `var liveContentView: UIView?` (Views/NowPlaying/PopupTransition.swift:306)
- `var previousP: CGFloat` (Views/NowPlaying/PopupTransition.swift:307)
- `var dragCornersRounded` (Views/NowPlaying/PopupTransition.swift:311)
- `var lastBlurDismissing` (Views/NowPlaying/PopupTransition.swift:314)
- `var lastZReorderAt: CFTimeInterval` (Views/NowPlaying/PopupTransition.swift:316)
- `var cachedBarArt: (frame: CGRect, image: UIImage?)?` (Views/NowPlaying/PopupTransition.swift:317)
- `var cachedBarArtForNative: (frame: CGRect, image: UIImage?)?` (Views/NowPlaying/PopupTransition.swift:320)
- `var liveArtSlotFrame: CGRect` (Views/NowPlaying/PopupTransition.swift:326)
- `var closedArtSlotFrame: CGRect` (Views/NowPlaying/PopupTransition.swift:334)
- `var midFlightArtFrame: CGRect?` (Views/NowPlaying/PopupTransition.swift:342)
- `func handArtToNativeDriver()` (Views/NowPlaying/PopupTransition.swift:360)
- `var nativeArtHandoff: CGRect?` (Views/NowPlaying/PopupTransition.swift:365)
- `func takeNativeArtHandoff() -> CGRect?` (Views/NowPlaying/PopupTransition.swift:366)
- `var currentTickArtFrame: CGRect?` (Views/NowPlaying/PopupTransition.swift:371)
- `var lastLoggedP: CGFloat` (Views/NowPlaying/PopupTransition.swift:374)
- `var fullArt: UIImage?` (Views/NowPlaying/PopupTransition.swift:380)
- `var fullArtForNative: UIImage?` (Views/NowPlaying/PopupTransition.swift:382)
- `var fullArtURL: URL?` (Views/NowPlaying/PopupTransition.swift:383)
- `var fullArtTask: Task<Void, Never>?` (Views/NowPlaying/PopupTransition.swift:384)
- `var announceObserver: NSObjectProtocol?` (Views/NowPlaying/PopupTransition.swift:386)
- `weak var backingEffectView: UIVisualEffectView?` (Views/NowPlaying/PopupTransition.swift:414)
- `var didDumpSubviewTree` (Views/NowPlaying/PopupTransition.swift:415)
- `var lastChromeVisible: Bool?` (Views/NowPlaying/PopupTransition.swift:416)
- `var lastCapsuleVisible: Bool?` (Views/NowPlaying/PopupTransition.swift:417)
- `weak var lastChromeBar: LNPopupBar?` (Views/NowPlaying/PopupTransition.swift:418)
- `var closedMinY: CGFloat` (Views/NowPlaying/PopupTransition.swift:421)
- `var openMinY: CGFloat` (Views/NowPlaying/PopupTransition.swift:422)
- `var calibrated` (Views/NowPlaying/PopupTransition.swift:423)

### ProgressBarView (struct)

Declared: `Views/NowPlaying/NowPlayingProgressBars.swift:11`

Used by 2 files: `Views/History/HistoryMapPieces.swift` 1, `Views/NowPlaying/NowPlayingView+Volume.swift` 1

Uses: AudioEnvelope, Design, Design.Control, Design.TextSize, Palette, PlaybackBarRow, PlaybackClock, ScrubSnap, SongCommentBubble, SongCommentBubbleLane, SongCommentTail, SongCommentVersionSwipe, SongComments, SongLength, SongLoudness, TrailingSwipeMarker.View, WaveformBars, Work

- `var progress: CGFloat` (Views/NowPlaying/NowPlayingProgressBars.swift:12)
- `var expanded: Bool` (Views/NowPlaying/NowPlayingProgressBars.swift:14)
- `let width: CGFloat` (Views/NowPlaying/NowPlayingProgressBars.swift:15)
- `let expandedWidth: CGFloat` (Views/NowPlaying/NowPlayingProgressBars.swift:16)
- `var collapsedHeight: CGFloat` (Views/NowPlaying/NowPlayingProgressBars.swift:17)
- `var expandedHeight: CGFloat` (Views/NowPlaying/NowPlayingProgressBars.swift:18)
- `var bars: [Float]?` (Views/NowPlaying/NowPlayingProgressBars.swift:19)
- `var commit: ((CGFloat) -> Void)?` (Views/NowPlaying/NowPlayingProgressBars.swift:20)
- `var scrubActive: Binding<Bool>?` (Views/NowPlaying/NowPlayingProgressBars.swift:21)
- `var body: some View` (Views/NowPlaying/NowPlayingProgressBars.swift:37)

### QueueHeaderOverlay (struct)

Declared: `Views/NowPlaying/QueueListView.swift:43`; extended: `Views/NowPlaying/QueueListView.swift:325`

Used by 1 files: `Views/NowPlaying/NowPlayingView.swift` 1

Uses: AddToPlaylist, Design, Design.Control, Design.Space, Design.TextSize, FavoriteSymbol, LibraryState, ListFadeMask, LyricsPane, MediaItem, MusicBackend, Palette, PlayHistoryEntry, PlaybackClock, PlaybackRules, PlayerDotMenuButton, QueueScrollAnchor, SongCommentCountButton, SongCommentsPane, TileLabel, TrailingSwipeMarker.View, UpNextList, UpNextRow

- `let song: Song` (Views/NowPlaying/QueueListView.swift:44)
- `let artists: String` (Views/NowPlaying/QueueListView.swift:45)
- `let visible: Bool` (Views/NowPlaying/QueueListView.swift:46)
- `var collapsed: Bool` (Views/NowPlaying/QueueListView.swift:50)
- `var sourceLabel: String?` (Views/NowPlaying/QueueListView.swift:52)
- `var onPlayUpNext: (Int) -> Void` (Views/NowPlaying/QueueListView.swift:54)
- `var history: [PlayHistoryEntry]` (Views/NowPlaying/QueueListView.swift:56)
- `var onClearHistory: () -> Void` (Views/NowPlaying/QueueListView.swift:58)
- `var onPlayHistory: (MediaItem) -> Void` (Views/NowPlaying/QueueListView.swift:60)
- `var tab: QueueTab` (Views/NowPlaying/QueueListView.swift:63)
- `var currentTrack: MediaItem?` (Views/NowPlaying/QueueListView.swift:65)
- `let clock: PlaybackClock` (Views/NowPlaying/QueueListView.swift:68)
- `var onSeek: (TimeInterval) -> Void` (Views/NowPlaying/QueueListView.swift:70)
- `var menuNavRows: (() -> [UIMenuElement])?` (Views/NowPlaying/QueueListView.swift:72)
- `var showsComments` (Views/NowPlaying/QueueListView.swift:73)
- `var onComments: () -> Void` (Views/NowPlaying/QueueListView.swift:74)
- `var onOpenFullHistory: (() -> Void)?` (Views/NowPlaying/QueueListView.swift:75)
- `var onArtSlot: (CGRect) -> Void` (Views/NowPlaying/QueueListView.swift:76)
- `var body: some View` (Views/NowPlaying/QueueListView.swift:99)

### QueueTab (enum)

Declared: `Views/NowPlaying/QueueListView.swift:36`

Used by: not traced (another type has the same name).

Uses: AddToPlaylist, Design, Design.Control, Design.Space, Design.TextSize, FavoriteSymbol, LibraryState, ListFadeMask, LyricsPane, MediaItem, MusicBackend, Palette, PlayHistoryEntry, PlaybackClock, PlaybackRules, PlayerDotMenuButton, QueueHeaderOverlay, QueueScrollAnchor, SongCommentCountButton, SongCommentsPane, TileLabel, TrailingSwipeMarker.View, UpNextList, UpNextRow

Cases: queue, history, lyrics, comments

### SharedGlassController (class)

Declared: `Views/NowPlaying/SharedGlassController.swift:14`; extended: `Views/NowPlaying/SharedGlassController+Apply.swift:5`, `Views/NowPlaying/SharedGlassController+BarLift.swift:5`, `Views/NowPlaying/SharedGlassController+Clip.swift:5`, `Views/NowPlaying/SharedGlassController+Debug.swift:4`

Used by 6 files: `Views/NowPlaying/NativeMorphDriver.swift` 4, `Views/NowPlaying/PopupTransition+EarlyAnnounce.swift` 2, `Views/NowPlaying/PopupTransition+FlightLog.swift` 2, `Views/NowPlaying/PopupTransition+Morph.swift` 1, `Views/NowPlaying/PopupTransition+Tick.swift` 10, `Views/NowPlaying/TransitionFrameCapture.swift` 2

Uses: ArtMorphController, GlassMorph, NativeMorphDriver, PopupTransitionProgress

- `func apply(progress p: CGFloat, dismissing: Bool, sheetTop: CGFloat)` (Views/NowPlaying/SharedGlassController+Apply.swift:6)
- `func applyBarThrow(_ dy: CGFloat)` (Views/NowPlaying/SharedGlassController+BarLift.swift:57)
- `func restoreBarThrow()` (Views/NowPlaying/SharedGlassController+BarLift.swift:76)
- `func enforceGlassZOrder()` (Views/NowPlaying/SharedGlassController+BarLift.swift:114)
- `static func sweepStaleGlass(in parent: UIView)` (Views/NowPlaying/SharedGlassController+BarLift.swift:165)
- `func backdropBlurView() -> UIView?` (Views/NowPlaying/SharedGlassController+Clip.swift:6)
- `func applyShapeClip(localRect local: CGRect, radius: CGFloat, squareBottom: Bool = false)` (Views/NowPlaying/SharedGlassController+Clip.swift:27)
- `func localRect(_ rect: CGRect, in view: UIView) -> CGRect` (Views/NowPlaying/SharedGlassController+Clip.swift:75)
- `func clearMasks()` (Views/NowPlaying/SharedGlassController+Clip.swift:88)
- `func backdropAnchor() -> UIView?` (Views/NowPlaying/SharedGlassController+Clip.swift:103)
- `func applyGlassOnly(_ strip: UIView)` (Views/NowPlaying/SharedGlassController+Clip.swift:120)
- `func currentSheetTop() -> CGFloat` (Views/NowPlaying/SharedGlassController+Clip.swift:132)
- `var liveCapsuleForDebug: CGRect` (Views/NowPlaying/SharedGlassController+Debug.swift:9)
- `func debugBoxMeasure(p: CGFloat, sheet: CGRect) -> String` (Views/NowPlaying/SharedGlassController+Debug.swift:17)
- `var debugContainerInfo: String` (Views/NowPlaying/SharedGlassController+Debug.swift:42)
- `var debugMaskRect: CGRect?` (Views/NowPlaying/SharedGlassController+Debug.swift:78)
- `static let shared` (Views/NowPlaying/SharedGlassController.swift:15)
- `var container: UIView?` (Views/NowPlaying/SharedGlassController.swift:22)
- `var effectView: UIVisualEffectView?` (Views/NowPlaying/SharedGlassController.swift:24)
- `var glassViewForNative: UIView?` (Views/NowPlaying/SharedGlassController.swift:27)
- `var cutoffRim: UIView?` (Views/NowPlaying/SharedGlassController.swift:32)
- `var capsuleFrame: CGRect` (Views/NowPlaying/SharedGlassController.swift:33)
- `var capsuleFrameForNative: CGRect` (Views/NowPlaying/SharedGlassController.swift:35)
- `func captureRestCapsule()` (Views/NowPlaying/SharedGlassController.swift:46)
- `var barHeight: CGFloat` (Views/NowPlaying/SharedGlassController.swift:63)
- `var widthLatch: CGFloat` (Views/NowPlaying/SharedGlassController.swift:69)
- `var barAppliedThrow: CGFloat` (Views/NowPlaying/SharedGlassController.swift:80)
- `var barBaseZPosition: CGFloat?` (Views/NowPlaying/SharedGlassController.swift:86)
- `var lastHostReorderAt: CFTimeInterval` (Views/NowPlaying/SharedGlassController.swift:88)
- `static let barLiftedZPosition: CGFloat` (Views/NowPlaying/SharedGlassController.swift:89)
- `var screenRect: CGRect` (Views/NowPlaying/SharedGlassController.swift:92)
- `var screenRectForNative: CGRect` (Views/NowPlaying/SharedGlassController.swift:94)
- `func currentCapsuleFrame() -> CGRect` (Views/NowPlaying/SharedGlassController.swift:105)
- `private(set) var lastBeginFailure: String?` (Views/NowPlaying/SharedGlassController.swift:137)
- `var lastDiag` (Views/NowPlaying/SharedGlassController.swift:139)
- `func begin(progress: CGFloat)` (Views/NowPlaying/SharedGlassController.swift:141)
- `static let glassContainerTag` (Views/NowPlaying/SharedGlassController.swift:305)
- `weak var blurView: UIView?` (Views/NowPlaying/SharedGlassController.swift:310)
- `var contentMask: CAShapeLayer?` (Views/NowPlaying/SharedGlassController.swift:311)
- `var lastBoxTime: CFTimeInterval` (Views/NowPlaying/SharedGlassController.swift:314)
- `func end()` (Views/NowPlaying/SharedGlassController.swift:316)
- `var glassContainerView: UIView?` (Views/NowPlaying/SharedGlassController.swift:337)
- `var glassOnlyHidden: [UIView]` (Views/NowPlaying/SharedGlassController.swift:341)
- `var isActive: Bool` (Views/NowPlaying/SharedGlassController.swift:343)

### SkipAnchorView (class)

Declared: `Views/NowPlaying/LNPopupSkipInstaller.swift:66`

Used by: no other file.

Uses: AppRouter, LNPopupSkipGate, PopupCloseProbe, SkipDragRecognizer, SkipSwipeAnchor, SkipSwipeZone, SkipTapTarget, SongComments, SongShown, SwipeArmDirection, SwipePreview, TouchLog

- `weak var coordinator: SkipSwipeAnchor.Coordinator?` (Views/NowPlaying/LNPopupSkipInstaller.swift:67)
- `override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView?` (Views/NowPlaying/LNPopupSkipInstaller.swift:69)

### SkipDragRecognizer (class)

Declared: `Views/NowPlaying/LNPopupSkipInstaller.swift:95`

Used by: no other file.

Uses: AppRouter, LNPopupSkipGate, PopupCloseProbe, SkipAnchorView, SkipSwipeAnchor, SkipSwipeZone, SkipTapTarget, SongComments, SongShown, SwipeArmDirection, SwipePreview, TouchLog

- `weak var gate: LNPopupSkipGate?` (Views/NowPlaying/LNPopupSkipInstaller.swift:96)
- `var canSkipNext` (Views/NowPlaying/LNPopupSkipInstaller.swift:97)
- `var canSkipPrevious` (Views/NowPlaying/LNPopupSkipInstaller.swift:98)
- `override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent)` (Views/NowPlaying/LNPopupSkipInstaller.swift:102)
- `override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent)` (Views/NowPlaying/LNPopupSkipInstaller.swift:113)
- `override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent)` (Views/NowPlaying/LNPopupSkipInstaller.swift:163)
- `override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent)` (Views/NowPlaying/LNPopupSkipInstaller.swift:185)

### SkipSwipeAnchor (struct)

Declared: `Views/NowPlaying/LNPopupSkipInstaller.swift:195`

Used by 2 files: `Views/NowPlaying/NowPlayingView+Layout.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 1

Uses: AppRouter, LNPopupSkipGate, PopupCloseProbe, SkipAnchorView, SkipDragRecognizer, SkipSwipeZone, SkipTapTarget, SongComments, SongShown, SwipeArmDirection, SwipePreview, TouchLog

- `let gate: LNPopupSkipGate` (Views/NowPlaying/LNPopupSkipInstaller.swift:196)
- `var canSkipNext` (Views/NowPlaying/LNPopupSkipInstaller.swift:197)
- `var canSkipPrevious` (Views/NowPlaying/LNPopupSkipInstaller.swift:198)
- `func makeCoordinator() -> Coordinator` (Views/NowPlaying/LNPopupSkipInstaller.swift:200)
- `func makeUIView(context: Context) -> UIView` (Views/NowPlaying/LNPopupSkipInstaller.swift:202)
- `func updateUIView(_ uiView: UIView, context: Context)` (Views/NowPlaying/LNPopupSkipInstaller.swift:212)

### SkipSwipeAnchor.Coordinator (class)

Declared: `Views/NowPlaying/LNPopupSkipInstaller.swift:227`

Used by: not traced (another type has the same name).

Uses: AppRouter, LNPopupSkipGate, PopupCloseProbe, SkipAnchorView, SkipDragRecognizer, SkipSwipeZone, SkipTapTarget, SongComments, SongShown, SwipeArmDirection, SwipePreview, TouchLog

- `var gate: LNPopupSkipGate?` (Views/NowPlaying/LNPopupSkipInstaller.swift:228)
- `weak var recognizer: SkipDragRecognizer?` (Views/NowPlaying/LNPopupSkipInstaller.swift:229)

### SkipTapTarget (enum)

Declared: `Views/NowPlaying/LNPopupSkipInstaller.swift:11`

Used by: no other file.

Uses: AppRouter, LNPopupSkipGate, PopupCloseProbe, SkipAnchorView, SkipDragRecognizer, SkipSwipeAnchor, SkipSwipeZone, SongComments, SongShown, SwipeArmDirection, SwipePreview, TouchLog

Cases: artist, badge, titleActions

### SliderMenuBuilder (enum)

Declared: `Views/NowPlaying/PlaybackMenuContent.swift:292`

Used by: no other file.

Uses: AccessoryCircle, AddToPlaylist, Design, Design.Control, Design.TextSize, DotMenuButton, FavoriteSymbol, LibraryState, MediaItem, MenuSlidersView, MiniBarMenu, ModSettings, MusicBackend, PlaybackCoordinator, PlayerDotMenuButton, SearchService.Section, ShareKit, SpeedPitchMenuContent, TapMenuButton, TrackInfoPopoverView, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View

- `static func children() -> [UIMenuElement]` (Views/NowPlaying/PlaybackMenuContent.swift:295)
- `static func customElement(_ make: () -> UIView) -> UIMenuElement?` (Views/NowPlaying/PlaybackMenuContent.swift:310)

### SongComment (struct)

Declared: `Views/NowPlaying/SongComments.swift:3`

Used by 1 files: `Views/NowPlaying/SongCommentsViews.swift` 3

Uses: CommentAge, CommentMatchOption, CommentRow, CommentSort, CommentSource, CommentTimeRule, CommentTimeTap, CommentVersionShelf, CommentWave, CommentsService, MediaItem, MusicBackend, PendingComment, ResolvedSong, SongCommentFocus, SongCommentMoment, SongCommentReplyTarget, SongCommentSamples, SongCommentSort, SongComments, Toast

- `var id: String` (Views/NowPlaying/SongComments.swift:4)
- `var user: String` (Views/NowPlaying/SongComments.swift:5)
- `var isFriend` (Views/NowPlaying/SongComments.swift:6)
- `var isMine` (Views/NowPlaying/SongComments.swift:7)
- `var hoursAgo: Double` (Views/NowPlaying/SongComments.swift:8)
- `var text: String` (Views/NowPlaying/SongComments.swift:9)
- `var likes: Int` (Views/NowPlaying/SongComments.swift:10)
- `var version: String?` (Views/NowPlaying/SongComments.swift:11)
- `var time: TimeInterval?` (Views/NowPlaying/SongComments.swift:12)
- `var end: TimeInterval?` (Views/NowPlaying/SongComments.swift:13)
- `var replies: [SongComment]` (Views/NowPlaying/SongComments.swift:14)
- `var isDeleted` (Views/NowPlaying/SongComments.swift:15)
- `var isFresh` (Views/NowPlaying/SongComments.swift:16)
- `var replyCount: Int?` (Views/NowPlaying/SongComments.swift:17)
- `var isEdited` (Views/NowPlaying/SongComments.swift:18)
- `var recordingID: String?` (Views/NowPlaying/SongComments.swift:19)
- `var shownReplies: Int` (Views/NowPlaying/SongComments.swift:21)
- `func renamed(_ newID: String) -> SongComment` (Views/NowPlaying/SongComments.swift:23)
- `var score: Double` (Views/NowPlaying/SongComments.swift:29)
- `var agoText: String` (Views/NowPlaying/SongComments.swift:33)

### SongCommentAvatar (struct)

Declared: `Views/NowPlaying/SongCommentsViews.swift:129`

Used by 1 files: `Views/Social/CommentNoticeRows.swift` 1

Uses: CommentMatchOption, Design, Design.Control, Design.Corner, Design.Space, EqualizerBars, InitialPicture, ListFadeMask, MediaItem, MessageBar, PageSwipeHaptic, PageSwipeState, Palette, PlaybackClock, ResolvedSong, SongComment, SongCommentBubble, SongCommentBubbleLane, SongCommentCountButton, SongCommentMatchPicker, SongCommentRow, SongCommentSort, SongCommentTail, SongCommentTimeButton, SongCommentVersionSwipe, SongComments, SongCommentsPane, SongLength, Toast, TrailingSwipeMarker.View

- `let comment: SongComment` (Views/NowPlaying/SongCommentsViews.swift:130)
- `let side: CGFloat` (Views/NowPlaying/SongCommentsViews.swift:131)
- `var body: some View` (Views/NowPlaying/SongCommentsViews.swift:133)
- `static func color(for user: String) -> Color` (Views/NowPlaying/SongCommentsViews.swift:142)

### SongCommentBubble (struct)

Declared: `Views/NowPlaying/SongCommentsViews.swift:86`

Used by 1 files: `Views/NowPlaying/NowPlayingProgressBars.swift` 1

Uses: CommentMatchOption, Design, Design.Control, Design.Corner, Design.Space, EqualizerBars, InitialPicture, ListFadeMask, MediaItem, MessageBar, PageSwipeHaptic, PageSwipeState, Palette, PlaybackClock, ResolvedSong, SongComment, SongCommentAvatar, SongCommentBubbleLane, SongCommentCountButton, SongCommentMatchPicker, SongCommentRow, SongCommentSort, SongCommentTail, SongCommentTimeButton, SongCommentVersionSwipe, SongComments, SongCommentsPane, SongLength, Toast, TrailingSwipeMarker.View

- `let comment: SongComment` (Views/NowPlaying/SongCommentsViews.swift:87)
- `let time: TimeInterval` (Views/NowPlaying/SongCommentsViews.swift:88)
- `let likes: Int` (Views/NowPlaying/SongCommentsViews.swift:89)
- `let action: () -> Void` (Views/NowPlaying/SongCommentsViews.swift:90)
- `var body: some View` (Views/NowPlaying/SongCommentsViews.swift:92)

### SongCommentBubbleLane (struct)

Declared: `Views/NowPlaying/SongCommentsViews.swift:40`

Used by 1 files: `Views/NowPlaying/NowPlayingProgressBars.swift` 1

Uses: CommentMatchOption, Design, Design.Control, Design.Corner, Design.Space, EqualizerBars, InitialPicture, ListFadeMask, MediaItem, MessageBar, PageSwipeHaptic, PageSwipeState, Palette, PlaybackClock, ResolvedSong, SongComment, SongCommentAvatar, SongCommentBubble, SongCommentCountButton, SongCommentMatchPicker, SongCommentRow, SongCommentSort, SongCommentTail, SongCommentTimeButton, SongCommentVersionSwipe, SongComments, SongCommentsPane, SongLength, Toast, TrailingSwipeMarker.View

- `let anchorX: CGFloat` (Views/NowPlaying/SongCommentsViews.swift:41)
- `let top: CGFloat` (Views/NowPlaying/SongCommentsViews.swift:42)
- `let low: CGFloat` (Views/NowPlaying/SongCommentsViews.swift:43)
- `let high: CGFloat` (Views/NowPlaying/SongCommentsViews.swift:44)
- `static let tailSize` (Views/NowPlaying/SongCommentsViews.swift:46)
- `func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize` (Views/NowPlaying/SongCommentsViews.swift:48)
- `func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ())` (Views/NowPlaying/SongCommentsViews.swift:52)

### SongCommentCountButton (struct)

Declared: `Views/NowPlaying/SongCommentsViews.swift:4`

Used by 3 files: `Views/NowPlaying/NowPlayingView+Title.swift` 1, `Views/NowPlaying/NowPlayingView+TitleActions.swift` 1, `Views/NowPlaying/QueueListView.swift` 1

Uses: CommentMatchOption, Design, Design.Control, Design.Corner, Design.Space, EqualizerBars, InitialPicture, ListFadeMask, MediaItem, MessageBar, PageSwipeHaptic, PageSwipeState, Palette, PlaybackClock, ResolvedSong, SongComment, SongCommentAvatar, SongCommentBubble, SongCommentBubbleLane, SongCommentMatchPicker, SongCommentRow, SongCommentSort, SongCommentTail, SongCommentTimeButton, SongCommentVersionSwipe, SongComments, SongCommentsPane, SongLength, Toast, TrailingSwipeMarker.View

- `let isOn: Bool` (Views/NowPlaying/SongCommentsViews.swift:5)
- `let action: () -> Void` (Views/NowPlaying/SongCommentsViews.swift:6)
- `static let width: CGFloat` (Views/NowPlaying/SongCommentsViews.swift:10)
- `var body: some View` (Views/NowPlaying/SongCommentsViews.swift:12)
- `static func label(_ count: Int) -> String` (Views/NowPlaying/SongCommentsViews.swift:33)

### SongCommentFocus (struct)

Declared: `Views/NowPlaying/SongComments.swift:71`

Used by: no other file.

Uses: CommentAge, CommentMatchOption, CommentRow, CommentSort, CommentSource, CommentTimeRule, CommentTimeTap, CommentVersionShelf, CommentWave, CommentsService, MediaItem, MusicBackend, PendingComment, ResolvedSong, SongComment, SongCommentMoment, SongCommentReplyTarget, SongCommentSamples, SongCommentSort, SongComments, Toast

- `let id: String` (Views/NowPlaying/SongComments.swift:72)
- `let token: Int` (Views/NowPlaying/SongComments.swift:73)

### SongCommentMatchPicker (struct)

Declared: `Views/NowPlaying/SongCommentsViews.swift:154`

Used by: no other file.

Uses: CommentMatchOption, Design, Design.Control, Design.Corner, Design.Space, EqualizerBars, InitialPicture, ListFadeMask, MediaItem, MessageBar, PageSwipeHaptic, PageSwipeState, Palette, PlaybackClock, ResolvedSong, SongComment, SongCommentAvatar, SongCommentBubble, SongCommentBubbleLane, SongCommentCountButton, SongCommentRow, SongCommentSort, SongCommentTail, SongCommentTimeButton, SongCommentVersionSwipe, SongComments, SongCommentsPane, SongLength, Toast, TrailingSwipeMarker.View

- `var body: some View` (Views/NowPlaying/SongCommentsViews.swift:158)
- `static func detail(_ song: ResolvedSong) -> String` (Views/NowPlaying/SongCommentsViews.swift:231)

### SongCommentMoment (struct)

Declared: `Views/NowPlaying/SongComments.swift:59`

Used by: no other file.

Uses: CommentAge, CommentMatchOption, CommentRow, CommentSort, CommentSource, CommentTimeRule, CommentTimeTap, CommentVersionShelf, CommentWave, CommentsService, MediaItem, MusicBackend, PendingComment, ResolvedSong, SongComment, SongCommentFocus, SongCommentReplyTarget, SongCommentSamples, SongCommentSort, SongComments, Toast

- `let time: TimeInterval` (Views/NowPlaying/SongComments.swift:60)
- `let comment: SongComment` (Views/NowPlaying/SongComments.swift:61)

### SongCommentReplyTarget (struct)

Declared: `Views/NowPlaying/SongComments.swift:64`

Used by: no other file.

Uses: CommentAge, CommentMatchOption, CommentRow, CommentSort, CommentSource, CommentTimeRule, CommentTimeTap, CommentVersionShelf, CommentWave, CommentsService, MediaItem, MusicBackend, PendingComment, ResolvedSong, SongComment, SongCommentFocus, SongCommentMoment, SongCommentSamples, SongCommentSort, SongComments, Toast

- `let parentID: String` (Views/NowPlaying/SongComments.swift:65)
- `let replyID: String` (Views/NowPlaying/SongComments.swift:66)
- `let user: String` (Views/NowPlaying/SongComments.swift:67)
- `let isMine: Bool` (Views/NowPlaying/SongComments.swift:68)

### SongCommentRow (struct)

Declared: `Views/NowPlaying/SongCommentsViews.swift:507`

Used by: no other file.

Uses: CommentMatchOption, Design, Design.Control, Design.Corner, Design.Space, EqualizerBars, InitialPicture, ListFadeMask, MediaItem, MessageBar, PageSwipeHaptic, PageSwipeState, Palette, PlaybackClock, ResolvedSong, SongComment, SongCommentAvatar, SongCommentBubble, SongCommentBubbleLane, SongCommentCountButton, SongCommentMatchPicker, SongCommentSort, SongCommentTail, SongCommentTimeButton, SongCommentVersionSwipe, SongComments, SongCommentsPane, SongLength, Toast, TrailingSwipeMarker.View

- `let comment: SongComment` (Views/NowPlaying/SongCommentsViews.swift:508)
- `let parentID: String` (Views/NowPlaying/SongCommentsViews.swift:509)
- `let isReply: Bool` (Views/NowPlaying/SongCommentsViews.swift:510)
- `let flashToken: Int` (Views/NowPlaying/SongCommentsViews.swift:511)
- `var onSeek: (TimeInterval) -> Void` (Views/NowPlaying/SongCommentsViews.swift:512)
- `var body: some View` (Views/NowPlaying/SongCommentsViews.swift:523)

### SongCommentSamples (enum)

Declared: `Views/NowPlaying/SongComments.swift:547`

Used by: no other file.

Uses: CommentAge, CommentMatchOption, CommentRow, CommentSort, CommentSource, CommentTimeRule, CommentTimeTap, CommentVersionShelf, CommentWave, CommentsService, MediaItem, MusicBackend, PendingComment, ResolvedSong, SongComment, SongCommentFocus, SongCommentMoment, SongCommentReplyTarget, SongCommentSort, SongComments, Toast

- `static func comments(duration: TimeInterval) -> [SongComment]` (Views/NowPlaying/SongComments.swift:548)

### SongCommentSort (enum)

Declared: `Views/NowPlaying/SongComments.swift:44`

Used by 1 files: `Views/NowPlaying/SongCommentsViews.swift` 1

Uses: CommentAge, CommentMatchOption, CommentRow, CommentSort, CommentSource, CommentTimeRule, CommentTimeTap, CommentVersionShelf, CommentWave, CommentsService, MediaItem, MusicBackend, PendingComment, ResolvedSong, SongComment, SongCommentFocus, SongCommentMoment, SongCommentReplyTarget, SongCommentSamples, SongComments, Toast

Cases: top, newest, friends, timeline

- `var id: String` (Views/NowPlaying/SongComments.swift:47)
- `var title: String` (Views/NowPlaying/SongComments.swift:49)

### SongCommentTail (struct)

Declared: `Views/NowPlaying/SongCommentsViews.swift:70`

Used by 1 files: `Views/NowPlaying/NowPlayingProgressBars.swift` 1

Uses: CommentMatchOption, Design, Design.Control, Design.Corner, Design.Space, EqualizerBars, InitialPicture, ListFadeMask, MediaItem, MessageBar, PageSwipeHaptic, PageSwipeState, Palette, PlaybackClock, ResolvedSong, SongComment, SongCommentAvatar, SongCommentBubble, SongCommentBubbleLane, SongCommentCountButton, SongCommentMatchPicker, SongCommentRow, SongCommentSort, SongCommentTimeButton, SongCommentVersionSwipe, SongComments, SongCommentsPane, SongLength, Toast, TrailingSwipeMarker.View

- `func path(in rect: CGRect) -> Path` (Views/NowPlaying/SongCommentsViews.swift:71)

### SongCommentTimeButton (struct)

Declared: `Views/NowPlaying/SongCommentsViews.swift:476`

Used by: no other file.

Uses: CommentMatchOption, Design, Design.Control, Design.Corner, Design.Space, EqualizerBars, InitialPicture, ListFadeMask, MediaItem, MessageBar, PageSwipeHaptic, PageSwipeState, Palette, PlaybackClock, ResolvedSong, SongComment, SongCommentAvatar, SongCommentBubble, SongCommentBubbleLane, SongCommentCountButton, SongCommentMatchPicker, SongCommentRow, SongCommentSort, SongCommentTail, SongCommentVersionSwipe, SongComments, SongCommentsPane, SongLength, Toast, TrailingSwipeMarker.View

- `var clock: PlaybackClock` (Views/NowPlaying/SongCommentsViews.swift:477)
- `let version: String` (Views/NowPlaying/SongCommentsViews.swift:478)
- `var attached: TimeInterval?` (Views/NowPlaying/SongCommentsViews.swift:479)
- `var body: some View` (Views/NowPlaying/SongCommentsViews.swift:481)

### SongCommentVersionSwipe (enum)

Declared: `Views/NowPlaying/SongCommentsViews.swift:150`

Used by 1 files: `Views/NowPlaying/NowPlayingProgressBars.swift` 1

Uses: CommentMatchOption, Design, Design.Control, Design.Corner, Design.Space, EqualizerBars, InitialPicture, ListFadeMask, MediaItem, MessageBar, PageSwipeHaptic, PageSwipeState, Palette, PlaybackClock, ResolvedSong, SongComment, SongCommentAvatar, SongCommentBubble, SongCommentBubbleLane, SongCommentCountButton, SongCommentMatchPicker, SongCommentRow, SongCommentSort, SongCommentTail, SongCommentTimeButton, SongComments, SongCommentsPane, SongLength, Toast, TrailingSwipeMarker.View

- `static let state` (Views/NowPlaying/SongCommentsViews.swift:151)

### SongComments (class)

Declared: `Views/NowPlaying/SongComments.swift:77`

Used by 8 files: `Views/NowPlaying/LNPopupSkipInstaller.swift` 3, `Views/NowPlaying/NowPlayingProgressBars.swift` 1, `Views/NowPlaying/NowPlayingView+Layout.swift` 1, `Views/NowPlaying/NowPlayingView+Panes.swift` 2, `Views/NowPlaying/NowPlayingView+Title.swift` 1, `Views/NowPlaying/NowPlayingView+TitleActions.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 4, `Views/NowPlaying/SongCommentsViews.swift` 4

Uses: CommentAge, CommentMatchOption, CommentRow, CommentSort, CommentSource, CommentTimeRule, CommentTimeTap, CommentVersionShelf, CommentWave, CommentsService, MediaItem, MusicBackend, PendingComment, ResolvedSong, SongComment, SongCommentFocus, SongCommentMoment, SongCommentReplyTarget, SongCommentSamples, SongCommentSort, Toast

- `static let shared` (Views/NowPlaying/SongComments.swift:78)
- `nonisolated static let enabled` (Views/NowPlaying/SongComments.swift:80)
- `nonisolated static let enabled` (Views/NowPlaying/SongComments.swift:82)
- `static let popularLikes` (Views/NowPlaying/SongComments.swift:84)
- `static let momentLength: TimeInterval` (Views/NowPlaying/SongComments.swift:85)
- `private(set) var shelf` (Views/NowPlaying/SongComments.swift:87)
- `private(set) var comments: [SongComment]` (Views/NowPlaying/SongComments.swift:88)
- `private(set) var moments: [SongCommentMoment]` (Views/NowPlaying/SongComments.swift:89)
- `private(set) var liked: Set<String>` (Views/NowPlaying/SongComments.swift:90)
- `private(set) var matchOptions: [CommentMatchOption]` (Views/NowPlaying/SongComments.swift:91)
- `private(set) var markers: [String: [Int]]` (Views/NowPlaying/SongComments.swift:92)
- `var sort: SongCommentSort` (Views/NowPlaying/SongComments.swift:93)
- `var expanded: Set<String>` (Views/NowPlaying/SongComments.swift:96)
- `var replyTo: SongCommentReplyTarget?` (Views/NowPlaying/SongComments.swift:97)
- `private(set) var focus: SongCommentFocus?` (Views/NowPlaying/SongComments.swift:98)
- `private(set) var pendingFocus: String?` (Views/NowPlaying/SongComments.swift:99)
- `private(set) var isLoading` (Views/NowPlaying/SongComments.swift:100)
- `var versions: [String]` (Views/NowPlaying/SongComments.swift:112)
- `var playingVersion: String` (Views/NowPlaying/SongComments.swift:113)
- `var filter: String?` (Views/NowPlaying/SongComments.swift:114)
- `var viewedVersion: String?` (Views/NowPlaying/SongComments.swift:115)
- `var localLength: TimeInterval` (Views/NowPlaying/SongComments.swift:116)
- `var localItem: MediaItem?` (Views/NowPlaying/SongComments.swift:117)
- `var count: Int` (Views/NowPlaying/SongComments.swift:119)
- `var shown: [SongComment]` (Views/NowPlaying/SongComments.swift:123)
- `func load(songKey: String, duration: TimeInterval)` (Views/NowPlaying/SongComments.swift:144)
- `func loadMore(after id: String)` (Views/NowPlaying/SongComments.swift:170)
- `func moment(at time: TimeInterval) -> SongCommentMoment?` (Views/NowPlaying/SongComments.swift:183)
- `func likes(of comment: SongComment) -> Int` (Views/NowPlaying/SongComments.swift:187)
- `func toggleLike(_ id: String)` (Views/NowPlaying/SongComments.swift:191)
- `func toggleReplies(_ id: String)` (Views/NowPlaying/SongComments.swift:206)
- `func reply(to comment: SongComment, parentID: String)` (Views/NowPlaying/SongComments.swift:227)
- `func show(_ id: String)` (Views/NowPlaying/SongComments.swift:231)
- `func takePendingFocus()` (Views/NowPlaying/SongComments.swift:238)
- `func post(_ text: String, at time: TimeInterval?)` (Views/NowPlaying/SongComments.swift:244)
- `func delete(_ id: String)` (Views/NowPlaying/SongComments.swift:299)
- `func report(_ id: String)` (Views/NowPlaying/SongComments.swift:316)
- `func link(_ option: CommentMatchOption)` (Views/NowPlaying/SongComments.swift:378)
- `func refuseMatches()` (Views/NowPlaying/SongComments.swift:393)
- `func choose(_ version: String?)` (Views/NowPlaying/SongComments.swift:402)
- `func viewVersion(_ index: Int)` (Views/NowPlaying/SongComments.swift:407)
- `func viewVersion(named name: String)` (Views/NowPlaying/SongComments.swift:412)
- `func tap(_ comment: SongComment) -> CommentTimeTap` (Views/NowPlaying/SongComments.swift:417)
- `func waveBars(for index: Int, count: Int) -> [Float]` (Views/NowPlaying/SongComments.swift:422)
- `func length(of index: Int) -> TimeInterval?` (Views/NowPlaying/SongComments.swift:428)

### SongCommentsPane (struct)

Declared: `Views/NowPlaying/SongCommentsViews.swift:240`

Used by 1 files: `Views/NowPlaying/QueueListView.swift` 1

Uses: CommentMatchOption, Design, Design.Control, Design.Corner, Design.Space, EqualizerBars, InitialPicture, ListFadeMask, MediaItem, MessageBar, PageSwipeHaptic, PageSwipeState, Palette, PlaybackClock, ResolvedSong, SongComment, SongCommentAvatar, SongCommentBubble, SongCommentBubbleLane, SongCommentCountButton, SongCommentMatchPicker, SongCommentRow, SongCommentSort, SongCommentTail, SongCommentTimeButton, SongCommentVersionSwipe, SongComments, SongLength, Toast, TrailingSwipeMarker.View

- `let clock: PlaybackClock` (Views/NowPlaying/SongCommentsViews.swift:241)
- `var onSeek: (TimeInterval) -> Void` (Views/NowPlaying/SongCommentsViews.swift:242)
- `var body: some View` (Views/NowPlaying/SongCommentsViews.swift:258)

### SpeedPitchMenuContent (struct)

Declared: `Views/NowPlaying/PlaybackMenuContent.swift:15`

Used by 1 files: `Debug/MenuLabView.swift` 2

Uses: AccessoryCircle, AddToPlaylist, Design, Design.Control, Design.TextSize, DotMenuButton, FavoriteSymbol, LibraryState, MediaItem, MenuSlidersView, MiniBarMenu, ModSettings, MusicBackend, PlaybackCoordinator, PlayerDotMenuButton, SearchService.Section, ShareKit, SliderMenuBuilder, TapMenuButton, TrackInfoPopoverView, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View

- `var body: some View` (Views/NowPlaying/PlaybackMenuContent.swift:18)

### SwipeArmDirection (enum)

Declared: `Views/NowPlaying/LNPopupSkipInstaller.swift:6`

Used by: no other file.

Uses: AppRouter, LNPopupSkipGate, PopupCloseProbe, SkipAnchorView, SkipDragRecognizer, SkipSwipeAnchor, SkipSwipeZone, SkipTapTarget, SongComments, SongShown, SwipePreview, TouchLog

Cases: next, previous

### SwipePreview (struct)

Declared: `Views/NowPlaying/LNPopupSkipInstaller.swift:16`

Used by 3 files: `Views/NowPlaying/NativeNowPlaying.swift` 2, `Views/NowPlaying/NowPlayingView+Title.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 3

Uses: AppRouter, LNPopupSkipGate, PopupCloseProbe, SkipAnchorView, SkipDragRecognizer, SkipSwipeAnchor, SkipSwipeZone, SkipTapTarget, SongComments, SongShown, SwipeArmDirection, TouchLog

- `let title: String` (Views/NowPlaying/LNPopupSkipInstaller.swift:17)
- `let artists: String` (Views/NowPlaying/LNPopupSkipInstaller.swift:18)
- `var shown: SongShown?` (Views/NowPlaying/LNPopupSkipInstaller.swift:19)

### TapMenuButton (struct)

Declared: `Views/NowPlaying/PlaybackMenuContent.swift:155`

Used by 2 files: `Views/NowPlaying/NowPlayingView+Title.swift` 1, `Views/Shared/StatsLook.swift` 1

Uses: AccessoryCircle, AddToPlaylist, Design, Design.Control, Design.TextSize, DotMenuButton, FavoriteSymbol, LibraryState, MediaItem, MenuSlidersView, MiniBarMenu, ModSettings, MusicBackend, PlaybackCoordinator, PlayerDotMenuButton, SearchService.Section, ShareKit, SliderMenuBuilder, SpeedPitchMenuContent, TrackInfoPopoverView, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View

- `var children: () -> [UIMenuElement]` (Views/NowPlaying/PlaybackMenuContent.swift:156)
- `var text: String?` (Views/NowPlaying/PlaybackMenuContent.swift:159)
- `var fontSize: CGFloat` (Views/NowPlaying/PlaybackMenuContent.swift:160)
- `var whiteAlpha: CGFloat` (Views/NowPlaying/PlaybackMenuContent.swift:161)
- `func makeUIView(context: Context) -> UIButton` (Views/NowPlaying/PlaybackMenuContent.swift:163)
- `func updateUIView(_ button: UIButton, context: Context)` (Views/NowPlaying/PlaybackMenuContent.swift:176)
- `func makeCoordinator() -> Coordinator` (Views/NowPlaying/PlaybackMenuContent.swift:186)

### TapMenuButton.Coordinator (class)

Declared: `Views/NowPlaying/PlaybackMenuContent.swift:187`

Used by: not traced (another type has the same name).

Uses: AccessoryCircle, AddToPlaylist, Design, Design.Control, Design.TextSize, DotMenuButton, FavoriteSymbol, LibraryState, MediaItem, MenuSlidersView, MiniBarMenu, ModSettings, MusicBackend, PlaybackCoordinator, PlayerDotMenuButton, SearchService.Section, ShareKit, SliderMenuBuilder, SpeedPitchMenuContent, TrackInfoPopoverView, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View

- `var children: () -> [UIMenuElement]` (Views/NowPlaying/PlaybackMenuContent.swift:188)
- `init(children: () -> [UIMenuElement])` (Views/NowPlaying/PlaybackMenuContent.swift:189)

### TrackDestination (enum)

Declared: `Views/NowPlaying/TrackDestination.swift:5`

Used by 2 files: `Views/Library/LibraryJump.swift` 2, `Views/MCUIHost/BackroomAccessories.swift` 2

Uses: ArtistPageView, ArtworkView, Design, Design.Space, Design.TextSize, LibraryState, LocalAlbum, LocalAlbumView, MediaItem, OnlineAlbum, OnlineAlbumView, OnlineArtist, OnlineArtistView, TrackJump, TrackJumpPage, TrailingSwipeMarker.View

Cases: localAlbum, onlineAlbum, localArtist, onlineArtist, lookingUp

- `var id: String` (Views/NowPlaying/TrackDestination.swift:14)
- `static func == (a: Self, b: Self) -> Bool` (Views/NowPlaying/TrackDestination.swift:24)
- `func hash(into hasher: inout Hasher)` (Views/NowPlaying/TrackDestination.swift:25)
- `var page: some View` (Views/NowPlaying/TrackDestination.swift:27)
- `static func album(for track: MediaItem) -> TrackDestination?` (Views/NowPlaying/TrackDestination.swift:37)
- `static func artist(for track: MediaItem) -> TrackDestination?` (Views/NowPlaying/TrackDestination.swift:46)
- `static func lookUpAlbum(for track: MediaItem) async -> TrackDestination?` (Views/NowPlaying/TrackDestination.swift:56)
- `static func lookUpArtist(for track: MediaItem) async -> TrackDestination?` (Views/NowPlaying/TrackDestination.swift:65)

### TrackDestination.LookUp (enum)

Declared: `Views/NowPlaying/TrackDestination.swift:12`

Used by: no other file.

Uses: ArtistPageView, ArtworkView, Design, Design.Space, Design.TextSize, LibraryState, LocalAlbum, LocalAlbumView, MediaItem, OnlineAlbum, OnlineAlbumView, OnlineArtist, OnlineArtistView, TrackJump, TrackJumpPage, TrailingSwipeMarker.View

Cases: album, artist

### TrackInfoPopoverView (struct)

Declared: `Views/NowPlaying/TrackInfoPopoverView.swift:5`

Used by 4 files: `Views/Album/LocalAlbumView.swift` 1, `Views/Library/SongListPage.swift` 1, `Views/NowPlaying/NowPlayingView+TitleActions.swift` 1, `Views/NowPlaying/PlaybackMenuContent.swift` 2

Uses: AudioSpecs, DatabaseStore, DatabaseStore.TagOverride, Design, Design.List, Design.TextSize, LibraryState, MediaItem, SearchService.Section, SwipePager, TrailingSwipeMarker.View

- `init(track: MediaItem, in list: [MediaItem] = [])` (Views/NowPlaying/TrackInfoPopoverView.swift:8)
- `var body: some View` (Views/NowPlaying/TrackInfoPopoverView.swift:23)

### TrackInfoPresenter (enum)

Declared: `Views/NowPlaying/PlaybackMenuContent.swift:239`

Used by 1 files: `Views/MCUIHost/BackroomAccessories.swift` 1

Uses: AccessoryCircle, AddToPlaylist, Design, Design.Control, Design.TextSize, DotMenuButton, FavoriteSymbol, LibraryState, MediaItem, MenuSlidersView, MiniBarMenu, ModSettings, MusicBackend, PlaybackCoordinator, PlayerDotMenuButton, SearchService.Section, ShareKit, SliderMenuBuilder, SpeedPitchMenuContent, TapMenuButton, TrackInfoPopoverView, TrackNavMenuRows, TrailingSwipeMarker.View

- `static func trackInfo(_ track: MediaItem, from view: UIView?)` (Views/NowPlaying/PlaybackMenuContent.swift:245)
- `static func present(_ controller: UIViewController, from view: UIView?)` (Views/NowPlaying/PlaybackMenuContent.swift:254)

### TrackJumpPage (struct)

Declared: `Views/NowPlaying/TrackDestination.swift:82`

Used by: no other file.

Uses: ArtistPageView, ArtworkView, Design, Design.Space, Design.TextSize, LibraryState, LocalAlbum, LocalAlbumView, MediaItem, OnlineAlbum, OnlineAlbumView, OnlineArtist, OnlineArtistView, TrackDestination, TrackDestination.LookUp, TrackJump, TrailingSwipeMarker.View

- `let track: MediaItem` (Views/NowPlaying/TrackDestination.swift:83)
- `let kind: TrackDestination.LookUp` (Views/NowPlaying/TrackDestination.swift:84)
- `var body: some View` (Views/NowPlaying/TrackDestination.swift:88)

### TransitionFrameCapture (class)

Declared: `Views/NowPlaying/TransitionFrameCapture.swift:15`

Used by 4 files: `App/ContentView.swift` 3, `Views/NowPlaying/PopupTransition+ContentView.swift` 1, `Views/NowPlaying/PopupTransition+EarlyAnnounce.swift` 1, `Views/NowPlaying/PopupTransition+Tick.swift` 9

Uses: MusicBackend, PopupTransitionProgress, SharedGlassController, Work

- `static let shared` (Views/NowPlaying/TransitionFrameCapture.swift:16)
- `var enabled` (Views/NowPlaying/TransitionFrameCapture.swift:17)
- `var isRunning: Bool` (Views/NowPlaying/TransitionFrameCapture.swift:33)
- `var flightNumber: Int` (Views/NowPlaying/TransitionFrameCapture.swift:37)
- `func finishIfSettled(_ f: Int)` (Views/NowPlaying/TransitionFrameCapture.swift:42)
- `func noteTree(_ build: () -> String)` (Views/NowPlaying/TransitionFrameCapture.swift:53)
- `func begin(direction opening: Bool)` (Views/NowPlaying/TransitionFrameCapture.swift:59)
- `func noteBail(_ reason: String)` (Views/NowPlaying/TransitionFrameCapture.swift:80)
- `func note(p: CGFloat, stripMinY: CGFloat, bar: CGRect?, art: CGRect?, glass: CGRect?, npArt: CGRect, barAlpha: CGFloat?)` (Views/NowPlaying/TransitionFrameCapture.swift:93)
- `func saveLatest()` (Views/NowPlaying/TransitionFrameCapture.swift:135)
- `var recordedFrames: Int` (Views/NowPlaying/TransitionFrameCapture.swift:147)

### UpNextList (struct)

Declared: `Views/NowPlaying/UpNextList.swift:4`

Used by 2 files: `Views/MCUIHost/BackroomAccessories.swift` 1, `Views/NowPlaying/QueueListView.swift` 2

Uses: ArtworkView, Design, Design.Corner, Design.Space, Design.TextSize, LibraryState, MediaItem, MusicBackend, PlaybackRules, QueueScrollAnchor, QueueSwipeTip, SongSwipe, TrailingSwipeMarker.View, UpNextRow

- `var onPlayUpNext: (Int) -> Void` (Views/NowPlaying/UpNextList.swift:5)
- `var onEdges: (Bool, Bool) -> Void` (Views/NowPlaying/UpNextList.swift:6)
- `static func artistsText(for item: MediaItem) -> String` (Views/NowPlaying/UpNextList.swift:16)
- `var body: some View` (Views/NowPlaying/UpNextList.swift:22)

### UpNextRow (struct)

Declared: `Views/NowPlaying/UpNextList.swift:237`

Used by 2 files: `Debug/CornersView.swift` 1, `Views/NowPlaying/QueueListView.swift` 1

Uses: ArtworkView, Design, Design.Corner, Design.Space, Design.TextSize, LibraryState, MediaItem, MusicBackend, PlaybackRules, QueueScrollAnchor, QueueSwipeTip, SongSwipe, TrailingSwipeMarker.View, UpNextList

- `let item: MediaItem` (Views/NowPlaying/UpNextList.swift:238)
- `let artists: String` (Views/NowPlaying/UpNextList.swift:239)
- `var showSwipeTip: Bool` (Views/NowPlaying/UpNextList.swift:240)
- `var body: some View` (Views/NowPlaying/UpNextList.swift:242)

## Extensions here of types from elsewhere

### EnvironmentValues (a system type)

Extended in: `Views/NowPlaying/NativeNowPlaying.swift:29`

- `var nativeMorph: NativeMorph?` (Views/NowPlaying/NativeNowPlaying.swift:30)

### LibraryState (from Backend-State)

Extended in: `Views/NowPlaying/QueueListView.swift:540`

- `var queueSongs: [MediaItem]` (Views/NowPlaying/QueueListView.swift:541)
- `var upNextSongs: [MediaItem]` (Views/NowPlaying/QueueListView.swift:545)
- `var hasUpNext: Bool` (Views/NowPlaying/QueueListView.swift:550)
- `var barSongs: [MediaItem]` (Views/NowPlaying/QueueListView.swift:554)

### UIView (a system type)

Extended in: `Views/NowPlaying/SharedGlassController.swift:346`

- `var musicBarCapsule: UIView?` (Views/NowPlaying/SharedGlassController.swift:347)

### View (a system type)

Extended in: `Views/NowPlaying/PressStyles.swift:57`, `Views/NowPlaying/SongCommentsViews.swift:731`, `Views/NowPlaying/TransitionVisibility.swift:18`, `Views/NowPlaying/UpNextList.swift:200`

- `func playerGlass<S: Shape>(in shape: S, on: Bool = false) -> some View` (Views/NowPlaying/PressStyles.swift:58)
- `func playerGlyph<S: Shape>(in shape: S) -> some View` (Views/NowPlaying/PressStyles.swift:62)
- `func hiddenDuringTransition() -> some View` (Views/NowPlaying/TransitionVisibility.swift:20)
- `func hiddenPastDismissLanding() -> some View` (Views/NowPlaying/TransitionVisibility.swift:27)
- `func scrollCollapseDetector(onCollapseChange: (Bool) -> Void) -> some View` (Views/NowPlaying/UpNextList.swift:201)
- `func scrollEdgeTracker(onEdgeChange: (Bool, Bool) -> Void) -> some View` (Views/NowPlaying/UpNextList.swift:211)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### action (22 types)

- ActionPill: `Views/Album/AlbumActionRow.swift:158`
- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:17`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:25`
- AlbumEditDot: `Views/Album/AlbumEditPanel.swift:295`
- AlbumMenuAction: `Views/Album/AlbumDetailPieces.swift:155`
- ArtistPlayButton: `Views/Shared/UniversalButton.swift:83`
- ArtistSectionHeader: `Views/Artist/ArtistSectionHeader.swift:17`
- CircleActionButton: `Views/Album/AlbumActionRow.swift:137`
- DestructiveButton: `Views/Shared/UniversalButton.swift:64`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:48`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:3`
- HistorySongSection: `Views/History/HistorySongSection.swift:39`
- OperationText: `Core/History/OperationText.swift:46`
- SettingsTopBarButton: `Views/Shared/ToolbarChrome.swift:100`
- SocialFriendButton: `Views/Social/SocialProfile.swift:51`
- SocialIconButton: `Views/Social/SocialProfile.swift:40`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:90`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:6`
- Toast.Item: `Views/Shared/Toast.swift:21`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:112`
- TopBarCheckmark: `Views/Shared/ToolbarChrome.swift:151`
- TourStep: `Views/Onboarding/Tour.swift:52`

### animationController (2 types)

- NativeNowPlayingPresenter: `Views/NowPlaying/NativeNowPlaying.swift:486`, `Views/NowPlaying/NativeNowPlaying.swift:494`
- SheetSpike: `Debug/LaunchHooks.swift:478`, `Debug/LaunchHooks.swift:483`

### apply (7 types)

- ArtMorphController: `Views/NowPlaying/ArtMorphController.swift:104`
- CleanBook: `Core/Clean/CleanRun.swift:58`
- LibraryState: `Backend/State/LibraryState.swift:331`
- LyricsService.GeniusMeanings: `Backend/Lyrics/LyricsService.swift:575`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:143`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:44`
- SharedGlassController: `Views/NowPlaying/SharedGlassController+Apply.swift:6`

### artSide (2 types)

- NativeMiniPlayer: `Views/NowPlaying/NativeNowPlaying.swift:45`
- SettingsArtRow: `Views/Settings/SettingRow.swift:52`

### artists (16 types)

- Album: `Backend/Models/Models.swift:80`
- AlbumDetailView.RelatedAlbum: `Views/Album/AlbumDetailView+Footer.swift:28`
- LibraryState: `Backend/State/LibraryStateLists.swift:44`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:215`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:14`
- PlayHistory: `Backend/History/PlayHistory.swift:93`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:45`
- SessionArtists: `Core/History/SessionArtists.swift:16`
- SocialRecap: `Views/Social/SocialSample.swift:98`
- SocialRecapPodium: `Views/Social/SocialRecapReveal.swift:162`
- SocialSample: `Views/Social/SocialSample.swift:221`
- Song: `Backend/Models/Models.swift:51`
- StatsDay: `Core/Stats/PlayStats.swift:104`
- SwipePreview: `Views/NowPlaying/LNPopupSkipInstaller.swift:18`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:239`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:31`

### artistsText (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+Artists.swift:17`
- UpNextList: `Views/NowPlaying/UpNextList.swift:16`

### artworkMean (2 types)

- BackdropRenderer: `Views/NowPlaying/BackdropEngine.swift:149`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:40`

### attach (4 types)

- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:168`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:328`
- MCUISession: `Views/MCUIHost/MCUIMount.swift:14`
- PopupTransitionProgress: `Views/NowPlaying/PopupTransition+ContentView.swift:12`

### audioFileURL (5 types)

- AnimatedArtworkBackground: `Views/NowPlaying/AnimatedArtworkBackground.swift:19`
- AppleBackdropView: `Views/NowPlaying/AppleBackdropView.swift:29`
- ChoreographedBackdrop: `Views/NowPlaying/ChoreographedBackdrop.swift:15`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:20`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:185`

### available (2 types)

- HistorySongRow: `Views/History/HistoryPieces.swift:7`
- NativeBackdrop: `Views/NowPlaying/NativeBackdrop.swift:12`

### background (3 types)

- PanacheField: `Views/NowPlaying/PanacheDirect.swift:28`
- SwipePager: `Views/Shared/SwipePager.swift:25`
- Work: `Backend/Work/Work.swift:72`, `Backend/Work/Work.swift:81`

### barHeight (3 types)

- GlassField: `Views/Shared/ToolbarChrome.swift:226`
- SearchGlassInput: `Views/Search/SearchGlassModel.swift:23`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:63`

### barSlide (2 types)

- NowPlayingView: `Views/NowPlaying/NowPlayingView+SongSwap.swift:29`
- PlaybackRules: `Core/Playback/PlaybackRules.swift:110`

### bars (3 types)

- CommentWave: `Core/Comments/CommentVersions.swift:103`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:19`
- SongLoudness: `Backend/Playback/SongLoudness.swift:80`

### begin (9 types)

- Activity: `Backend/Support/WorkActivity.swift:65`
- ArtMorphController: `Views/NowPlaying/ArtMorphController.swift:53`
- CleanBook: `Core/Clean/CleanRun.swift:46`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:249`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:329`
- SearchRepeat: `Core/Search/SearchRepeat.swift:16`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:141`
- TouchLog: `Debug/TouchLog.swift:35`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:59`

### blackScrim (2 types)

- BackdropTuning: `Views/NowPlaying/BackdropTuning.swift:103`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:19`

### bytes (9 types)

- BackdropBlurMask: `Views/NowPlaying/BackdropBlurMask.swift:40`
- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:8`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:10`
- ModuleFetchReply: `Backend/Modules/ModuleHostScripts.swift:6`
- NetworkHost: `Core/History/NetworkLedger.swift:16`
- NetworkVisit: `Core/History/NetworkLedger.swift:7`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:110`
- ScreenPictureBook.Limits: `Debug/ScreenPictureBook.swift:15`
- ScreenPictureBook.Picture: `Debug/ScreenPictureBook.swift:20`

### cached (10 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:152`
- AlbumQualityScanner: `Backend/Albums/AlbumQuality.swift:39`
- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:113`
- ArtistPageLink: `Backend/Search/SearchService.swift:861`
- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:20`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:40`
- BackdropTextures: `Views/NowPlaying/AppleBackdropView.swift:14`
- ImageStore: `Backend/Artwork/ImageStore.swift:142`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:13`
- Store: `Backend/Store/Cache.swift:96`

### canSkipNext (3 types)

- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:55`
- SkipDragRecognizer: `Views/NowPlaying/LNPopupSkipInstaller.swift:97`
- SkipSwipeAnchor: `Views/NowPlaying/LNPopupSkipInstaller.swift:197`

### canSkipPrevious (3 types)

- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:61`
- SkipDragRecognizer: `Views/NowPlaying/LNPopupSkipInstaller.swift:98`
- SkipSwipeAnchor: `Views/NowPlaying/LNPopupSkipInstaller.swift:198`

### children (4 types)

- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:123`
- SliderMenuBuilder: `Views/NowPlaying/PlaybackMenuContent.swift:295`
- TapMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:156`
- TapMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:188`

### choose (4 types)

- AlbumHeaderLayout: `Core/Album/AlbumHeaderLayout.swift:7`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:78`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:28`
- SongComments: `Views/NowPlaying/SongComments.swift:402`

### clock (11 types)

- ChatThreads: `Core/Models/ChatThreads.swift:135`
- LyricsPane: `Views/Lyrics/LyricsPane.swift:33`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:51`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:180`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:29`
- PopupBarProgressSink: `Views/NowPlaying/PopupBar.swift:144`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:68`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:477`
- SongCommentsPane: `Views/NowPlaying/SongCommentsViews.swift:241`
- SongLength: `Core/Shared/SongLength.swift:20`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:75`

### collapsed (2 types)

- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:50`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:68`

### color (10 types)

- AlbumRowRule: `Views/Album/AlbumLight.swift:90`
- FittedMarquee: `Views/Library/LibraryListsView.swift:299`
- HistoryMapView.Stroke: `Views/History/HistoryMapView.swift:37`
- MarqueeText: `Views/NowPlaying/MarqueeText.swift:16`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:30`
- ProfileColor: `Views/Social/SocialSample.swift:10`
- SocialPerson: `Views/Social/SocialSample.swift:30`
- SongCommentAvatar: `Views/NowPlaying/SongCommentsViews.swift:142`
- TileLabel: `Views/Shared/StatsLook.swift:205`
- TrailPaint: `Views/History/HistoryMapView.swift:213`

### comment (4 types)

- SongCommentAvatar: `Views/NowPlaying/SongCommentsViews.swift:130`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:87`
- SongCommentMoment: `Views/NowPlaying/SongComments.swift:61`
- SongCommentRow: `Views/NowPlaying/SongCommentsViews.swift:508`

### commentWaveExpandedHeight (2 types)

- Design.NowPlaying: `Core/Shared/Design.swift:308`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:217`

### commentWaveHeight (2 types)

- Design.NowPlaying: `Core/Shared/Design.swift:309`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:216`

### comments (2 types)

- SongCommentSamples: `Views/NowPlaying/SongComments.swift:548`
- SongComments: `Views/NowPlaying/SongComments.swift:88`

### commentsOpenDrop (2 types)

- Design.NowPlaying: `Core/Shared/Design.swift:307`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:125`

### commit (3 types)

- BuildStamp: `App/BuildStamp.swift:4`
- HistoryStore: `Backend/History/HistoryStore.swift:546`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:20`

### container (2 types)

- PictureNest: `Core/Shared/Picture.swift:16`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:22`

### count (21 types)

- ActivityItem: `Core/Support/ActivityItem.swift:35`
- ActivityRow: `Backend/Support/WorkActivity.swift:159`
- CacheMisses: `Core/Shared/StoreLookup.swift:59`
- CreateService.Drop.Count: `Backend/Create/CreateService.swift:23`
- FreezeEntry: `Debug/FreezeEntry.swift:21`
- HomeUnread: `Views/Library/LibraryView.swift:199`
- ImportWindow: `Core/Import/ImportWindow.swift:6`
- LRUCache: `Core/Shared/LRUCache.swift:23`
- LibraryArtistRow: `Core/Library/LibraryLists.swift:22`
- LoudnessBars: `Backend/Playback/SongLoudness.swift:4`
- NoteMorph: `Core/Shared/NoteMorph.swift:11`
- RevisionHeader: `Core/History/HistoryModels.swift:67`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:107`
- SearchGenres.Card: `Views/Search/SearchGenres.swift:7`
- Shelf: `Backend/Store/Cache.swift:377`
- ShowAllButton: `Views/History/HistoryPieces.swift:80`
- SongComments: `Views/NowPlaying/SongComments.swift:119`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:6`
- StereoAudio: `Backend/Clean/CleanAudio.swift:11`
- SwipePager: `Views/Shared/SwipePager.swift:19`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:90`

### current (19 types)

- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:117`
- ArtworkStore.CoverRow: `Backend/Artwork/ArtworkStore.swift:566`
- CleanRun: `Core/Clean/CleanRun.swift:113`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:86`
- LibraryPins: `Views/Library/LibraryPins.swift:21`
- ListeningSession: `Core/History/ListeningSession.swift:49`
- Locked: `Backend/Work/Locked.swift:14`
- ModuleMoves: `Core/Modules/ModuleMoves.swift:42`
- NowPlayingHost: `Views/NowPlaying/NowPlayingHost.swift:19`
- PlayOrigin: `Backend/Playback/StartPlayback.swift:72`
- PlaySessions.Key: `Core/History/PlaySessions.swift:25`
- PlayerSnapshot: `Core/History/ListeningSession.swift:97`
- ScreenFacts: `Debug/ScreenFacts+Current.swift:6`
- SheetSpike: `Debug/LaunchHooks.swift:397`
- SocialGhost: `Views/Social/SocialProfile.swift:298`
- StoreLoad: `Backend/Store/Cache.swift:45`
- SystemVolume: `Backend/Playback/SystemVolume.swift:46`
- TourController: `Views/Onboarding/Tour.swift:114`
- VersionRow: `Views/History/PlaylistHistoryView.swift:142`

### currentTrack (3 types)

- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:43`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:20`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:65`

### darkeningScrim (2 types)

- BackdropRenderer: `Views/NowPlaying/BackdropEngine.swift:146`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:37`

### defaultValue (2 types)

- MarqueeWidthKey: `Views/NowPlaying/MarqueeText.swift:109`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:30`

### delete (5 types)

- CommentsService: `Backend/Comments/CommentsService.swift:116`
- KeychainStore: `Backend/Support/KeychainStore.swift:142`
- PlaylistBook: `Core/Library/PlaylistBook.swift:38`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:58`
- SongComments: `Views/NowPlaying/SongComments.swift:299`

### detail (14 types)

- ActivityItem: `Core/Support/ActivityItem.swift:34`
- ActivityRow: `Backend/Support/WorkActivity.swift:158`
- ActivityScan: `Backend/Support/WorkActivity.swift:13`
- AlbumQuality.Row: `Backend/Albums/AlbumQuality.swift:7`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:9`
- HistorySongLine: `Views/History/HistorySongSection.swift:5`
- HistorySongRow: `Views/History/HistoryPieces.swift:6`
- Lantern.Offer: `Backend/Support/Lantern+Shop.swift:9`
- OperationText: `Core/History/OperationText.swift:91`
- PictureCardLook: `Views/Shared/PictureCardLooks.swift:10`
- SocialSign: `Views/Social/SocialSample.swift:89`
- SongCommentMatchPicker: `Views/NowPlaying/SongCommentsViews.swift:231`
- StatsRow: `Views/Shared/StatsLook.swift:66`
- WeeklyRecapData.Sign: `Core/Stats/WeeklyRecapData.swift:26`

### device (3 types)

- BackdropRenderer: `Views/NowPlaying/BackdropEngine.swift:53`
- Lantern: `Backend/Support/Lantern+Device.swift:236`
- Lantern.Pass: `Backend/Support/Lantern.swift:17`

### diameter (2 types)

- AccessoryCircle: `Views/NowPlaying/PlaybackMenuContent.swift:53`
- DownloadRing: `Views/Album/AlbumActionMenu.swift:148`

### dragX (2 types)

- LNPopupSkipGate: `Views/NowPlaying/LNPopupSkipInstaller.swift:42`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:90`

### dragging (3 types)

- LNPopupSkipGate: `Views/NowPlaying/LNPopupSkipInstaller.swift:43`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:94`
- PageSwipeState: `Views/Shared/SwipePager.swift:194`

### duration (13 types)

- HistoryText: `Core/History/HistoryText.swift:34`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:26`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:14`
- MediaItem: `Core/Models/MusicModels.swift:28`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:9`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:57`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:181`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:31`
- PopupBarProgressSink: `Views/NowPlaying/PopupBar.swift:145`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:275`
- ScrobbleItem: `Core/Models/MusicModels.swift:186`
- SilenceScans.Saved: `Backend/AudioFiles/SilenceScans.swift:8`
- SilenceTrimmer.TrimResult: `Backend/AudioFiles/SilenceTrimmer.swift:14`

### enabled (9 types)

- AppleSignInFlag: `Views/Create/CreateView.swift:39`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:58`
- HeaderArtToy: `Views/Album/HeaderArtToy.swift:4`
- LaunchHooks: `Debug/LaunchHooks.swift:17`
- MiniBarTipAnchor: `Views/Onboarding/Tips.swift:401`
- NativeMiniPlayerAccessory: `Views/NowPlaying/NativeNowPlaying.swift:106`
- SongComments: `Views/NowPlaying/SongComments.swift:80`, `Views/NowPlaying/SongComments.swift:82`
- SwipePager: `Views/Shared/SwipePager.swift:22`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:17`

### end (12 types)

- Activity: `Backend/Support/WorkActivity.swift:76`
- CleanFade: `Core/Clean/CleanPlan.swift:19`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:254`
- HeardWord: `Core/Clean/CleanPlan.swift:6`
- LyricWord: `Core/Models/MusicModels.swift:157`
- PlaySession: `Core/History/PlaySessions.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:20`
- SessionPlaceSteps.Wait: `Core/History/SessionPlaceSteps.swift:25`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:316`
- SongComment: `Views/NowPlaying/SongComments.swift:13`
- StatsDay: `Core/Stats/PlayStats.swift:102`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:13`

### envelope (3 types)

- BackdropRenderer: `Views/NowPlaying/BackdropEngine.swift:86`
- CleanPrint: `Core/Clean/CleanPrint.swift:10`
- SongLoudness: `Backend/Playback/SongLoudness.swift:37`

### expanded (4 types)

- HistorySongSection: `Views/History/HistorySongSection.swift:34`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:14`
- ShowAllButton: `Views/History/HistoryPieces.swift:81`
- SongComments: `Views/NowPlaying/SongComments.swift:96`

### fallbackName (4 types)

- AnimatedArtworkBackground: `Views/NowPlaying/AnimatedArtworkBackground.swift:17`
- AppleBackdropView: `Views/NowPlaying/AppleBackdropView.swift:28`
- ChoreographedBackdrop: `Views/NowPlaying/ChoreographedBackdrop.swift:14`
- NativeBackdropView: `Views/NowPlaying/NativeBackdrop.swift:69`

### favorited (3 types)

- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:57`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:111`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:204`

### filter (3 types)

- CommentVersionShelf: `Core/Comments/CommentVersions.swift:35`
- PlaySessions: `Core/History/PlaySessions.swift:91`
- SongComments: `Views/NowPlaying/SongComments.swift:114`

### finish (10 types)

- BoundedIntake: `Core/Shared/BoundedIntake.swift:54`
- CleanRun: `Core/Clean/CleanRun.swift:135`
- CommentOutbox: `Core/Comments/CommentWire.swift:258`
- FrameDriver: `Views/Shared/SwipePager.swift:373`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:94`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:587`
- PageSlideDriver: `Views/Shared/SwipePager.swift:171`
- ScanQueue: `Backend/Library/ScanQueue.swift:14`
- SearchRepeat: `Core/Search/SearchRepeat.swift:22`
- TourController: `Views/Onboarding/Tour.swift:145`

### follow (14 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:5`
- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:35`
- AlbumPageRetirement: `Views/Album/AlbumPageHost.swift:33`
- CleanRun: `Core/Clean/CleanRun.swift:118`
- DeadLinkRecovery: `Backend/Playback/DeadLinkRecovery.swift:9`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:87`
- LyricLockScreenService: `Backend/Lyrics/LyricLockScreenService.swift:20`
- MusicVideoScreen: `Views/NowPlaying/MusicVideoScreen.swift:22`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:417`
- ScrubSnap: `Core/NowPlaying/ScrubSnap.swift:23`
- SongLoudness: `Backend/Playback/SongLoudness.swift:48`
- Toast: `Views/Shared/Toast.swift:67`
- ToastTopBarHiding.MarkView: `Views/Shared/Toast.swift:247`
- ZoomCoverHost: `Views/Album/ZoomCoverHost.swift:46`

### fontSize (2 types)

- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:11`
- TapMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:160`

### fullBleedActive (2 types)

- FrameVideoSource: `Views/Shared/AnimatedCover.swift:208`
- NowPlayingView: `Views/NowPlaying/NowPlayingView+Art.swift:9`

### gate (3 types)

- SkipDragRecognizer: `Views/NowPlaying/LNPopupSkipInstaller.swift:96`
- SkipSwipeAnchor: `Views/NowPlaying/LNPopupSkipInstaller.swift:196`
- SkipSwipeAnchor.Coordinator: `Views/NowPlaying/LNPopupSkipInstaller.swift:228`

### height (5 types)

- BackdropBlurMask: `Views/NowPlaying/BackdropBlurMask.swift:36`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:7`
- GlassField: `Views/Shared/ToolbarChrome.swift:224`
- PageCard: `Views/Shared/SwipePager.swift:282`
- SheetFit.Footer: `Core/Shared/SheetFit.swift:32`

### high (2 types)

- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:10`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:44`

### history (3 types)

- LibraryPins: `Views/Library/LibraryPins.swift:12`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:74`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:56`

### host (8 types)

- NetworkHost: `Core/History/NetworkLedger.swift:13`
- NetworkVisit: `Core/History/NetworkLedger.swift:4`
- NowPlayingHostMount: `Views/NowPlaying/NowPlayingHost.swift:41`
- RoadPack: `Core/History/RoadPack.swift:10`
- RoadPacks: `Backend/History/RoadPacks.swift:30`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:28`
- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:15`
- TidalLibrary: `Core/Import/WebSession/TidalLibrary.swift:15`

### install (8 types)

- DefaultModules: `Core/Modules/DefaultModules.swift:37`
- DefaultModules.Plan: `Core/Modules/DefaultModules.swift:10`
- HangStack: `App/BackroomApp.swift:405`
- MCUIMiniSwipe: `Views/MCUIHost/MCUIMount.swift:126`
- MiniBarLoading: `Views/NowPlaying/PopupBar.swift:68`
- MiniBarMenu: `Views/NowPlaying/PlaybackMenuContent.swift:270`
- MiniBarSlide: `Views/NowPlaying/PopupBar.swift:86`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:231`

### isActive (5 types)

- AnimatedArtworkBackground: `Views/NowPlaying/AnimatedArtworkBackground.swift:25`
- AppleBackdropView: `Views/NowPlaying/AppleBackdropView.swift:39`
- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:101`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:343`
- SongRow: `Views/Album/AlbumSongRow.swift:15`

### isDeleted (4 types)

- CommentRow: `Core/Comments/CommentWire.swift:109`
- PlaylistHistoryModel: `Core/History/PlaylistHistoryModel.swift:26`
- RevisionHeader: `Core/History/HistoryModels.swift:74`
- SongComment: `Views/NowPlaying/SongComments.swift:15`

### isEnabled (4 types)

- LNPopupSkipGate: `Views/NowPlaying/LNPopupSkipInstaller.swift:27`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:112`
- SpotifySettings: `Backend/Search/SpotifySettings.swift:22`
- SpotifySettings.Keys: `Backend/Search/SpotifySettings.swift:40`

### isFresh (4 types)

- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:127`
- DescriptionSource: `Core/Search/DescriptionSource.swift:19`
- SongComment: `Views/NowPlaying/SongComments.swift:16`
- StorePolicy: `Backend/Store/Cache.swift:15`

### isFriend (3 types)

- CommentRow: `Core/Comments/CommentWire.swift:88`
- SocialProfile: `Views/Social/SocialSample.swift:139`
- SongComment: `Views/NowPlaying/SongComments.swift:6`

### isLoading (5 types)

- ImageStore: `Backend/Artwork/ImageStore.swift:183`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:42`
- SongComments: `Views/NowPlaying/SongComments.swift:100`
- Store: `Backend/Store/Cache.swift:112`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:48`

### isMine (4 types)

- CommentReplyRow: `Core/Comments/CommentWire.swift:122`
- CommentRow: `Core/Comments/CommentWire.swift:89`
- SongComment: `Views/NowPlaying/SongComments.swift:7`
- SongCommentReplyTarget: `Views/NowPlaying/SongComments.swift:68`

### isOn (5 types)

- ModuleRoles: `Backend/Modules/ModuleRoles.swift:35`
- MusicFolderWatchSwitch: `Core/Library/MusicFolderChange.swift:18`
- ScreenPictures: `Debug/ScreenPictures.swift:18`
- SelectionMark: `Views/Trackers/ArtistCatalogView.swift:778`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:5`

### isOpen (4 types)

- ChoreographedBackdrop: `Views/NowPlaying/ChoreographedBackdrop.swift:17`
- NowPlayingScreen: `Views/NowPlaying/NativeNowPlaying.swift:125`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:64`
- SessionFolds: `Core/History/PlaySessions.swift:168`

### isPlaying (9 types)

- AnimatedArtworkBackground: `Views/NowPlaying/AnimatedArtworkBackground.swift:20`
- AppleBackdropView: `Views/NowPlaying/AppleBackdropView.swift:30`
- ChoreographedBackdrop: `Views/NowPlaying/ChoreographedBackdrop.swift:16`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:52`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:23`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:182`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:23`
- PlayerSnapshot: `Core/History/ListeningSession.swift:94`
- SongRow: `Views/Album/AlbumSongRow.swift:17`

### isRunning (3 types)

- ScanQueue: `Backend/Library/ScanQueue.swift:2`
- TourController: `Views/Onboarding/Tour.swift:104`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:33`

### isShown (4 types)

- AlbumPageActivity: `Views/Album/AlbumPageHost.swift:6`
- AnimatedArtworkBackground: `Views/NowPlaying/AnimatedArtworkBackground.swift:26`
- AppleBackdropView: `Views/NowPlaying/AppleBackdropView.swift:40`
- ScreenMark: `Core/Support/NamedScreen.swift:80`

### item (23 types)

- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:55`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:7`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:58`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:134`
- HistorySongRow: `Views/History/HistoryPieces.swift:4`
- HistorySongSection: `Views/History/HistorySongSection.swift:37`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:59`
- LibraryPinnedEntry: `Views/Library/LibraryHome.swift:83`
- MapTop: `Core/History/MapDays.swift:9`
- OfflineDownloadManager.DownloadBatchWrites.PendingRepair: `Backend/Library/OfflineDownloadManager.swift:535`
- PlayArt.Cover: `Core/History/PlayArt.swift:19`
- PlayHistoryEntry: `Core/Library/PlayHistoryList.swift:5`
- SocialPlay: `Views/Social/SocialSample.swift:120`
- SocialSentSongCard: `Views/Social/SongShareSheet.swift:263`
- SocialSongFind: `Core/Create/SocialSongFind.swift:41`, `Core/Create/SocialSongFind.swift:76`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:23`
- Song: `Backend/Models/Models.swift:65`
- SongCodeCard: `Views/Social/SongShareSheet.swift:218`
- SongShareSheet: `Views/Social/SongShareSheet.swift:6`
- Toast: `Views/Shared/Toast.swift:26`
- TrackerSongs: `Views/Trackers/TrackerSongs.swift:10`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:238`
- WeeklyRecapData.Track: `Core/Stats/WeeklyRecapData.swift:14`

### kind (24 types)

- ActivityItem.Key: `Core/Support/ActivityItem.swift:28`
- AppDataRegistry.Change: `Backend/SavedData/AppDataRegistry.swift:24`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:83`
- ArtistPhotoFind: `Core/Search/ArtistPhotoRules.swift:12`
- ChatLine: `Core/Models/ChatThreads.swift:28`
- CommentNotice: `Core/Comments/CommentNotice.swift:11`
- DownloadJobSnapshot.Failure: `Core/Downloads/DownloadJobSnapshot.swift:19`
- InboxEvent: `Core/Models/InboxGroups.swift:9`
- InboxGroup: `Core/Models/InboxGroups.swift:16`
- InboxNotice: `Core/Models/InboxNotices.swift:40`
- InboxNoticeRow: `Core/Models/InboxNotices.swift:18`
- LibraryEditOffer: `Backend/State/LibraryFiles.swift:5`
- LibraryEditUndo: `Core/History/LibraryEditUndo.swift:20`
- LibraryOperation: `Core/History/HistoryModels.swift:93`
- LibraryPin: `Core/Library/LibraryPinList.swift:16`
- ModuleRegistry.CatalogEntry: `Backend/Modules/ModuleRegistry.swift:68`
- PlayedSource: `Core/Playback/PlayedSource.swift:13`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:5`
- PlaylistHistoryModel.VersionLine: `Core/History/PlaylistHistoryModel.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:10`
- SessionOrigin: `Core/History/ListeningSession.swift:6`
- StatsGraphView: `Views/Stats/StatsGraph.swift:9`
- TrackJumpPage: `Views/NowPlaying/TrackDestination.swift:84`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:74`

### landing (2 types)

- GlassMorph: `Views/NowPlaying/GlassMorph.swift:144`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:20`

### length (5 types)

- CleanPrint: `Core/Clean/CleanPrint.swift:9`
- PageSwipeShift: `Views/Shared/SwipePager.swift:257`
- SocialGhost: `Views/Social/SocialProfile.swift:289`
- SongComments: `Views/NowPlaying/SongComments.swift:428`
- SongShown: `Core/SongState/SongState.swift:36`

### lighteningScrim (2 types)

- BackdropRenderer: `Views/NowPlaying/BackdropEngine.swift:145`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:36`

### liked (3 types)

- CommentReplyRow: `Core/Comments/CommentWire.swift:121`
- CommentRow: `Core/Comments/CommentWire.swift:87`
- SongComments: `Views/NowPlaying/SongComments.swift:90`

### likes (4 types)

- SongComment: `Views/NowPlaying/SongComments.swift:10`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:89`
- SongComments: `Views/NowPlaying/SongComments.swift:187`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:79`

### link (13 types)

- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:31`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:98`
- CommentsService: `Backend/Comments/CommentsService.swift:34`
- DownloadLanes: `Core/Downloads/DownloadLanes.swift:6`
- LegalDoc: `Views/Settings/LegalView.swift:18`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:153`
- Palette: `Views/Shared/Theme.swift:5`
- SheetSpike: `Debug/LaunchHooks.swift:400`
- SocialLinkBar: `Views/Social/SocialProfileCode.swift:182`
- SocialProfileCodeCard: `Views/Social/SocialProfileCode.swift:71`
- SongCodeCard: `Views/Social/SongShareSheet.swift:217`
- SongComments: `Views/NowPlaying/SongComments.swift:378`
- WikipediaText: `Core/Search/DescriptionSource.swift:7`

### load (18 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:163`
- ArtistLogo: `Backend/Search/SearchProvider.swift:132`
- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:29`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:44`
- AvatarPicture: `Views/Shared/AvatarImage.swift:60`
- Covers: `Backend/Artwork/Covers.swift:58`
- HistoryChunks: `Backend/History/HistoryChunks.swift:18`, `Backend/History/HistoryChunks.swift:34`
- ImageStore: `Backend/Artwork/ImageStore.swift:211`
- ImportAppIcons: `Backend/Import/ImportAppIcons.swift:24`
- LanternShop: `Backend/Support/Lantern+Shop.swift:39`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:112`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:65`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:70`
- SearchGenres: `Views/Search/SearchGenres.swift:16`
- SongComments: `Views/NowPlaying/SongComments.swift:144`
- SoundMatch: `Backend/Albums/SoundMatch.swift:247`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:56`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:20`

### low (2 types)

- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:8`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:43`

### make (6 types)

- CleanPrint: `Backend/Clean/CleanAudio.swift:332`
- LibraryArtistLookup: `Backend/State/LibraryArtistIndex.swift:71`
- NativeBackdrop: `Views/NowPlaying/NativeBackdrop.swift:41`
- NowPlayingAnimatedArtwork: `Backend/Artwork/NowPlayingArtwork.swift:64`
- SongShown: `Core/SongState/SongState.swift:48`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:20`

### makeBody (7 types)

- CenteredIconTipStyle: `Views/Onboarding/Tips.swift:107`
- DimPressStyle: `Views/NowPlaying/PressStyles.swift:37`
- GlassPillButtonStyle: `Views/Shared/UniversalButton.swift:45`
- PlayCirclePressStyle: `Views/NowPlaying/PressStyles.swift:18`
- PopoverStepButtonStyle: `Views/Shared/ArrowPopover.swift:27`
- SocialMoveLabel: `Views/Social/SocialProfile.swift:776`
- SolidGlassButtonStyle: `Views/Shared/UniversalButton.swift:16`

### markers (2 types)

- CommentsService: `Backend/Comments/CommentsService.swift:82`
- SongComments: `Views/NowPlaying/SongComments.swift:92`

### minimized (2 types)

- PopupBarMinimizationWatch: `Views/NowPlaying/PopupBar.swift:108`
- PopupBarTransport: `Views/NowPlaying/PopupBar.swift:16`

### modSettings (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView.swift:150`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:121`

### morph (4 types)

- NativeMiniPlayer: `Views/NowPlaying/NativeNowPlaying.swift:39`
- NativeNowPlayingPresenter: `Views/NowPlaying/NativeNowPlaying.swift:298`
- NowPlayingAnimationController: `Views/NowPlaying/NativeNowPlaying.swift:245`
- SearchView: `Views/Search/SearchView+Glass.swift:90`

### namespace (2 types)

- CommentSource: `Core/Comments/CommentWire.swift:4`
- NativeMorph: `Views/NowPlaying/NativeNowPlaying.swift:25`

### nativeMorph (2 types)

- EnvironmentValues: `Views/NowPlaying/NativeNowPlaying.swift:30`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:139`

### navRows (3 types)

- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:67`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:116`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:207`

### note (8 types)

- Activity: `Backend/Support/WorkActivity.swift:88`
- ArtworkDiary: `Backend/Artwork/ArtworkCache.swift:111`
- DescriptionSource: `Core/Search/DescriptionSource.swift:23`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:60`
- HistorySongSection: `Views/History/HistorySongSection.swift:36`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:57`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:93`
- WebImportSite: `Core/Import/LibraryImportFile.swift:47`

### offset (7 types)

- CleanCandidate: `Backend/Clean/CleanPipeline.swift:37`
- CleanPrintCompare: `Core/Clean/CleanPrint.swift:67`
- CleanPrintMatch: `Core/Clean/CleanPrint.swift:53`
- LyricOffsetPopoverView: `Views/Lyrics/LyricsPopovers.swift:104`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:12`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:44`
- TidalLibrary.Page: `Core/Import/WebSession/TidalLibrary.swift:12`

### on (2 types)

- FlightRecorder: `Debug/LaunchHooks.swift:522`
- PlayerGlass: `Views/NowPlaying/PressStyles.swift:46`

### onAddToPlaylist (7 types)

- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:60`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:113`
- LibraryHome: `Views/Library/LibraryHome.swift:90`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:254`
- NativeDotsMenu: `Views/Shared/NativeDotsMenu.swift:11`
- PinnedTile: `Views/Library/LibraryHome.swift:327`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:206`

### onClearHistory (2 types)

- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:76`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:58`

### onDismiss (2 types)

- NowPlayingScreen: `Views/NowPlaying/NativeNowPlaying.swift:127`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:30`

### onEdges (2 types)

- LyricsPane: `Views/Lyrics/LyricsPane.swift:36`
- UpNextList: `Views/NowPlaying/UpNextList.swift:6`

### onExpand (2 types)

- NativeMiniPlayer: `Views/NowPlaying/NativeNowPlaying.swift:38`
- NowPlayingScreen: `Views/NowPlaying/NativeNowPlaying.swift:130`

### onLiveScrub (2 types)

- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:61`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:184`

### onPlayHistory (2 types)

- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:78`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:60`

### onPlayUpNext (3 types)

- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:72`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:54`
- UpNextList: `Views/NowPlaying/UpNextList.swift:5`

### onScrub (2 types)

- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:60`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:183`

### onSeek (6 types)

- LyricsPane: `Views/Lyrics/LyricsPane.swift:34`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:70`
- SongCommentRow: `Views/NowPlaying/SongCommentsViews.swift:512`
- SongCommentsPane: `Views/NowPlaying/SongCommentsViews.swift:242`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:133`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:77`

### onToggleFavorite (3 types)

- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:59`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:112`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:205`

### onTrackInfo (2 types)

- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:61`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:114`

### open (10 types)

- AlbumEditOpen: `Views/Album/AlbumEditOpen.swift:7`
- AlbumZoomGrid: `Views/Album/AlbumZoomPush.swift:134`, `Views/Album/AlbumZoomPush.swift:164`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:7`
- LibraryJump: `Views/Library/LibraryJump.swift:9`
- MusicVideoScreen: `Views/NowPlaying/MusicVideoScreen.swift:11`
- PagerGate: `Views/Shared/SwipePager.swift:15`
- SocialInboxState: `Views/Social/SocialView.swift:7`
- SocialLinkOpener: `Views/Social/SocialProfileCode.swift:218`
- SocialPush: `Views/Social/SocialView.swift:117`
- SocialRoute: `Views/Social/SocialView.swift:137`

### page (14 types)

- AlbumLookup: `Core/Library/AlbumLookup.swift:25`
- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:56`
- CommentsService: `Backend/Comments/CommentsService.swift:71`
- LibraryJump: `Views/Library/LibraryJump.swift:6`
- MeaningPages: `Views/Shared/PageSwipeLanding.swift:190`
- MeaningSheet: `Views/Lyrics/LyricsPopovers.swift:6`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:25`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:402`
- SlidingTopBarButtons: `Views/Shared/SwipePager.swift:481`
- SocialPage: `Views/Social/SocialView.swift:84`
- SocialPageHost: `Views/Social/SocialView.swift:151`
- SocialRoute: `Views/Social/SocialView.swift:135`
- SwipePager: `Views/Shared/SwipePager.swift:20`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:27`

### paneBottom (2 types)

- NowPlayingPlacement: `Core/NowPlaying/NowPlayingPlacement.swift:6`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:127`

### parentID (3 types)

- PendingComment: `Core/Comments/CommentWire.swift:208`
- SongCommentReplyTarget: `Views/NowPlaying/SongComments.swift:65`
- SongCommentRow: `Views/NowPlaying/SongCommentsViews.swift:509`

### path (11 types)

- AvatarImage: `Views/Shared/AvatarImage.swift:4`
- GlassRimRing: `Views/Shared/ArtworkView.swift:159`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:13`
- PictureCardShape: `Views/Shared/ArtworkView.swift:38`
- RoadPack: `Core/History/RoadPack.swift:16`
- SidesOnlyClip: `Views/Shared/SwipePager.swift:315`
- SongCommentTail: `Views/NowPlaying/SongCommentsViews.swift:71`
- SongKey.Place: `Core/Library/SongKey.swift:37`
- TiltedCapsule: `Views/Album/AlbumActionRow.swift:417`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:9`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:5`

### phase (9 types)

- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:14`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:23`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:60`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:37`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:46`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:70`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:23`
- NativeMorphState: `Views/NowPlaying/NativeNowPlaying.swift:15`
- SearchGlassModel: `Views/Search/SearchGlassModel.swift:36`

### pinchMix (2 types)

- BackdropRenderer: `Views/NowPlaying/BackdropEngine.swift:89`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:26`

### placeSubviews (3 types)

- PictureColumnInset: `Views/Shared/ArtworkView.swift:106`
- SocialFlow: `Views/Social/SocialProfile.swift:935`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:52`

### plain (4 types)

- AccountEmail: `Core/Create/AccountForm.swift:13`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:63`
- HTMLText: `Core/Search/HTMLText.swift:8`
- ShelfItem: `Views/Album/OnlineAlbumView.swift:308`

### player (17 types)

- BackroomContextMenuButton: `Views/MCUIHost/BackroomAccessories.swift:127`
- BackroomController: `Views/MCUIHost/BackroomController.swift:9`
- BackroomFavoriteButton: `Views/MCUIHost/BackroomAccessories.swift:105`
- BackroomHostedView: `Views/MCUIHost/BackroomAccessories.swift:174`
- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:45`
- BackroomLookupView: `Views/MCUIHost/BackroomAccessories.swift:57`
- FlightVideoPrewarm: `Views/NowPlaying/FlightVideo.swift:37`
- MCUIArtworkTile: `Views/MCUIHost/BackroomController.swift:120`
- MCUIMount: `Views/MCUIHost/MCUIMount.swift:403`
- MiniPlayerSlot: `Views/NowPlaying/NativeNowPlaying.swift:506`
- MusicBackend: `Backend/Playback/MusicBackend.swift:10`
- NativeMiniPlayer: `Views/NowPlaying/NativeNowPlaying.swift:37`
- NativeMiniPlayerAccessory: `Views/NowPlaying/NativeNowPlaying.swift:107`
- NowPlayingHostMount: `Views/NowPlaying/NowPlayingHost.swift:42`
- NowPlayingScreen: `Views/NowPlaying/NativeNowPlaying.swift:124`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:82`
- PopupBarTransport: `Views/NowPlaying/PopupBar.swift:17`

### post (2 types)

- CommentsService: `Backend/Comments/CommentsService.swift:88`
- SongComments: `Views/NowPlaying/SongComments.swift:244`

### prepare (7 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:157`
- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:127`
- FlightVideoPrewarm: `Views/NowPlaying/FlightVideo.swift:15`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:371`
- NowPlayingArtworkStore: `Backend/Artwork/NowPlayingArtwork.swift:104`
- PageSwipeHaptic: `Views/Shared/SwipePager.swift:325`
- SystemVolume: `Backend/Playback/SystemVolume.swift:42`

### prepareCancelOpen (2 types)

- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:303`
- PopupTransitionProgress: `Views/NowPlaying/PopupTransition+Morph.swift:13`

### present (7 types)

- AddToPlaylist: `Views/Library/PlaylistsView.swift:171`
- FilePicker: `Views/Shared/FilePicker.swift:8`
- FittedSheet: `Views/Shared/SheetHeights.swift:95`
- HostedSheet: `Views/Shared/SheetHeights.swift:113`
- ShareKit: `Views/Shared/ShareKit.swift:11`, `Views/Shared/ShareKit.swift:27`
- SheetSpike: `Debug/LaunchHooks.swift:406`
- TrackInfoPresenter: `Views/NowPlaying/PlaybackMenuContent.swift:254`

### pressed (2 types)

- AirPlayRoutePicker: `Views/NowPlaying/AirPlayRoutePicker.swift:9`
- AirPlayRoutePicker.Coordinator: `Views/NowPlaying/AirPlayRoutePicker.swift:12`

### pressedOpacity (2 types)

- DimPressStyle: `Views/NowPlaying/PressStyles.swift:36`
- PlayCirclePressStyle: `Views/NowPlaying/PressStyles.swift:16`

### progress (12 types)

- AlbumDockFlyer: `Views/Album/AlbumRowDownloads.swift:98`
- DownloadJobSnapshot: `Core/Downloads/DownloadJobSnapshot.swift:23`
- DownloadRing: `Views/Album/AlbumActionMenu.swift:147`
- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:96`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:28`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:404`
- PageTitleSwipe.Slide: `Views/Shared/SwipePager.swift:391`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:76`
- PopupTransitionProgress: `Views/NowPlaying/PopupTransition.swift:59`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:12`
- RoadPacks: `Backend/History/RoadPacks.swift:43`
- RowDownloadRing: `Views/Album/AlbumActionMenu.swift:135`

### put (5 types)

- BackdropTextures: `Views/NowPlaying/AppleBackdropView.swift:18`
- ImageStore: `Backend/Artwork/ImageStore.swift:200`
- Shelf: `Backend/Store/Cache.swift:345`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:15`
- Store: `Backend/Store/Cache.swift:164`

### queue (12 types)

- BackdropRenderer: `Views/NowPlaying/BackdropEngine.swift:54`
- BackroomItem: `Views/MCUIHost/BackroomAccessories.swift:30`
- BackroomToggles: `Views/MCUIHost/BackroomAccessories.swift:39`
- LibraryState: `Backend/State/LibraryState.swift:247`
- ListeningSession: `Core/History/ListeningSession.swift:35`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:97`
- PlayerSnapshot: `Core/History/ListeningSession.swift:88`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:5`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:18`
- SongVideoPairs: `Core/Search/CatalogIdentity.swift:134`
- StreamAssetLoader: `Backend/Playback/StreamAssetLoader.swift:25`
- Work.Lane: `Backend/Work/Work.swift:27`

### queueArtShift (2 types)

- NowPlayingPlacement: `Core/NowPlaying/NowPlayingPlacement.swift:13`
- NowPlayingView: `Views/NowPlaying/NowPlayingView+Art.swift:8`

### radius (2 types)

- ActionWheel: `Views/Album/AlbumActionRow.swift:227`
- GlassMorph: `Views/NowPlaying/GlassMorph.swift:39`, `Views/NowPlaying/GlassMorph.swift:44`

### read (17 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:54`
- CleanAudio: `Backend/Clean/CleanAudio.swift:26`
- CoverColors: `Backend/Library/CoverColors.swift:80`
- DeezerSession: `Backend/Import/WebSessionImport/DeezerSession.swift:33`
- DefaultModules.Record: `Core/Modules/DefaultModules.swift:25`
- FLACTags: `Core/AudioFiles/FLACTags.swift:53`
- KeychainStore: `Backend/Support/KeychainStore.swift:114`
- LaunchSwitch: `Views/NowPlaying/NowPlayingHost.swift:7`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:9`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:45`
- SoundCloudSession: `Backend/Import/WebSessionImport/SoundCloudSession.swift:57`
- SpotifySession: `Backend/Import/WebSessionImport/SpotifySession.swift:69`
- StoreDisk: `Backend/Store/StoreDisk.swift:20`
- TidalSession: `Backend/Import/WebSessionImport/TidalSession.swift:38`
- WebSessionImport: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:129`
- Work.Lane: `Backend/Work/Work.swift:56`
- YouTubeMusicSession: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:187`

### recordingID (6 types)

- CommentRecording: `Core/Comments/CommentVersions.swift:4`
- CommentRow: `Core/Comments/CommentWire.swift:81`
- CommentVersion: `Core/Comments/CommentVersions.swift:18`
- PendingComment: `Core/Comments/CommentWire.swift:207`
- ResolvedSong: `Core/Comments/CommentWire.swift:142`
- SongComment: `Views/NowPlaying/SongComments.swift:19`

### refuseMatches (2 types)

- CommentsService: `Backend/Comments/CommentsService.swift:45`
- SongComments: `Views/NowPlaying/SongComments.swift:393`

### renamed (3 types)

- LibraryState: `Backend/State/LibraryState.swift:239`
- SongComment: `Views/NowPlaying/SongComments.swift:23`
- VersionComparison: `Backend/History/PlaylistDiff.swift:70`

### replies (2 types)

- CommentsService: `Backend/Comments/CommentsService.swift:78`
- SongComment: `Views/NowPlaying/SongComments.swift:14`

### replyCount (2 types)

- CommentRow: `Core/Comments/CommentWire.swift:86`
- SongComment: `Views/NowPlaying/SongComments.swift:17`

### report (6 types)

- CommentsService: `Backend/Comments/CommentsService.swift:106`
- CreateService: `Backend/Create/CreateService.swift:527`, `Backend/Create/CreateService.swift:531`
- PlainReason: `Core/Playback/PlainReason.swift:12`
- SavedFiles: `Backend/SavedData/SavedFile.swift:45`
- SocialReportStore: `Views/Social/SocialReportStore.swift:19`
- SongComments: `Views/NowPlaying/SongComments.swift:316`

### run (13 types)

- AMRFileListDump: `App/BackroomApp.swift:306`
- BackdropDump: `Views/NowPlaying/NativeBackdrop.swift:127`
- BackroomShareTile: `Views/Social/SongShareSheet.swift:195`
- CleanBook: `Core/Clean/CleanRun.swift:42`
- CleanJobs: `Backend/Clean/CleanJobs.swift:15`
- CleanPipeline: `Backend/Clean/CleanPipeline.swift:48`
- FrameDriver: `Views/Shared/SwipePager.swift:352`
- PageSlideDriver: `Views/Shared/SwipePager.swift:155`
- PausingClock: `Core/Create/PausingClock.swift:11`
- Retry: `Core/Work/Retry.swift:6`
- SongMenu: `Views/Shared/SongMenu.swift:10`
- Toast.Action: `Views/Shared/Toast.swift:14`
- WebSessionImport: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:116`

### saturation (3 types)

- BackdropTuning: `Views/NowPlaying/BackdropTuning.swift:93`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:17`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:40`

### scale (4 types)

- Dissolve.Look: `Core/Shared/Dissolve.swift:6`
- PageCard: `Views/Shared/SwipePager.swift:285`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:43`
- RoadPack: `Core/History/RoadPack.swift:12`

### score (2 types)

- SearchRelevance: `Backend/Search/SearchProvider.swift:355`
- SongComment: `Views/NowPlaying/SongComments.swift:29`

### scrimVignette (2 types)

- BackdropTuning: `Views/NowPlaying/BackdropTuning.swift:451`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:38`

### set (11 types)

- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:9`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:102`
- FileDefaults: `Backend/Settings/FileDefaults.swift:72`
- LRUCache: `Core/Shared/LRUCache.swift:39`
- LibraryShelf: `Backend/State/LibraryShelf.swift:45`
- ListBoxFrame: `Views/Shared/UniversalButton.swift:103`
- Locked: `Backend/Work/Locked.swift:18`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:114`, `Views/NowPlaying/PanacheDirect.swift:124`
- SocialInboxState: `Views/Social/SocialView.swift:14`
- SongLoading: `Backend/Playback/StartPlayback.swift:93`
- SystemVolume: `Backend/Playback/SystemVolume.swift:58`

### shape (3 types)

- PictureCardBackground: `Views/Shared/ArtworkView.swift:54`
- PlayerGlass: `Views/NowPlaying/PressStyles.swift:45`
- SolidGlassButtonStyle: `Views/Shared/UniversalButton.swift:10`

### shelf (5 types)

- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:55`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:27`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:6`
- ShelfItem: `Views/Album/OnlineAlbumView.swift:304`
- SongComments: `Views/NowPlaying/SongComments.swift:87`

### show (6 types)

- HomeChrome: `Core/Library/HomePage.swift:97`
- LibraryChromeState: `Views/Library/LibraryView.swift:68`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:143`
- SongComments: `Views/NowPlaying/SongComments.swift:231`
- Toast: `Views/Shared/Toast.swift:31`, `Views/Shared/Toast.swift:35`
- UnlockSheet: `Views/Settings/UnlockSheet.swift:17`

### showSwipeTip (2 types)

- SongRow: `Views/Album/AlbumSongRow.swift:23`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:240`

### showsComments (2 types)

- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:187`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:73`

### size (24 types)

- ArtistMotionHeader: `Views/Artist/ArtistMotionHeader.swift:9`
- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:5`
- ArtworkView: `Views/Shared/ArtworkView.swift:181`
- BackdropLUT: `Views/NowPlaying/BackdropLUT.swift:71`
- BigIcon: `Views/Shared/HandIcons.swift:37`
- ChangeCover: `Views/History/LibraryChangesView.swift:402`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:4`
- FittedMarquee: `Views/Library/LibraryListsView.swift:297`
- FolderTrim.Entry: `Core/Artwork/FolderTrim.swift:6`
- IconBox: `Views/Shared/IconBox.swift:14`
- InitialLetter: `Core/Shared/InitialLetter.swift:11`
- ItemDelta: `Core/History/HistoryModels.swift:21`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:14`
- LyricVideoRenderer: `Backend/Artwork/LyricVideoRenderer.swift:8`
- MarqueeText: `Views/NowPlaying/MarqueeText.swift:14`
- MosaicArtworkView: `Views/Library/PlaylistsView.swift:220`
- NetworkLedger: `Core/History/NetworkLedger.swift:72`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:112`
- RealFFT: `Backend/Clean/CleanAudio.swift:114`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:59`
- SizePick: `Core/Artwork/SizePick.swift:4`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:37`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:29`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:8`

### sizeThatFits (3 types)

- PictureColumnInset: `Views/Shared/ArtworkView.swift:98`
- SocialFlow: `Views/Social/SocialProfile.swift:927`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:48`

### skipGate (5 types)

- MiniPlayerSlot: `Views/NowPlaying/NativeNowPlaying.swift:507`
- NativeMiniPlayerAccessory: `Views/NowPlaying/NativeNowPlaying.swift:108`
- NowPlayingHostMount: `Views/NowPlaying/NowPlayingHost.swift:43`
- NowPlayingScreen: `Views/NowPlaying/NativeNowPlaying.swift:126`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:34`

### song (25 types)

- BackroomLink: `Core/Create/BackroomLink.swift:23`
- CommentMatchOption: `Core/Comments/CommentMatch.swift:15`
- CommentsService: `Backend/Comments/CommentsService.swift:50`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:35`, `Views/Shared/ExplicitBadge.swift:39`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:143`
- LibrarySongRow: `Views/Library/LibraryHome.swift:483`
- LibraryState: `Backend/State/LibraryState.swift:281`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:13`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:44`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:214`
- ShareKit: `Views/Shared/ShareKit.swift:39`
- SocialChartSong: `Views/Social/SocialSample.swift:165`
- SocialChats: `Views/Social/SocialChats.swift:43`
- SocialCover: `Views/Social/SocialSample.swift:307`
- SocialMessage: `Views/Social/SocialChatPage.swift:11`
- SocialNote: `Views/Social/SocialSample.swift:46`
- SocialReaction: `Views/Social/SocialSample.swift:64`
- SocialRecap: `Views/Social/SocialSample.swift:94`
- SocialRecapTrack: `Views/Social/SocialSample.swift:77`
- SocialRepliedCard: `Views/Social/SocialChatPage.swift:210`
- SongLoading: `Backend/Playback/StartPlayback.swift:90`
- SongRow: `Views/Album/AlbumSongRow.swift:9`
- SongVideoSwitchButton: `Views/Album/SongVideoSwitch.swift:33`
- SpeedingMark: `Core/History/Speeding.swift:9`
- StartPlayback: `Backend/Playback/StartPlayback.swift:17`, `Backend/Playback/StartPlayback.swift:29`

### songID (7 types)

- BackroomLink: `Core/Create/BackroomLink.swift:31`
- ChatLine: `Core/Models/ChatThreads.swift:35`
- ChatRow: `Core/Models/ChatThreads.swift:11`
- CommentNotice: `Core/Comments/CommentNotice.swift:13`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:40`
- PendingComment: `Core/Comments/CommentWire.swift:206`
- ResolvedSong: `Core/Comments/CommentWire.swift:141`

### sort (2 types)

- AlbumSortChoice: `Core/Library/AlbumOrder.swift:32`
- SongComments: `Views/NowPlaying/SongComments.swift:93`

### sourceLabel (2 types)

- MediaItem: `Backend/Search/SearchProvider.swift:326`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:52`

### space (2 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:6`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:126`

### speed (4 types)

- PanacheField: `Views/NowPlaying/PanacheDirect.swift:62`
- SpeedingMark: `Core/History/Speeding.swift:7`
- TrailFix: `Core/History/TrailFilter.swift:16`
- TrailPoint: `Core/History/TrailFilter.swift:7`

### state (12 types)

- CleanRun: `Core/Clean/CleanRun.swift:116`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:2`
- HistoryStore: `Backend/History/HistoryStore.swift:198`
- Lantern.Plan: `Backend/Support/LanternPlan.swift:10`
- LockScreenSync: `Core/Playback/LockScreenSync.swift:16`
- NativeMorph: `Views/NowPlaying/NativeNowPlaying.swift:26`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:291`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:65`
- PageSwipeShift: `Views/Shared/SwipePager.swift:253`
- SocialFriendButton: `Views/Social/SocialProfile.swift:50`
- SocialFriends: `Backend/Create/SocialFriends.swift:211`
- SongCommentVersionSwipe: `Views/NowPlaying/SongCommentsViews.swift:151`

### stop (9 types)

- BackroomController: `Views/MCUIHost/BackroomController.swift:82`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:337`
- DeadLinkRecovery: `Backend/Playback/DeadLinkRecovery.swift:29`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:269`
- FlightFramePump: `Views/NowPlaying/FlightVideo.swift:162`
- FrameDriver: `Views/Shared/SwipePager.swift:367`
- MusicFolderWatch: `Backend/Library/MusicFolderWatch.swift:21`
- PageSlideDriver: `Views/Shared/SwipePager.swift:164`
- WebSignIn: `Core/Import/WebSignIn.swift:13`

### swipeTextGap (2 types)

- Design.NowPlaying: `Core/Shared/Design.swift:376`
- NowPlayingView: `Views/NowPlaying/NowPlayingView+Title.swift:14`

### tab (4 types)

- AppRouter: `Views/Onboarding/Tour.swift:13`
- LaunchHooks: `Debug/LaunchHooks.swift:77`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:63`
- ScreenFacts: `Debug/ScreenFacts.swift:5`

### tap (4 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:48`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:93`
- Design.Control: `Core/Shared/Design.swift:19`
- SongComments: `Views/NowPlaying/SongComments.swift:417`

### tick (5 types)

- ArtToy: `Core/Album/ArtToy.swift:25`
- MapCameraClock: `Views/History/HistoryMapView.swift:208`
- PageSwipeHaptic: `Views/Shared/SwipePager.swift:335`
- PopupTransitionProgress: `Views/NowPlaying/PopupTransition+Tick.swift:25`
- SheetSpike: `Debug/LaunchHooks.swift:499`

### time (23 types)

- ActivityItem: `Core/Support/ActivityItem.swift:36`
- ActivityRow: `Backend/Support/WorkActivity.swift:160`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:14`
- ChatLine: `Core/Models/ChatThreads.swift:31`
- ChatSummary: `Core/Models/ChatThreads.swift:41`
- HistoryText: `Core/History/HistoryText.swift:26`
- Lantern.Mark: `Backend/Support/Lantern.swift:25`
- LyricLine: `Core/Models/MusicModels.swift:164`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:56`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:27`
- PastRecap: `Core/Stats/WeeklyRecapNotice.swift:29`
- PastRecapRow.Payload: `Backend/Create/CreateService.swift:994`
- PausingClock: `Core/Create/PausingClock.swift:7`
- PlaybackClock: `Backend/Playback/PlaybackClock.swift:5`
- SocialChatSummary: `Views/Social/SocialSample.swift:54`
- SocialListener: `Views/Social/SocialSample.swift:175`
- SocialMessage: `Views/Social/SocialChatPage.swift:8`
- SocialNote: `Views/Social/SocialSample.swift:47`
- SocialReaction: `Views/Social/SocialSample.swift:66`
- SocialRecap: `Views/Social/SocialSample.swift:96`
- SongComment: `Views/NowPlaying/SongComments.swift:12`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:88`
- SongCommentMoment: `Views/NowPlaying/SongComments.swift:60`

### token (2 types)

- PushDevices: `Backend/Support/PushDevices.swift:7`
- SongCommentFocus: `Views/NowPlaying/SongComments.swift:73`

### top (8 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:15`
- Design.Unlock: `Core/Shared/Design.swift:469`
- MapDay: `Core/History/MapDays.swift:16`
- MapDays: `Core/History/MapDays.swift:47`
- ScreenFacts: `Debug/ScreenFacts.swift:9`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:42`
- TipArea: `Views/Onboarding/Tips.swift:139`
- Toast: `Views/Shared/Toast.swift:27`

### track (18 types)

- ArtistCatalogView.CatalogRow: `Views/Trackers/ArtistCatalogView.swift:73`
- AttachLyricsSheet: `Views/Lyrics/AttachLyricsSheet.swift:9`
- CleanSongSheet: `Views/NowPlaying/CleanSongSheet.swift:4`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:65`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:115`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:349`
- LyricIndexEntry: `Backend/Lyrics/LyricsService.swift:5`
- LyricsPane: `Views/Lyrics/LyricsPane.swift:27`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:51`, `Views/MCUIHost/MCUIFrame.swift:58`
- PlaybackCoordinator.OverlapState: `Backend/Playback/PlaybackCoordinator.swift:69`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:201`
- ReportSheet: `Views/Create/ReportSheet.swift:5`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:4`
- ScrobbleItem: `Core/Models/MusicModels.swift:182`
- SearchView.LyricHit: `Views/Search/SearchView+Lyrics.swift:7`
- SongStats: `Core/Stats/PlayStats.swift:62`
- TrackJumpPage: `Views/NowPlaying/TrackDestination.swift:83`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:74`

### transition (3 types)

- BackdropRenderer: `Views/NowPlaying/BackdropEngine.swift:84`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:16`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:133`

### treatmentCurve (2 types)

- BackdropTuning: `Views/NowPlaying/BackdropTuning.swift:379`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:34`

### treatmentIntensity (3 types)

- BackdropRenderer: `Views/NowPlaying/BackdropEngine.swift:138`
- BackdropTuning: `Views/NowPlaying/BackdropTuning.swift:323`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:32`

### treatmentMapRange (2 types)

- BackdropTuning: `Views/NowPlaying/BackdropTuning.swift:510`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:42`

### treatmentMonochrome (2 types)

- BackdropTuning: `Views/NowPlaying/BackdropTuning.swift:483`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:41`

### treatmentVibrancy (2 types)

- BackdropTuning: `Views/NowPlaying/BackdropTuning.swift:360`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:33`

### useLUT (2 types)

- BackdropTuning: `Views/NowPlaying/BackdropTuning.swift:248`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:30`

### user (4 types)

- DeezerGateway: `Core/Import/WebSession/DeezerGateway.swift:34`
- Lantern.Pass: `Backend/Support/Lantern.swift:16`
- SongComment: `Views/NowPlaying/SongComments.swift:5`
- SongCommentReplyTarget: `Views/NowPlaying/SongComments.swift:67`

### version (19 types)

- AppAttestRequest: `Core/Support/AppAttestRequest.swift:4`
- CoverColors: `Backend/Library/CoverColors.swift:14`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:59`
- HistorySchema: `Core/History/HistoryModels.swift:4`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:4`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:14`
- LibraryState: `Backend/State/LibraryState.swift:289`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:24`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:15`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:37`
- PlaylistHistoryModel: `Core/History/PlaylistHistoryModel.swift:43`
- RoadPack: `Core/History/RoadPack.swift:11`
- RoadPacks: `Backend/History/RoadPacks.swift:46`
- ScanDiff.Row: `Core/Library/ScanDiff.swift:6`
- SongComment: `Views/NowPlaying/SongComments.swift:11`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:478`
- StorePolicy: `Backend/Store/Cache.swift:13`
- TrailStore: `Backend/History/TrailStore.swift:10`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:4`

### versions (12 types)

- AlbumVersions: `Backend/Albums/AlbumVersions.swift:14`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:15`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:32`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:42`
- LibraryDuplicatePairs: `Backend/State/LibraryFiles.swift:39`
- LibraryFiles: `Backend/State/LibraryFiles.swift:32`
- LibraryMonth: `Core/History/HistoryModels.swift:135`
- LibraryState: `Backend/State/LibraryState.swift:236`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:129`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:677`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:66`
- SongComments: `Views/NowPlaying/SongComments.swift:112`

### videoPlayer (2 types)

- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:47`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:22`

### view (5 types)

- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:116`
- BackroomAnchor: `Views/MCUIHost/BackroomAccessories.swift:156`
- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:51`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:72`
- WebViewHandle: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:5`

### viewedVersion (2 types)

- CommentVersionShelf: `Core/Comments/CommentVersions.swift:59`
- SongComments: `Views/NowPlaying/SongComments.swift:115`

### watch (8 types)

- ActivityFeed: `Backend/Support/WorkActivity.swift:204`
- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:204`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:66`
- LibraryMirrors: `Backend/State/LibraryMirrors.swift:27`, `Backend/State/LibraryState.swift:16`, `Backend/State/LibraryState.swift:22`
- LibraryShelf: `Backend/State/LibraryShelf.swift:30`, `Backend/State/LibraryShelf.swift:38`
- LibraryState: `Backend/State/LibraryState.swift:471`
- PopupBarMinimizationWatch: `Views/NowPlaying/PopupBar.swift:115`
- PopupCloseProbe: `Views/NowPlaying/LNPopupSkipInstaller.swift:237`

### weight (3 types)

- DemucsLayout: `Core/Clean/DemucsLayout.swift:28`
- FittedMarquee: `Views/Library/LibraryListsView.swift:298`
- MarqueeText: `Views/NowPlaying/MarqueeText.swift:15`

### whiteScrim (2 types)

- BackdropTuning: `Views/NowPlaying/BackdropTuning.swift:102`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:18`

### width (9 types)

- BackdropBlurMask: `Views/NowPlaying/BackdropBlurMask.swift:35`
- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:37`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:6`
- GlassRimRing: `Views/Shared/ArtworkView.swift:157`
- ImportWindow: `Core/Import/ImportWindow.swift:7`
- LibraryAlbumCell: `Views/Library/LibraryListsView.swift:250`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:15`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:10`
- TrailingFade: `Views/Shared/TrailingFade.swift:4`
