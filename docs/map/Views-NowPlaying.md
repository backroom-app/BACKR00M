# Views-NowPlaying

Folder `Backroom/Views/NowPlaying`: 37 files, 105 types, 726 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Shared (62), Views-Shared (42), Backend-Playback (24), Backend-Create (10), Backend-Library (10), Core-Models (7), Debug (7), Views-Onboarding (6), Backend-Clean (5), Backend-State (5), Backend-Support (5), Views-Album (5), Backend-Artwork (4), Backend-Search (4), Backend-Store (4), Core-Clean (4), Views-Library (4), Core-NowPlaying (3), Views-MCUIHost (3), Core-Library (2), Core-Playback (2), Views-Artist (2), App (1), Backend-Lyrics (1), Backend-Settings (1), Views-Lyrics (1), Vitrine (1).

Its types are used from: App (14), Views-MCUIHost (7), Views-Library (6), Debug (4), Views-Album (2), Views-Lyrics (2), Backend-Playback (1), Views-QueueTab (1), Views-Search (1), Views-Shared (1), Views-Stats (1).

## Files

- `Views/NowPlaying/AirPlayRoutePicker.swift`: AirPlayRoutePicker, AirPlayRoutePicker.Coordinator
- `Views/NowPlaying/AnimatedArtworkBackground.swift`: AnimatedArtworkBackground
- `Views/NowPlaying/AppleBackdropView.swift`: AppleBackdropView, AppleBackdropView.Coordinator, BackdropTextures
- `Views/NowPlaying/ArtMorphController.swift`: ArtMorphController
- `Views/NowPlaying/BackdropBlurMask.swift`: BackdropBlurMask
- `Views/NowPlaying/BackdropEngine.swift`: BackdropRenderer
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
- `Views/NowPlaying/NativeBackdrop.swift`: AppleEffectOverlay, AppleEffectOverlay.V, BackdropDump, NativeBackdrop, NativeBackdropView
- `Views/NowPlaying/NativeMorphDriver.swift`: NativeMorphDriver
- `Views/NowPlaying/NativeNowPlaying.swift`: EnvironmentValues (extension), MiniPlayerSlot, MiniPlayerSlotController, NativeMiniPlayer, NativeMiniPlayerAccessory, NativeMorph, NativeMorphState, NativeNowPlayingPresenter, NativePlayerStyle, NativeTransitionPhase, NowPlayingAnimationController, NowPlayingScreen
- `Views/NowPlaying/NowPlayingHost.swift`: LaunchSwitch, NowPlayingHost, NowPlayingHostMount
- `Views/NowPlaying/NowPlayingProgressBars.swift`: PlaybackBarRow, ProgressBarView
- `Views/NowPlaying/NowPlayingView.swift`: MusicVideoScreen, NowPlayingView
- `Views/NowPlaying/PanacheDirect.swift`: PanacheDirect, PanacheField, PanacheUniformBuffer
- `Views/NowPlaying/PlaybackMenuContent.swift`: AccessoryCircle, DotMenuButton, DotMenuButton.Coordinator, MenuSlidersView, MiniBarMenu, PlayerDotMenuButton, SliderMenuBuilder, SpeedPitchMenuContent, TapMenuButton, TapMenuButton.Coordinator, TrackInfoPresenter
- `Views/NowPlaying/PopupBar.swift`: MiniBarLoading, PopupBarMinimizationWatch, PopupBarProgressSink, PopupBarTransport
- `Views/NowPlaying/PopupTransition.swift`: PopupTransitionProgress
- `Views/NowPlaying/PressStyles.swift`: DimPressStyle, PlayCirclePressStyle, PlayerGlass, View (extension)
- `Views/NowPlaying/QueueListView.swift`: LibraryState (extension), QueueHeaderOverlay, QueueHeaderOverlay (extension), QueueTab
- `Views/NowPlaying/SharedGlassController.swift`: SharedGlassController, UIView (extension)
- `Views/NowPlaying/SongComments.swift`: SongComment, SongCommentFocus, SongCommentMoment, SongCommentReplyTarget, SongCommentSamples, SongCommentSort, SongComments
- `Views/NowPlaying/SongCommentsViews.swift`: SongCommentAvatar, SongCommentBubble, SongCommentBubbleLane, SongCommentCountButton, SongCommentRow, SongCommentTail, SongCommentTimeButton, SongCommentsPane, View (extension)
- `Views/NowPlaying/TrackDestination.swift`: TrackDestination
- `Views/NowPlaying/TrackInfoPopoverView.swift`: TrackInfoPopoverView, TrackInfoPopoverView.AudioSpecs
- `Views/NowPlaying/TransitionFrameCapture.swift`: TransitionFrameCapture
- `Views/NowPlaying/TransitionVisibility.swift`: HiddenDuringTransition, HiddenPastDismissLanding, View (extension)
- `Views/NowPlaying/UpNextList.swift`: UpNextList, UpNextRow, View (extension)

## Types

### AMRFlightCover (class)

Declared: `Views/NowPlaying/FlightVideo.swift:60`

Used by: no other file.

Uses: AnimatedArtworkService, FlightFramePump, FlightVideoPrewarm, FlightVideoView, FrameVideoSource, MusicBackend, PopupTransitionProgress

- `static func startFramePump(on layer: CALayer) -> FlightFramePump?` (Views/NowPlaying/FlightVideo.swift:62)
- `static func stopFramePump(_ pump: FlightFramePump?)` (Views/NowPlaying/FlightVideo.swift:71)
- `static func coverFrameImage() -> UIImage?` (Views/NowPlaying/FlightVideo.swift:75)
- `static func isFullBleedNow() -> Bool` (Views/NowPlaying/FlightVideo.swift:92)
- `static func flightBoxColor() -> UIColor?` (Views/NowPlaying/FlightVideo.swift:98)
- `static func isPlayingNow() -> Bool` (Views/NowPlaying/FlightVideo.swift:113)
- `static func playZoom() -> CGFloat` (Views/NowPlaying/FlightVideo.swift:117)

### AccessoryCircle (enum)

Declared: `Views/NowPlaying/PlaybackMenuContent.swift:52`

Used by 1 files: `Views/MCUIHost/BackroomAccessories.swift` 2

Uses: AddToPlaylist, DatabaseStore, Design, Design.Control, Design.TextSize, DotMenuButton, FavoriteSymbol, FavoritesStore, LibraryState, MediaItem, MenuSlidersView, MiniBarMenu, MusicBackend, PlaybackCoordinator, PlayerDotMenuButton, SearchService.Section, ShareKit, SliderMenuBuilder, SocialFriends.State, SpeedPitchMenuContent, TapMenuButton, TrackInfoPopoverView, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View

- `static let diameter: CGFloat` (Views/NowPlaying/PlaybackMenuContent.swift:53)

### AirPlayRoutePicker (struct)

Declared: `Views/NowPlaying/AirPlayRoutePicker.swift:7`

Used by 1 files: `Views/NowPlaying/NowPlayingView.swift` 1

- `var pressed: Bool` (Views/NowPlaying/AirPlayRoutePicker.swift:9)
- `func makeCoordinator() -> Coordinator` (Views/NowPlaying/AirPlayRoutePicker.swift:18)
- `func makeUIView(context: Context) -> AVRoutePickerView` (Views/NowPlaying/AirPlayRoutePicker.swift:20)
- `func updateUIView(_ uiView: AVRoutePickerView, context: Context)` (Views/NowPlaying/AirPlayRoutePicker.swift:39)

### AirPlayRoutePicker.Coordinator (class)

Declared: `Views/NowPlaying/AirPlayRoutePicker.swift:11`

Used by: not traced (another type has the same name).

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

Uses: ArtworkLoader, ArtworkStore, AudioEnvelope, BackdropRenderer, BackdropTextures, BackdropTuning, ImageKey, ImagePayload, ImageStore, Work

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

Uses: ArtworkLoader, ArtworkStore, AudioEnvelope, BackdropRenderer, BackdropTextures, BackdropTuning, ImageKey, ImagePayload, ImageStore, Work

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

Uses: AppleBackdropView, BackdropDump, Design, Design.NowPlaying, LaunchHooks, NativeBackdrop, NativeBackdropView, PrivateSymbol, SocialFriends.State, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `func makeUIView(context: Context) -> V` (Views/NowPlaying/NativeBackdrop.swift:388)
- `func updateUIView(_ v: V, context: Context)` (Views/NowPlaying/NativeBackdrop.swift:389)

### AppleEffectOverlay.V (class)

Declared: `Views/NowPlaying/NativeBackdrop.swift:373`

Used by 2 files: `Views/Album/LocalAlbumView.swift` 6, `Views/Library/LibraryHome.swift` 2

Uses: AppleBackdropView, BackdropDump, Design, Design.NowPlaying, LaunchHooks, NativeBackdrop, NativeBackdropView, PrivateSymbol, SocialFriends.State, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `var fx: CALayer?` (Views/NowPlaying/NativeBackdrop.swift:374)
- `override init(frame: CGRect)` (Views/NowPlaying/NativeBackdrop.swift:375)
- `required init?(coder: NSCoder)` (Views/NowPlaying/NativeBackdrop.swift:385)
- `override func layoutSubviews()` (Views/NowPlaying/NativeBackdrop.swift:386)

### ArtMorphController (class)

Declared: `Views/NowPlaying/ArtMorphController.swift:9`

Used by 3 files: `Views/NowPlaying/NativeMorphDriver.swift` 2, `Views/NowPlaying/PopupTransition.swift` 19, `Views/NowPlaying/SharedGlassController.swift` 1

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

Uses: AppleBackdropView, AppleEffectOverlay, AppleEffectOverlay.V, Design, Design.NowPlaying, LaunchHooks, NativeBackdrop, NativeBackdropView, PrivateSymbol, SocialFriends.State, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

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

Declared: `Views/NowPlaying/BackdropEngine.swift:52`; extended: `Views/NowPlaying/BackdropRenderer+Analysis.swift:4`

Used by 1 files: `Views/NowPlaying/AppleBackdropView.swift` 3

Uses: AudioEnvelope, BackdropBlurMask, BackdropTextures, BackdropTuning, BackdropTuning.BackdropTreatmentError, LaunchHooks, Locked, PanacheDirect, PanacheField, PanacheUniformBuffer, Work

- `init?(device: MTLDevice, pixelFormat: MTLPixelFormat, displayScale: Float)` (Views/NowPlaying/BackdropEngine.swift:191)
- `func prepareArtwork(key: String, image: UIImage?)` (Views/NowPlaying/BackdropEngine.swift:355)
- `func setAudioEnvelope(_ e: AudioEnvelope?)` (Views/NowPlaying/BackdropEngine.swift:416)
- `func syncPlayback(playing: Bool, time: Double? = nil)` (Views/NowPlaying/BackdropEngine.swift:427)
- `func setPinchTarget(_ v: Float)` (Views/NowPlaying/BackdropEngine.swift:437)
- `func finishCrossfade()` (Views/NowPlaying/BackdropEngine.swift:443)
- `func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize)` (Views/NowPlaying/BackdropEngine.swift:753)
- `func draw(in view: MTKView)` (Views/NowPlaying/BackdropEngine.swift:1385)
- `nonisolated static func rgbToHSV(_ c: SIMD4<Float>) -> (x: Double, y: Double, z: Double)` (Views/NowPlaying/BackdropRenderer+Analysis.swift:27)
- `nonisolated static func hsvToRGB(h: Double, s: Double, v: Double) -> SIMD3<Float>` (Views/NowPlaying/BackdropRenderer+Analysis.swift:42)
- `nonisolated(unsafe) static var decodedLuma: Float` (Views/NowPlaying/BackdropRenderer+Analysis.swift:71)
- `nonisolated(unsafe) static var decodedLumDriver: Float` (Views/NowPlaying/BackdropRenderer+Analysis.swift:72)
- `nonisolated static func computeDecodedLuminance(pixels: [UInt8], w: Int, h: Int)` (Views/NowPlaying/BackdropRenderer+Analysis.swift:74)
- `nonisolated static func reportLiveProbe(texture: MTLTexture, width: Int, height: Int)` (Views/NowPlaying/BackdropRenderer+Analysis.swift:101)
- `nonisolated static func reportProbe(probe: MTLTexture, ovrSig: String, dom: SIMD4<Float>, coverSat: Float, flip: Bool)` (Views/NowPlaying/BackdropRenderer+Analysis.swift:131)
- `nonisolated static func extractPalette(from image: UIImage?) -> [SIMD4<Float>]` (Views/NowPlaying/BackdropRenderer+Analysis.swift:171)

### BackdropTextures (enum)

Declared: `Views/NowPlaying/AppleBackdropView.swift:4`

Used by 1 files: `Views/NowPlaying/BackdropEngine.swift` 2

Uses: AppleBackdropView, ArtworkLoader, ArtworkStore, AudioEnvelope, BackdropRenderer, BackdropTuning, ImageKey, ImagePayload, ImageStore, Work

- `static func cached(_ name: String) -> [MTLTexture]?` (Views/NowPlaying/AppleBackdropView.swift:14)
- `static func put(_ textures: [MTLTexture], for name: String)` (Views/NowPlaying/AppleBackdropView.swift:18)

### BackdropTimingFunction (enum)

Declared: `Views/NowPlaying/BackdropTimingFunction.swift:6`

Used by 1 files: `Views/NowPlaying/BackdropTuning.swift` 1

Cases: linear, easeIn, easeOut, easeInEaseOut, smoothstep, custom

- `func eased(_ x: Float) -> Float` (Views/NowPlaying/BackdropTimingFunction.swift:39)

### BackdropTuning (enum)

Declared: `Views/NowPlaying/BackdropTuning.swift:8`

Used by 3 files: `App/BackroomApp.swift` 1, `Views/NowPlaying/AppleBackdropView.swift` 1, `Views/NowPlaying/BackdropEngine.swift` 66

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

Used by 1 files: `Views/NowPlaying/BackdropEngine.swift` 2

Uses: BackdropTimingFunction, LaunchHooks

Cases: noImage, invalidImageSize, impossibleAverageLuminance

- `var description: String` (Views/NowPlaying/BackdropTuning.swift:557)

### ChoreographedBackdrop (struct)

Declared: `Views/NowPlaying/ChoreographedBackdrop.swift:12`

Used by 2 files: `Views/NowPlaying/NowPlayingView.swift` 1, `Views/NowPlaying/PopupTransition.swift` 1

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

Uses: CleanJobs, CleanLibrary, CleanRecord, CleanRun, CleanStep, CleanStepState, CleanText, Design, Design.NowPlaying, Design.Space, DownloadRing, ExplicitBadge, MediaItem, MusicBackend, SheetBottomStack, SocialFriends.State, SongLength, TrailingSwipeMarker.View

- `let track: MediaItem` (Views/NowPlaying/CleanSongSheet.swift:4)
- `var body: some View` (Views/NowPlaying/CleanSongSheet.swift:13)

### DimPressStyle (struct)

Declared: `Views/NowPlaying/PressStyles.swift:35`

Used by 1 files: `Views/NowPlaying/NowPlayingView.swift` 3

Uses: Design, Design.NowPlaying, PlayCirclePressStyle, PlayerGlass, TrailingSwipeMarker.View

- `static let pressedOpacity` (Views/NowPlaying/PressStyles.swift:36)
- `func makeBody(configuration: Configuration) -> some View` (Views/NowPlaying/PressStyles.swift:37)

### DotMenuButton (struct)

Declared: `Views/NowPlaying/PlaybackMenuContent.swift:56`

Used by 2 files: `Views/MCUIHost/BackroomAccessories.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 1

Uses: AccessoryCircle, AddToPlaylist, DatabaseStore, Design, Design.Control, Design.TextSize, FavoriteSymbol, FavoritesStore, LibraryState, MediaItem, MenuSlidersView, MiniBarMenu, MusicBackend, PlaybackCoordinator, PlayerDotMenuButton, SearchService.Section, ShareKit, SliderMenuBuilder, SocialFriends.State, SpeedPitchMenuContent, TapMenuButton, TrackInfoPopoverView, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View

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

Uses: AccessoryCircle, AddToPlaylist, DatabaseStore, Design, Design.Control, Design.TextSize, FavoriteSymbol, FavoritesStore, LibraryState, MediaItem, MenuSlidersView, MiniBarMenu, MusicBackend, PlaybackCoordinator, PlayerDotMenuButton, SearchService.Section, ShareKit, SliderMenuBuilder, SocialFriends.State, SpeedPitchMenuContent, TapMenuButton, TrackInfoPopoverView, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View

- `var favorited: Bool` (Views/NowPlaying/PlaybackMenuContent.swift:111)
- `var onToggleFavorite: () -> Void` (Views/NowPlaying/PlaybackMenuContent.swift:112)
- `var onAddToPlaylist: () -> Void` (Views/NowPlaying/PlaybackMenuContent.swift:113)
- `var onTrackInfo: () -> Void` (Views/NowPlaying/PlaybackMenuContent.swift:114)
- `var track: MediaItem?` (Views/NowPlaying/PlaybackMenuContent.swift:115)
- `var navRows: (() -> [UIMenuElement])?` (Views/NowPlaying/PlaybackMenuContent.swift:116)
- `init(favorited: Bool, onToggleFavorite: () -> Void, onAddToPlaylist: () -> Void, onTrackInfo: () -> Void)` (Views/NowPlaying/PlaybackMenuContent.swift:117)
- `func children() -> [UIMenuElement]` (Views/NowPlaying/PlaybackMenuContent.swift:123)

### FlightFramePump (class)

Declared: `Views/NowPlaying/FlightVideo.swift:134`

Used by: no other file.

Uses: AMRFlightCover, AnimatedArtworkService, FlightVideoPrewarm, FlightVideoView, FrameVideoSource, MusicBackend, PopupTransitionProgress

- `init(layer: CALayer, source: FrameVideoSource)` (Views/NowPlaying/FlightVideo.swift:139)
- `func stop()` (Views/NowPlaying/FlightVideo.swift:157)

### FlightVideoPrewarm (class)

Declared: `Views/NowPlaying/FlightVideo.swift:8`

Used by: no other file.

Uses: AMRFlightCover, AnimatedArtworkService, FlightFramePump, FlightVideoView, FrameVideoSource, MusicBackend, PopupTransitionProgress

- `static let shared` (Views/NowPlaying/FlightVideo.swift:9)
- `func prepare(_ url: URL?)` (Views/NowPlaying/FlightVideo.swift:14)
- `func player(for url: URL) -> AVPlayer` (Views/NowPlaying/FlightVideo.swift:32)

### FlightVideoView (class)

Declared: `Views/NowPlaying/FlightVideo.swift:39`

Used by 1 files: `Views/NowPlaying/NativeMorphDriver.swift` 2

Uses: AMRFlightCover, AnimatedArtworkService, FlightFramePump, FlightVideoPrewarm, FrameVideoSource, MusicBackend, PopupTransitionProgress

- `override class var layerClass: AnyClass` (Views/NowPlaying/FlightVideo.swift:40)
- `init(url: URL, startAt: CMTime? = nil)` (Views/NowPlaying/FlightVideo.swift:44)
- `required init?(coder: NSCoder)` (Views/NowPlaying/FlightVideo.swift:54)

### GlassMorph (enum)

Declared: `Views/NowPlaying/GlassMorph.swift:24`

Used by 3 files: `Views/NowPlaying/ArtMorphController.swift` 2, `Views/NowPlaying/NativeMorphDriver.swift` 2, `Views/NowPlaying/SharedGlassController.swift` 15

Uses: Design, Design.NowPlaying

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

Declared: `Views/NowPlaying/LNPopupSkipInstaller.swift:27`

Used by 5 files: `App/ContentView.swift` 1, `Debug/LaunchHooks.swift` 1, `Views/NowPlaying/NativeNowPlaying.swift` 6, `Views/NowPlaying/NowPlayingHost.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 2

Uses: AppRouter, PopupCloseProbe, SkipAnchorView, SkipDragRecognizer, SkipSwipeAnchor, SkipTapTarget, SongComments, SwipeArmDirection, SwipePreview, TouchLog

- `var isEnabled` (Views/NowPlaying/LNPopupSkipInstaller.swift:28)
- `var tapRects: [SkipTapTarget: CGRect]` (Views/NowPlaying/LNPopupSkipInstaller.swift:29)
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

Used by 6 files: `Views/Lyrics/LyricsPane.swift` 1, `Views/Lyrics/LyricsPopovers.swift` 1, `Views/NowPlaying/QueueListView.swift` 3, `Views/NowPlaying/SongCommentsViews.swift` 1, `Views/QueueTab/DuplicatesView.swift` 1, `Views/Search/SearchView.swift` 1

Uses: Design, Design.NowPlaying, TrailingSwipeMarker.View

- `let atTop: Bool` (Views/NowPlaying/ListFadeMask.swift:10)
- `let atBottom: Bool` (Views/NowPlaying/ListFadeMask.swift:11)
- `var body: some View` (Views/NowPlaying/ListFadeMask.swift:13)

### MarqueeText (struct)

Declared: `Views/NowPlaying/MarqueeText.swift:12`

Used by 2 files: `Views/Library/LibraryListsView.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 4

Uses: Design, Design.NowPlaying, MarqueeWidthKey, SocialFriends.State, TrailingFade, TrailingSwipeMarker.View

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

Declared: `Views/NowPlaying/MarqueeText.swift:103`

Used by 1 files: `Views/Library/LibraryListsView.swift` 1

Uses: Design, Design.NowPlaying, MarqueeText, SocialFriends.State, TrailingFade, TrailingSwipeMarker.View

- `static let defaultValue: CGFloat` (Views/NowPlaying/MarqueeText.swift:104)
- `static func reduce(value: inout CGFloat, nextValue: () -> CGFloat)` (Views/NowPlaying/MarqueeText.swift:105)

### MenuSlidersView (class)

Declared: `Views/NowPlaying/PlaybackMenuContent.swift:328`

Used by: no other file.

Uses: AccessoryCircle, AddToPlaylist, DatabaseStore, Design, Design.Control, Design.TextSize, DotMenuButton, FavoriteSymbol, FavoritesStore, LibraryState, MediaItem, MiniBarMenu, MusicBackend, PlaybackCoordinator, PlayerDotMenuButton, SearchService.Section, ShareKit, SliderMenuBuilder, SocialFriends.State, SpeedPitchMenuContent, TapMenuButton, TrackInfoPopoverView, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View

- `override init(frame: CGRect)` (Views/NowPlaying/PlaybackMenuContent.swift:337)
- `required init?(coder: NSCoder)` (Views/NowPlaying/PlaybackMenuContent.swift:377)

### MiniBarLoading (enum)

Declared: `Views/NowPlaying/PopupBar.swift:65`

Used by 1 files: `App/ContentView.swift` 1

Uses: Design, Design.Control, Design.Space, PlaybackClock, PlaybackCoordinator, PopupBarMinimizationWatch, PopupBarProgressSink, PopupBarTransport, TouchLog, TrailingSwipeMarker.View

- `static func install(on bar: LNPopupBar)` (Views/NowPlaying/PopupBar.swift:68)

### MiniBarMenu (class)

Declared: `Views/NowPlaying/PlaybackMenuContent.swift:266`

Used by 2 files: `App/ContentView.swift` 1, `Views/MCUIHost/BackroomController.swift` 2

Uses: AccessoryCircle, AddToPlaylist, DatabaseStore, Design, Design.Control, Design.TextSize, DotMenuButton, FavoriteSymbol, FavoritesStore, LibraryState, MediaItem, MenuSlidersView, MusicBackend, PlaybackCoordinator, PlayerDotMenuButton, SearchService.Section, ShareKit, SliderMenuBuilder, SocialFriends.State, SpeedPitchMenuContent, TapMenuButton, TrackInfoPopoverView, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View

- `static let shared` (Views/NowPlaying/PlaybackMenuContent.swift:267)
- `init(player: PlaybackCoordinator)` (Views/NowPlaying/PlaybackMenuContent.swift:271)
- `static func install(on bar: UIView)` (Views/NowPlaying/PlaybackMenuContent.swift:275)
- `func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configurationForMenuAtLocation location: CGPoint) -> UIContextMenuConfiguration?` (Views/NowPlaying/PlaybackMenuContent.swift:280)

### MiniPlayerSlot (struct)

Declared: `Views/NowPlaying/NativeNowPlaying.swift:505`

Used by: no other file.

Uses: AlbumPresentation, CleanLibrary, ContentView, Design, Design.Control, Design.NowPlaying, Design.Space, Design.TextSize, LNPopupSkipGate, MiniPlayerSlotController, NativeMiniPlayer, NativeMiniPlayerAccessory, NativeMorph, NativeMorphState, NativeNowPlayingPresenter, NativePlayerStyle, NativeTransitionPhase, NowPlayingAnimationController, NowPlayingHost, NowPlayingScreen, NowPlayingView, PlayHistoryStore, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

- `let player: PlaybackCoordinator` (Views/NowPlaying/NativeNowPlaying.swift:506)
- `let skipGate: LNPopupSkipGate` (Views/NowPlaying/NativeNowPlaying.swift:507)
- `func makeUIViewController(context: Context) -> MiniPlayerSlotController` (Views/NowPlaying/NativeNowPlaying.swift:509)
- `func updateUIViewController(_ vc: MiniPlayerSlotController, context: Context)` (Views/NowPlaying/NativeNowPlaying.swift:514)

### MiniPlayerSlotController (class)

Declared: `Views/NowPlaying/NativeNowPlaying.swift:517`

Used by: no other file.

Uses: AlbumPresentation, CleanLibrary, ContentView, Design, Design.Control, Design.NowPlaying, Design.Space, Design.TextSize, LNPopupSkipGate, MiniPlayerSlot, NativeMiniPlayer, NativeMiniPlayerAccessory, NativeMorph, NativeMorphState, NativeNowPlayingPresenter, NativePlayerStyle, NativeTransitionPhase, NowPlayingAnimationController, NowPlayingHost, NowPlayingScreen, NowPlayingView, PlayHistoryStore, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

- `override func viewDidLayoutSubviews()` (Views/NowPlaying/NativeNowPlaying.swift:518)

### MusicVideoScreen (enum)

Declared: `Views/NowPlaying/NowPlayingView.swift:1603`

Used by: no other file.

Uses: AddToPlaylist, AirPlayRoutePicker, AnimatedArtworkService, AppRouter, ArtistMenuTip, ArtworkView, BigIcon, CenteredIconTipStyle, ChoreographedBackdrop, CleanLibrary, CleanSongSheet, Design, Design.Control, Design.NowPlaying, Design.Space, DimPressStyle, DotMenuButton, ExplicitBadge, FavoriteSymbol, FavoritesStore, FrameVideoSource, FrameVideoView, IconBox, LNPopupSkipGate, LibraryState, LyricsService, MarqueeText, MediaItem, ModSettings, MusicBackend, NativeMorph, NowPlayingClose, NowPlayingPlacement, NowPlayingSwipeTip, NowPlayingView, PlayCirclePressStyle, PlayHistoryEntry, PlaybackBarRow, PlaybackClock, PopupTransitionProgress, ProgressBarView, QueueHeaderOverlay, SkipSwipeAnchor, SocialFriends.State, SongCommentCountButton, SongComments, SwipePreview, TapMenuButton, TopController, TrackInfoPopoverView, TrackNavMenuRows, TrailingSwipeMarker.View, VitrineNowPlayingHost

- `static func open(_ player: AVPlayer)` (Views/NowPlaying/NowPlayingView.swift:1606)
- `static func follow(_ player: AVPlayer?)` (Views/NowPlaying/NowPlayingView.swift:1617)

### NativeBackdrop (enum)

Declared: `Views/NowPlaying/NativeBackdrop.swift:11`

Used by 2 files: `Backend/Playback/PlaybackCoordinator.swift` 1, `Views/NowPlaying/AnimatedArtworkBackground.swift` 1

Uses: AppleBackdropView, AppleEffectOverlay, AppleEffectOverlay.V, BackdropDump, Design, Design.NowPlaying, LaunchHooks, NativeBackdropView, PrivateSymbol, SocialFriends.State, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `static let available: Bool` (Views/NowPlaying/NativeBackdrop.swift:12)
- `static let hasIntensity: Bool` (Views/NowPlaying/NativeBackdrop.swift:25)
- `static func make(_ image: UIImage?) -> AnyView` (Views/NowPlaying/NativeBackdrop.swift:41)

### NativeBackdropView (struct)

Declared: `Views/NowPlaying/NativeBackdrop.swift:67`

Used by 1 files: `Views/NowPlaying/AnimatedArtworkBackground.swift` 1

Uses: AppleBackdropView, AppleEffectOverlay, AppleEffectOverlay.V, BackdropDump, Design, Design.NowPlaying, LaunchHooks, NativeBackdrop, PrivateSymbol, SocialFriends.State, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `let artworkURL: URL?` (Views/NowPlaying/NativeBackdrop.swift:68)
- `let fallbackName: String` (Views/NowPlaying/NativeBackdrop.swift:69)
- `var body: some View` (Views/NowPlaying/NativeBackdrop.swift:72)

### NativeMiniPlayer (struct)

Declared: `Views/NowPlaying/NativeNowPlaying.swift:36`

Used by: no other file.

Uses: AlbumPresentation, CleanLibrary, ContentView, Design, Design.Control, Design.NowPlaying, Design.Space, Design.TextSize, LNPopupSkipGate, MiniPlayerSlot, MiniPlayerSlotController, NativeMiniPlayerAccessory, NativeMorph, NativeMorphState, NativeNowPlayingPresenter, NativePlayerStyle, NativeTransitionPhase, NowPlayingAnimationController, NowPlayingHost, NowPlayingScreen, NowPlayingView, PlayHistoryStore, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

- `var player: PlaybackCoordinator` (Views/NowPlaying/NativeNowPlaying.swift:37)
- `var onExpand: () -> Void` (Views/NowPlaying/NativeNowPlaying.swift:38)
- `let morph: NativeMorph` (Views/NowPlaying/NativeNowPlaying.swift:39)
- `static let artSide: CGFloat` (Views/NowPlaying/NativeNowPlaying.swift:45)
- `static let buttonFont` (Views/NowPlaying/NativeNowPlaying.swift:48)
- `var body: some View` (Views/NowPlaying/NativeNowPlaying.swift:50)

### NativeMiniPlayerAccessory (struct)

Declared: `Views/NowPlaying/NativeNowPlaying.swift:105`

Used by 1 files: `App/ContentView.swift` 1

Uses: AlbumPresentation, CleanLibrary, ContentView, Design, Design.Control, Design.NowPlaying, Design.Space, Design.TextSize, LNPopupSkipGate, MiniPlayerSlot, MiniPlayerSlotController, NativeMiniPlayer, NativeMorph, NativeMorphState, NativeNowPlayingPresenter, NativePlayerStyle, NativeTransitionPhase, NowPlayingAnimationController, NowPlayingHost, NowPlayingScreen, NowPlayingView, PlayHistoryStore, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

- `let enabled: Bool` (Views/NowPlaying/NativeNowPlaying.swift:106)
- `var player: PlaybackCoordinator` (Views/NowPlaying/NativeNowPlaying.swift:107)
- `let skipGate: LNPopupSkipGate` (Views/NowPlaying/NativeNowPlaying.swift:108)
- `func body(content: Content) -> some View` (Views/NowPlaying/NativeNowPlaying.swift:110)

### NativeMorph (struct)

Declared: `Views/NowPlaying/NativeNowPlaying.swift:23`

Used by 1 files: `Views/NowPlaying/NowPlayingView.swift` 2

Uses: AlbumPresentation, CleanLibrary, ContentView, Design, Design.Control, Design.NowPlaying, Design.Space, Design.TextSize, LNPopupSkipGate, MiniPlayerSlot, MiniPlayerSlotController, NativeMiniPlayer, NativeMiniPlayerAccessory, NativeMorphState, NativeNowPlayingPresenter, NativePlayerStyle, NativeTransitionPhase, NowPlayingAnimationController, NowPlayingHost, NowPlayingScreen, NowPlayingView, PlayHistoryStore, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

- `static let artID` (Views/NowPlaying/NativeNowPlaying.swift:24)
- `let namespace: Namespace.ID` (Views/NowPlaying/NativeNowPlaying.swift:25)
- `let state: NativeMorphState` (Views/NowPlaying/NativeNowPlaying.swift:26)

### NativeMorphDriver (class)

Declared: `Views/NowPlaying/NativeMorphDriver.swift:34`

Used by 2 files: `Views/NowPlaying/PopupTransition.swift` 9, `Views/NowPlaying/SharedGlassController.swift` 1

Uses: AnimatedArtworkService, ArtMorphController, Design, Design.Shared, FlightVideoView, GlassMorph, LaunchHooks, MusicBackend, PopupTransitionProgress, SharedGlassController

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

Uses: AlbumPresentation, CleanLibrary, ContentView, Design, Design.Control, Design.NowPlaying, Design.Space, Design.TextSize, LNPopupSkipGate, MiniPlayerSlot, MiniPlayerSlotController, NativeMiniPlayer, NativeMiniPlayerAccessory, NativeMorph, NativeNowPlayingPresenter, NativePlayerStyle, NativeTransitionPhase, NowPlayingAnimationController, NowPlayingHost, NowPlayingScreen, NowPlayingView, PlayHistoryStore, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

- `var style: NativePlayerStyle` (Views/NowPlaying/NativeNowPlaying.swift:14)
- `var phase: NativeTransitionPhase` (Views/NowPlaying/NativeNowPlaying.swift:15)
- `var miniHeight: CGFloat` (Views/NowPlaying/NativeNowPlaying.swift:17)
- `var backdropRuns: Bool` (Views/NowPlaying/NativeNowPlaying.swift:19)

### NativeNowPlayingPresenter (class)

Declared: `Views/NowPlaying/NativeNowPlaying.swift:288`

Used by 2 files: `Debug/LaunchHooks.swift` 2, `Views/Library/LibraryJump.swift` 1

Uses: AlbumPresentation, CleanLibrary, ContentView, Design, Design.Control, Design.NowPlaying, Design.Space, Design.TextSize, LNPopupSkipGate, MiniPlayerSlot, MiniPlayerSlotController, NativeMiniPlayer, NativeMiniPlayerAccessory, NativeMorph, NativeMorphState, NativePlayerStyle, NativeTransitionPhase, NowPlayingAnimationController, NowPlayingHost, NowPlayingScreen, NowPlayingView, PlayHistoryStore, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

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

Uses: AlbumPresentation, CleanLibrary, ContentView, Design, Design.Control, Design.NowPlaying, Design.Space, Design.TextSize, LNPopupSkipGate, MiniPlayerSlot, MiniPlayerSlotController, NativeMiniPlayer, NativeMiniPlayerAccessory, NativeMorph, NativeMorphState, NativeNowPlayingPresenter, NativeTransitionPhase, NowPlayingAnimationController, NowPlayingHost, NowPlayingScreen, NowPlayingView, PlayHistoryStore, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

Cases: mini, fullScreen

### NativeTransitionPhase (enum)

Declared: `Views/NowPlaying/NativeNowPlaying.swift:8`

Used by: no other file.

Uses: AlbumPresentation, CleanLibrary, ContentView, Design, Design.Control, Design.NowPlaying, Design.Space, Design.TextSize, LNPopupSkipGate, MiniPlayerSlot, MiniPlayerSlotController, NativeMiniPlayer, NativeMiniPlayerAccessory, NativeMorph, NativeMorphState, NativeNowPlayingPresenter, NativePlayerStyle, NowPlayingAnimationController, NowPlayingHost, NowPlayingScreen, NowPlayingView, PlayHistoryStore, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

Cases: expanding, expandingAfterCancelledDismissal, expanded, dismissingInteractively

### NowPlayingAnimationController (class)

Declared: `Views/NowPlaying/NativeNowPlaying.swift:244`

Used by: no other file.

Uses: AlbumPresentation, CleanLibrary, ContentView, Design, Design.Control, Design.NowPlaying, Design.Space, Design.TextSize, LNPopupSkipGate, MiniPlayerSlot, MiniPlayerSlotController, NativeMiniPlayer, NativeMiniPlayerAccessory, NativeMorph, NativeMorphState, NativeNowPlayingPresenter, NativePlayerStyle, NativeTransitionPhase, NowPlayingHost, NowPlayingScreen, NowPlayingView, PlayHistoryStore, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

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

Uses: AlbumPresentation, CleanLibrary, ContentView, Design, Design.Control, Design.NowPlaying, Design.Space, Design.TextSize, LNPopupSkipGate, MiniPlayerSlot, MiniPlayerSlotController, NativeMiniPlayer, NativeMiniPlayerAccessory, NativeMorph, NativeMorphState, NativeNowPlayingPresenter, NativePlayerStyle, NativeTransitionPhase, NowPlayingAnimationController, NowPlayingHost, NowPlayingView, PlayHistoryStore, PlaybackCoordinator, StartPlayback, SwipePreview, TrailingSwipeMarker.View

- `var player: PlaybackCoordinator` (Views/NowPlaying/NativeNowPlaying.swift:124)
- `let isOpen: Bool` (Views/NowPlaying/NativeNowPlaying.swift:125)
- `let skipGate: LNPopupSkipGate` (Views/NowPlaying/NativeNowPlaying.swift:126)
- `let onDismiss: () -> Void` (Views/NowPlaying/NativeNowPlaying.swift:127)
- `var morphState: NativeMorphState?` (Views/NowPlaying/NativeNowPlaying.swift:129)
- `var onExpand: () -> Void` (Views/NowPlaying/NativeNowPlaying.swift:130)
- `var body: some View` (Views/NowPlaying/NativeNowPlaying.swift:134)

### NowPlayingView (struct)

Declared: `Views/NowPlaying/NowPlayingView.swift:12`

Used by 1 files: `Views/NowPlaying/NativeNowPlaying.swift` 1

Uses: AddToPlaylist, AirPlayRoutePicker, AnimatedArtworkService, AppRouter, ArtistMenuTip, ArtworkView, BigIcon, CenteredIconTipStyle, ChoreographedBackdrop, CleanLibrary, CleanSongSheet, Design, Design.Control, Design.NowPlaying, Design.Space, DimPressStyle, DotMenuButton, ExplicitBadge, FavoriteSymbol, FavoritesStore, FrameVideoSource, FrameVideoView, IconBox, LNPopupSkipGate, LibraryState, LyricsService, MarqueeText, MediaItem, ModSettings, MusicBackend, MusicVideoScreen, NativeMorph, NowPlayingClose, NowPlayingPlacement, NowPlayingSwipeTip, PlayCirclePressStyle, PlayHistoryEntry, PlaybackBarRow, PlaybackClock, PopupTransitionProgress, ProgressBarView, QueueHeaderOverlay, SkipSwipeAnchor, SocialFriends.State, SongCommentCountButton, SongComments, SwipePreview, TapMenuButton, TopController, TrackInfoPopoverView, TrackNavMenuRows, TrailingSwipeMarker.View, VitrineNowPlayingHost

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
- `static let coverSwap` (Views/NowPlaying/NowPlayingView.swift:411)
- `var body: some View` (Views/NowPlaying/NowPlayingView.swift:1250)

### PanacheDirect (enum)

Declared: `Views/NowPlaying/PanacheDirect.swift:133`

Used by 1 files: `Views/NowPlaying/BackdropEngine.swift` 1

Uses: PanacheField, PanacheUniformBuffer

- `static let compositeFragmentName` (Views/NowPlaying/PanacheDirect.swift:142)
- `static func functions(device: MTLDevice) -> (vertex: MTLFunction, fragment: MTLFunction)?` (Views/NowPlaying/PanacheDirect.swift:148)

### PanacheField (enum)

Declared: `Views/NowPlaying/PanacheDirect.swift:25`

Used by 1 files: `Views/NowPlaying/BackdropEngine.swift` 133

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

Used by 1 files: `Views/NowPlaying/BackdropEngine.swift` 7

Uses: PanacheDirect, PanacheField

- `private(set) var bytes` (Views/NowPlaying/PanacheDirect.swift:110)
- `static let size` (Views/NowPlaying/PanacheDirect.swift:112)
- `mutating func set(_ v: Float, _ offset: Int)` (Views/NowPlaying/PanacheDirect.swift:114)
- `mutating func set(_ v: SIMD4<Float>, _ offset: Int)` (Views/NowPlaying/PanacheDirect.swift:124)
- `func withBlockBytes<R>(_ body: (UnsafeRawBufferPointer) -> R) -> R` (Views/NowPlaying/PanacheDirect.swift:128)

### PlayCirclePressStyle (struct)

Declared: `Views/NowPlaying/PressStyles.swift:8`

Used by 1 files: `Views/NowPlaying/NowPlayingView.swift` 1

Uses: Design, Design.NowPlaying, DimPressStyle, PlayerGlass, TrailingSwipeMarker.View

- `static let pressedCircle: CGFloat` (Views/NowPlaying/PressStyles.swift:11)
- `static let restCircle: CGFloat` (Views/NowPlaying/PressStyles.swift:12)
- `static let pressedGlyphScale: CGFloat` (Views/NowPlaying/PressStyles.swift:14)
- `static let pressedOpacity: Double` (Views/NowPlaying/PressStyles.swift:16)
- `func makeBody(configuration: Configuration) -> some View` (Views/NowPlaying/PressStyles.swift:18)

### PlaybackBarRow (struct)

Declared: `Views/NowPlaying/NowPlayingProgressBars.swift:179`

Used by 1 files: `Views/NowPlaying/NowPlayingView.swift` 2

Uses: AudioEnvelope, Design, Design.Control, Design.NowPlaying, Design.TextSize, Palette, PlaybackClock, ProgressBarView, ScrubSnap, SocialFriends.State, SongCommentBubble, SongCommentBubbleLane, SongCommentTail, SongComments, SongLength, SongLoudness, TrailingSwipeMarker.View, WaveformBars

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

Declared: `Views/NowPlaying/PlaybackMenuContent.swift:204`

Used by 1 files: `Views/NowPlaying/QueueListView.swift` 1

Uses: AccessoryCircle, AddToPlaylist, DatabaseStore, Design, Design.Control, Design.TextSize, DotMenuButton, FavoriteSymbol, FavoritesStore, LibraryState, MediaItem, MenuSlidersView, MiniBarMenu, MusicBackend, PlaybackCoordinator, SearchService.Section, ShareKit, SliderMenuBuilder, SocialFriends.State, SpeedPitchMenuContent, TapMenuButton, TrackInfoPopoverView, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View

- `let track: MediaItem?` (Views/NowPlaying/PlaybackMenuContent.swift:206)
- `var favorited: Bool` (Views/NowPlaying/PlaybackMenuContent.swift:209)
- `var onToggleFavorite: (() -> Void)?` (Views/NowPlaying/PlaybackMenuContent.swift:210)
- `var onAddToPlaylist: ((MediaItem) -> Void)?` (Views/NowPlaying/PlaybackMenuContent.swift:211)
- `var navRows: (() -> [UIMenuElement])?` (Views/NowPlaying/PlaybackMenuContent.swift:212)
- `var body: some View` (Views/NowPlaying/PlaybackMenuContent.swift:216)

### PlayerGlass (struct)

Declared: `Views/NowPlaying/PressStyles.swift:44`

Used by: no other file.

Uses: Design, Design.NowPlaying, DimPressStyle, PlayCirclePressStyle, TrailingSwipeMarker.View

- `let shape: S` (Views/NowPlaying/PressStyles.swift:45)
- `let on: Bool` (Views/NowPlaying/PressStyles.swift:46)
- `func body(content: Content) -> some View` (Views/NowPlaying/PressStyles.swift:48)

### PopupBarMinimizationWatch (class)

Declared: `Views/NowPlaying/PopupBar.swift:91`

Used by 1 files: `App/ContentView.swift` 1

Uses: Design, Design.Control, Design.Space, MiniBarLoading, PlaybackClock, PlaybackCoordinator, PopupBarProgressSink, PopupBarTransport, TouchLog, TrailingSwipeMarker.View

- `var minimized` (Views/NowPlaying/PopupBar.swift:92)
- `var currentBar: LNPopupBar?` (Views/NowPlaying/PopupBar.swift:96)
- `func watch(_ bar: LNPopupBar)` (Views/NowPlaying/PopupBar.swift:99)

### PopupBarProgressSink (struct)

Declared: `Views/NowPlaying/PopupBar.swift:127`

Used by 1 files: `App/ContentView.swift` 1

Uses: Design, Design.Control, Design.Space, MiniBarLoading, PlaybackClock, PlaybackCoordinator, PopupBarMinimizationWatch, PopupBarTransport, TouchLog, TrailingSwipeMarker.View

- `var clock: PlaybackClock` (Views/NowPlaying/PopupBar.swift:128)
- `let duration: TimeInterval` (Views/NowPlaying/PopupBar.swift:129)
- `var body: some View` (Views/NowPlaying/PopupBar.swift:131)

### PopupBarTransport (struct)

Declared: `Views/NowPlaying/PopupBar.swift:15`

Used by 1 files: `App/ContentView.swift` 1

Uses: Design, Design.Control, Design.Space, MiniBarLoading, PlaybackClock, PlaybackCoordinator, PopupBarMinimizationWatch, PopupBarProgressSink, TouchLog, TrailingSwipeMarker.View

- `let minimized: PopupBarMinimizationWatch` (Views/NowPlaying/PopupBar.swift:16)
- `var player: PlaybackCoordinator` (Views/NowPlaying/PopupBar.swift:17)
- `var body: some ToolbarContent` (Views/NowPlaying/PopupBar.swift:19)

### PopupCloseProbe (class)

Declared: `Views/NowPlaying/LNPopupSkipInstaller.swift:232`

Used by 1 files: `App/ContentView.swift` 1

Uses: AppRouter, LNPopupSkipGate, SkipAnchorView, SkipDragRecognizer, SkipSwipeAnchor, SkipTapTarget, SongComments, SwipeArmDirection, SwipePreview, TouchLog

- `static let shared` (Views/NowPlaying/LNPopupSkipInstaller.swift:233)
- `func watch(_ contentView: LNPopupContentView)` (Views/NowPlaying/LNPopupSkipInstaller.swift:236)

### PopupTransitionProgress (class)

Declared: `Views/NowPlaying/PopupTransition.swift:55`

Used by 10 files: `App/ContentView.swift` 6, `Views/NowPlaying/ArtMorphController.swift` 5, `Views/NowPlaying/ChoreographedBackdrop.swift` 1, `Views/NowPlaying/FlightVideo.swift` 1, `Views/NowPlaying/NativeMorphDriver.swift` 13, `Views/NowPlaying/NowPlayingView.swift` 3, `Views/NowPlaying/SharedGlassController.swift` 29, `Views/NowPlaying/TransitionFrameCapture.swift` 5, `Views/NowPlaying/TransitionVisibility.swift` 2, `Views/Stats/StatsPageDots.swift` 1

Uses: ArtMorphController, ArtworkLoader, ChoreographedBackdrop, Design, Design.Shared, LaunchHooks, MusicBackend, NativeMorphDriver, SharedGlassController, TransitionFrameCapture

- `static let shared` (Views/NowPlaying/PopupTransition.swift:56)
- `private(set) var progress: CGFloat` (Views/NowPlaying/PopupTransition.swift:59)
- `private(set) var transitioning` (Views/NowPlaying/PopupTransition.swift:63)
- `private(set) var isDismissing` (Views/NowPlaying/PopupTransition.swift:67)
- `private(set) var coverAnimated` (Views/NowPlaying/PopupTransition.swift:72)
- `func setCoverAnimated(_ on: Bool)` (Views/NowPlaying/PopupTransition.swift:73)
- `private(set) var interactiveDragActive` (Views/NowPlaying/PopupTransition.swift:83)
- `private(set) var artInFlight` (Views/NowPlaying/PopupTransition.swift:106)
- `private(set) var dismissHoldingArt` (Views/NowPlaying/PopupTransition.swift:116)
- `var barFadeStartP: CGFloat` (Views/NowPlaying/PopupTransition.swift:121)
- `var cancelOpenFlight` (Views/NowPlaying/PopupTransition.swift:127)
- `var cancelPrepared` (Views/NowPlaying/PopupTransition.swift:132)
- `var shapeDismissing: Bool` (Views/NowPlaying/PopupTransition.swift:137)
- `func prepareCancelOpen()` (Views/NowPlaying/PopupTransition.swift:143)
- `var morphImage: UIImage?` (Views/NowPlaying/PopupTransition.swift:193)
- `private(set) var lastBarArtFrame: CGRect` (Views/NowPlaying/PopupTransition.swift:196)
- `var barArtProvider: (() -> (frame: CGRect, image: UIImage?)?)?` (Views/NowPlaying/PopupTransition.swift:201)
- `private(set) var isAtRest` (Views/NowPlaying/PopupTransition.swift:216)
- `var npArtSide: CGFloat?` (Views/NowPlaying/PopupTransition.swift:230)
- `var npArtFrame: CGRect` (Views/NowPlaying/PopupTransition.swift:232)
- `var debugLogging` (Views/NowPlaying/PopupTransition.swift:305)
- `var captureFrames` (Views/NowPlaying/PopupTransition.swift:318)
- `nonisolated static let logFileURL` (Views/NowPlaying/PopupTransition.swift:324)
- `static func flog(_ line: String)` (Views/NowPlaying/PopupTransition.swift:327)
- `nonisolated static let furnitureFileURL` (Views/NowPlaying/PopupTransition.swift:350)
- `nonisolated static func flogFurniture(_ text: String)` (Views/NowPlaying/PopupTransition.swift:355)
- `var barViewProvider: (() -> LNPopupBar?)?` (Views/NowPlaying/PopupTransition.swift:373)
- `private(set) var lastDockBarFrame: CGRect?` (Views/NowPlaying/PopupTransition.swift:378)
- `weak var contentView: UIView?` (Views/NowPlaying/PopupTransition.swift:381)
- `var liveContentView: UIView?` (Views/NowPlaying/PopupTransition.swift:393)
- `private(set) var dragCornersRounded` (Views/NowPlaying/PopupTransition.swift:398)
- `var cachedBarArtForNative: (frame: CGRect, image: UIImage?)?` (Views/NowPlaying/PopupTransition.swift:407)
- `var liveArtSlotFrame: CGRect` (Views/NowPlaying/PopupTransition.swift:413)
- `var closedArtSlotFrame: CGRect` (Views/NowPlaying/PopupTransition.swift:421)
- `var midFlightArtFrame: CGRect?` (Views/NowPlaying/PopupTransition.swift:429)
- `func handArtToNativeDriver()` (Views/NowPlaying/PopupTransition.swift:447)
- `func takeNativeArtHandoff() -> CGRect?` (Views/NowPlaying/PopupTransition.swift:453)
- `var currentTickArtFrame: CGRect?` (Views/NowPlaying/PopupTransition.swift:458)
- `var fullArtForNative: UIImage?` (Views/NowPlaying/PopupTransition.swift:469)
- `nonisolated func attach(contentView: UIView)` (Views/NowPlaying/PopupTransition.swift:733)
- `func loadFullArt(from url: URL?)` (Views/NowPlaying/PopupTransition.swift:1563)

### ProgressBarView (struct)

Declared: `Views/NowPlaying/NowPlayingProgressBars.swift:11`

Used by 1 files: `Views/NowPlaying/NowPlayingView.swift` 1

Uses: AudioEnvelope, Design, Design.Control, Design.NowPlaying, Design.TextSize, Palette, PlaybackBarRow, PlaybackClock, ScrubSnap, SocialFriends.State, SongCommentBubble, SongCommentBubbleLane, SongCommentTail, SongComments, SongLength, SongLoudness, TrailingSwipeMarker.View, WaveformBars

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

Declared: `Views/NowPlaying/QueueListView.swift:43`; extended: `Views/NowPlaying/QueueListView.swift:320`

Used by 1 files: `Views/NowPlaying/NowPlayingView.swift` 1

Uses: AddToPlaylist, Design, Design.Control, Design.NowPlaying, Design.Space, Design.TextSize, FavoriteSymbol, FavoritesStore, LibraryState, ListFadeMask, LyricsPane, MediaItem, MusicBackend, Palette, PlayHistoryEntry, PlaybackClock, PlaybackRules, PlayerDotMenuButton, SocialFriends.State, SongCommentCountButton, SongCommentsPane, TileLabel, TrailingSwipeMarker.View, UpNextList, UpNextRow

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
- `var body: some View` (Views/NowPlaying/QueueListView.swift:97)

### QueueTab (enum)

Declared: `Views/NowPlaying/QueueListView.swift:36`

Used by: not traced (another type has the same name).

Uses: AddToPlaylist, Design, Design.Control, Design.NowPlaying, Design.Space, Design.TextSize, FavoriteSymbol, FavoritesStore, LibraryState, ListFadeMask, LyricsPane, MediaItem, MusicBackend, Palette, PlayHistoryEntry, PlaybackClock, PlaybackRules, PlayerDotMenuButton, QueueHeaderOverlay, SocialFriends.State, SongCommentCountButton, SongCommentsPane, TileLabel, TrailingSwipeMarker.View, UpNextList, UpNextRow

Cases: queue, history, lyrics, comments

### SharedGlassController (class)

Declared: `Views/NowPlaying/SharedGlassController.swift:14`

Used by 3 files: `Views/NowPlaying/NativeMorphDriver.swift` 4, `Views/NowPlaying/PopupTransition.swift` 15, `Views/NowPlaying/TransitionFrameCapture.swift` 2

Uses: ArtMorphController, GlassMorph, NativeMorphDriver, PopupTransitionProgress

- `static let shared` (Views/NowPlaying/SharedGlassController.swift:15)
- `var glassViewForNative: UIView?` (Views/NowPlaying/SharedGlassController.swift:27)
- `var capsuleFrameForNative: CGRect` (Views/NowPlaying/SharedGlassController.swift:35)
- `var liveCapsuleForDebug: CGRect` (Views/NowPlaying/SharedGlassController.swift:41)
- `func captureRestCapsule()` (Views/NowPlaying/SharedGlassController.swift:52)
- `static let barLiftedZPosition: CGFloat` (Views/NowPlaying/SharedGlassController.swift:95)
- `var screenRectForNative: CGRect` (Views/NowPlaying/SharedGlassController.swift:100)
- `private(set) var lastBeginFailure: String?` (Views/NowPlaying/SharedGlassController.swift:143)
- `private(set) var lastDiag` (Views/NowPlaying/SharedGlassController.swift:145)
- `func begin(progress: CGFloat)` (Views/NowPlaying/SharedGlassController.swift:147)
- `func apply(progress p: CGFloat, dismissing: Bool, sheetTop: CGFloat)` (Views/NowPlaying/SharedGlassController.swift:309)
- `func applyBarThrow(_ dy: CGFloat)` (Views/NowPlaying/SharedGlassController.swift:793)
- `func restoreBarThrow()` (Views/NowPlaying/SharedGlassController.swift:812)
- `func enforceGlassZOrder()` (Views/NowPlaying/SharedGlassController.swift:850)
- `static let glassContainerTag` (Views/NowPlaying/SharedGlassController.swift:900)
- `static func sweepStaleGlass(in parent: UIView)` (Views/NowPlaying/SharedGlassController.swift:905)
- `func debugBoxMeasure(p: CGFloat, sheet: CGRect) -> String` (Views/NowPlaying/SharedGlassController.swift:985)
- `func clearMasks()` (Views/NowPlaying/SharedGlassController.swift:1031)
- `func end()` (Views/NowPlaying/SharedGlassController.swift:1040)
- `var glassContainerView: UIView?` (Views/NowPlaying/SharedGlassController.swift:1081)
- `var debugContainerInfo: String` (Views/NowPlaying/SharedGlassController.swift:1102)
- `var isActive: Bool` (Views/NowPlaying/SharedGlassController.swift:1136)
- `var debugMaskRect: CGRect?` (Views/NowPlaying/SharedGlassController.swift:1149)

### SkipAnchorView (class)

Declared: `Views/NowPlaying/LNPopupSkipInstaller.swift:66`

Used by: no other file.

Uses: AppRouter, LNPopupSkipGate, PopupCloseProbe, SkipDragRecognizer, SkipSwipeAnchor, SkipTapTarget, SongComments, SwipeArmDirection, SwipePreview, TouchLog

- `weak var coordinator: SkipSwipeAnchor.Coordinator?` (Views/NowPlaying/LNPopupSkipInstaller.swift:67)
- `override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView?` (Views/NowPlaying/LNPopupSkipInstaller.swift:69)

### SkipDragRecognizer (class)

Declared: `Views/NowPlaying/LNPopupSkipInstaller.swift:94`

Used by: no other file.

Uses: AppRouter, LNPopupSkipGate, PopupCloseProbe, SkipAnchorView, SkipSwipeAnchor, SkipTapTarget, SongComments, SwipeArmDirection, SwipePreview, TouchLog

- `weak var gate: LNPopupSkipGate?` (Views/NowPlaying/LNPopupSkipInstaller.swift:95)
- `var canSkipNext` (Views/NowPlaying/LNPopupSkipInstaller.swift:96)
- `var canSkipPrevious` (Views/NowPlaying/LNPopupSkipInstaller.swift:97)
- `override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent)` (Views/NowPlaying/LNPopupSkipInstaller.swift:101)
- `override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent)` (Views/NowPlaying/LNPopupSkipInstaller.swift:112)
- `override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent)` (Views/NowPlaying/LNPopupSkipInstaller.swift:162)
- `override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent)` (Views/NowPlaying/LNPopupSkipInstaller.swift:184)

### SkipSwipeAnchor (struct)

Declared: `Views/NowPlaying/LNPopupSkipInstaller.swift:194`

Used by 1 files: `Views/NowPlaying/NowPlayingView.swift` 2

Uses: AppRouter, LNPopupSkipGate, PopupCloseProbe, SkipAnchorView, SkipDragRecognizer, SkipTapTarget, SongComments, SwipeArmDirection, SwipePreview, TouchLog

- `let gate: LNPopupSkipGate` (Views/NowPlaying/LNPopupSkipInstaller.swift:195)
- `var canSkipNext` (Views/NowPlaying/LNPopupSkipInstaller.swift:196)
- `var canSkipPrevious` (Views/NowPlaying/LNPopupSkipInstaller.swift:197)
- `func makeCoordinator() -> Coordinator` (Views/NowPlaying/LNPopupSkipInstaller.swift:199)
- `func makeUIView(context: Context) -> UIView` (Views/NowPlaying/LNPopupSkipInstaller.swift:201)
- `func updateUIView(_ uiView: UIView, context: Context)` (Views/NowPlaying/LNPopupSkipInstaller.swift:211)

### SkipSwipeAnchor.Coordinator (class)

Declared: `Views/NowPlaying/LNPopupSkipInstaller.swift:226`

Used by: not traced (another type has the same name).

Uses: AppRouter, LNPopupSkipGate, PopupCloseProbe, SkipAnchorView, SkipDragRecognizer, SkipTapTarget, SongComments, SwipeArmDirection, SwipePreview, TouchLog

- `var gate: LNPopupSkipGate?` (Views/NowPlaying/LNPopupSkipInstaller.swift:227)
- `weak var recognizer: SkipDragRecognizer?` (Views/NowPlaying/LNPopupSkipInstaller.swift:228)

### SkipTapTarget (enum)

Declared: `Views/NowPlaying/LNPopupSkipInstaller.swift:11`

Used by: no other file.

Uses: AppRouter, LNPopupSkipGate, PopupCloseProbe, SkipAnchorView, SkipDragRecognizer, SkipSwipeAnchor, SongComments, SwipeArmDirection, SwipePreview, TouchLog

Cases: artist, badge, titleActions

### SliderMenuBuilder (enum)

Declared: `Views/NowPlaying/PlaybackMenuContent.swift:298`

Used by: no other file.

Uses: AccessoryCircle, AddToPlaylist, DatabaseStore, Design, Design.Control, Design.TextSize, DotMenuButton, FavoriteSymbol, FavoritesStore, LibraryState, MediaItem, MenuSlidersView, MiniBarMenu, MusicBackend, PlaybackCoordinator, PlayerDotMenuButton, SearchService.Section, ShareKit, SocialFriends.State, SpeedPitchMenuContent, TapMenuButton, TrackInfoPopoverView, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View

- `static func children() -> [UIMenuElement]` (Views/NowPlaying/PlaybackMenuContent.swift:301)
- `static func customElement(_ make: () -> UIView) -> UIMenuElement?` (Views/NowPlaying/PlaybackMenuContent.swift:315)

### SongComment (struct)

Declared: `Views/NowPlaying/SongComments.swift:3`

Used by 1 files: `Views/NowPlaying/SongCommentsViews.swift` 3

Uses: SongCommentFocus, SongCommentMoment, SongCommentReplyTarget, SongCommentSamples, SongCommentSort, SongComments

- `let id: String` (Views/NowPlaying/SongComments.swift:4)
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
- `var shownReplies: Int` (Views/NowPlaying/SongComments.swift:18)
- `var score: Double` (Views/NowPlaying/SongComments.swift:20)
- `var agoText: String` (Views/NowPlaying/SongComments.swift:24)

### SongCommentAvatar (struct)

Declared: `Views/NowPlaying/SongCommentsViews.swift:128`

Used by: no other file.

Uses: Design, Design.Control, Design.Corner, Design.NowPlaying, Design.Page, Design.Space, EqualizerBars, InitialPicture, ListFadeMask, Palette, PlaybackClock, SocialFriends.State, SongComment, SongCommentBubble, SongCommentBubbleLane, SongCommentCountButton, SongCommentRow, SongCommentSort, SongCommentTail, SongCommentTimeButton, SongComments, SongCommentsPane, SongLength, TrailingSwipeMarker.View

- `let comment: SongComment` (Views/NowPlaying/SongCommentsViews.swift:129)
- `let side: CGFloat` (Views/NowPlaying/SongCommentsViews.swift:130)
- `var body: some View` (Views/NowPlaying/SongCommentsViews.swift:132)
- `static func color(for user: String) -> Color` (Views/NowPlaying/SongCommentsViews.swift:141)

### SongCommentBubble (struct)

Declared: `Views/NowPlaying/SongCommentsViews.swift:85`

Used by 1 files: `Views/NowPlaying/NowPlayingProgressBars.swift` 1

Uses: Design, Design.Control, Design.Corner, Design.NowPlaying, Design.Page, Design.Space, EqualizerBars, InitialPicture, ListFadeMask, Palette, PlaybackClock, SocialFriends.State, SongComment, SongCommentAvatar, SongCommentBubbleLane, SongCommentCountButton, SongCommentRow, SongCommentSort, SongCommentTail, SongCommentTimeButton, SongComments, SongCommentsPane, SongLength, TrailingSwipeMarker.View

- `let comment: SongComment` (Views/NowPlaying/SongCommentsViews.swift:86)
- `let time: TimeInterval` (Views/NowPlaying/SongCommentsViews.swift:87)
- `let likes: Int` (Views/NowPlaying/SongCommentsViews.swift:88)
- `let action: () -> Void` (Views/NowPlaying/SongCommentsViews.swift:89)
- `var body: some View` (Views/NowPlaying/SongCommentsViews.swift:91)

### SongCommentBubbleLane (struct)

Declared: `Views/NowPlaying/SongCommentsViews.swift:39`

Used by 1 files: `Views/NowPlaying/NowPlayingProgressBars.swift` 1

Uses: Design, Design.Control, Design.Corner, Design.NowPlaying, Design.Page, Design.Space, EqualizerBars, InitialPicture, ListFadeMask, Palette, PlaybackClock, SocialFriends.State, SongComment, SongCommentAvatar, SongCommentBubble, SongCommentCountButton, SongCommentRow, SongCommentSort, SongCommentTail, SongCommentTimeButton, SongComments, SongCommentsPane, SongLength, TrailingSwipeMarker.View

- `let anchorX: CGFloat` (Views/NowPlaying/SongCommentsViews.swift:40)
- `let top: CGFloat` (Views/NowPlaying/SongCommentsViews.swift:41)
- `let low: CGFloat` (Views/NowPlaying/SongCommentsViews.swift:42)
- `let high: CGFloat` (Views/NowPlaying/SongCommentsViews.swift:43)
- `static let tailSize` (Views/NowPlaying/SongCommentsViews.swift:45)
- `func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize` (Views/NowPlaying/SongCommentsViews.swift:47)
- `func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ())` (Views/NowPlaying/SongCommentsViews.swift:51)

### SongCommentCountButton (struct)

Declared: `Views/NowPlaying/SongCommentsViews.swift:4`

Used by 2 files: `Views/NowPlaying/NowPlayingView.swift` 2, `Views/NowPlaying/QueueListView.swift` 1

Uses: Design, Design.Control, Design.Corner, Design.NowPlaying, Design.Page, Design.Space, EqualizerBars, InitialPicture, ListFadeMask, Palette, PlaybackClock, SocialFriends.State, SongComment, SongCommentAvatar, SongCommentBubble, SongCommentBubbleLane, SongCommentRow, SongCommentSort, SongCommentTail, SongCommentTimeButton, SongComments, SongCommentsPane, SongLength, TrailingSwipeMarker.View

- `let isOn: Bool` (Views/NowPlaying/SongCommentsViews.swift:5)
- `let action: () -> Void` (Views/NowPlaying/SongCommentsViews.swift:6)
- `static let width: CGFloat` (Views/NowPlaying/SongCommentsViews.swift:10)
- `var body: some View` (Views/NowPlaying/SongCommentsViews.swift:12)
- `static func label(_ count: Int) -> String` (Views/NowPlaying/SongCommentsViews.swift:32)

### SongCommentFocus (struct)

Declared: `Views/NowPlaying/SongComments.swift:61`

Used by: no other file.

Uses: SongComment, SongCommentMoment, SongCommentReplyTarget, SongCommentSamples, SongCommentSort, SongComments

- `let id: String` (Views/NowPlaying/SongComments.swift:62)
- `let token: Int` (Views/NowPlaying/SongComments.swift:63)

### SongCommentMoment (struct)

Declared: `Views/NowPlaying/SongComments.swift:50`

Used by: no other file.

Uses: SongComment, SongCommentFocus, SongCommentReplyTarget, SongCommentSamples, SongCommentSort, SongComments

- `let time: TimeInterval` (Views/NowPlaying/SongComments.swift:51)
- `let comment: SongComment` (Views/NowPlaying/SongComments.swift:52)

### SongCommentReplyTarget (struct)

Declared: `Views/NowPlaying/SongComments.swift:55`

Used by: no other file.

Uses: SongComment, SongCommentFocus, SongCommentMoment, SongCommentSamples, SongCommentSort, SongComments

- `let parentID: String` (Views/NowPlaying/SongComments.swift:56)
- `let user: String` (Views/NowPlaying/SongComments.swift:57)
- `let isMine: Bool` (Views/NowPlaying/SongComments.swift:58)

### SongCommentRow (struct)

Declared: `Views/NowPlaying/SongCommentsViews.swift:398`

Used by: no other file.

Uses: Design, Design.Control, Design.Corner, Design.NowPlaying, Design.Page, Design.Space, EqualizerBars, InitialPicture, ListFadeMask, Palette, PlaybackClock, SocialFriends.State, SongComment, SongCommentAvatar, SongCommentBubble, SongCommentBubbleLane, SongCommentCountButton, SongCommentSort, SongCommentTail, SongCommentTimeButton, SongComments, SongCommentsPane, SongLength, TrailingSwipeMarker.View

- `let comment: SongComment` (Views/NowPlaying/SongCommentsViews.swift:399)
- `let parentID: String` (Views/NowPlaying/SongCommentsViews.swift:400)
- `let isReply: Bool` (Views/NowPlaying/SongCommentsViews.swift:401)
- `let flashToken: Int` (Views/NowPlaying/SongCommentsViews.swift:402)
- `var onSeek: (TimeInterval) -> Void` (Views/NowPlaying/SongCommentsViews.swift:403)
- `var body: some View` (Views/NowPlaying/SongCommentsViews.swift:414)

### SongCommentSamples (enum)

Declared: `Views/NowPlaying/SongComments.swift:231`

Used by: no other file.

Uses: SongComment, SongCommentFocus, SongCommentMoment, SongCommentReplyTarget, SongCommentSort, SongComments

- `static func comments(duration: TimeInterval) -> [SongComment]` (Views/NowPlaying/SongComments.swift:232)

### SongCommentSort (enum)

Declared: `Views/NowPlaying/SongComments.swift:35`

Used by 1 files: `Views/NowPlaying/SongCommentsViews.swift` 1

Uses: SongComment, SongCommentFocus, SongCommentMoment, SongCommentReplyTarget, SongCommentSamples, SongComments

Cases: top, newest, friends, timeline

- `var id: String` (Views/NowPlaying/SongComments.swift:38)
- `var title: String` (Views/NowPlaying/SongComments.swift:40)

### SongCommentTail (struct)

Declared: `Views/NowPlaying/SongCommentsViews.swift:69`

Used by 1 files: `Views/NowPlaying/NowPlayingProgressBars.swift` 1

Uses: Design, Design.Control, Design.Corner, Design.NowPlaying, Design.Page, Design.Space, EqualizerBars, InitialPicture, ListFadeMask, Palette, PlaybackClock, SocialFriends.State, SongComment, SongCommentAvatar, SongCommentBubble, SongCommentBubbleLane, SongCommentCountButton, SongCommentRow, SongCommentSort, SongCommentTimeButton, SongComments, SongCommentsPane, SongLength, TrailingSwipeMarker.View

- `func path(in rect: CGRect) -> Path` (Views/NowPlaying/SongCommentsViews.swift:70)

### SongCommentTimeButton (struct)

Declared: `Views/NowPlaying/SongCommentsViews.swift:367`

Used by: no other file.

Uses: Design, Design.Control, Design.Corner, Design.NowPlaying, Design.Page, Design.Space, EqualizerBars, InitialPicture, ListFadeMask, Palette, PlaybackClock, SocialFriends.State, SongComment, SongCommentAvatar, SongCommentBubble, SongCommentBubbleLane, SongCommentCountButton, SongCommentRow, SongCommentSort, SongCommentTail, SongComments, SongCommentsPane, SongLength, TrailingSwipeMarker.View

- `var clock: PlaybackClock` (Views/NowPlaying/SongCommentsViews.swift:368)
- `let version: String` (Views/NowPlaying/SongCommentsViews.swift:369)
- `var attached: TimeInterval?` (Views/NowPlaying/SongCommentsViews.swift:370)
- `var body: some View` (Views/NowPlaying/SongCommentsViews.swift:372)

### SongComments (class)

Declared: `Views/NowPlaying/SongComments.swift:67`

Used by 4 files: `Views/NowPlaying/LNPopupSkipInstaller.swift` 3, `Views/NowPlaying/NowPlayingProgressBars.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 9, `Views/NowPlaying/SongCommentsViews.swift` 3

Uses: SongComment, SongCommentFocus, SongCommentMoment, SongCommentReplyTarget, SongCommentSamples, SongCommentSort

- `static let shared` (Views/NowPlaying/SongComments.swift:68)
- `nonisolated static let enabled` (Views/NowPlaying/SongComments.swift:70)
- `nonisolated static let enabled` (Views/NowPlaying/SongComments.swift:72)
- `static let popularLikes` (Views/NowPlaying/SongComments.swift:74)
- `static let momentLength: TimeInterval` (Views/NowPlaying/SongComments.swift:75)
- `let versions` (Views/NowPlaying/SongComments.swift:77)
- `let playingVersion` (Views/NowPlaying/SongComments.swift:78)
- `private(set) var comments: [SongComment]` (Views/NowPlaying/SongComments.swift:80)
- `private(set) var moments: [SongCommentMoment]` (Views/NowPlaying/SongComments.swift:81)
- `private(set) var liked: Set<String>` (Views/NowPlaying/SongComments.swift:82)
- `var filter: String?` (Views/NowPlaying/SongComments.swift:83)
- `var sort: SongCommentSort` (Views/NowPlaying/SongComments.swift:84)
- `var expanded: Set<String>` (Views/NowPlaying/SongComments.swift:85)
- `var replyTo: SongCommentReplyTarget?` (Views/NowPlaying/SongComments.swift:86)
- `private(set) var focus: SongCommentFocus?` (Views/NowPlaying/SongComments.swift:87)
- `private(set) var pendingFocus: String?` (Views/NowPlaying/SongComments.swift:88)
- `var count: Int` (Views/NowPlaying/SongComments.swift:94)
- `var shown: [SongComment]` (Views/NowPlaying/SongComments.swift:98)
- `func load(songKey: String, duration: TimeInterval)` (Views/NowPlaying/SongComments.swift:119)
- `func moment(at time: TimeInterval) -> SongCommentMoment?` (Views/NowPlaying/SongComments.swift:134)
- `func likes(of comment: SongComment) -> Int` (Views/NowPlaying/SongComments.swift:138)
- `func toggleLike(_ id: String)` (Views/NowPlaying/SongComments.swift:142)
- `func toggleReplies(_ id: String)` (Views/NowPlaying/SongComments.swift:146)
- `func reply(to comment: SongComment, parentID: String)` (Views/NowPlaying/SongComments.swift:150)
- `func show(_ id: String)` (Views/NowPlaying/SongComments.swift:154)
- `func takePendingFocus()` (Views/NowPlaying/SongComments.swift:162)
- `func post(_ text: String, at time: TimeInterval?)` (Views/NowPlaying/SongComments.swift:168)
- `func delete(_ id: String)` (Views/NowPlaying/SongComments.swift:187)

### SongCommentsPane (struct)

Declared: `Views/NowPlaying/SongCommentsViews.swift:148`

Used by 1 files: `Views/NowPlaying/QueueListView.swift` 1

Uses: Design, Design.Control, Design.Corner, Design.NowPlaying, Design.Page, Design.Space, EqualizerBars, InitialPicture, ListFadeMask, Palette, PlaybackClock, SocialFriends.State, SongComment, SongCommentAvatar, SongCommentBubble, SongCommentBubbleLane, SongCommentCountButton, SongCommentRow, SongCommentSort, SongCommentTail, SongCommentTimeButton, SongComments, SongLength, TrailingSwipeMarker.View

- `let clock: PlaybackClock` (Views/NowPlaying/SongCommentsViews.swift:149)
- `var onSeek: (TimeInterval) -> Void` (Views/NowPlaying/SongCommentsViews.swift:150)
- `var body: some View` (Views/NowPlaying/SongCommentsViews.swift:166)

### SpeedPitchMenuContent (struct)

Declared: `Views/NowPlaying/PlaybackMenuContent.swift:15`

Used by 1 files: `Debug/MenuLabView.swift` 2

Uses: AccessoryCircle, AddToPlaylist, DatabaseStore, Design, Design.Control, Design.TextSize, DotMenuButton, FavoriteSymbol, FavoritesStore, LibraryState, MediaItem, MenuSlidersView, MiniBarMenu, MusicBackend, PlaybackCoordinator, PlayerDotMenuButton, SearchService.Section, ShareKit, SliderMenuBuilder, SocialFriends.State, TapMenuButton, TrackInfoPopoverView, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View

- `var body: some View` (Views/NowPlaying/PlaybackMenuContent.swift:18)

### SwipeArmDirection (enum)

Declared: `Views/NowPlaying/LNPopupSkipInstaller.swift:6`

Used by: no other file.

Uses: AppRouter, LNPopupSkipGate, PopupCloseProbe, SkipAnchorView, SkipDragRecognizer, SkipSwipeAnchor, SkipTapTarget, SongComments, SwipePreview, TouchLog

Cases: next, previous

### SwipePreview (struct)

Declared: `Views/NowPlaying/LNPopupSkipInstaller.swift:16`

Used by 2 files: `Views/NowPlaying/NativeNowPlaying.swift` 2, `Views/NowPlaying/NowPlayingView.swift` 4

Uses: AppRouter, LNPopupSkipGate, PopupCloseProbe, SkipAnchorView, SkipDragRecognizer, SkipSwipeAnchor, SkipTapTarget, SongComments, SwipeArmDirection, TouchLog

- `let title: String` (Views/NowPlaying/LNPopupSkipInstaller.swift:17)
- `let artists: String` (Views/NowPlaying/LNPopupSkipInstaller.swift:18)
- `var isExplicit` (Views/NowPlaying/LNPopupSkipInstaller.swift:19)
- `var isClean` (Views/NowPlaying/LNPopupSkipInstaller.swift:20)

### TapMenuButton (struct)

Declared: `Views/NowPlaying/PlaybackMenuContent.swift:160`

Used by 2 files: `Views/NowPlaying/NowPlayingView.swift` 1, `Views/Shared/StatsLook.swift` 1

Uses: AccessoryCircle, AddToPlaylist, DatabaseStore, Design, Design.Control, Design.TextSize, DotMenuButton, FavoriteSymbol, FavoritesStore, LibraryState, MediaItem, MenuSlidersView, MiniBarMenu, MusicBackend, PlaybackCoordinator, PlayerDotMenuButton, SearchService.Section, ShareKit, SliderMenuBuilder, SocialFriends.State, SpeedPitchMenuContent, TrackInfoPopoverView, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View

- `var children: () -> [UIMenuElement]` (Views/NowPlaying/PlaybackMenuContent.swift:161)
- `var text: String?` (Views/NowPlaying/PlaybackMenuContent.swift:164)
- `var fontSize: CGFloat` (Views/NowPlaying/PlaybackMenuContent.swift:165)
- `var whiteAlpha: CGFloat` (Views/NowPlaying/PlaybackMenuContent.swift:166)
- `func makeUIView(context: Context) -> UIButton` (Views/NowPlaying/PlaybackMenuContent.swift:168)
- `func updateUIView(_ button: UIButton, context: Context)` (Views/NowPlaying/PlaybackMenuContent.swift:181)
- `func makeCoordinator() -> Coordinator` (Views/NowPlaying/PlaybackMenuContent.swift:191)

### TapMenuButton.Coordinator (class)

Declared: `Views/NowPlaying/PlaybackMenuContent.swift:192`

Used by: not traced (another type has the same name).

Uses: AccessoryCircle, AddToPlaylist, DatabaseStore, Design, Design.Control, Design.TextSize, DotMenuButton, FavoriteSymbol, FavoritesStore, LibraryState, MediaItem, MenuSlidersView, MiniBarMenu, MusicBackend, PlaybackCoordinator, PlayerDotMenuButton, SearchService.Section, ShareKit, SliderMenuBuilder, SocialFriends.State, SpeedPitchMenuContent, TrackInfoPopoverView, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View

- `var children: () -> [UIMenuElement]` (Views/NowPlaying/PlaybackMenuContent.swift:193)
- `init(children: () -> [UIMenuElement])` (Views/NowPlaying/PlaybackMenuContent.swift:194)

### TrackDestination (enum)

Declared: `Views/NowPlaying/TrackDestination.swift:5`

Used by 2 files: `Views/Library/LibraryJump.swift` 2, `Views/MCUIHost/BackroomAccessories.swift` 2

Uses: ArtistPageView, LocalAlbum, LocalAlbumView, MediaItem, MediaLibrary, OnlineAlbum, OnlineAlbumView, OnlineArtist, OnlineArtistView, TrailingSwipeMarker.View

Cases: localAlbum, onlineAlbum, localArtist, onlineArtist

- `var id: String` (Views/NowPlaying/TrackDestination.swift:11)
- `static func == (a: Self, b: Self) -> Bool` (Views/NowPlaying/TrackDestination.swift:20)
- `func hash(into hasher: inout Hasher)` (Views/NowPlaying/TrackDestination.swift:21)
- `var page: some View` (Views/NowPlaying/TrackDestination.swift:23)
- `static func album(for track: MediaItem) async -> TrackDestination?` (Views/NowPlaying/TrackDestination.swift:32)
- `static func artist(for track: MediaItem) async -> TrackDestination?` (Views/NowPlaying/TrackDestination.swift:44)

### TrackInfoPopoverView (struct)

Declared: `Views/NowPlaying/TrackInfoPopoverView.swift:7`

Used by 3 files: `Views/Album/LocalAlbumView.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 1, `Views/NowPlaying/PlaybackMenuContent.swift` 2

Uses: AudioEnvelope, DatabaseStore, DatabaseStore.TagOverride, Design, Design.List, Design.NowPlaying, Design.TextSize, LibraryState, LibraryWriter, MediaItem, MediaLibrary, SearchService.Section, SocialFriends.State, SwipePager, TrailingSwipeMarker.View, Work

- `init(track: MediaItem, in list: [MediaItem] = [])` (Views/NowPlaying/TrackInfoPopoverView.swift:10)
- `var body: some View` (Views/NowPlaying/TrackInfoPopoverView.swift:37)
- `static func inspect(_ track: MediaItem) async -> AudioSpecs` (Views/NowPlaying/TrackInfoPopoverView.swift:117)

### TrackInfoPopoverView.AudioSpecs (struct)

Declared: `Views/NowPlaying/TrackInfoPopoverView.swift:16`

Used by: no other file.

Uses: AudioEnvelope, DatabaseStore, DatabaseStore.TagOverride, Design, Design.List, Design.NowPlaying, Design.TextSize, LibraryState, LibraryWriter, MediaItem, MediaLibrary, SearchService.Section, SocialFriends.State, SwipePager, TrailingSwipeMarker.View, Work

- `var formatName: String` (Views/NowPlaying/TrackInfoPopoverView.swift:17)
- `var sampleRateHz: Double?` (Views/NowPlaying/TrackInfoPopoverView.swift:18)
- `var bitDepth: Int?` (Views/NowPlaying/TrackInfoPopoverView.swift:19)
- `var channels: Int?` (Views/NowPlaying/TrackInfoPopoverView.swift:20)
- `var fileSizeBytes: Int64?` (Views/NowPlaying/TrackInfoPopoverView.swift:21)
- `var estimatedBitrateKbps: Int?` (Views/NowPlaying/TrackInfoPopoverView.swift:22)
- `var peakDB: Float?` (Views/NowPlaying/TrackInfoPopoverView.swift:23)
- `var rmsDB: Float?` (Views/NowPlaying/TrackInfoPopoverView.swift:24)
- `var filePath: String?` (Views/NowPlaying/TrackInfoPopoverView.swift:25)

### TrackInfoPresenter (enum)

Declared: `Views/NowPlaying/PlaybackMenuContent.swift:244`

Used by 1 files: `Views/MCUIHost/BackroomAccessories.swift` 1

Uses: AccessoryCircle, AddToPlaylist, DatabaseStore, Design, Design.Control, Design.TextSize, DotMenuButton, FavoriteSymbol, FavoritesStore, LibraryState, MediaItem, MenuSlidersView, MiniBarMenu, MusicBackend, PlaybackCoordinator, PlayerDotMenuButton, SearchService.Section, ShareKit, SliderMenuBuilder, SocialFriends.State, SpeedPitchMenuContent, TapMenuButton, TrackInfoPopoverView, TrackNavMenuRows, TrailingSwipeMarker.View

- `static func trackInfo(_ track: MediaItem, from view: UIView?)` (Views/NowPlaying/PlaybackMenuContent.swift:250)
- `static func present(_ controller: UIViewController, from view: UIView?)` (Views/NowPlaying/PlaybackMenuContent.swift:259)

### TransitionFrameCapture (class)

Declared: `Views/NowPlaying/TransitionFrameCapture.swift:15`

Used by 2 files: `App/ContentView.swift` 3, `Views/NowPlaying/PopupTransition.swift` 11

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

Uses: ArtworkView, Design, Design.Corner, Design.NowPlaying, Design.Space, Design.TextSize, LibraryState, MediaItem, MusicBackend, PlaybackRules, QueueSwipeTip, SocialFriends.State, TrailingSwipeMarker.View, UpNextRow

- `var onPlayUpNext: (Int) -> Void` (Views/NowPlaying/UpNextList.swift:5)
- `var onEdges: (Bool, Bool) -> Void` (Views/NowPlaying/UpNextList.swift:6)
- `static func artistsText(for item: MediaItem) -> String` (Views/NowPlaying/UpNextList.swift:15)
- `var body: some View` (Views/NowPlaying/UpNextList.swift:21)

### UpNextRow (struct)

Declared: `Views/NowPlaying/UpNextList.swift:226`

Used by 2 files: `Debug/CornersView.swift` 1, `Views/NowPlaying/QueueListView.swift` 1

Uses: ArtworkView, Design, Design.Corner, Design.NowPlaying, Design.Space, Design.TextSize, LibraryState, MediaItem, MusicBackend, PlaybackRules, QueueSwipeTip, SocialFriends.State, TrailingSwipeMarker.View, UpNextList

- `let item: MediaItem` (Views/NowPlaying/UpNextList.swift:227)
- `let artists: String` (Views/NowPlaying/UpNextList.swift:228)
- `var showSwipeTip: Bool` (Views/NowPlaying/UpNextList.swift:229)
- `var body: some View` (Views/NowPlaying/UpNextList.swift:231)

## Extensions here of types from elsewhere

### EnvironmentValues (a system type)

Extended in: `Views/NowPlaying/NativeNowPlaying.swift:29`

- `var nativeMorph: NativeMorph?` (Views/NowPlaying/NativeNowPlaying.swift:30)

### LibraryState (from Backend-State)

Extended in: `Views/NowPlaying/QueueListView.swift:531`

- `var queueSongs: [MediaItem]` (Views/NowPlaying/QueueListView.swift:532)
- `var upNextSongs: [MediaItem]` (Views/NowPlaying/QueueListView.swift:536)
- `var hasUpNext: Bool` (Views/NowPlaying/QueueListView.swift:541)
- `var barSongs: [MediaItem]` (Views/NowPlaying/QueueListView.swift:545)

### UIView (a system type)

Extended in: `Views/NowPlaying/SharedGlassController.swift:1152`

- `var musicBarCapsuleInWindow: CGRect?` (Views/NowPlaying/SharedGlassController.swift:1153)
- `var musicBarCapsule: UIView?` (Views/NowPlaying/SharedGlassController.swift:1157)

### View (a system type)

Extended in: `Views/NowPlaying/PressStyles.swift:57`, `Views/NowPlaying/SongCommentsViews.swift:604`, `Views/NowPlaying/TransitionVisibility.swift:18`, `Views/NowPlaying/UpNextList.swift:189`

- `func playerGlass<S: Shape>(in shape: S, on: Bool = false) -> some View` (Views/NowPlaying/PressStyles.swift:58)
- `func playerGlyph<S: Shape>(in shape: S) -> some View` (Views/NowPlaying/PressStyles.swift:62)
- `func hiddenDuringTransition() -> some View` (Views/NowPlaying/TransitionVisibility.swift:20)
- `func hiddenPastDismissLanding() -> some View` (Views/NowPlaying/TransitionVisibility.swift:27)
- `func scrollCollapseDetector(onCollapseChange: (Bool) -> Void) -> some View` (Views/NowPlaying/UpNextList.swift:190)
- `func scrollEdgeTracker(onEdgeChange: (Bool, Bool) -> Void) -> some View` (Views/NowPlaying/UpNextList.swift:200)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### action (21 types)

- ActionPill: `Views/Album/AlbumActionRow.swift:159`
- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:17`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:57`
- AlbumEditDot: `Views/Album/AlbumEditPanel.swift:323`
- AlbumMenuAction: `Views/Album/AlbumDetailPieces.swift:155`
- ArtistPlayButton: `Views/Shared/UniversalButton.swift:83`
- ArtistSectionHeader: `Views/Artist/ArtistSectionHeader.swift:17`
- CircleActionButton: `Views/Album/AlbumActionRow.swift:138`
- DestructiveButton: `Views/Shared/UniversalButton.swift:64`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:81`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:3`
- HistorySongSection: `Views/History/HistorySongSection.swift:39`
- OperationText: `Core/History/OperationText.swift:46`
- SocialFriendButton: `Views/Social/SocialProfile.swift:51`
- SocialIconButton: `Views/Social/SocialProfile.swift:40`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:89`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:6`
- Toast.Item: `Views/Shared/Toast.swift:21`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:81`
- TopBarCheckmark: `Views/Shared/ToolbarChrome.swift:120`
- TourStep: `Views/Onboarding/Tour.swift:39`

### album (24 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:54`
- AlbumDetailView: `Views/Album/AlbumDetailView.swift:15`
- AlbumVersionsPage: `Views/Album/LocalAlbumView.swift:704`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:33`
- CatalogMerge: `Backend/Search/CatalogMerge.swift:54`
- ImportedSong: `Core/Import/LibraryImportFile.swift:6`
- LibraryAlbumCell: `Views/Library/LibraryListsView.swift:380`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:40`
- LibraryAlbumLabels: `Views/Library/LibraryListsView.swift:412`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:407`
- LibraryState: `Backend/State/LibraryState.swift:270`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:218`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:348`
- LocalAlbumView: `Views/Album/LocalAlbumView.swift:243`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:761`
- OnlineAlbumMenu: `Views/Album/AlbumActionMenu.swift:409`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:253`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:276`
- ScrobbleItem: `Core/Models/MusicModels.swift:183`
- SearchService: `Backend/Search/SearchService.swift:282`
- ShareText: `Core/Shared/ShareText.swift:6`
- StartPlayback: `Backend/Playback/StartPlayback.swift:6`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:32`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:127`

### animationController (2 types)

- NativeNowPlayingPresenter: `Views/NowPlaying/NativeNowPlaying.swift:486`, `Views/NowPlaying/NativeNowPlaying.swift:494`
- SheetSpike: `Debug/LaunchHooks.swift:481`, `Debug/LaunchHooks.swift:486`

### apply (7 types)

- ArtMorphController: `Views/NowPlaying/ArtMorphController.swift:104`
- CleanBook: `Core/Clean/CleanRun.swift:58`
- LibraryState: `Backend/State/LibraryState.swift:312`
- LyricsService.GeniusMeanings: `Backend/Lyrics/LyricsService.swift:577`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:143`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:44`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:309`

### artSide (2 types)

- NativeMiniPlayer: `Views/NowPlaying/NativeNowPlaying.swift:45`
- SettingsArtRow: `Views/Settings/SettingRow.swift:52`

### artist (20 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:71`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:115`
- AppleCardsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:95`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:236`
- ArtistCatalogView: `Views/Trackers/ArtistCatalogView.swift:13`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:241`
- ImportedSong: `Core/Import/LibraryImportFile.swift:5`
- LibraryFirstScreen.Tile: `Backend/Store/LibraryFirstScreen.swift:9`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:17`
- PlaySessions.Key: `Core/History/PlaySessions.swift:27`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:275`
- ScrobbleItem: `Core/Models/MusicModels.swift:181`
- SessionFilters: `Views/History/SessionsHeader.swift:4`
- SocialFriends.Listen: `Backend/Create/SocialFriends.swift:85`
- SocialFriends.Song: `Backend/Create/SocialFriends.swift:6`
- SocialListenersPage: `Views/Social/SocialProfile.swift:815`
- SocialSchoolArtistRow: `Views/Social/SocialProfile.swift:742`
- SocialSong: `Views/Social/SocialSample.swift:20`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:44`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:126`

### artists (13 types)

- Album: `Backend/Models/Models.swift:78`
- AlbumDetailView.RelatedAlbum: `Views/Album/AlbumDetailView.swift:1723`
- LibraryListsMemo: `Views/Library/LibraryListsView.swift:62`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:217`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:14`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:45`
- SessionArtists: `Core/History/SessionArtists.swift:16`
- SocialRecap: `Views/Social/SocialSample.swift:79`
- SocialSample: `Views/Social/SocialSample.swift:198`
- Song: `Backend/Models/Models.swift:51`
- StatsDay: `Views/Stats/StatsGraph.swift:14`
- SwipePreview: `Views/NowPlaying/LNPopupSkipInstaller.swift:18`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:228`

### attach (4 types)

- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:168`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:356`
- MCUISession: `Views/MCUIHost/MCUIMount.swift:14`
- PopupTransitionProgress: `Views/NowPlaying/PopupTransition.swift:733`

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
- Work: `Backend/Support/Work.swift:69`, `Backend/Support/Work.swift:78`

### bars (2 types)

- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:19`
- SongLoudness: `Backend/Playback/SongLoudness.swift:80`

### begin (9 types)

- Activity: `Backend/Support/WorkActivity.swift:113`
- ArtMorphController: `Views/NowPlaying/ArtMorphController.swift:53`
- CleanBook: `Core/Clean/CleanRun.swift:46`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:270`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:329`
- SearchRepeat: `Core/Search/SearchRepeat.swift:16`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:147`
- TouchLog: `Debug/TouchLog.swift:35`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:59`

### bitDepth (2 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:28`
- TrackInfoPopoverView.AudioSpecs: `Views/NowPlaying/TrackInfoPopoverView.swift:19`

### bytes (6 types)

- BackdropBlurMask: `Views/NowPlaying/BackdropBlurMask.swift:40`
- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:8`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:10`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:110`
- ScreenPictureBook.Limits: `Debug/ScreenPictureBook.swift:15`
- ScreenPictureBook.Picture: `Debug/ScreenPictureBook.swift:20`

### cached (9 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:144`
- AlbumQualityScanner: `Backend/Albums/AlbumQuality.swift:39`
- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:113`
- ArtistPageLink: `Backend/Search/SearchService.swift:804`
- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:19`
- BackdropTextures: `Views/NowPlaying/AppleBackdropView.swift:14`
- ImageStore: `Backend/Store/ImageStore.swift:168`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:13`
- Store: `Backend/Store/Store.swift:92`

### canSkipNext (3 types)

- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:55`
- SkipDragRecognizer: `Views/NowPlaying/LNPopupSkipInstaller.swift:96`
- SkipSwipeAnchor: `Views/NowPlaying/LNPopupSkipInstaller.swift:196`

### canSkipPrevious (3 types)

- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:61`
- SkipDragRecognizer: `Views/NowPlaying/LNPopupSkipInstaller.swift:97`
- SkipSwipeAnchor: `Views/NowPlaying/LNPopupSkipInstaller.swift:197`

### children (4 types)

- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:123`
- SliderMenuBuilder: `Views/NowPlaying/PlaybackMenuContent.swift:301`
- TapMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:161`
- TapMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:193`

### clock (10 types)

- LyricsPane: `Views/Lyrics/LyricsPane.swift:34`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:51`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:180`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:28`
- PopupBarProgressSink: `Views/NowPlaying/PopupBar.swift:128`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:68`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:368`
- SongCommentsPane: `Views/NowPlaying/SongCommentsViews.swift:149`
- SongLength: `Core/Shared/SongLength.swift:20`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:75`

### collapsed (2 types)

- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:50`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:68`

### color (7 types)

- AlbumRowRule: `Views/Album/AlbumLight.swift:90`
- FittedMarquee: `Views/Library/LibraryListsView.swift:432`
- MarqueeText: `Views/NowPlaying/MarqueeText.swift:16`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:30`
- SocialPerson: `Views/Social/SocialSample.swift:11`
- SongCommentAvatar: `Views/NowPlaying/SongCommentsViews.swift:141`
- TileLabel: `Views/Shared/StatsLook.swift:203`

### comment (4 types)

- SongCommentAvatar: `Views/NowPlaying/SongCommentsViews.swift:129`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:86`
- SongCommentMoment: `Views/NowPlaying/SongComments.swift:52`
- SongCommentRow: `Views/NowPlaying/SongCommentsViews.swift:399`

### commentWaveExpandedHeight (2 types)

- Design.NowPlaying: `Core/Shared/Design.swift:288`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:217`

### commentWaveHeight (2 types)

- Design.NowPlaying: `Core/Shared/Design.swift:289`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:216`

### comments (2 types)

- SongCommentSamples: `Views/NowPlaying/SongComments.swift:232`
- SongComments: `Views/NowPlaying/SongComments.swift:80`

### commit (3 types)

- BuildStamp: `App/BuildStamp.swift:4`
- HistoryStore: `Backend/History/HistoryStore.swift:546`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:20`

### count (17 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:36`
- ActivityRow: `Backend/Support/WorkActivity.swift:207`
- CreateService.Drop.Count: `Backend/Create/CreateService.swift:23`
- FreezeEntry: `Debug/FreezeEntry.swift:21`
- HomeUnread: `Views/Library/LibraryView.swift:195`
- LRUCache: `Backend/Store/LRUCache.swift:15`
- LibraryListsMemo.ArtistRow: `Views/Library/LibraryListsView.swift:14`
- LoudnessBars: `Backend/Playback/SongLoudness.swift:4`
- RevisionHeader: `Core/History/HistoryModels.swift:67`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:107`
- SearchGenres.Card: `Views/Search/SearchGenres.swift:7`
- ShowAllButton: `Views/History/HistoryPieces.swift:68`
- SongComments: `Views/NowPlaying/SongComments.swift:94`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:6`
- StereoAudio: `Backend/Clean/CleanAudio.swift:11`
- SwipePager: `Views/Shared/SwipePager.swift:19`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:90`

### current (18 types)

- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:117`
- ArtworkStore.CoverRow: `Backend/Artwork/ArtworkStore.swift:550`
- CleanRun: `Core/Clean/CleanRun.swift:113`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:86`
- LibraryPins: `Views/Library/LibraryPins.swift:21`
- ListeningSession: `Core/History/ListeningSession.swift:49`
- Locked: `Backend/Store/Locked.swift:14`
- ModuleMoves: `Core/Modules/ModuleMoves.swift:39`
- NowPlayingHost: `Views/NowPlaying/NowPlayingHost.swift:19`
- PlaySessions.Key: `Core/History/PlaySessions.swift:25`
- PlayerSnapshot: `Core/History/ListeningSession.swift:97`
- ScreenFacts: `Debug/ScreenFacts+Current.swift:6`
- SheetSpike: `Debug/LaunchHooks.swift:400`
- SocialGhost: `Views/Social/SocialProfile.swift:295`
- StoreLoad: `Backend/Store/Store.swift:45`
- SystemVolume: `Backend/Playback/SystemVolume.swift:46`
- TourController: `Views/Onboarding/Tour.swift:95`
- VersionRow: `Views/History/PlaylistHistoryView.swift:147`

### currentTrack (3 types)

- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:43`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:19`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:65`

### defaultValue (2 types)

- MarqueeWidthKey: `Views/NowPlaying/MarqueeText.swift:104`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:30`

### delete (4 types)

- KeychainStore: `Backend/Support/KeychainStore.swift:142`
- PlaylistBook: `Core/Library/PlaylistBook.swift:38`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:58`
- SongComments: `Views/NowPlaying/SongComments.swift:187`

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

- DatabaseStore.SilenceCacheEntry: `Backend/Library/DatabaseStore.swift:329`
- HistoryText: `Core/History/HistoryText.swift:34`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:26`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:14`
- MediaItem: `Core/Models/MusicModels.swift:28`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:9`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:57`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:181`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:30`
- PopupBarProgressSink: `Views/NowPlaying/PopupBar.swift:129`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:277`
- ScrobbleItem: `Core/Models/MusicModels.swift:186`
- SilenceTrimmer.TrimResult: `Backend/AudioFiles/SilenceTrimmer.swift:14`

### enabled (8 types)

- AppleSignInFlag: `Views/Create/CreateView.swift:21`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:58`
- LaunchHooks: `Debug/LaunchHooks.swift:17`
- MiniBarTipAnchor: `Views/Onboarding/Tips.swift:388`
- NativeMiniPlayerAccessory: `Views/NowPlaying/NativeNowPlaying.swift:106`
- SongComments: `Views/NowPlaying/SongComments.swift:70`, `Views/NowPlaying/SongComments.swift:72`
- SwipePager: `Views/Shared/SwipePager.swift:22`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:17`

### end (12 types)

- Activity: `Backend/Support/WorkActivity.swift:124`
- CleanFade: `Core/Clean/CleanPlan.swift:19`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:275`
- HeardWord: `Core/Clean/CleanPlan.swift:6`
- LyricWord: `Core/Models/MusicModels.swift:157`
- PlaySession: `Core/History/PlaySessions.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:20`
- SessionPlaceSteps.Wait: `Core/History/SessionPlaceSteps.swift:25`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:1040`
- SongComment: `Views/NowPlaying/SongComments.swift:13`
- StatsDay: `Views/Stats/StatsGraph.swift:12`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:13`

### expanded (4 types)

- HistorySongSection: `Views/History/HistorySongSection.swift:34`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:14`
- ShowAllButton: `Views/History/HistoryPieces.swift:69`
- SongComments: `Views/NowPlaying/SongComments.swift:85`

### fallbackName (4 types)

- AnimatedArtworkBackground: `Views/NowPlaying/AnimatedArtworkBackground.swift:17`
- AppleBackdropView: `Views/NowPlaying/AppleBackdropView.swift:28`
- ChoreographedBackdrop: `Views/NowPlaying/ChoreographedBackdrop.swift:14`
- NativeBackdropView: `Views/NowPlaying/NativeBackdrop.swift:69`

### favorited (3 types)

- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:57`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:111`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:209`

### filter (2 types)

- PlaySessions: `Core/History/PlaySessions.swift:88`
- SongComments: `Views/NowPlaying/SongComments.swift:83`

### finish (9 types)

- ArtworkLimits.Intake: `Core/Artwork/ArtworkLimits.swift:211`
- CleanRun: `Core/Clean/CleanRun.swift:135`
- FrameDriver: `Views/Shared/SwipePager.swift:373`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:94`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:587`
- PageSlideDriver: `Views/Shared/SwipePager.swift:171`
- ScanQueue: `Backend/Library/ScanQueue.swift:14`
- SearchRepeat: `Core/Search/SearchRepeat.swift:22`
- TourController: `Views/Onboarding/Tour.swift:126`

### follow (15 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:5`
- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:35`
- AlbumPageRetirement: `Views/Album/AlbumPageHost.swift:33`
- BottomStack: `Core/Shared/BottomStack.swift:94`
- CleanRun: `Core/Clean/CleanRun.swift:118`
- DeadLinkRecovery: `Backend/Playback/DeadLinkRecovery.swift:9`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:68`
- LyricLockScreenService: `Backend/Lyrics/LyricLockScreenService.swift:20`
- MusicVideoScreen: `Views/NowPlaying/NowPlayingView.swift:1617`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:417`
- ScrubSnap: `Core/NowPlaying/ScrubSnap.swift:23`
- SongLoudness: `Backend/Playback/SongLoudness.swift:48`
- Toast: `Views/Shared/Toast.swift:67`
- ToastTopBarHiding.MarkView: `Views/Shared/Toast.swift:247`
- ZoomCoverHost: `Views/Album/ZoomCoverHost.swift:46`

### fontSize (2 types)

- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:11`
- TapMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:165`

### gate (3 types)

- SkipDragRecognizer: `Views/NowPlaying/LNPopupSkipInstaller.swift:95`
- SkipSwipeAnchor: `Views/NowPlaying/LNPopupSkipInstaller.swift:195`
- SkipSwipeAnchor.Coordinator: `Views/NowPlaying/LNPopupSkipInstaller.swift:227`

### height (5 types)

- BackdropBlurMask: `Views/NowPlaying/BackdropBlurMask.swift:36`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:7`
- GlassField: `Views/Shared/ToolbarChrome.swift:193`
- PageCard: `Views/Shared/SwipePager.swift:282`
- SheetFit.Footer: `Core/Shared/SheetFit.swift:32`

### high (2 types)

- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:10`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:43`

### history (3 types)

- LibraryPins: `Views/Library/LibraryPins.swift:12`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:74`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:56`

### install (5 types)

- DefaultModules.Plan: `Core/Modules/DefaultModules.swift:10`
- HangStack: `App/BackroomApp.swift:403`
- MCUIMiniSwipe: `Views/MCUIHost/MCUIMount.swift:126`
- MiniBarLoading: `Views/NowPlaying/PopupBar.swift:68`
- MiniBarMenu: `Views/NowPlaying/PlaybackMenuContent.swift:275`

### isActive (5 types)

- AnimatedArtworkBackground: `Views/NowPlaying/AnimatedArtworkBackground.swift:25`
- AppleBackdropView: `Views/NowPlaying/AppleBackdropView.swift:39`
- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:101`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:1136`
- SongRow: `Views/Album/AlbumSongRow.swift:14`

### isClean (2 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:50`
- SwipePreview: `Views/NowPlaying/LNPopupSkipInstaller.swift:20`

### isDeleted (2 types)

- RevisionHeader: `Core/History/HistoryModels.swift:74`
- SongComment: `Views/NowPlaying/SongComments.swift:15`

### isEnabled (4 types)

- LNPopupSkipGate: `Views/NowPlaying/LNPopupSkipInstaller.swift:28`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:112`
- SpotifySettings: `Backend/Search/SpotifySettings.swift:22`
- SpotifySettings.Keys: `Backend/Search/SpotifySettings.swift:40`

### isExplicit (8 types)

- ApplePageCard: `Core/Search/ArtistPage.swift:8`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:94`
- MediaItem: `Core/Models/MusicModels.swift:36`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:78`
- OnlinePlaylist: `Backend/Search/ApplePlaylist.swift:12`
- Song: `Backend/Models/Models.swift:46`
- SwipePreview: `Views/NowPlaying/LNPopupSkipInstaller.swift:19`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:88`

### isFresh (3 types)

- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:127`
- SongComment: `Views/NowPlaying/SongComments.swift:16`
- StorePolicy: `Backend/Store/Store.swift:15`

### isFriend (2 types)

- SocialProfile: `Views/Social/SocialSample.swift:116`
- SongComment: `Views/NowPlaying/SongComments.swift:6`

### isMine (2 types)

- SongComment: `Views/NowPlaying/SongComments.swift:7`
- SongCommentReplyTarget: `Views/NowPlaying/SongComments.swift:58`

### isOn (5 types)

- ModuleRoles: `Backend/Modules/ModuleRoles.swift:34`
- MusicFolderWatchSwitch: `Core/Library/MusicFolderChange.swift:18`
- ScreenPictures: `Debug/ScreenPictures.swift:18`
- SelectionMark: `Views/Trackers/ArtistCatalogView.swift:783`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:5`

### isOpen (4 types)

- ChoreographedBackdrop: `Views/NowPlaying/ChoreographedBackdrop.swift:17`
- NowPlayingScreen: `Views/NowPlaying/NativeNowPlaying.swift:125`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:64`
- SessionFolds: `Core/History/PlaySessions.swift:158`

### isPlaying (9 types)

- AnimatedArtworkBackground: `Views/NowPlaying/AnimatedArtworkBackground.swift:20`
- AppleBackdropView: `Views/NowPlaying/AppleBackdropView.swift:30`
- ChoreographedBackdrop: `Views/NowPlaying/ChoreographedBackdrop.swift:16`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:52`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:23`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:182`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:22`
- PlayerSnapshot: `Core/History/ListeningSession.swift:94`
- SongRow: `Views/Album/AlbumSongRow.swift:16`

### isRunning (3 types)

- ScanQueue: `Backend/Library/ScanQueue.swift:2`
- TourController: `Views/Onboarding/Tour.swift:85`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:33`

### isShown (4 types)

- AlbumPageActivity: `Views/Album/AlbumPageHost.swift:6`
- AnimatedArtworkBackground: `Views/NowPlaying/AnimatedArtworkBackground.swift:26`
- AppleBackdropView: `Views/NowPlaying/AppleBackdropView.swift:40`
- ScreenMark: `Core/Support/NamedScreen.swift:77`

### item (19 types)

- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:55`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:7`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:91`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:118`
- HistorySongRow: `Views/History/HistoryPieces.swift:4`
- HistorySongSection: `Views/History/HistorySongSection.swift:37`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:59`
- LibraryPinnedEntry: `Views/Library/LibraryHome.swift:83`
- OfflineDownloadManager.DownloadBatchWrites.PendingRepair: `Backend/Library/OfflineDownloadManager.swift:670`
- PlayHistoryEntry: `Core/Library/PlayHistoryList.swift:5`
- SocialPlay: `Views/Social/SocialSample.swift:97`
- SocialSentSongCard: `Views/Social/SongShareSheet.swift:270`
- SocialSongFind: `Core/Create/SocialSongFind.swift:41`, `Core/Create/SocialSongFind.swift:76`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:18`
- SongCodeCard: `Views/Social/SongShareSheet.swift:217`
- SongShareSheet: `Views/Social/SongShareSheet.swift:6`
- Toast: `Views/Shared/Toast.swift:26`
- TrackerSongs: `Views/Trackers/TrackerSongs.swift:10`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:227`

### label (23 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:646`
- AlbumPageLink: `Views/Album/AlbumPageLink.swift:42`
- AlbumQuality: `Backend/Albums/AlbumQuality.swift:10`
- AlbumSort: `Core/Library/AlbumOrder.swift:11`
- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:34`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:99`
- FriendSymbol: `Views/Social/SocialProfile.swift:14`
- HomePage.TopButton: `Core/Library/HomePage.swift:20`
- ImageSource: `Backend/Store/ImageStore.swift:13`
- LyricSidecar: `Core/Lyrics/LyricSidecar.swift:4`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:26`
- ModuleSetting.Option: `Backend/Modules/ModuleModels.swift:21`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:682`
- OperationSummary: `Core/History/HistoryModels.swift:84`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:8`
- RevisionDetailView: `Views/History/PlaylistHistoryView.swift:180`
- SocialIconButton: `Views/Social/SocialProfile.swift:39`
- SocialLinkBar: `Views/Social/SocialProfileCode.swift:183`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:32`
- StatNumber: `Views/Shared/StatsLook.swift:5`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:78`
- TopBarCheckmark: `Views/Shared/ToolbarChrome.swift:119`
- TopBarMenu: `Views/Shared/ToolbarChrome.swift:109`

### landing (2 types)

- GlassMorph: `Views/NowPlaying/GlassMorph.swift:144`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:29`

### likes (3 types)

- SongComment: `Views/NowPlaying/SongComments.swift:10`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:88`
- SongComments: `Views/NowPlaying/SongComments.swift:138`

### load (15 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:155`
- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:29`
- AvatarPicture: `Views/Shared/AvatarImage.swift:57`
- CoverPicture: `Views/Social/SongShareSheet.swift:242`
- HistoryChunks: `Backend/History/HistoryChunks.swift:18`, `Backend/History/HistoryChunks.swift:34`
- ImageStore: `Backend/Store/ImageStore.swift:241`
- ImportAppIcons: `Backend/Import/ImportAppIcons.swift:10`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:200`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:65`
- SavedFolder: `Backend/Store/SavedFolder.swift:70`
- SearchGenres: `Views/Search/SearchGenres.swift:16`
- SongComments: `Views/NowPlaying/SongComments.swift:119`
- SoundMatch: `Backend/Albums/SoundMatch.swift:247`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:56`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:20`

### low (2 types)

- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:8`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:42`

### make (5 types)

- CleanPrint: `Backend/Clean/CleanAudio.swift:332`
- LibraryArtistLookup: `Views/Artist/LocalArtistSections.swift:154`
- NativeBackdrop: `Views/NowPlaying/NativeBackdrop.swift:41`
- NowPlayingAnimatedArtwork: `Backend/Playback/NowPlayingArtwork.swift:64`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:24`

### makeBody (7 types)

- CenteredIconTipStyle: `Views/Onboarding/Tips.swift:107`
- DimPressStyle: `Views/NowPlaying/PressStyles.swift:37`
- GlassPillButtonStyle: `Views/Shared/UniversalButton.swift:45`
- PlayCirclePressStyle: `Views/NowPlaying/PressStyles.swift:18`
- PopoverStepButtonStyle: `Views/Shared/ArrowPopover.swift:27`
- SocialMoveLabel: `Views/Social/SocialProfile.swift:732`
- SolidGlassButtonStyle: `Views/Shared/UniversalButton.swift:16`

### minimized (2 types)

- PopupBarMinimizationWatch: `Views/NowPlaying/PopupBar.swift:92`
- PopupBarTransport: `Views/NowPlaying/PopupBar.swift:16`

### morph (3 types)

- NativeMiniPlayer: `Views/NowPlaying/NativeNowPlaying.swift:39`
- NativeNowPlayingPresenter: `Views/NowPlaying/NativeNowPlaying.swift:298`
- NowPlayingAnimationController: `Views/NowPlaying/NativeNowPlaying.swift:245`

### navRows (3 types)

- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:67`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:116`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:212`

### note (6 types)

- Activity: `Backend/Support/WorkActivity.swift:136`
- ArtworkDiary: `Backend/Artwork/ArtworkCache.swift:142`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:60`
- HistorySongSection: `Views/History/HistorySongSection.swift:36`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:57`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:93`

### offset (6 types)

- CleanCandidate: `Backend/Clean/CleanPipeline.swift:37`
- CleanPrintCompare: `Core/Clean/CleanPrint.swift:67`
- CleanPrintMatch: `Core/Clean/CleanPrint.swift:53`
- LyricOffsetPopoverView: `Views/Lyrics/LyricsPopovers.swift:104`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:12`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:44`

### on (2 types)

- FlightRecorder: `Debug/LaunchHooks.swift:525`
- PlayerGlass: `Views/NowPlaying/PressStyles.swift:46`

### onAddToPlaylist (7 types)

- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:60`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:113`
- LibraryHome: `Views/Library/LibraryHome.swift:90`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:349`
- NativeDotsMenu: `Views/Shared/NativeDotsMenu.swift:11`
- PinnedTile: `Views/Library/LibraryHome.swift:329`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:211`

### onClearHistory (2 types)

- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:76`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:58`

### onDismiss (2 types)

- NowPlayingScreen: `Views/NowPlaying/NativeNowPlaying.swift:127`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:30`

### onEdges (2 types)

- LyricsPane: `Views/Lyrics/LyricsPane.swift:37`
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

- LyricsPane: `Views/Lyrics/LyricsPane.swift:35`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:70`
- SongCommentRow: `Views/NowPlaying/SongCommentsViews.swift:403`
- SongCommentsPane: `Views/NowPlaying/SongCommentsViews.swift:150`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:133`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:77`

### onToggleFavorite (3 types)

- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:59`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:112`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:210`

### onTrackInfo (2 types)

- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:61`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:114`

### open (9 types)

- AlbumZoomGrid: `Views/Album/AlbumZoomPush.swift:131`, `Views/Album/AlbumZoomPush.swift:161`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:7`
- LibraryJump: `Views/Library/LibraryJump.swift:9`
- MusicVideoScreen: `Views/NowPlaying/NowPlayingView.swift:1606`
- PagerGate: `Views/Shared/SwipePager.swift:15`
- SocialInboxState: `Views/Social/SocialView.swift:7`
- SocialLinkOpener: `Views/Social/SocialProfileCode.swift:219`
- SocialPush: `Views/Social/SocialView.swift:99`
- SocialRoute: `Views/Social/SocialView.swift:119`

### page (11 types)

- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:56`
- LibraryJump: `Views/Library/LibraryJump.swift:6`
- MeaningPages: `Views/Shared/PageSwipeLanding.swift:190`
- MeaningSheet: `Views/Lyrics/LyricsPopovers.swift:6`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:347`
- SlidingTopBarButtons: `Views/Shared/SwipePager.swift:479`
- SocialPage: `Views/Social/SocialView.swift:66`
- SocialPageHost: `Views/Social/SocialView.swift:133`
- SocialRoute: `Views/Social/SocialView.swift:117`
- SwipePager: `Views/Shared/SwipePager.swift:20`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:23`

### parentID (2 types)

- SongCommentReplyTarget: `Views/NowPlaying/SongComments.swift:56`
- SongCommentRow: `Views/NowPlaying/SongCommentsViews.swift:400`

### path (8 types)

- AvatarImage: `Views/Shared/AvatarImage.swift:4`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:21`
- PictureCardShape: `Views/Shared/ArtworkView.swift:38`
- SidesOnlyClip: `Views/Shared/SwipePager.swift:315`
- SongCommentTail: `Views/NowPlaying/SongCommentsViews.swift:70`
- TiltedCapsule: `Views/Album/AlbumActionRow.swift:418`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:9`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:5`

### phase (9 types)

- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:14`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:55`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:62`
- AlbumDownloads: `Backend/Downloads/AlbumDownloads.swift:36`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:79`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:104`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:22`
- NativeMorphState: `Views/NowPlaying/NativeNowPlaying.swift:15`
- SearchGlassModel: `Views/Search/SearchGlassModel.swift:36`

### placeSubviews (3 types)

- PictureColumnInset: `Views/Shared/ArtworkView.swift:106`
- SocialFlow: `Views/Social/SocialProfile.swift:891`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:51`

### plain (3 types)

- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:63`
- HTMLText: `Backend/Search/HTMLText.swift:8`
- ShelfItem: `Views/Album/OnlineAlbumView.swift:297`

### player (16 types)

- BackroomContextMenuButton: `Views/MCUIHost/BackroomAccessories.swift:128`
- BackroomController: `Views/MCUIHost/BackroomController.swift:9`
- BackroomFavoriteButton: `Views/MCUIHost/BackroomAccessories.swift:105`
- BackroomHostedView: `Views/MCUIHost/BackroomAccessories.swift:176`
- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:45`
- BackroomLookupView: `Views/MCUIHost/BackroomAccessories.swift:57`
- FlightVideoPrewarm: `Views/NowPlaying/FlightVideo.swift:32`
- MCUIArtworkTile: `Views/MCUIHost/BackroomController.swift:120`
- MCUIMount: `Views/MCUIHost/MCUIMount.swift:403`
- MiniPlayerSlot: `Views/NowPlaying/NativeNowPlaying.swift:506`
- MusicBackend: `Backend/Playback/MusicBackend.swift:10`
- NativeMiniPlayer: `Views/NowPlaying/NativeNowPlaying.swift:37`
- NativeMiniPlayerAccessory: `Views/NowPlaying/NativeNowPlaying.swift:107`
- NowPlayingHostMount: `Views/NowPlaying/NowPlayingHost.swift:42`
- NowPlayingScreen: `Views/NowPlaying/NativeNowPlaying.swift:124`
- PopupBarTransport: `Views/NowPlaying/PopupBar.swift:17`

### prepare (7 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:149`
- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:127`
- FlightVideoPrewarm: `Views/NowPlaying/FlightVideo.swift:14`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:346`
- NowPlayingArtworkStore: `Backend/Playback/NowPlayingArtwork.swift:105`
- PageSwipeHaptic: `Views/Shared/SwipePager.swift:325`
- SystemVolume: `Backend/Playback/SystemVolume.swift:42`

### prepareCancelOpen (2 types)

- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:303`
- PopupTransitionProgress: `Views/NowPlaying/PopupTransition.swift:143`

### present (7 types)

- AddToPlaylist: `Views/Library/PlaylistsView.swift:213`
- FilePicker: `Views/Shared/FilePicker.swift:8`
- FittedSheet: `Views/Shared/SheetHeights.swift:95`
- HostedSheet: `Views/Shared/SheetHeights.swift:113`
- ShareKit: `Views/Shared/ShareKit.swift:11`, `Views/Shared/ShareKit.swift:27`
- SheetSpike: `Debug/LaunchHooks.swift:409`
- TrackInfoPresenter: `Views/NowPlaying/PlaybackMenuContent.swift:259`

### pressed (2 types)

- AirPlayRoutePicker: `Views/NowPlaying/AirPlayRoutePicker.swift:9`
- AirPlayRoutePicker.Coordinator: `Views/NowPlaying/AirPlayRoutePicker.swift:12`

### pressedOpacity (2 types)

- DimPressStyle: `Views/NowPlaying/PressStyles.swift:36`
- PlayCirclePressStyle: `Views/NowPlaying/PressStyles.swift:16`

### progress (11 types)

- AlbumDockFlyer: `Views/Album/AlbumRowDownloads.swift:131`
- DownloadJobSnapshot: `Core/Downloads/AlbumDownloadSummary.swift:11`
- DownloadRing: `Views/Album/AlbumActionMenu.swift:147`
- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:96`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:28`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:404`
- PageTitleSwipe.Slide: `Views/Shared/SwipePager.swift:391`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:76`
- PopupTransitionProgress: `Views/NowPlaying/PopupTransition.swift:59`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:12`
- RowDownloadRing: `Views/Album/AlbumActionMenu.swift:135`

### put (4 types)

- BackdropTextures: `Views/NowPlaying/AppleBackdropView.swift:18`
- ImageStore: `Backend/Store/ImageStore.swift:221`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:15`
- Store: `Backend/Store/Store.swift:158`

### radius (2 types)

- ActionWheel: `Views/Album/AlbumActionRow.swift:228`
- GlassMorph: `Views/NowPlaying/GlassMorph.swift:39`, `Views/NowPlaying/GlassMorph.swift:44`

### read (10 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:54`
- CleanAudio: `Backend/Clean/CleanAudio.swift:26`
- CoverColors: `Backend/Library/CoverColors.swift:48`
- FLACTags: `Core/AudioFiles/FLACTags.swift:53`
- KeychainStore: `Backend/Support/KeychainStore.swift:114`
- LaunchSwitch: `Views/NowPlaying/NowPlayingHost.swift:7`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:9`
- SavedFolder: `Backend/Store/SavedFolder.swift:45`
- StoreDisk: `Backend/Store/StoreDisk.swift:20`
- Work.Lane: `Backend/Support/Work.swift:53`

### run (11 types)

- AMRFileListDump: `App/BackroomApp.swift:304`
- BackdropDump: `Views/NowPlaying/NativeBackdrop.swift:127`
- BackroomShareTile: `Views/Social/SongShareSheet.swift:194`
- CleanBook: `Core/Clean/CleanRun.swift:42`
- CleanJobs: `Backend/Clean/CleanJobs.swift:15`
- CleanPipeline: `Backend/Clean/CleanPipeline.swift:48`
- FrameDriver: `Views/Shared/SwipePager.swift:352`
- PageSlideDriver: `Views/Shared/SwipePager.swift:155`
- PausingClock: `Core/Create/PausingClock.swift:11`
- SongMenu: `Views/Shared/SongMenu.swift:10`
- Toast.Action: `Views/Shared/Toast.swift:14`

### saturation (2 types)

- BackdropTuning: `Views/NowPlaying/BackdropTuning.swift:93`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:40`

### scale (2 types)

- PageCard: `Views/Shared/SwipePager.swift:285`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:43`

### score (2 types)

- SearchRelevance: `Backend/Search/SearchProvider.swift:365`
- SongComment: `Views/NowPlaying/SongComments.swift:20`

### set (10 types)

- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:9`
- FileDefaults: `Backend/Settings/FileDefaults.swift:72`
- LRUCache: `Backend/Store/LRUCache.swift:28`
- LibraryShelf: `Backend/State/LibraryShelf.swift:45`
- ListBoxFrame: `Views/Shared/UniversalButton.swift:103`
- Locked: `Backend/Store/Locked.swift:18`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:114`, `Views/NowPlaying/PanacheDirect.swift:124`
- SocialInboxState: `Views/Social/SocialView.swift:14`
- SongLoading: `Backend/Playback/StartPlayback.swift:70`
- SystemVolume: `Backend/Playback/SystemVolume.swift:58`

### shape (3 types)

- PictureCardBackground: `Views/Shared/ArtworkView.swift:54`
- PlayerGlass: `Views/NowPlaying/PressStyles.swift:45`
- SolidGlassButtonStyle: `Views/Shared/UniversalButton.swift:10`

### show (3 types)

- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:115`
- SongComments: `Views/NowPlaying/SongComments.swift:154`
- Toast: `Views/Shared/Toast.swift:31`, `Views/Shared/Toast.swift:35`

### showSwipeTip (2 types)

- SongRow: `Views/Album/AlbumSongRow.swift:22`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:229`

### shown (16 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:69`
- AlbumEditDotLayer: `Views/Album/AlbumEditPanel.swift:389`
- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:125`
- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:21`
- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:15`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:89`
- HomePage: `Core/Library/HomePage.swift:5`, `Core/Library/HomePage.swift:7`
- ImageOrigin: `Backend/Store/ImageStore.swift:69`
- PagerPages: `Core/Shared/PagerPages.swift:4`
- ScreenFacts: `Debug/ScreenFacts.swift:7`
- SearchGlassInput: `Views/Search/SearchGlassModel.swift:17`
- SearchRepeat: `Core/Search/SearchRepeat.swift:6`
- SocialSchoolList: `Views/Social/SocialProfile.swift:675`
- SongComments: `Views/NowPlaying/SongComments.swift:98`
- Toast.Item: `Views/Shared/Toast.swift:22`
- TopController: `Views/Shared/ShareKit.swift:72`

### showsComments (2 types)

- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:187`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:73`

### size (22 types)

- ArtistMotionHeader: `Views/Artist/OnlineArtistView.swift:1147`
- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:5`
- ArtworkView: `Views/Shared/ArtworkView.swift:154`
- BackdropLUT: `Views/NowPlaying/BackdropLUT.swift:71`
- BigIcon: `Views/Shared/HandIcons.swift:36`
- ChangeCover: `Views/History/LibraryChangesView.swift:402`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:4`
- FittedMarquee: `Views/Library/LibraryListsView.swift:430`
- FolderTrim.Entry: `Core/Artwork/FolderTrim.swift:6`
- IconBox: `Views/Shared/IconBox.swift:14`
- InitialLetter: `Core/Shared/InitialLetter.swift:9`
- ItemDelta: `Core/History/HistoryModels.swift:21`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:14`
- LyricVideoRenderer: `Backend/Artwork/LyricVideoRenderer.swift:8`
- MarqueeText: `Views/NowPlaying/MarqueeText.swift:14`
- MosaicArtworkView: `Views/Library/PlaylistsView.swift:262`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:112`
- RealFFT: `Backend/Clean/CleanAudio.swift:114`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:80`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:37`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:29`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:8`

### sizeThatFits (3 types)

- PictureColumnInset: `Views/Shared/ArtworkView.swift:98`
- SocialFlow: `Views/Social/SocialProfile.swift:883`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:47`

### skipGate (5 types)

- MiniPlayerSlot: `Views/NowPlaying/NativeNowPlaying.swift:507`
- NativeMiniPlayerAccessory: `Views/NowPlaying/NativeNowPlaying.swift:108`
- NowPlayingHostMount: `Views/NowPlaying/NowPlayingHost.swift:43`
- NowPlayingScreen: `Views/NowPlaying/NativeNowPlaying.swift:126`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:34`

### song (21 types)

- BackroomLink: `Core/Create/BackroomLink.swift:23`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:35`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:143`
- LibrarySongRow: `Views/Library/LibraryHome.swift:480`
- LibraryState: `Backend/State/LibraryState.swift:274`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:13`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:44`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:247`
- ShareKit: `Views/Shared/ShareKit.swift:39`
- SocialChartSong: `Views/Social/SocialSample.swift:142`
- SocialCover: `Views/Social/SocialSample.swift:283`
- SocialMessage: `Views/Social/SocialChatPage.swift:11`
- SocialNote: `Views/Social/SocialSample.swift:27`
- SocialReaction: `Views/Social/SocialSample.swift:45`
- SocialRecap: `Views/Social/SocialSample.swift:75`
- SocialRecapTrack: `Views/Social/SocialSample.swift:58`
- SocialRepliedCard: `Views/Social/SocialChatPage.swift:186`
- SongLoading: `Backend/Playback/StartPlayback.swift:68`
- SongRow: `Views/Album/AlbumSongRow.swift:9`
- SongVideoSwitchButton: `Views/Album/SongVideoSwitch.swift:33`
- StartPlayback: `Backend/Playback/StartPlayback.swift:14`, `Backend/Playback/StartPlayback.swift:19`

### songID (2 types)

- BackroomLink: `Core/Create/BackroomLink.swift:31`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:40`

### sort (2 types)

- AlbumSortChoice: `Core/Library/AlbumOrder.swift:32`
- SongComments: `Views/NowPlaying/SongComments.swift:84`

### sourceLabel (2 types)

- MediaItem: `Backend/Search/SearchProvider.swift:336`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:52`

### state (8 types)

- CleanRun: `Core/Clean/CleanRun.swift:116`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:2`
- HistoryStore: `Backend/History/HistoryStore.swift:198`
- NativeMorph: `Views/NowPlaying/NativeNowPlaying.swift:26`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:451`
- PageSwipeShift: `Views/Shared/SwipePager.swift:253`
- SocialFriendButton: `Views/Social/SocialProfile.swift:50`
- SocialFriends: `Backend/Create/SocialFriends.swift:211`

### stop (8 types)

- BackroomController: `Views/MCUIHost/BackroomController.swift:82`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:365`
- DeadLinkRecovery: `Backend/Playback/DeadLinkRecovery.swift:29`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:290`
- FlightFramePump: `Views/NowPlaying/FlightVideo.swift:157`
- FrameDriver: `Views/Shared/SwipePager.swift:367`
- MusicFolderWatch: `Backend/Library/MusicFolderWatch.swift:21`
- PageSlideDriver: `Views/Shared/SwipePager.swift:164`

### tab (4 types)

- AppRouter: `Views/Onboarding/Tour.swift:13`
- LaunchHooks: `Debug/LaunchHooks.swift:77`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:63`
- ScreenFacts: `Debug/ScreenFacts.swift:5`

### time (18 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:37`
- ActivityRow: `Backend/Support/WorkActivity.swift:208`
- HistoryText: `Core/History/HistoryText.swift:26`
- Lantern.Mark: `Backend/Support/Lantern.swift:25`
- LyricLine: `Core/Models/MusicModels.swift:164`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:56`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:27`
- PausingClock: `Core/Create/PausingClock.swift:7`
- PlaybackClock: `Backend/Playback/PlaybackClock.swift:5`
- SocialChatSummary: `Views/Social/SocialSample.swift:35`
- SocialListener: `Views/Social/SocialSample.swift:152`
- SocialMessage: `Views/Social/SocialChatPage.swift:8`
- SocialNote: `Views/Social/SocialSample.swift:28`
- SocialReaction: `Views/Social/SocialSample.swift:47`
- SocialRecap: `Views/Social/SocialSample.swift:77`
- SongComment: `Views/NowPlaying/SongComments.swift:12`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:87`
- SongCommentMoment: `Views/NowPlaying/SongComments.swift:51`

### top (5 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:15`
- ScreenFacts: `Debug/ScreenFacts.swift:9`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:41`
- TipArea: `Views/Onboarding/Tips.swift:139`
- Toast: `Views/Shared/Toast.swift:27`

### track (15 types)

- ArtistCatalogView.CatalogRow: `Views/Trackers/ArtistCatalogView.swift:74`
- AttachLyricsSheet: `Views/Lyrics/AttachLyricsSheet.swift:9`
- CleanSongSheet: `Views/NowPlaying/CleanSongSheet.swift:4`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:65`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:115`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:379`
- LyricIndexEntry: `Backend/Lyrics/LyricsService.swift:5`
- LyricsPane: `Views/Lyrics/LyricsPane.swift:27`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:51`, `Views/MCUIHost/MCUIFrame.swift:58`
- PlayHistoryStore.SongStats: `Backend/Library/PlayHistoryStore.swift:192`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:206`
- ReportSheet: `Views/Create/ReportSheet.swift:5`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:4`
- ScrobbleItem: `Core/Models/MusicModels.swift:182`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:74`

### user (3 types)

- Lantern.Pass: `Backend/Support/Lantern.swift:16`
- SongComment: `Views/NowPlaying/SongComments.swift:5`
- SongCommentReplyTarget: `Views/NowPlaying/SongComments.swift:57`

### version (13 types)

- CoverColors: `Backend/Library/CoverColors.swift:7`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:92`
- HistorySchema: `Core/History/HistoryModels.swift:4`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:4`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:14`
- LibraryState: `Backend/State/LibraryState.swift:278`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:24`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:15`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:37`
- SongComment: `Views/NowPlaying/SongComments.swift:11`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:369`
- StorePolicy: `Backend/Store/Store.swift:13`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:4`

### versions (9 types)

- AlbumVersions: `Backend/Albums/AlbumVersions.swift:14`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:15`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:42`
- LibraryMonth: `Core/History/HistoryModels.swift:135`
- LibraryState: `Backend/State/LibraryState.swift:232`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:129`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:679`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:81`
- SongComments: `Views/NowPlaying/SongComments.swift:77`

### videoPlayer (2 types)

- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:47`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:21`

### view (3 types)

- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:116`
- BackroomAnchor: `Views/MCUIHost/BackroomAccessories.swift:158`
- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:51`

### watch (8 types)

- ActivityFeed: `Backend/Support/WorkActivity.swift:252`
- AppDataRegistry: `Backend/Store/AppDataRegistry.swift:203`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:66`
- LibraryMirrors: `Backend/State/LibraryMirrors.swift:27`, `Backend/State/LibraryMirrors.swift:31`, `Backend/State/LibraryState.swift:42`, `Backend/State/LibraryState.swift:48`
- LibraryShelf: `Backend/State/LibraryShelf.swift:30`, `Backend/State/LibraryShelf.swift:38`
- LibraryState: `Backend/State/LibraryState.swift:412`
- PopupBarMinimizationWatch: `Views/NowPlaying/PopupBar.swift:99`
- PopupCloseProbe: `Views/NowPlaying/LNPopupSkipInstaller.swift:236`

### weight (3 types)

- DemucsLayout: `Core/Clean/DemucsLayout.swift:28`
- FittedMarquee: `Views/Library/LibraryListsView.swift:431`
- MarqueeText: `Views/NowPlaying/MarqueeText.swift:15`

### width (7 types)

- BackdropBlurMask: `Views/NowPlaying/BackdropBlurMask.swift:35`
- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:37`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:6`
- LibraryAlbumCell: `Views/Library/LibraryListsView.swift:382`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:15`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:10`
- TrailingFade: `Views/Shared/TrailingFade.swift:4`
