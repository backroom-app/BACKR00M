// MCUINowPlayingViewModel.swift
// Port of Apple MediaCoreUI (iOS 27.0.1, dsc 24A446) NowPlayingViewModel: DECLARATIONS only.
// Source: types.tsv descriptors + field records. "UNREAD" = not read yet.
//
// Type inventory (descriptor, kind), all `NowPlayingViewModel.` prefixed:
//  24b440 class  NowPlayingViewModel
//  238530 enum   PlayerStyle                 (stand-in: MCUI.PlayerStyle)
//  23854c class  Presentation                (stand-in: MCUI.Presentation)
//  238640 enum   PresentationStyle           (stand-in: MCUI.PresentationStyle)
//  239234 struct MetadataButtonAction ; 239250 enum .Source
//  2398a8 class  BackgroundArtwork ; 23991c struct .SnapshotInputs ; 239938 enum .Variant ; 239954 struct .ViewGeometry
//  23a0bc enum   SubtitleStyle
//  23a0d8 class  PrimaryMetadata
//  23a1d4 struct EyebrowConfiguration ; 23a3bc enum .Value
//  23a1f0 struct MiniPlayerTitle ; 23a20c struct .CopyField ; 23a384 enum .CopyField.Value ; 23a3a0 enum .Value
//  23a228 struct MiniPlayerSubtitle ; 23a244 enum .CopyField ; 23a368 enum .Value ; 23a34c enum .Value.Resolved
//  23a260 class  MiniPlayerMetadata ; 23a3d8 enum .ContentState
//  23a750 class  Metrics ; 23a7c8 enum .Event ; 247ba8 class .HostedContentToggleButtonMetrics
//  23de30 class  ContextMenu
//  23e858 class  HostedContent ; 23ea6c struct .Transition ; 23ea88 enum .ContentSelectionReason
//  23f2f4 class  Artwork ; 23f414 class .Transition ; 23f494 class .MiniPlayerAppearance (stand-in MCUI.MiniPlayerAppearance) ; 23fdb8 class .DefaultArtwork
//  23f958 class  TrackSections ; 23f9a0 class .Cell ; 23f9e8 enum .RelativePlayheadPosition
//  2403dc class  TransportControls ; 24057c struct .Availability ; 240424 enum TransportButtonAction ; 240560 struct TransportControlsAvailability
//  2437e8 class  TransportInteractionMonitor
//  244450 class  Debug ; 247230 class Banner
//  247ef0 class  TimeControl ; 247f38 class .Strings ; 247f80 class .Strings.TimestampCache
//  247fbc class  PlaybackPosition ; 248040 struct DurationSnapshot ; 24805c enum TimeControlAction ; 248078 enum PlayheadControlAction
//  248874 class  VolumeControl ; 24890c enum .Action ; 248928 struct .Action.VolumeValue
//  2499d0 class  MiniPlayerNotice
//  249d1c struct LeadingTransportButtonConfiguration ; 249d38 struct TrailingTransportButtonConfiguration ; 249d70 enum CenterTransportButtonState
//  24b2d8 class  Backdrop ; 24b5ec class Lifecycle ; 24b810 enum Lifecycle.TransitionPhase
//  24b694 class  CurrentItem ; 24b70c class AppIntents ; 24b7f4 enum TransitionDestination ; 24d77c class Markers
// (descriptor prefix 0x1ce2...; file-private status not yet checked.)

import SwiftUI
import Combine
import Observation

// NOTE FOR LEAD: MCUIArtwork.swift stand-ins MCUI.Presentation / MCUI.PlayerStyle / MCUI.PresentationStyle /
// MCUI.MiniPlayerAppearance must be replaced by MCUI.NPVM.Presentation / .PlayerStyle / .PresentationStyle /
// .Artwork.MiniPlayerAppearance declared here.

extension MCUI {

// ===== Value types / enums with fully read field records (fields(desc), descriptors 0x1ce2...).
// "NPVM" is OUR namespace (Apple nests these inside NowPlayingViewModel; the class itself is not codeable yet, init unread).
// Case order = field-record order. Conformances (Equatable/Hashable/Sendable) UNREAD, none declared.
// Inner namespaces (Lifecycle, VolumeControl, ...) are ours too: they stand for Apple's nested classes.
enum NPVM {
    // 0x1ce239234 struct MetadataButtonAction
    struct MetadataButtonAction {
        // 0x1ce239250 enum Source
        enum Source { case title, subtitle }
        var source: Source?
        var sourceFrameInWindow: CGRect?
    }
    // 0x1ce23a0bc enum SubtitleStyle
    enum SubtitleStyle: Equatable { case text, menu }
    // 0x1ce23ea88 enum HostedContent.ContentSelectionReason
    enum HostedContentSelectionReason { case explicit, layoutDependent }
    // 0x1ce23a7c8 enum Metrics.Event
    enum MetricsEvent: Hashable { case toggle }
    // 0x1ce23a3d8 enum MiniPlayerMetadata.ContentState
    enum MiniPlayerMetadataContentState: Hashable { case empty, loading, populated }
    // 0x1ce23a244 enum MiniPlayerSubtitle.CopyField
    enum MiniPlayerSubtitleCopyField: Hashable { case primaryEyebrow, primarySubtitle }   // Hashable per allconf (0x1cdf37604)
    // 0x1ce23a384 enum MiniPlayerTitle.CopyField.Value ; 0x1ce23a20c struct MiniPlayerTitle.CopyField{value}
    enum MiniPlayerTitleCopyFieldValue { case primaryTitle }
    struct MiniPlayerTitleCopyField { var value: MiniPlayerTitleCopyFieldValue }
    // 0x1ce23a3a0 enum MiniPlayerTitle.Value ; 0x1ce23a1f0 struct MiniPlayerTitle{value}
    enum MiniPlayerTitleValue { case text(String), copy(MiniPlayerTitleCopyFieldValue) }
    struct MiniPlayerTitle { var value: MiniPlayerTitleValue }
    // 0x1ce23a368 enum MiniPlayerSubtitle.Value {text:String; customView:NowPlayingLookupID; copy:CopyField}; Equatable 0x1cdf7b368
    // customView payload type: field record ref resolves to MediaCoreUI.NowPlayingLookupID (descriptor _$s11MediaCoreUI18NowPlayingLookupIDVMn).
    enum MiniPlayerSubtitleValue: Equatable { case text(String), customView(NowPlayingLookupID), copy(MiniPlayerSubtitleCopyField) }
    // 0x1ce23a34c enum MiniPlayerSubtitle.Value.Resolved {text:String; customView:NowPlayingLookupID}; Equatable 0x1cdf7b364 (same inference)
    enum MiniPlayerSubtitleValueResolved: Equatable { case text(String), customView(NowPlayingLookupID) }
    // 0x1ce23a228 struct MiniPlayerSubtitle { value }; Equatable 0x1cdf7b3e8
    struct MiniPlayerSubtitle: Equatable { var value: MiniPlayerSubtitleValue }
    // 0x1ce23a3bc EyebrowConfiguration.Value {text:String; lookup:NowPlayingLookupID; none; empty}; 0x1ce23a1d4 struct EyebrowConfiguration{value} -> needs NowPlayingLookupID
    // 0x1ce23ea6c HostedContent.Transition struct {from: NowPlayingHostedContentID?; to: NowPlayingHostedContentID?} -> needs NowPlayingHostedContentID
    // 0x1ce23f9e8 TrackSections.RelativePlayheadPosition
    enum RelativePlayheadPosition { case inSection(index: Int), betweenSections(playedSectionCount: Int) }
    // 0x1ce240424 enum TransportButtonAction
    enum TransportButtonAction { case tap, holdBegin, holdEnd }
    // 0x1ce24057c struct TransportControls.Availability ; 0x1ce240560 struct TransportControlsAvailability{override}
    struct TransportControlsAvailabilityFlags { var leading: Bool; var center: Bool; var trailing: Bool }
    struct TransportControlsAvailability { var override: TransportControlsAvailabilityFlags? }
    // 0x1ce249d70 enum CenterTransportButtonState
    enum CenterTransportButtonState: String, Hashable { case play, pause, stop }
    // 0x1ce249d1c Leading / 0x1ce249d38 TrailingTransportButtonConfiguration { image: TransportButtonImage } -> needs TransportButtonImage (other file)
    // 0x1ce248040 struct DurationSnapshot
    struct DurationSnapshot: Equatable {   // Equatable 0x1ce132d3c
        var elapsedDuration: Double
        var duration: Double
        var bufferedDuration: Double?
        var snapshotTime: Double
        var rate: Double
        var isLoading: Bool
    }
    // 0x1ce24805c enum TimeControlAction
    enum TimeControlAction { case seekTo(Double) }
    // 0x1ce248078 enum PlayheadControlAction: markerTapped(kind: NowPlayingTimeControlMarkerKind, position: Double) -> needs NowPlayingTimeControlMarkerKind
    //   cases in order: seekTo(Double); markerTapped(kind:position:); leadingAccessoryTapped; trailingAccessoryTapped
    // 0x1ce248928 struct VolumeControl.Action.VolumeValue ; 0x1ce24890c enum VolumeControl.Action
    struct VolumeValue { var _value: Float }
    enum VolumeControlAction { case valueChanged(VolumeValue), editingBegan, editingEnded }
    // 0x1ce24b7f4 enum TransitionDestination
    enum TransitionDestination { case fullScreenPlayer(animated: Bool), miniPlayer(animated: Bool) }
    // 0x1ce24b810 enum Lifecycle.TransitionPhase
    enum LifecycleTransitionPhase: String, Hashable {
        case expanding, expandingAfterCancelledDismissal, expanded, dismissingInteractively, collapsing, collapsed
    }
    // 0x1ce239954 struct BackgroundArtwork.ViewGeometry
    struct BackgroundArtworkViewGeometry {
        var size: CGSize
        var displayScale: CGFloat
        var safeAreaInsets: EdgeInsets
        var layoutMargins: EdgeInsets
    }
    // 0x1ce239938 enum BackgroundArtwork.Variant (payload label "metadataTopY")
    enum BackgroundArtworkVariant {
        case regular(metadataTopY: CGFloat), regularExtendedWithHostedContent(metadataTopY: CGFloat), compact, compactLandscape
    }
    // 0x1ce23991c struct BackgroundArtwork.SnapshotInputs
    struct BackgroundArtworkSnapshotInputs {
        var image: UIImage
        var viewGeometry: BackgroundArtworkViewGeometry
        var variant: BackgroundArtworkVariant
    }
    // 0x1ce247f80 class TimeControl.Strings.TimestampCache {second: Int?; string: String?; format: (Int) -> String? ("SSSdc" = closure, exact sig UNREAD)} class: init UNREAD

@Observable final class BackgroundArtwork {}
@Observable final class TrackSections {}
@Observable final class AppIntents {}

class NowPlayingViewModel {
    let primaryMetadata: PrimaryMetadata
    let metrics: Metrics
    let presentation: Presentation
    let lifecycle: Lifecycle
    let geometry: Geometry
    let currentItem: CurrentItem
    let backdrop: Backdrop
    let artwork: Artwork
    #if MCUI_UNREAD
    let backgroundArtwork: BackgroundArtwork
    #endif
    let miniPlayerMetadata: MiniPlayerMetadata
    let contextMenu: ContextMenu
    #if MCUI_APPLE_INTERNAL
    let timeControl: TimeControl
    #endif
    let transportControls: TransportControls
    #if MCUI_UNREAD
    let hostedContent: HostedContent
    #endif
    let banner: Banner
    let miniPlayerNotice: MiniPlayerNotice
    let debug: Debug
    #if MCUI_UNREAD
    let trackSections: TrackSections
    let appIntents: AppIntents
    #endif
    let windowProperties: WindowProperties
    let activeScrubPositionSubject: PassthroughSubject<Double?, Never>
    let pendingTransition: PassthroughSubject<TransitionDestination?, Never>
    var isLive: Bool = false // 0x1cdec8918
    var isPlaying: Bool = false { // 0x1cdedcbfc
        didSet { // 0x1cdedc900
            guard oldValue != isPlaying else { return }
            MCUI.nowPlayingLogger.log("ViewModel.isPlaying was changed from \(oldValue) to \(self.isPlaying)")
            artwork.`default`.isExpanded = isPlaying
            transportControls.center = isPlaying ? (isLive ? .stop : .pause) : .play // 0x1ce036ebc
        }
    }
    let volumeControl: VolumeControl

    init() {
        primaryMetadata = PrimaryMetadata() // 0x1cdec84d4
        metrics = Metrics() // 0x1cdec84ec
        presentation = Presentation() // 0x1cdec8550
        lifecycle = Lifecycle() // 0x1cdec8574
        geometry = Geometry() // 0x1cdec859c
        currentItem = CurrentItem() // 0x1cdec85f4
        backdrop = Backdrop() // 0x1cdec8680
        miniPlayerMetadata = MiniPlayerMetadata() // 0x1cdec8698
        contextMenu = ContextMenu() // 0x1cdec86f8
        #if MCUI_APPLE_INTERNAL
        timeControl = TimeControl() // 0x1cdec873c
        #endif
        banner = Banner() // 0x1cdec8754
        miniPlayerNotice = MiniPlayerNotice() // 0x1cdec8774
        debug = Debug() // 0x1cdec87ec
        #if MCUI_UNREAD
        // UNREAD 0x1cdec8830
        // UNREAD 0x1cdec88a4
        #endif
        activeScrubPositionSubject = PassthroughSubject<Double?, Never>() // 0x1cdec8910
        pendingTransition = PassthroughSubject<TransitionDestination?, Never>() // 0x1cdec8910
        volumeControl = VolumeControl() // 0x1cdec8920
        let transportControls = TransportControls() // 0x1cdec894c
        self.transportControls = transportControls
        let artwork = Artwork() // 0x1cdec89b8
        self.artwork = artwork
        let windowProperties = WindowProperties() // 0x1cdec89d8
        self.windowProperties = windowProperties
        #if MCUI_UNREAD
        let hostedContent = HostedContent(transportControls: transportControls, windowProperties: windowProperties) // 0x1cdec8a04
        self.hostedContent = hostedContent
        // UNREAD 0x1cdec8a40
        #endif
    }
}
}

// MCUI.PlayerStyle / MCUI.PresentationStyle stand-ins: Apple cases PlayerStyle {mini, fullScreen} (0x1ce238530);
//   PresentationStyle {sheet, morphWithArtworkTranslation} (0x1ce238640). Check stand-in order.
// Artwork.MiniPlayerAppearance / Artwork.Transition / Artwork.DefaultArtwork: real code in `extension MCUI.NPVM` below.
// TrackSections.Cell (0x1ce23f9a0, @Observable): section: NowPlayingTrackSection; widestFormattedTimeRemaining, formattedDuration, axDurationFormatted: String; registrar
// TimeControl.Strings (0x1ce247f38, @Observable): _totalDuration, _totalDurationAccessibilityLabel: String; timeElapsed, timeRemaining, timeElapsedAX,
//   totalDurationCache, totalDurationAccessibilityCache: TimestampCache; registrar
// Metrics.HostedContentToggleButtonMetrics (0x1ce247ba8, not observable): handlers: [NowPlayingHostedContentID: [Metrics.Event: (Bool) -> Void]]

// ---- NowPlayingViewModel (class, desc 0x1ce24b440) fields(desc), in order. NOT @Observable
// (no _$observationRegistrar). Offsets by layout: header 0x10, then 8-byte refs, Bool x2, ref.
// Stored property names are Apple's (field records). Init UNREAD (0x1ce24b440 init not read yet).
//   +0x10 primaryMetadata: PrimaryMetadata            // NowPlayingViewModel.PrimaryMetadata (class)
//   +0x18 metrics: Metrics                            // NowPlayingViewModel.Metrics
//   +0x20 presentation: Presentation                  // MCUI.Presentation stand-in
//   +0x28 lifecycle: Lifecycle                        // NowPlayingViewModel.Lifecycle
//   +0x30 geometry: Geometry                          // type "Geometry": NOT a NowPlayingViewModel.* nested type (needs Geometry, other file/UNREAD)
//   +0x38 currentItem: CurrentItem                    // NowPlayingViewModel.CurrentItem
//   +0x40 backdrop: Backdrop
//   +0x48 artwork: Artwork
//   +0x50 backgroundArtwork: BackgroundArtwork
//   +0x58 miniPlayerMetadata: MiniPlayerMetadata
//   +0x60 contextMenu: ContextMenu
//   +0x68 timeControl: TimeControl
//   +0x70 transportControls: TransportControls
//   +0x78 hostedContent: HostedContent
//   +0x80 banner: Banner
//   +0x88 miniPlayerNotice: MiniPlayerNotice
//   +0x90 debug: Debug
//   +0x98 trackSections: TrackSections
//   +0xA0 appIntents: AppIntents
//   +0xA8 windowProperties: WindowProperties          // "WindowProperties": not a NowPlayingViewModel.* nested type (needs WindowProperties, other file/UNREAD)
//   +0xB0 activeScrubPositionSubject: PassthroughSubject<Double?, Never>   // Combine
//   +0xB8 pendingTransition: PassthroughSubject<TransitionDestination?, Never>
//   +0xC0 _isLive: Bool       (property-wrapper-backed name "_isLive": wrapper unidentified, UNREAD)
//   +0xC1 _isPlaying: Bool    (same)
//   +0xC8 volumeControl: VolumeControl
// Offsets above are computed from field order/types, not yet confirmed from getters.

// ---- NowPlayingViewModel.Presentation: see `extension NPVM` below (real code).

// ===== Stored properties of the other classes (fields(desc) order; offsets NOT confirmed; inits UNREAD).
// "PublishedOnChange" = a Published-like wrapper from MediaCoreUI (type unread). `_x` names are the wrapper/@Observable backing storage.
// @Observable (has _$observationRegistrar): Presentation, BackgroundArtwork, Metrics, ContextMenu, HostedContent, Artwork,
//   TrackSections, TransportControls, TransportInteractionMonitor, TimeControl, VolumeControl, MiniPlayerNotice, Lifecycle, AppIntents, Markers.
// Combine-based (no registrar): PrimaryMetadata, MiniPlayerMetadata, Debug, Banner, Backdrop, CurrentItem, PlaybackPosition, top-level class.
//
// BackgroundArtwork (0x1ce2398a8): _snapshotImage: UIImage?; snapshotter: (any BackgroundArtwork.Snapshotter)? [weak: "_pSgXw"];
//   snapshotInputs: SnapshotInputs?; snapshotTask: Task<Void, Never>?; cancellables: Set<AnyCancellable>; registrar
// PrimaryMetadata (0x1ce23a0d8): _eyebrowConfiguration: PublishedOnChange<EyebrowConfiguration.Value>; _title: PublishedOnChange<String>;
//   _titleBadges: PublishedOnChange<[TrailingBadge]>; _subtitle: PublishedOnChange<String?>; _subtitleStyle: PublishedOnChange<SubtitleStyle>;
//   _interaction: PublishedOnChange<NowPlayingMetadataConfiguration.Interaction>; _showsAccessories: PublishedOnChange<Bool>
// MiniPlayerMetadata (0x1ce23a260): _contentState: PublishedOnChange<ContentState>; _title: PublishedOnChange<String>;
//   _subtitle: PublishedOnChange<MiniPlayerSubtitle.Value.Resolved?>; _interaction: PublishedOnChange<NowPlayingMetadataConfiguration.Interaction>;
//   _canMarquee: PublishedOnChange<Bool>; copyFields: [MiniPlayerSubtitle.CopyField: String?]
// Metrics (0x1ce23a750): hostedContentToggleButton: HostedContentToggleButtonMetrics; registrar
// ContextMenu (0x1ce23de30): _isVisible: Bool; registrar
// HostedContent (0x1ce23e858): _contentAvailability: [NowPlayingHostedContentID: Bool]; _defaultContent: NowPlayingHostedContentID?;
//   _selectedContent: NowPlayingHostedContentID?; _selectedContentReason: ContentSelectionReason; _displayedContent: NowPlayingHostedContentID?;
//   _displayedContentSubject: PassthroughSubject<(NowPlayingHostedContentID?, NowPlayingHostedContentID?), Never> (tuple "_ACt": two same-typed elems; element labels unread);
//   _activeTransition: HostedContent.Transition?; transportControls: TransportControls; windowProperties: WindowProperties; registrar
// Artwork (0x1ce23f2f4): real code in `extension MCUI.NPVM` below.
// TrackSections (0x1ce23f958): _sections: [Cell]; _annotation: Text?; _playheadPosition: RelativePlayheadPosition?; _isExpanded: Bool; platterFrame: CGRect; registrar
// TransportControls (0x1ce2403dc): _leading: LeadingTransportButtonConfiguration?; _center: CenterTransportButtonState; _trailing: TrailingTransportButtonConfiguration?;
//   _isHidden: Bool; _hasCurrentItem: Bool; _availabilityOverride: TransportControls.Availability?; registrar
// TransportInteractionMonitor (0x1ce2437e8): actionSubject: PassthroughSubject<TransportButtonAction, Never>; registrar
// Debug (0x1ce244450): _isEnabled/_showGradientMasks/_showFooterBaseline: PublishedOnChange<Bool>; _showRedBackdrop: Published<Bool>
// Banner (0x1ce247230): _isVisible: PublishedOnChange<Bool>
// TimeControl (0x1ce247ef0): _isLive: Bool; _snapshot: DurationSnapshot?; _lastKnownUnpausedRate: Double?; strings: TimeControl.Strings;
//   _customAccessories: [NowPlayingTimeControlAccessory.Position.Value: NowPlayingTimeControlAccessory]; pptScrubberInteractionState: PassthroughSubject<ScrubState, Never>;
//   activeScrubPositionSubject: PassthroughSubject<Double?, Never>; markers: Markers; $__lazy_storage_$_playbackPosition: PlaybackPosition?;
//   jumpSubject: PassthroughSubject<Double, Never>; registrar
// PlaybackPosition (0x1ce247fbc): timeControl: unowned TimeControl ("Xo")
// VolumeControl (0x1ce248874): _volume: Float; preMuteVolume: Float?; _miniPlayer: MiniPlayer; registrar
// MiniPlayerNotice (0x1ce2499d0): _noticeSession: NoticeSession?; _miniPlayerContentPosition: MiniPlayerContentPosition; _hideTask: Task<Void, Never>?; registrar
// Backdrop (0x1ce24b2d8): _image: Published<UIImage?>; _isPaused: Published<Bool>; _isLegibilityOverlayShown: Published<Bool>
// CurrentItem (0x1ce24b694): _id: Published<AnyHashable?>
// AppIntents (0x1ce24b70c): _appEntityIdentifier: EntityIdentifier?; registrar
// Markers (0x1ce24d77c): _behavior: NowPlayingTimeControlMarkerBehavior; _significantPosition: Double?; potentialSignificantPositionScrub: ActiveScrub?;
//   visibleScrubbers: Set<UUID>; clearSignificantPositionTask: Task<Void, Never>?; registrar

}

extension MCUI.NPVM {
    // 0x1ce238530 enum PlayerStyle (field-record case order)
    enum PlayerStyle: Hashable { case mini, fullScreen }
    // 0x1ce238640 enum PresentationStyle
    enum PresentationStyle: Hashable { case sheet, morphWithArtworkTranslation }

    // 0x1ce23854c class Presentation, @Observable. init = 0x1cdee7020 (called from NowPlayingViewModel.init 0x1cdec849c)
    @Observable final class Presentation {
        var hasBeenPresented: Bool                      // +0x10 strh wzr (0x10..0x11)
        var isMiniPlayerInstalled: Bool                 // +0x11
        var playerStyle: PlayerStyle                    // +0x12 strb wzr = case 0 (mini)
        @ObservationIgnored let playerStyleSubject: PassthroughSubject<PlayerStyle, Never>  // +0x18 PassthroughSubject.init()
        var isEnabled: Bool                             // +0x20 strb 1
        var overrideIcon: String?                       // +0x28 stur q0 (nil)
        var primaryActionHandler: (@MainActor () -> Void)?  // +0x38 stur q0 (nil)
        // +0x48 _$observationRegistrar (macro)
        init() {
            hasBeenPresented = false
            isMiniPlayerInstalled = false
            playerStyle = .mini
            playerStyleSubject = PassthroughSubject()
            isEnabled = true
            overrideIcon = nil
            primaryActionHandler = nil
        }
    }

    // 0x1ce24b5ec class Lifecycle, @Observable. init inlined in NowPlayingViewModel.init (0x1cdec8570: strb #5,[obj,#0x10])
    @Observable final class Lifecycle: ObservableObject {
        @ObservationIgnored var transitionPhase: LifecycleTransitionPhase = .collapsed

        // 0x1ce18f6c8
        func unread_1ce18f6c8(_ newValue: LifecycleTransitionPhase) {
            access(keyPath: \.transitionPhase)
            let old = transitionPhase                                    // 0x1ce18f6ec
            if old != newValue {                                         // 0x1ce18f758
                objectWillChange.send()                                  // 0x1ce18f7b0
            }
            transitionPhase = newValue                                   // 0x1ce18f7c0
            fn_1ce18f328(old)                                            // 0x1ce18f7c8
        }

        // 0x1ce18f328
        func fn_1ce18f328(_ old: LifecycleTransitionPhase) {
            access(keyPath: \.transitionPhase)                           // 0x1ce18f434
            if transitionPhase == old { return }                         // 0x1ce18f43c
            access(keyPath: \.transitionPhase)                           // 0x1ce18f508
            MCUI.nowPlayingLogger.log(level: .default, "Player transitioned to \(self.transitionPhase.rawValue, privacy: .public)")  // 0x1ce18f458
        }
    }

    // 0x1ce238bbc enum DeviceMetrics.SizeClass (field-record order)
    enum DeviceMetricsSizeClass: Hashable { case class1, class2, class3, class4, class5, class6, class7, class8, class9 }
    // 0x1ce238b84 struct DeviceMetrics {size: CGSize?; layout: Layout?; layoutMargins: EdgeInsets; sizeClass: SizeClass?}
    // (size: field type ref -> 0x1ce237778 = imported __C.CGSize, so CGSize?. Layout = MCUI.DeviceMetricsLayout.)
    struct DeviceMetrics {
        var size: CGSize?
        var layout: MCUI.DeviceMetricsLayout?
        var layoutMargins: EdgeInsets
        var sizeClass: DeviceMetricsSizeClass?
    }
    // 0x1ce23ce3c protocol NowPlayingArtworkTreatment: Equatable (base 0x1ce23ce60);
    // requirement 0x1ce23ce68: placements(for: DeviceMetrics) -> Set<NowPlayingArtwork.Placement> (MCUI.ArtworkPlacement, 0x1ce23f478)
    protocol NowPlayingArtworkTreatment: Equatable {
        func placements(for deviceMetrics: DeviceMetrics) -> Set<MCUI.ArtworkPlacement>
    }

    // 0x1ce23cea0 struct NowPlayingStandardArtworkTreatment : NowPlayingArtworkTreatment, NowPlayingLookupArtworkTreatment (unread protocol), Equatable (== 0x1cdfcc190 -> 0x1cded649c, memberwise)
    struct NowPlayingStandardArtworkTreatment: NowPlayingArtworkTreatment {
        var primaryArtwork: MCUI.NowPlayingLookupID?
        var miniPlayerArtwork: MCUI.NowPlayingLookupID?
        var metadataArtwork: MCUI.NowPlayingLookupID?
        var primaryArtworkIdealAspectRatio: CGFloat

        // placements(for:) 0x1cdfcc184: returns the constant array object 0x1ee6a3720 as a Set (via 0x1cdee21dc = Set(array));
        // array bytes 00 02 04 = Placement raw cases default, header, miniPlayer. Ignores DeviceMetrics.
        func placements(for deviceMetrics: DeviceMetrics) -> Set<MCUI.ArtworkPlacement> {
            [.default, .header, .miniPlayer]
        }

        // NowPlayingLookupID: Equatable 0x1cdeedc80.
        static func == (l: Self, r: Self) -> Bool {
            l.primaryArtwork == r.primaryArtwork && l.miniPlayerArtwork == r.miniPlayerArtwork
                && l.metadataArtwork == r.metadataArtwork
                && l.primaryArtworkIdealAspectRatio == r.primaryArtworkIdealAspectRatio
        }
    }

    // 0x1ce23f2f4 class Artwork, @Observable. init = 0x1cdedffa4 (called from NowPlayingViewModel.init 0x1cdec89b8)
    @Observable final class Artwork: ObservableObject {
        // 0x1ce23f494 class MiniPlayerAppearance, @Observable: 4 Bools +0x10..0x13, init = `str wzr` (0x1cdee013c) -> all false.
        @Observable final class MiniPlayerAppearance {
            var isSubdued: Bool = false         // +0x10
            var isFloating: Bool = false        // +0x11
            var showsExpansionIndicator: Bool = false  // +0x12
            var isHidden: Bool = false          // +0x13
        }
        // 0x1ce23f414 class Transition, @Observable: _context +0x10 = 0 (strb wzr 0x1cdee0170)
        @Observable final class Transition {
            // 0x1ce23f520 enum Context (field-record order)
            enum Context { case none, videoVisibilityChange }
            var context: Context = .none
        }
        // 0x1ce23fdb8 class DefaultArtwork, @Observable: _isExpanded +0x10 = 0 (strb wzr 0x1cdee010c)
        @Observable final class DefaultArtwork {
            var isExpanded: Bool = false
        }

        // +0x10 _baseTreatment (existential, 0x28 bytes): 0x1cdedfff4..0x1cdee0040 builds a Standard treatment:
        //   primary = .internal("PlaceholderArtwork") (tag 0), mini = same, metadata = nil (tag 0xff), ratio = 1.0 (0x3ff0...)
        var baseTreatment: any NowPlayingArtworkTreatment
        @ObservationIgnored var contrast: UIAccessibilityContrast          // +0x38 = -1 (unspecified)
        @ObservationIgnored var isAccessibilityTextSize: Bool              // +0x40 = 0
        var displayedTreatment: any NowPlayingArtworkTreatment             // +0x48, same value as above (0x1cdee0068..0x1cdee008c)
        @ObservationIgnored let displayedTreatmentSubject: CurrentValueSubject<any NowPlayingArtworkTreatment, Never>  // +0x70, initial = same value (0x1cdee00ec)
        @ObservationIgnored let `default`: DefaultArtwork                  // +0x78
        @ObservationIgnored let miniPlayerAppearance: MiniPlayerAppearance // +0x80
        @ObservationIgnored let transition: Transition                     // +0x88
        // +0x?? _$observationRegistrar (macro)

        init() {
            func placeholder() -> NowPlayingStandardArtworkTreatment {
                NowPlayingStandardArtworkTreatment(
                    primaryArtwork: MCUI.NowPlayingLookupID(id: .internal("PlaceholderArtwork")),
                    miniPlayerArtwork: MCUI.NowPlayingLookupID(id: .internal("PlaceholderArtwork")),
                    metadataArtwork: nil,
                    primaryArtworkIdealAspectRatio: 1.0)
            }
            baseTreatment = placeholder()
            contrast = .unspecified
            isAccessibilityTextSize = false
            displayedTreatment = placeholder()
            displayedTreatmentSubject = CurrentValueSubject(placeholder())
            `default` = DefaultArtwork()
            miniPlayerAppearance = MiniPlayerAppearance()
            transition = Transition()
        }
    }
}

// ===== PublishedOnChange (struct 0x1ce24a0e8, MediaCoreUI's own; fields: value) + PrimaryMetadata (0x1ce23a0d8)
extension MCUI {
    /// 0x1ce24a0e8. wrappedValue get/set are Apple's assertionFailure("Fatal error", PublishedOnChange.swift:43/44) (0x1ce16490c/0x1ce164958);
    /// the live path is `_enclosingInstance` (get 0x1ce1641d4, set 0x1ce1643a4): the setter reads the old value, and only when `old != new`
    /// sends `objectWillChange` (dynamicCast to ObservableObjectPublisher, .send()), then writes the storage keypath.
    @propertyWrapper struct PublishedOnChange<Value: Equatable> {
        var value: Value                                                     // 0x1ce1649ac init(wrappedValue:)
        init(wrappedValue: Value) { value = wrappedValue }
        var wrappedValue: Value {
            get { fatalError("", file: "MediaCoreUI/PublishedOnChange.swift", line: 43) }
            set { fatalError("", file: "MediaCoreUI/PublishedOnChange.swift", line: 44) }
        }
        static subscript<Instance: ObservableObject>(
            _enclosingInstance instance: Instance,
            wrapped wrappedKeyPath: ReferenceWritableKeyPath<Instance, Value>,
            storage storageKeyPath: ReferenceWritableKeyPath<Instance, PublishedOnChange<Value>>
        ) -> Value {
            get { instance[keyPath: storageKeyPath].value }
            set {
                if instance[keyPath: storageKeyPath].value != newValue {
                    (instance.objectWillChange as? ObservableObjectPublisher)?.send()
                    instance[keyPath: storageKeyPath].value = newValue
                }
            }
        }
    }
}

extension MCUI.NPVM {

    // 0x1ce23a3bc enum EyebrowConfiguration.Value {text:String; lookup:NowPlayingLookupID; none; empty}; Equatable 0x1cdf7b228
    // 0x1ce23a1d4 struct EyebrowConfiguration{value}
    enum EyebrowConfigurationValue: Equatable {
        case text(String), lookup(MCUI.NowPlayingLookupID), none, empty
        static func == (l: Self, r: Self) -> Bool {
            switch (l, r) {
            case let (.text(a), .text(b)): return a == b
            case let (.lookup(a), .lookup(b)): return a == b
            case (.none, .none), (.empty, .empty): return true
            default: return false
            }
        }
    }
    // 0x1ce239344 enum Interaction.Button.Value ; 0x1ce239218 struct Button{value} ; 0x1ce239360 enum Interaction.Value{button(Button); none} ;
    // 0x1ce2391fc struct NowPlayingMetadataConfiguration.Interaction{value}. All Equatable (0x1cdece1c0/0x1cdf55080/0x1cdf55100).
    enum MetadataInteractionButtonValue: Hashable { case singleAction, splitAction }
    struct MetadataInteractionButton: Equatable { var value: MetadataInteractionButtonValue }
    enum MetadataInteractionValue: Equatable { case button(MetadataInteractionButton), none }
    struct MetadataInteraction: Equatable { var value: MetadataInteractionValue }

    // 0x1ce23cfdc struct TrailingBadge {accessibilityDescription: String (+0); textView: Text (+0x18 in PublishedOnChange payload)}
    // Equatable 0x1cdfd172c: String == then SwiftUI.Text.== ($s7SwiftUI4TextV2eeoiySbAC_ACtFZ).
    // Static badges (explicit 0x1cdfd0428, koreaAgeRestricted 0x1cdfd0668, dolby 0x1cdfd08a0, lossless 0x1cdfd0ae0, favorite 0x1cdfd0d0c, immersive 0x1cdfd0f48, ...): UNREAD
    struct TrailingBadge {
        var accessibilityDescription: String
        var textView: Text
    }

    // 0x1cdeb1574 (swift_once) static: String(localized: "Not Playing", bundle: MediaCoreUI bundle (0x1e7a6bc8), locale: .current,
    //   comment: "Metadata label indicating no current playing item.")
    static let notPlayingTitle = String(localized: "Not Playing", bundle: .main, comment: "Metadata label indicating no current playing item.")

    // 0x1ce23a0d8 class PrimaryMetadata (ObservableObject; PublishedOnChange fields), init 0x1cdeb147c
    final class PrimaryMetadata: ObservableObject {
        @MCUI.PublishedOnChange var eyebrowConfiguration: EyebrowConfigurationValue = .empty     // +0x10 (payload 1, tag 0x80 = case `empty`)
        @MCUI.PublishedOnChange var title: String = MCUI.NPVM.notPlayingTitle                      // +0x28
        #if MCUI_APPLE_INTERNAL   // TrailingBadge: Equatable needs SwiftUI.Text.== (internal)
        @MCUI.PublishedOnChange var titleBadges: [TrailingBadge] = []                              // +0x38
        #endif
        @MCUI.PublishedOnChange var subtitle: String? = nil                                        // +0x40
        @MCUI.PublishedOnChange var subtitleStyle: SubtitleStyle = .text                           // +0x50 = 0
        @MCUI.PublishedOnChange var interaction: MetadataInteraction = MetadataInteraction(value: .none)  // +0x51 = 2
        @MCUI.PublishedOnChange var showsAccessories: Bool = false                                 // +0x52 = 0
    }

    // 0x1ce246594 struct NowPlayingGeometryIdentifier {matchedGeometryEffectID: String}; Hashable
    struct NowPlayingGeometryIdentifier: Hashable { var matchedGeometryEffectID: String }

    // 0x1ce2465b0 class Geometry (not a NowPlayingViewModel.* type; needed by the top-level init). ObservableObject; one field.
    // Created at 0x1cdec85e8 (class 0x1cdeeebbc), Published(initialValue: empty Set singleton).
    final class Geometry: ObservableObject {
        @Published var visibleViews: Set<NowPlayingGeometryIdentifier> = []
    }

    // 0x1ce24b694 class CurrentItem: init 0x1cdec8664 region: Published(initialValue: nil)
    final class CurrentItem: ObservableObject {
        @Published var id: AnyHashable? = nil
    }

    // 0x1ce24b2d8 class Backdrop: init 0x1cdee05a8: Published(nil), Published(false), Published(false) (+ weak none)
    final class Backdrop: ObservableObject {
        @Published var image: UIImage? = nil
        @Published var isPaused: Bool = false
        @Published var isLegibilityOverlayShown: Bool = false
    }

    // 0x1ce23e820 struct NowPlayingHostedContentID {id: String}; Hashable (0x1cdff78c4), Equatable 0x1cded25a4
    struct NowPlayingHostedContentID: Hashable {
        var id: String
        // 0x1cded45c4 static var queue: small string "queue"
        static var queue: NowPlayingHostedContentID { NowPlayingHostedContentID(id: "queue") }
    }

    // 0x1ce247ba8 class HostedContentToggleButtonMetrics (not observable): handlers, init at 0x1cdec84fc..0x1cdec851c: alloc 0x18, +0x10 = [:]
    final class HostedContentToggleButtonMetrics {
        var handlers: [NowPlayingHostedContentID: [MetricsEvent: (Bool) -> Void]] = [:]
    }

    // 0x1ce23a750 class Metrics, @Observable. init inlined at 0x1cdec84e0..0x1cdec8530 (HostedContentToggleButtonMetrics() then registrar)
    @Observable final class Metrics {
        @ObservationIgnored var hostedContentToggleButton = HostedContentToggleButtonMetrics()   // +0x10
        // 0x1cded39f8 func on(_ event: Event, for id: NowPlayingHostedContentID, handler: @escaping (Bool) -> Void):
        //   modify access on hostedContentToggleButton.handlers; handlers[id, default: [:]][event] = handler
        func on(_ event: MetricsEvent, for id: NowPlayingHostedContentID, handler: @escaping (Bool) -> Void) {
            hostedContentToggleButton.handlers[id, default: [:]][event] = handler
        }
    }

    // 0x1ce23de30 class ContextMenu, @Observable: _isVisible +0x10 = 0 (strb wzr 0x1cdec8700); init class 0x1cdedd664
    @Observable final class ContextMenu {
        var isVisible: Bool = false
    }

    // 0x1ce247230 class Banner: _isVisible PublishedOnChange<Bool> +0x10 = 0 (strb wzr 0x1cdec8758; alloc 0x11)
    final class Banner: ObservableObject {
        @MCUI.PublishedOnChange var isVisible: Bool = false
    }

    // 0x1ce244450 class Debug (0x1cdec87e8..0x1cdec8828): +0x10 _isEnabled, +0x11 _showGradientMasks, +0x12 _showFooterBaseline (PublishedOnChange<Bool> = 0),
    //   _showRedBackdrop: Published<Bool>(false)  (0x1cdec8814..0x1cdec8824)
    final class Debug: ObservableObject {
        @MCUI.PublishedOnChange var isEnabled: Bool = false
        @MCUI.PublishedOnChange var showGradientMasks: Bool = false
        @MCUI.PublishedOnChange var showFooterBaseline: Bool = false
        @Published var showRedBackdrop: Bool = false
    }

    // ===== TOP-LEVEL init 0x1cdec849c: store map read (self = x19). Order of creation / offsets:
    //   +0x10 primaryMetadata = PrimaryMetadata()  [DONE]          +0x18 metrics = Metrics()  [DONE]
    //   +0x20 presentation = Presentation()  [DONE]                +0x28 lifecycle = Lifecycle()  [DONE]
    //   +0x30 geometry = Geometry()  [DONE]                         +0x38 currentItem = CurrentItem()  [DONE]
    //   +0x40 backdrop = Backdrop()  [DONE]
    //   (created next, in this order) timeControl +0x68 (init 0x1cdee451c) -> then:
    //   +0x58 miniPlayerMetadata (inline init, class 0x1cded00f8, size 0x48: +0x10 contentState=0(.empty); +0x38 strh 0x02fe: _canMarquee/_interaction...;
    //         +0x3a=1; +0x28/+0x30 = nil; +0x40 copyFields = [:] via 0x1cdef0260(emptyArray); title default via once 0x1cdeb1508 (= notPlayingTitle copy) [UNREAD fields mapping])
    //   +0x60 contextMenu = ContextMenu()  [DONE]    +0x80 banner = Banner()  [DONE]    +0x90 debug = Debug()  [DONE]
    //   +0x88 miniPlayerNotice (class 0x1cdee9300 area, init inline 0x1cdec8774..0x1cdec87e0)  [UNREAD]
    //   +0x98 trackSections (inline 0x1cdec8838..0x1cdec8878): _sections=[]; _annotation=Text? nil (0x18..0x37 zero); _playheadPosition? nil (+0x38 Int 0, +0x40 tag 0xff);
    //         _isExpanded=false (+0x41); platterFrame=.zero (+0x48..0x67)  [Cell class UNREAD, so not coded]
    //   +0xa0 appIntents (inline 0x1cdec8890..0x1cdec88e8): _appEntityIdentifier = nil (AppIntents.EntityIdentifier?), registrar  [UNREAD type use]
    //   +0xa8 windowProperties = WindowProperties() 0x1cdff2790  [UNREAD 0x1ce23e0cc, @Observable, 13 fields]
    //   +0xb0 activeScrubPositionSubject = timeControl.activeScrubPositionSubject (timeControl +0x78)
    //   +0xb8 pendingTransition = PassthroughSubject<TransitionDestination?, Never>()
    //   +0xc0 isLive = false ; +0xc1 isPlaying = false
    //   +0xc8 volumeControl = VolumeControl() 0x1ce13e9d4  [DONE]
    //   +0x48 artwork = Artwork() 0x1cdedffa4 [DONE]; +0x70 transportControls = TransportControls (class 0x1cded0234, inline init 0x1cdec894c..0x1cdec899c) [UNREAD]
    //   +0x78 hostedContent = HostedContent(transportControls, windowProperties) 0x1cdffd62c [DONE, gated]
    //   +0x50 backgroundArtwork = BackgroundArtwork(artwork, hostedContent, windowProperties) 0x1cdf5ed04 [UNREAD]
    //   PublishedOnChange users still to port from their inits: MiniPlayerMetadata.
    // ===== TimeControl (0x1ce247ef0). Everything below needs AVTimeFormatter / AXDurationStringForDuration (Apple-internal) -> whole group in #if.
    #if MCUI_APPLE_INTERNAL
    /// 0x1ce247f80 class TimestampCache {second: Int?; string: String?; format: (Double) -> String} ("SSSdc"), init(format:) = allocation 0x1ce131c78.. stores nil, nil, closure
    final class TimestampCache {
        var second: Int? = nil                      // +0x10 (tag +0x18 = 1)
        var string: String? = nil                   // +0x20
        var format: (Double) -> String              // +0x30
        init(format: @escaping (Double) -> String) { self.format = format }
    }

    /// 0x1ce247f38 class TimeControl.Strings, @Observable. init 0x1ce131c20.
    @Observable final class TimeControlStrings {
        // 0x1ce131440 (swift_once 0x1e7910c90): static copy of the global at 0x1e7926848 (once 0x1cdfe9080).
        // 0x1cdfe9080: String(localized: "Zero", table: nil, bundle: MediaCoreUI bundle, locale: .current, comment: "Accessibility label representing missing time value.")
        static let missingTimeAccessibilityLabel = String(localized: "Zero", bundle: .main, comment: "Accessibility label representing missing time value.")
        // 0x1ce1314ac (token 0x1e7910c80, formatter 0x1e7910c88): AVTimeFormatter(); setStyle: 1
        static let elapsedFormatter: AVTimeFormatter = { let f = AVTimeFormatter(); f.setStyle(1); return f }()
        // 0x1ce1314ec (formatter 0x1e6367280): AVTimeFormatter(); setStyle: 2
        static let remainingFormatter: AVTimeFormatter = { let f = AVTimeFormatter(); f.setStyle(2); return f }()

        var totalDuration: String = "--:--"                                                      // +0x10 (smol 0x2d2d3a2d2d)
        var totalDurationAccessibilityLabel: String = TimeControlStrings.missingTimeAccessibilityLabel              // +0x20 (0x1e7926898 copy)
        let timeElapsed = TimestampCache(format: { TimeControlStrings.elapsedFormatter.string(fromSeconds: $0) })     // +0x30 thunk 0x1ce134374 -> 0x1cdf14f64 -> 0x1ce1319f8 (elapsedFormatter)
        let timeRemaining = TimestampCache(format: { TimeControlStrings.remainingFormatter.string(fromSeconds: $0) }) // +0x38 0x1ce1319d4 (remainingFormatter)
        let timeElapsedAX = TimestampCache(format: { AXDurationStringForDuration($0) ?? TimeControlStrings.missingTimeAccessibilityLabel })     // +0x40 thunk 0x1ce134378 -> 0x1ce131a78
        let totalDurationCache = TimestampCache(format: { TimeControlStrings.elapsedFormatter.string(fromSeconds: $0) })                           // +0x48 (same as +0x30)
        let totalDurationAccessibilityCache = TimestampCache(format: { AXDurationStringForDuration($0) ?? TimeControlStrings.missingTimeAccessibilityLabel }) // +0x50 (same as +0x40)
    }

    /// 0x1ce247fbc class PlaybackPosition: timeControl unowned ("Xo"). Methods UNREAD.
    final class PlaybackPosition {
        unowned let timeControl: TimeControl
        init(timeControl: TimeControl) { self.timeControl = timeControl }
    }

    /// 0x1ce24d77c class Markers, @Observable. Init inlined in 0x1cdee451c (alloc 0x1ce1e0840).
    @Observable final class Markers {
        // 0x1ce1e0628 (token 0x1e790dbe8, value 0x1e790dbf0): static default = (fixedMarkerPositions: [], showSignificantPlaybackPositionMarker: false)
        static let defaultBehavior = MCUI.NowPlayingTimeControlMarkerBehavior(fixedMarkerPositions: [], showSignificantPlaybackPositionMarker: false)
        var behavior: MCUI.NowPlayingTimeControlMarkerBehavior = Markers.defaultBehavior   // +0x10
        var significantPosition: Double? = nil                                      // +0x20
        @ObservationIgnored var potentialSignificantPositionScrub: MCUI.ActiveScrub? = nil   // +0x30
        @ObservationIgnored var visibleScrubbers: Set<UUID> = []                    // +0x48
        @ObservationIgnored var clearSignificantPositionTask: Task<Void, Never>? = nil       // +0x50
    }

    /// 0x1ce247ef0 class TimeControl, @Observable. init 0x1cdee451c.
    @Observable final class TimeControl {
        var isLive: Bool = false                                                    // +0x10
        var snapshot: DurationSnapshot? = nil                                       // +0x18 (tag +0x48 = 2)
        var lastKnownUnpausedRate: Double? = nil                                    // +0x50 (tag +0x58 = 1)
        let strings = TimeControlStrings()                                          // +0x60 via 0x1ce131c20
        var customAccessories: [MCUI.NowPlayingTimeControlAccessory.Position.Value: MCUI.NowPlayingTimeControlAccessory] = [:]   // +0x68 (0x1ce14e320)
        let pptScrubberInteractionState = PassthroughSubject<MCUI.ScrubState, Never>()   // +0x70
        let activeScrubPositionSubject = PassthroughSubject<Double?, Never>()       // +0x78
        let markers = Markers()                                                     // +0x80
        @ObservationIgnored lazy var playbackPosition = PlaybackPosition(timeControl: self)   // +0x88 ($__lazy_storage_$_playbackPosition) = nil; PlaybackPosition init UNREAD
        let jumpSubject = PassthroughSubject<Double, Never>()                       // +0x90
        // 0x1ce1309ec = isLive setter: if old != new { withMutation(keyPath: \.isLive) { _isLive = new } } else { _isLive = new } (the @Observable macro's own code)
    }
    #endif
    // 0x1ce23a260 class MiniPlayerMetadata (ObservableObject; 0x1cded00f8 is only its ObjC metaclass accessor, no other methods found in the image).
    // Init inline in top-level init 0x1cdec8688..0x1cdec86e4, size 0x48:
    final class MiniPlayerMetadata: ObservableObject {
        @MCUI.PublishedOnChange var contentState: MiniPlayerMetadataContentState = .empty           // +0x10 = 0
        @MCUI.PublishedOnChange var title: String = MCUI.NPVM.notPlayingTitle                       // +0x18 copy of global 0x1e7926888
        @MCUI.PublishedOnChange var subtitle: MiniPlayerSubtitleValueResolved? = nil                // +0x28..+0x38 (tag byte +0x38 = 0xfe)
        @MCUI.PublishedOnChange var interaction: MetadataInteraction = MetadataInteraction(value: .none)   // +0x39 = 2
        @MCUI.PublishedOnChange var canMarquee: Bool = true                                         // +0x3a = 1
        var copyFields: [MiniPlayerSubtitleCopyField: String?] = [:]                                // +0x40 (0x1cdef0260 empty dict)
    }
    // 0x1ce249a20 enum MiniPlayerContentPosition (case order from field record); Hashable/Equatable per allconf
    enum MiniPlayerContentPosition: Hashable { case above, `default`, below }
    // 0x1ce249a44 struct NoticeSession {id; lookupID; duration} (anonymous parent 0x1ce249a3c = file-private in Apple's file).
    // Field types resolved from the field record: Foundation.UUID, MediaCoreUI.NowPlayingLookupID, Swift.Duration.
    struct NoticeSession: CustomStringConvertible {
        var id: UUID
        var lookupID: MCUI.NowPlayingLookupID
        var duration: Duration
        // 0x1ce155b14: "[" + id + ", lookupID: " + lookupID + ", duration: " + duration + "]"
        var description: String {
            var s = "["
            s += id.description
            s += ", lookupID: "
            print(lookupID, terminator: "", to: &s)
            s += ", duration: "
            s += duration.description
            s += "]"
            return s
        }
    }
    // 0x1ce2499d0 class MiniPlayerNotice, @Observable. init inline 0x1cdec8774..0x1cdec87e0.
    @Observable final class MiniPlayerNotice {
        var noticeSession: NoticeSession? = nil                                  // 0x578 (nil via storeEnumTagSinglePayload)
        var miniPlayerContentPosition: MiniPlayerContentPosition = .default      // 0x628 = 1 (w24 = 1)
        var hideTask: Task<Void, Never>? = nil                                    // 0x568 = 0 (field "_hideTask" = observation-tracked: ScTyyt<Never>GSg = Task<Void, Never>? resolvedGSg; failure type unresolved, Never INFERRED)
        // UNREAD 0x1ce156378 show(lookupID, duration, animated) (logs "Showing mini player notice: %{public}s. animated: %{bool}d", guards duration > .zero,
        //   creates NoticeSession(id: UUID(), ...), cancels hideTask); other methods UNREAD (0x1ce1560d8..0x1ce158xxx observable accessors are macro-generated).
    }
    // 0x1ce23e0cc class WindowProperties, @Observable. init 0x1cdff2790 (fields resolved from field record, defaults from the init's stores).
    // Offsets: 0x10 Bool, 0x11 Bool, 0x18 CGFloat, 0x20 EdgeInsets(32), 0x40 CGFloat, 0x48 enum(1), 0x50 CGSize, 0x60 SizeClass? ... as laid out by field order.
    @Observable final class WindowProperties {
        var isViewTransitioning: Bool = false                                   // +0x10 strh wzr (with +0x11)
        var isInteractivelyResizing: Bool = false                               // +0x11
        var grabberTopPadding: CGFloat = 0                                      // +0x18 (q0 zero)
        var safeAreaInsets: EdgeInsets = EdgeInsets() { didSet { fn_1cdfefc94(oldValue) } }                           // +0x20..0x3f zero
        var displayScale: CGFloat = 1                                           // +0x40 = 0x3ff0000000000000
        var miniPlayerPosition: MCUI.NowPlayingMiniPlayerPosition = .regular    // +0x48 strb wzr
        var miniPlayerContainerSize: CGSize = .zero                             // +0x50 stp xzr,xzr
        var miniPlayerHorizontalSizeClass: UserInterfaceSizeClass? = nil        // storeEnumTagSinglePayload(1, 1) = nil
        var isFullscreen: Bool = false                                          // strb wzr
        var toolbarHeight: CGFloat = 0                                          // str xzr
        // deviceMetrics value = zeroed block with +0x11 = 5 = Optional<DeviceMetrics>.nil (Layout? has 4 cases; 5 is the outer extra inhabitant)
        var deviceMetrics: DeviceMetrics? = nil { didSet { fn_1cdeb21f0(oldValue) } }
        @ObservationIgnored let deviceMetricsPublisher = CurrentValueSubject<DeviceMetrics?, Never>(nil)   // 0x1d015e720 CurrentValueSubject.init(_:) with the same nil block
    }
    // 0x1ce249d1c struct LeadingTransportButtonConfiguration{image}; 0x1ce249d38 struct TrailingTransportButtonConfiguration{image}
    // (field type resolved: MediaCoreUI.TransportButtonImage 0x1ce249d54, declared in MCUINowPlayingView+MiniPlayerContent.swift)
    struct LeadingTransportButtonConfiguration { var image: MCUI.TransportButtonImage }
    struct TrailingTransportButtonConfiguration { var image: MCUI.TransportButtonImage }
    // 0x1ce2403dc class TransportControls, @Observable. init inline 0x1cdec894c..0x1cdec899c (alloc size from metaaccessor 0x1cded0234).
    // Layout: +0x10 leading? (payload 0x20, tag +0x30), +0x31 center, +0x38 trailing? (payload 0x20, tag +0x58), +0x59 isHidden, +0x5a hasCurrentItem,
    // +0x5b availabilityOverride? (3 Bools), registrar after. Stores: q0 zeros, tag 0xff (= nil) at +0x30/+0x58, center 0 (.play), Bools 0,
    // availabilityOverride bytes = 2,0,0 (leading byte 2 = Optional nil via Bool extra inhabitant).
    @Observable final class TransportControls {
        typealias Availability = TransportControlsAvailabilityFlags              // 0x1ce24057c {leading, center, trailing}
        var leading: LeadingTransportButtonConfiguration? = nil
        var center: CenterTransportButtonState = .play
        var trailing: TrailingTransportButtonConfiguration? = nil
        var isHidden: Bool = false
        var hasCurrentItem: Bool = false
        var availabilityOverride: Availability? = nil
    }

    /// 0x1ce248874 class VolumeControl, @Observable. init 0x1ce13e9d4 (34 lines, read whole).
    @Observable final class VolumeControl {
        /// Nested MiniPlayer class: alloc'd in 0x1ce13e9d4 via metadata accessor 0x1ce13efc4 (called x0=0 = metadata request).
        /// Inline defaults 0x1ce13ea0c..0x1ce13ea18: +0x10 u8 = 0; +0x18 8 bytes = 0; +0x20 u16 = 1; +0x22 u8 = 0; registrar at
        /// runtime offset (global 0x1e79108d8). UNREAD: field names/types (field record not read), so no fields declared.
        @Observable final class MiniPlayer {}
        var volume: Float = 0                  // +0x10  0x1ce13e9e8 str xzr,[x20,#0x10] (8-byte store also zeroes +0x14 payload)
        var preMuteVolume: Float? = nil        // +0x14, tag +0x18 = 1 (0x1ce13e9ec..f0)
        var miniPlayer = MiniPlayer()          // +0x20  0x1ce13ea2c
        // registrar: ObservationRegistrar.init 0x1ce13ea3c at runtime offset (global 0x1e7910898): the @Observable macro's own.
    }
    /// 0x1ce23e858 class HostedContent, @Observable. init 0x1cdffd62c read whole (Haiku medium; layout checked by lead).
    /// Gated: calls unread helpers (0x1ce14dc44, 0x1cdeeee24, 0x1cdeeeb38, 0x1cdffb04c) and Transition/NowPlayingHostedContentID types.
    #if MCUI_UNREAD
    @Observable final class HostedContent {
        // Literal port of 0x1cdffd62c: NowPlayingViewModel.HostedContent.init(transportControls:windowProperties:)
        // Stored offsets from disassembly: 0x10 contentAvailability, 0x18 (16B) defaultContent, 0x28 (16B) selectedContent,
        // 0x38 (1B) selectedContentReason, 0x40 (16B) displayedContent, 0x50 displayedContentSubject, 0x58 (16B+16B) activeTransition (UNREAD),
        // 0x78 transportControls, 0x80 windowProperties, registrar at self+[0x1e7910000+0xa08] (UNREAD offset value).
        // Field names are from the prompt, not from the disassembly. Stores are literal, not interpreted.
        init(transportControls: TransportControls, windowProperties: WindowProperties) {
            // 0x1cdffd644-0x1cdffd654: prologue. x19 = self (entry x20), x23 = arg0 = transportControls, x21 = arg1 = windowProperties.

            // 0x1cdffd658-0x1cdffd664: _contentAvailability at 0x10
            // UNREAD 0x1ce14dc44 called with metatype cls:dyld_v1 at 0x1e0169000+0x448; result stored to 0x10. Helper not decoded.
            _contentAvailability = UNREAD_0x1ce14dc44(/* metatype @0x1e0169000+0x448 */)

            // 0x1cdffd668-0x1cdffd67c: zero-initialised stores
            // 0x18 16B zero: _defaultContent = nil (may be overwritten in block B, 0x1cdffd92c)
            // 0x28 16B zero: _selectedContent = nil (may be overwritten in block A, 0x1cdffd7e4)
            // 0x38 1B zero: _selectedContentReason = .explicit
            // 0x40 16B zero: _displayedContent = nil
            _defaultContent = nil
            _selectedContent = nil
            _selectedContentReason = .explicit
            _displayedContent = nil

            // 0x1cdffd67c-0x1cdffd6a0: _displayedContentSubject at 0x50
            // UNREAD 0x1cdeb0b54 metadata accessor (adrp 0x1e790d000+0xc0, arg 0x1ce1fa000+0xb28); returns metadata.
            //   instance size = [meta+0x30] (w1), align mask = [meta+0x34] (h2).
            // _swift_allocObject(meta, size, align) -> obj; PassthroughSubject init 0x1d0147540 on obj.
            _displayedContentSubject = PassthroughSubject<(NowPlayingHostedContentID?, NowPlayingHostedContentID?), Never>()

            // 0x1cdffd6a4-0x1cdffd6b4: _activeTransition storage at 0x58 (16B) and 0x68 (16B)
            // 0x58 16B loaded from constant at 0x1ce1f4550 (UNREAD: contents not read; may be nil tag)
            // 0x68 16B zero
            _activeTransition = UNREAD_0x1ce1f4550 /* 16B constant; 0x68 zeroed; Optional<Transition> encoding not decoded */

            // 0x1cdffd6b8-0x1cdffd6c4: _$observationRegistrar at self + [0x1e7910000+0xa08]
            // Offset value not read (UNREAD). Init 0x1d0143960 writes in place via x8 = self+offset.
            _$observationRegistrar = ObservationRegistrar()  // UNREAD offset @0x1e7910000+0xa08

            // 0x1cdffd6c8: transportControls at 0x78, windowProperties at 0x80
            self.transportControls = transportControls      // x23 = arg0
            self.windowProperties = windowProperties        // x21 = arg1

            // ---- Block A (0x1cdffd6cc-0x1cdffd7dc): candidate from standardUserDefaults, applied to 0x28 (_selectedContent) ----
            // 0x1cdffd6cc-0x1cdffd6e4: x22 = NSUserDefaults class; retains.
            // 0x1cdffd6e8-0x1cdffd704: x20 = [NSUserDefaults standardUserDefaults]; (x21, x23) = UNREAD 0x1cdeeee24(x20), an Optional
            //   (x23 = bridge word, 0 means nil).
            // 0x1cdffd708-0x1cdffd70c: candidate payload x20 = (x23 == 0) ? 0 : x21 (csel), bridge word = x23.
            let candA: (payload: UInt64?, bridge: UInt64?) = UNREAD_0x1cdeeee24(standardUserDefaults)  // UNREAD 0x1cdeeee24 @0x1cdeeee24
            // 0x1cdffd710-0x1cdffd730: old = [self+0x28] pair; x21 = UNREAD 0x1cdeeb38(old, candA) (Optional !=, bit0 = changed).
            // 0x1cdffd744 tbz w21#0 -> 0x1cdffd7e0 (not changed):
            //   0x1cdffd7e0-0x1cdffd7e4: _selectedContent = candA (direct store to 0x28)
            // else (changed) 0x1cdffd748-0x1cdffd7dc: withMutation(of: keyPath 0x1ce1fa000+0xa30) { closure captures self, candA; closure body UNREAD }
            //   UNREAD 0x1cdee44d4 (closure builder), 0x1cdeeb38 comparison, withMutation 0x1d0143920. Assumed: sets _selectedContent = candA.
            _selectedContent = candA  // literal store, matches the 0x1cdffd7e4 path

            // ---- Block B (0x1cdffd7f0-0x1cdffd934): key "com.apple.amp.MediaCoreUI.nowPlayingLastSelectedContentID" (57 chars, 0x39), applied to 0x18 ----
            // 0x1cdffd7f0-0x1cdffd808: x23 = [NSUserDefaults standardUserDefaults]; key literal bridged to NSString.
            // 0x1cdffd828-0x1cdffd838: x24 = [defaults stringForKey: key] (objc)
            // 0x1cdffd840-0x1cdffd868: if x24 nil -> candB = nil; else candB = unconditionallyBridgeFromObjC(x24) (0x1cdeeee24 is NOT used here)
            let candB: String? = UserDefaults.standard.string(forKey: "com.apple.amp.MediaCoreUI.nowPlayingLastSelectedContentID")
            // NAME MISMATCH: key says lastSelected, but this candidate is stored to 0x18, which the prompt lists as _defaultContent.
            //   Block A (the 0x1cdeeee24 result) is stored to 0x28, which the prompt lists as _selectedContent. Port is literal, names are not checked.
            // 0x1cdffd86c-0x1cdffd898: old = [self+0x18] pair; x23 = UNREAD 0x1cdeeeb38(old, candB) (Optional !=).
            // 0x1cdffd898 tbz w23#0 -> 0x1cdffd92c (not changed): 0x1cdffd92c-0x1cdffd930: _defaultContent = candB (direct store to 0x18/0x20)
            // else 0x1cdffd89c-0x1cdffd928: withMutation(of: keyPath 0x1ce1fa000+0xa08) { captures self, candB; closure body UNREAD }; then store.
            //   Note: 0xa08 here is a keypath descriptor offset in 0x1ce1fa000, not the registrar ivar offset in 0x1e7910000.
            _defaultContent = candB  // literal store

            // ---- Tail (0x1cdffd938-0x1cdffd948): UNREAD call ----
            // 0x1cdffd938: tmp: UInt8 = 4; 0x1cdffb04c(&tmp, self) (x20 = x19). UNREAD: callee not decoded.
            //   Value 4 is not a valid ContentSelectionReason raw (explicit=0, layoutDependent=1); the field it targets is not confirmed.
            UNREAD_0x1cdffb04c(/* &UInt8(4) */ 4, self)

            // 0x1cdffd94c-0x1cdffd968: return self (x0 = x19), epilogue.
        }
    }
    #endif
    // UNREAD next: TrackSections, AppIntents, BackgroundArtwork, top-level class.
}

// ===== Top-level MediaCoreUI types needed by TimeControl (read: field records + rawValue getters 0x1ce073424 / 0x1ce1d8f28)
extension MCUI {
    // 0x1ce23e364 enum NowPlayingMiniPlayerPosition (field record order: regular, inline)
    enum NowPlayingMiniPlayerPosition { case regular, inline }
    // 0x1ce241bfc enum ScrubState: String, Hashable (rawValue getter = case names)
    enum ScrubState: String, Hashable { case idle, tracking, decelerating, animating }
    // 0x1ce24d170 struct NowPlayingTimeControlAccessory{value: Value?}; 0x1ce24d18c struct .Position{value: Position.Value}
    struct NowPlayingTimeControlAccessory {
        // 0x1ce24d1a8 enum Value (cases carry no payload per field record); CustomDebugStringConvertible 0x1ce1d8eb4 UNREAD
        enum Value { case lookup, trackDuration, currentTimeOfDay, timeAtEnd }
        struct Position {
            // 0x1ce24d1c4 enum Position.Value: String, Hashable (rawValue getter 0x1ce1d8f28)
            enum Value: String, Hashable { case leading, center, trailing }
            var value: Value
        }
        var value: Value?
    }
    // 0x1ce24d7e0 struct NowPlayingTimeControlMarkerBehavior
    struct NowPlayingTimeControlMarkerBehavior {
        var fixedMarkerPositions: [Double]
        var showSignificantPlaybackPositionMarker: Bool
    }
    // 0x1ce24d804 struct ActiveScrub {startPlaybackPosition: Double; startLocation: CGFloat}
    struct ActiveScrub {
        var startPlaybackPosition: Double
        var startLocation: CGFloat
    }
}

#if MCUI_APPLE_INTERNAL
extension MCUI.NPVM.TrailingBadge: Equatable {                                  // 0x1cdfd172c
    static func == (l: Self, r: Self) -> Bool {
        guard l.accessibilityDescription == r.accessibilityDescription else { return false }
        return l.textView == r.textView                               // SwiftUI.Text.== $s7SwiftUI4TextV2eeoiySbAC_ACtFZ (internal symbol)
    }
}
#endif

// ===== Wave 3 Haiku micro-ports (Nov 16 2026). Pseudo-Swift, gated: never compiled until each is finished and checked.
#if MCUI_UNREAD
// ---- 0x1ce14dc44: Dictionary literal builder for HostedContent._contentAvailability (array literal @0x1e0169448)
// Literal port of MediaCoreUI 0x1ce14dc44 (arm64), from scratchpad/d-1ce14dc44.s.
// Not compiled (port sketch only). Offsets are read from the instructions.
// Behavior: walks an array-like buffer of 24-byte elements (16-byte key as two words,
// Bool at +0x10), inserts each key/value into a freshly allocated native dictionary
// storage, and returns that storage. If count == 0 it returns the global at 0x1e0169450.
//
// Unnamed externs, addresses only:
//   0x1cdeb0b54  UNREAD: args x0=0x1e6365000+0xcb0, x1=0x1ce210000+0xd10. Result is dead
//                (x0 is overwritten at 0x1ce14dc84 and 0x1ce14dc90). Maybe a metadata accessor.
//   0x1cded3bf0  UNREAD: (key word0, key word1) -> (x0 = bucket, w1 bit0 = found). Used as a find.
//   0x1ce14dd4c  UNREAD: taken when found bit is set. Not in dump, probably the duplicate-key trap.
//   0x1ce14dd50  UNREAD: taken on count overflow (b.vs). Not in dump.
//   0x1e0169450  UNREAD: label is "cls:dyld_v1 arm64e". Identity not confirmed. Used as the empty result.
// Named: _DictionaryStorage.allocate(capacity:) at 0x1d013e990, _swift_retain_x20 at 0x1d0140050,
//        _swift_bridgeObjectRetain at 0x1d013fad0, _swift_release_x20 at 0x1d013ff30.
//
// Storage field names (+0x10 count, +0x30 keys, +0x38 values, +0x40 bitmap) are inferred from
// stdlib layout. UNREAD confirmation.

import Foundation

typealias RawPtr = UnsafeMutableRawPointer

// Stubs for the unnamed or named externs. Addresses only, nothing guessed.
func unread_1cdeb0b54(_ a: RawPtr, _ b: RawPtr) -> RawPtr { fatalError("UNREAD 0x1cdeb0b54") }
func storageAllocate_1d013e990(capacity: Int) -> RawPtr { fatalError("0x1d013e990 DictionaryStorage.allocate") }
func find_1cded3bf0(_ w0: UInt, _ w1: UInt) -> (bucket: Int, found: Bool) { fatalError("UNREAD 0x1cded3bf0") }
func emptySingleton_1e0169450() -> RawPtr { fatalError("UNREAD global 0x1e0169450") }
func retain(_ p: RawPtr) {}            // 0x1d0140050 _swift_retain_x20
func release(_ p: RawPtr) {}           // 0x1d013ff30 _swift_release_x20
func bridgeRetain(_ w: UInt) {}        // 0x1d013fad0 _swift_bridgeObjectRetain

// Entry: x0 is the input array-like buffer.
// Returns x0 of the function: the native storage, or the empty singleton.
func port_1ce14dc44(_ x0: RawPtr) -> RawPtr {
    // 0x1ce14dc64 ldr x19,[x0,#0x10]: element count
    var x19 = x0.load(fromByteOffset: 0x10, as: Int.self)
    // 0x1ce14dc68 cbz x19, 0x1ce14dd1c
    if x19 == 0 {
        // 0x1ce14dd1c adrp/ldr x20,[0x1e0169000+0x450]; 0x1ce14dd24 retain x20
        // 0x1ce14dd28 release x20; 0x1ce14dd2c return x20
        let x20 = emptySingleton_1e0169450()
        retain(x20); release(x20)
        return x20
    }
    // 0x1ce14dc6c mov x21,x0
    let x21 = x0
    // 0x1ce14dc70-0x1ce14dc80 adrp/add x0,x1; bl 0x1cdeb0b54
    // UNREAD: result discarded (x0 overwritten at 0x1ce14dc84)
    _ = unread_1cdeb0b54(x21, x21)
    // 0x1ce14dc8c mov x0,x19; bl _DictionaryStorage.allocate(capacity:)
    // 0x1ce14dc90 mov x20,x0 (storage)
    var x20 = storageAllocate_1d013e990(capacity: x19)
    // 0x1ce14dc94 add x23,x21,#0x20: element base
    let x23 = x21 + 0x20
    // 0x1ce14dc98 add x24,x0,#0x40: occupancy bitmap base in storage
    let x24 = x20 + 0x40
    // 0x1ce14dc9c bl _swift_retain_x20
    retain(x20)
    // 0x1ce14dca0 mov x25,#0 (index i); 0x1ce14dca4 mov w26,#1 (bit mask base)
    var x25 = 0
    let w26: UInt = 1
    repeat {
        // 0x1ce14dca8 add x8,x25,x25,lsl#1; 0x1ce14dcac add x9,x23,x8,lsl#3: element i (stride 24)
        let x9 = x23 + x25 * 24
        // 0x1ce14dcb0 ldp x21,x22,[x9]: key words; 0x1ce14dcb4 ldrb w27,[x9,#0x10]: value
        let k0 = x9.load(as: UInt.self)
        let k1 = x9.load(fromByteOffset: 8, as: UInt.self)
        let w27 = x9.load(fromByteOffset: 0x10, as: UInt8.self)
        // 0x1ce14dcb8 bl _swift_bridgeObjectRetain(x22)
        bridgeRetain(k1)
        // 0x1ce14dcc0-0x1ce14dcc8 bl 0x1cded3bf0 (x0=k0, x1=k1) -> bucket x0, found w1
        let (bucket, found) = find_1cded3bf0(k0, k1)
        // 0x1ce14dccc tbnz w1,#0,0x1ce14dd4c
        if found {
            // UNREAD 0x1ce14dd4c: not decoded (likely duplicate-key path)
            fatalError("UNREAD 0x1ce14dd4c")
        }
        // 0x1ce14dcd0 lsr x8,x0,#3; 0x1ce14dcd4 and x8,x8,#0x1ffffffffffffff8: word byte offset = (bucket>>6)*8
        let wordOff = (bucket >> 3) & 0x1ffffffffffffff8
        // 0x1ce14dcd8 lsl x9,x26,x0: shift is mod 64 on arm64, so bit = bucket & 63
        let bit = w26 << UInt(bucket & 63)
        // 0x1ce14dcdc ldr x10,[x24,x8]; 0x1ce14dce0 orr x9,x10,x9; 0x1ce14dce4 str x9,[x24,x8]: set occupancy bit
        let word = (x24 + wordOff).load(as: UInt.self)
        (x24 + wordOff).storeBytes(of: word | bit, as: UInt.self)
        // 0x1ce14dce8 ldr x8,[x20,#0x30]: keys base; 0x1ce14dcec add x9,x8,x0,lsl#4: entry (stride 16)
        let keys = x20.load(fromByteOffset: 0x30, as: RawPtr.self)
        // 0x1ce14dcf0 stp x21,x22,[x9]: store key words
        (keys + bucket * 16).storeBytes(of: k0, as: UInt.self)
        (keys + bucket * 16 + 8).storeBytes(of: k1, as: UInt.self)
        // 0x1ce14dcf4 ldr x8,[x20,#0x38]: values base; 0x1ce14dcf8 strb w27,[x8,x0]: store Bool
        let values = x20.load(fromByteOffset: 0x38, as: RawPtr.self)
        (values + bucket).storeBytes(of: w27, as: UInt8.self)
        // 0x1ce14dcfc ldr x8,[x20,#0x10]; 0x1ce14dd00 adds x8,x8,#1; 0x1ce14dd04 b.vs 0x1ce14dd50 (UNREAD trap)
        let count = x20.load(fromByteOffset: 0x10, as: Int.self)
        let (next, overflow) = count.addingReportingOverflow(1)
        if overflow { fatalError("UNREAD 0x1ce14dd50") }
        // 0x1ce14dd08 str x8,[x20,#0x10]
        x20.storeBytes(of: next, toByteOffset: 0x10, as: Int.self)
        // 0x1ce14dd0c add x25,x25,#1
        x25 += 1
        // 0x1ce14dd10 subs x19,x19,#1; 0x1ce14dd14 b.ne 0x1ce14dca8
        x19 -= 1
    } while x19 != 0
    // 0x1ce14dd18 b 0x1ce14dd28
    // 0x1ce14dd28 bl _swift_release_x20
    release(x20)
    // 0x1ce14dd2c mov x0,x20; epilogue (ldp x29,x30 / retab)
    return x20
}
// ---- 0x1cdeeee24: selected content ID from UserDefaults (nowPlayingSelectedContentID, fallback nowPlayingSelectedFooterButton)
import Foundation

// Port of 0x1cdeeee24 (MediaCoreUI). Input: x20 = UserDefaults. Output: String? (x0,x1; x1 == 0 => nil).
// Source: d-1cdeeee24.s (dump ends at 0x1cdeeeee4; 0x1cdeeeee8 not in dump).
func port_1cdeeee24(_ x20: UserDefaults) -> String? {
    // 0x1cdeeee24-0x1cdeeee34: pacibsp, stp x22/x21/x20/x19/x29/x30, add x29 -- frame setup, no Swift equivalent
    // 0x1cdeeee38-0x1cdeeee54: x22 = 0xd000000000000035 (immortal String literal, count 0x35 = 53); x0 = same value
    // 0x1cdeeee40-0x1cdeeee4c: x1 = literal object | 0x8000000000000000 (immortal flag); the string is
    //                          "com.apple.amp.MediaCoreUI.nowPlayingSelectedContentID" (53 bytes, matches)
    // 0x1cdeeee58-0x1cdeeee5c: _bridgeToObjectiveC -> NSString (x21); ARC/bridging is implicit in Swift
    let key1 = "com.apple.amp.MediaCoreUI.nowPlayingSelectedContentID"

    // 0x1cdeeee60-0x1cdeeee78: x0 = x20, x2 = key1; msgSend:stringForKey: (-[NSUserDefaults stringForKey:]);
    //                          retainAutoreleasedReturnValue -> x19; objc_release(key1)
    var x19 = x20.string(forKey: key1)

    // 0x1cdeeee7c: cbnz x19 -> 0x1cdeeeebc (found: bridge + return)
    if x19 == nil {
        // 0x1cdeeee80-0x1cdeeee8c: x0 = x22 + 3 = 0xd000000000000038 (count 0x38 = 56); x1 = literal object | 0x8000000000000000
        //                          string is "com.apple.amp.MediaCoreUI.nowPlayingSelectedFooterButton" (56 bytes, matches)
        let key2 = "com.apple.amp.MediaCoreUI.nowPlayingSelectedFooterButton"

        // 0x1cdeeee94-0x1cdeeeeb4: x19 = [x20 stringForKey: key2] (retain autoreleased); objc_release(key2)
        x19 = x20.string(forKey: key2)

        // 0x1cdeeeeb8: cbz x19 -> 0x1cdeeeee8 (nil path)
        guard let found = x19 else {
            // UNREAD 0x1cdeeeee8: the block this branch targets is past the end of the dump; the dump ends at 0x1cdeeeee4.
            // Not decoded. Returning nil here is an assumption, not verified.
            return nil
        }
        // falls through to 0x1cdeeeebc
        return found
    }

    // 0x1cdeeeebc-0x1cdeeeecc: x0 = x19; _unconditionallyBridgeFromObjectiveC -> String (x0,x1); objc_release(x19)
    // 0x1cdeeeed0-0x1cdeeeee4: x0,x1 = bridged String; epilogue restores x19-x22, retab
    return x19
}
// ---- 0x1cdeeeb38: Optional<NowPlayingHostedContentID> != (1 = changed)
// Literal port of MediaCoreUI arm64 function 0x1cdeeeb38.
// Returns bit 0: 1 = NOT equal, 0 = equal.
// Operands: (x0, x1) = lhs Optional guts, (x2, x3) = rhs Optional guts.
// A bridge word (x1 / x3) of 0 is treated as nil, from the cbz tests (see UNREAD below).
// stringCompare stands for bl 0x1d013ed40 (_$ss27_stringCompareWithSmolCheck__9expecting...),
// called with expecting = 0 (mov w4, #0).
// retain/release (bl 0x1d013fad0 / 0x1d013fab0) are ARC-only; they do not change the result.

func port1cdeeeb38(
    x0: UInt, x1: UInt, x2: UInt, x3: UInt,
    stringCompare: (_ l0: UInt, _ l1: UInt, _ r0: UInt, _ r1: UInt, _ expecting: UInt32) -> Bool
) -> UInt32 {
    // 0x1cdeeeb38-0x1cdeeeb48: prologue; cbz x1, 0x1cdeeeb70 (lhs bridge == 0)
    if x1 == 0 {
        // 0x1cdeeeb70: cbz x3, 0x1cdeeeb9c (rhs bridge == 0)
        if x3 == 0 {
            // 0x1cdeeeb9c-0x1cdeeeba4: x19 = 0; w20 = 0; release(nil); -> return 0
            return 0
        }
        // 0x1cdeeeb74-0x1cdeeeb78: w20 = 1; -> return 1 (lhs nil, rhs not nil)
        return 1
    }
    // 0x1cdeeeb4c: cbz x3, 0x1cdeeeb74 (lhs not nil, rhs nil) -> return 1
    if x3 == 0 {
        return 1
    }
    // 0x1cdeeeb50: mov x19, x1
    let x19 = x1
    // 0x1cdeeeb54-0x1cdeeeb58: cmp x0, x2; b.ne 0x1cdeeeb7c
    if x0 == x2 {
        // 0x1cdeeeb5c-0x1cdeeeb60: cmp x19, x3; b.ne 0x1cdeeeb7c
        if x19 == x3 {
            // 0x1cdeeeb64-0x1cdeeeb6c: x0 = x19; retain; b 0x1cdeeeba0
            // 0x1cdeeeba0: w20 = 0 -> release -> return 0 (identical words = equal)
            return 0
        }
    }
    // 0x1cdeeeb7c-0x1cdeeeb84: x1 = x19; w4 = 0; bl stringCompare(lhs, rhs, .equal)
    let eq = stringCompare(x0, x19, x2, x3, 0)
    // 0x1cdeeeb88: mov x20, x0 (compare result)
    // 0x1cdeeeb8c-0x1cdeeeb90: retain x19
    // 0x1cdeeeb94: eor w20, w20, #1 -> inverts: w20 = 1 when NOT equal
    let w20: UInt32 = eq ? 0 : 1
    // 0x1cdeeeba4-0x1cdeeebb0: release x19; w0 = w20 & 1 (bit 0 is the answer)
    return w20 & 1
}

// UNREAD 0x1cdeeeb38: nil encoding of Optional<NowPlayingHostedContentID>. The asm treats bridge word == 0 as nil; the caller's nil layout was not read.
// UNREAD 0x1d013ed40: callee body not read. Its expecting value 0 was not mapped to a Swift enum case.
// UNREAD 0x1cdeeeb38: caller HostedContent.init (branch on bit 0 before withMutation) not read; only the bit's meaning is known here.
// ---- 0x1cdffb04c: HostedContent: withObservationTracking(.didSet) on a WindowProperties value
// Literal port of MediaCoreUI 0x1cdffb04c (arm64). Not compiled, per task.
// Unnamed bl/blraa targets are left as UNREAD comments, never named.
// Entry: x0 = UnsafePointer<UInt8> (value 4 at call site), x20 = self (HostedContent).

import Observation

// UNREAD 0x1cdee44d4 unnamed bl; its result is passed as x2 to Registrar.access (not confirmed what it returns).
// UNREAD 0x1cdffb0cc unnamed blraa through data at 0x1e8d38a30; receives size in x9; role not confirmed.
// UNREAD 0x1ce1fa9a8 key path pattern passed to swift_getKeyPath; only x0 is set, x1 is unset; key path target unknown.
// UNREAD 0x1cdffb1e8 x6 loaded from 0x1e0168000+0xaf0 (disassembly shows garbage bytes there); x7 from +0xb20; both passed to withObservationTracking as args 6 and 7; meaning unknown.
// UNREAD 0x1cdffb1f4 x5 = (0x1e0169430 global) + 8; meaning unknown.
// UNREAD 0x1cdffb240 x21 is swifterror: zeroed before the call, never tested after it.

extension HostedContent {
    func port_1cdffb04c(_ p: UnsafePointer<UInt8>) {
        // 0x1cdffb06c-0x1cdffb070: x21 = self; x20 = p
        let x21 = self
        let x20 = p

        // 0x1cdffb078-0x1cdffb080: x0 = 0; bl Options metadata accessor; x19 = metadata
        let x19: Any.Type = Observation.Tracking.Options.self

        // 0x1cdffb084-0x1cdffb0ac: VWT = metadata[-1] (autda, disc 0x2e3f); x22 = VWT
        // 0x1cdffb0b0-0x1cdffb0c0: authenticate again; x8 = VWT[+0x40] = size
        let size = MemoryLayout<Observation.Tracking.Options>.size // VWT+0x40

        // 0x1cdffb0c4-0x1cdffb0d4: UNREAD 0x1cdffb0cc (blraa, see header); call made with x9 = size
        // 0x1cdffb0d8-0x1cdffb0e4: x23 = sp - roundup16(size + 15); sp = x23 (alloca of `size` bytes)
        let x23 = UnsafeMutableRawPointer.allocate(byteCount: size, alignment: 16)
        defer { x23.deallocate() }

        // 0x1cdffb0ec: w25 = byte at x20 (= 4 at the call site)
        let w25: UInt8 = x20.pointee

        // 0x1cdffb0f0: x26 = x21[+0x80] = windowProperties
        let x26 = x21.windowProperties

        // 0x1cdffb0f4-0x1cdffb100: x24 = swift_getKeyPath(pattern 0x1ce1fa9a8)
        // UNREAD 0x1ce1fa9a8 (see header)
        let x24: AnyKeyPath = unreadKeyPath_1ce1fa9a8()

        // 0x1cdffb104-0x1cdffb110: x20 = x26 + ivarOffset(global 0x1e7911000+0x7b0); the Registrar lives at that address
        let x20registrar = registrarAddress(of: x26) // ivar offset from global 0x1e7911000+0x7b0

        // 0x1cdffb110-0x1cdffb11c: stur x26 -> tmp[-0x60] (subject copy on stack)
        var tmpSubject: AnyObject = x26

        // 0x1cdffb114-0x1cdffb144: x0/x1/x2 set; UNREAD 0x1cdee44d4 returns x2 for access
        let x2witness = unreadWitness_1cdee44d4()

        // 0x1cdffb148-0x1cdffb158: Registrar.access(subject: tmp[-0x60], keyPath: x24), swiftself = x20registrar
        // Observation.Registrar.access(_:keyPath:)
        x20registrar.access(&tmpSubject, keyPath: x24, witness: x2witness)

        // 0x1cdffb158: release x24 (key path)
        _ = x24

        // 0x1cdffb15c-0x1cdffb174: x9 = x26 + ivarOffset(global 0x1e6362000+0x260); x8 = [x9+0x10] (raw 64-bit)
        let raw = fieldRaw64(of: x26, at: 0x10) // ivar offset from global 0x1e6362000+0x260
        // 0x1cdffb174-0x1cdffb17c: if (raw & 0xff00) == 0x500 { w26 = 4 } else { w26 = (raw >> 8) }
        let w26: UInt8 = (raw & 0xff00) == 0x500 ? 4 : UInt8(truncatingIfNeeded: raw >> 8)

        // 0x1cdffb180-0x1cdffb184: x8 = x23; bl Options.didSet getter (indirect return into x23)
        // sym _$s11Observation0A8TrackingV7OptionsV6didSetAEvgZ
        x23.storeBytes(of: Observation.Tracking.Options.didSet, as: Observation.Tracking.Options.self)

        // 0x1cdffb188-0x1cdffb190: tmp[-0x50] = x21 (self); tmp[-0x48] = w25; tmp[-0x47] = w26
        // Not read again in this function.
        _ = (x21, w25, w26)

        // 0x1cdffb194-0x1cdffb1a4: box A = swift_allocObject(meta 0x1ee6a5000+0xb88, size 0x18, align 7); x20 = box A
        let boxA = AllocBoxA() // header 0x10, weak slot at +0x10

        // 0x1cdffb1ac-0x1cdffb1b4: swift_weakInit(&boxA+0x10, x21)
        boxA.weakSelf = x21 // weak reference to self

        // 0x1cdffb1b8-0x1cdffb1d4: box B = swift_allocObject(meta 0x1ee6a5000+0xbb0, size 0x19, align 7)
        // box B[+0x10] = boxA; box B[+0x18] = w26
        let boxB = AllocBoxB(boxA: boxA, flag: w26)

        // 0x1cdffb1d8: swift_retain(boxA)
        _ = boxA

        // 0x1cdffb1dc-0x1cdffb234: call withObservationTracking<T>(...)
        //   x0 = x23 (Options, indirect)           -> options
        //   x1 = apply fn  (0x1cdffd504, pac 0x720f) -> apply closure body (UNREAD body)
        //   x2 = &tmp[-0x60]                        -> apply context (windowProperties)
        //   x3 = onChange fn (0x1cdffd52c, pac 0x489d) -> onChange body (UNREAD body)
        //   x4 = boxB                               -> onChange context
        //   x5 = (0x1e0169430 global) + 8           -> UNREAD (see header)
        //   x6, x7                                  -> UNREAD (see header)
        //   x21 = 0                                 -> swifterror cleared (see header)
        var swifterror: Error? = nil
        _ = swifterror
        Observation.withObservationTracking(
            { unreadApplyBody_1cdffd504(tmpSubject) },   // UNREAD apply body at 0x1cdffd504
            options: x23.load(as: Observation.Tracking.Options.self),
            onChange: { unreadOnChangeBody_1cdffd52c(boxB) } // UNREAD onChange body at 0x1cdffd52c
        )

        // 0x1cdffb23c: release boxB
        _ = boxB
        // 0x1cdffb240-0x1cdffb254: destroy Options via VWT[+0x8] (destroy), arg0 = x23, arg1 = x19
        x23.load(as: Observation.Tracking.Options.self) // VWT destroy: no-op for trivial OptionSet
        // 0x1cdffb258: release boxA
        _ = boxA
    }
}

// Placeholders for unnamed/UNREAD items. These are NOT real APIs.
private func unreadKeyPath_1ce1fa9a8() -> AnyKeyPath { fatalError("UNREAD 0x1ce1fa9a8") }
private func unreadWitness_1cdee44d4() -> UnsafeRawPointer? { nil } // UNREAD 0x1cdee44d4
private func unreadApplyBody_1cdffd504(_ s: AnyObject) { } // UNREAD 0x1cdffd504
private func unreadOnChangeBody_1cdffd52c(_ b: AnyObject) { } // UNREAD 0x1cdffd52c
private func registrarAddress(of obj: AnyObject) -> Observation.Registrar { fatalError("UNREAD ivar 0x1e7911000+0x7b0") }
private func fieldRaw64(of obj: AnyObject, at off: Int) -> UInt64 { fatalError("UNREAD ivar 0x1e6362000+0x260") }
private final class AllocBoxA { var weakSelf: AnyObject? = nil } // 0x18 bytes: header + weak slot
private final class AllocBoxB { let boxA: AllocBoxA; let flag: UInt8; init(boxA: AllocBoxA, flag: UInt8) { self.boxA = boxA; self.flag = flag } } // 0x19 bytes
// ---- 0x1cdf5ed04: BackgroundArtwork.init (field names are placeholders by offset)
// Port of 0x1cdf5ed04 NowPlayingViewModel.BackgroundArtwork.init(artwork:hostedContent:windowProperties:)
// Literal line-group port from d-1cdf5ed04.s. Not compilable as-is: field names are offsets, and
// unnamed bl targets are kept as addresses. Pointer-auth (autda/blraa/pacda) and frame/spill
// instructions are omitted; they carry no Swift-level semantics.
//
// Register map: self = x20 (swiftself), copied to x19 (returned in x0 at 0x1cdf5f33c).
// Args (signature order): artwork = x0 -> x22, hostedContent = x1 -> x25, windowProperties = x2 -> x24.

extension NowPlayingViewModel.BackgroundArtwork {
    init(artwork: ArtworkArg0, hostedContent: ArgType1, windowProperties: ArgType2) {
        // 0x1cdf5ed28-0x1cdf5ed34 self/args into callee-saved regs (x19=self, x22=artwork, x25=hostedContent, x24=windowProperties)

        // 0x1cdf5ed60-0x1cdf5ed70 bl 0x1cdeb0b54 with x0=0x1e7913000+0x7e0, x1=0x1ce1f3000+0xfb0
        // UNREAD 0x1cdeb0b54 target not named; accessor for a global at 0x1e7913000+0x7e0 (likely a once-initialized static)
        // 0x1cdf5ed74-0x1cdf5ed9c load metadata at [x0-8], x8 = [metadata+0x40] (instance size), witness call via [0x1e8d38a30] (" ©S")
        // UNREAD 0x1cdf5ed98 witness at " ©S" slot; sized temp buffer of x8 bytes (16-aligned, sp-relative), x9 = x8 reused
        // 0x1cdf5edc8-0x1cdf5edd0 second same-sized temp buffer, x27 = sp - x12 (rounded size)
        // UNREAD 0x1cdf5edc4 second witness call with same slot (same buffer type) - intent unknown

        // 0x1cdf5edd4-0x1cdf5edd8 stored-property zeroing
        //   self.field_0x10 = 0
        //   self.field_0x20 = 0
        // 0x1cdf5edd8-0x1cdf5ede4 bl _swift_unknownObjectWeakInit(&self.field_0x18, nil)
        //   => weak var field_0x18 = nil
        // 0x1cdf5ede8        self.field_0x98 = 0

        // 0x1cdf5edec-0x1cdf5edf8 self.field_0xa0 = <class ptr from 0x1e0169000+0x458 (cls:dyld_v1)>
        //   UNREAD field_0xa0 type: stored class pointer written as first word, later used as an exclusive-access target (swift_beginAccess)

        // 0x1cdf5edfc-0x1cdf5ee18 zero-fill self.field_0x28 ... field_0x88 (16-byte stores, last one at 0x81, so 0x81..0x91)
        //   self.field_0x28 = 0; field_0x38 = 0; field_0x48 = 0; field_0x58 = 0; field_0x68 = 0; field_0x78 = 0; (0x81 partial overlap)

        // 0x1cdf5ee1c-0x1cdf5ee28 self.observationRegistrar storage: x8 = self + [0x1e635f000+0x528] (field offset)
        //   bl _$s11Observation0A9RegistrarVACycfC => self.<observation registrar> = ObservationRegistrar()

        // 0x1cdf5ee2c-0x1cdf5ee4c weakBox = swift_allocObject(0x1ee69f000+0x470, size 0x18, align 7); swift_weakInit(&weakBox.value, self)
        //   weakSelfA (x21) = weakBox

        // 0x1cdf5ee50-0x1cdf5ee58 x20 = $sScMMa(0)   (metadata accessor, Concurrency; "sScM")
        // 0x1cdf5ee5c-0x1cdf5ee70 retain x19 (self), x22 (artwork), x25 (hostedContent), x24 (windowProperties), x21 (weakSelfA)
        // 0x1cdf5ee70 spill x20 (-> -0xd0)

        // 0x1cdf5ee74 x23 = MainActor.shared   (_$sScM6sharedScMvgZ)

        // 0x1cdf5ee8c-0x1cdf5eec0 closureCtxA = swift_allocObject(0x1ee69f000+0x4e8, size 0x48, align 7)
        //   closureCtxA.+0x10 = MainActor (x23); .+0x18 = x20 (cls:  0x1e0169000+0xc68 metadata)
        //   closureCtxA.+0x20 = artwork (x22); .+0x28 = hostedContent (x25)
        //   closureCtxA.+0x30 = windowProperties (x24); .+0x38 = weakSelfA (x21)
        //   closureCtxA.+0x40 = typeof(self) (self isa, x16 from 0x1cdf5ed38)

        // 0x1cdf5eeb4-0x1cdf5eec0 swift_beginAccess(&self.field_0xa0, modify, nil)   (x26 = &self.field_0xa0)

        // 0x1cdf5eecc-0x1cdf5eef0 x22 = $sScPMa(0)   (metadata accessor "sScP"); x24 = x25 = [x16+0x38] witness-table slot
        // UNREAD 0x1cdf5ef24 witness at [meta+0x38] (blraa x8, x17) called with (x0=buf27, w1=1, w2=1, x3=meta)
        //   => initializes temp buffer x27 of the protocol value; semantics not decoded

        // 0x1cdf5ee8c-... (see above) second allocation:
        // 0x1cdf5ef28-0x1cdf5ef58 closureCtxB = swift_allocObject(0x1ee69f000+0x510, size 0x30)
        //   closureCtxB.+0x10 = MainActor (x23); .+0x18 = x20
        //   closureCtxB.+0x20 = fnptr 0x1ce1ee918 (signed); .+0x28 = closureCtxA (x28)
        // 0x1cdf5ef58-0x1cdf5ef78 x8 = [meta+0x30] witness; blraa(buf27, w1=1, x2=meta) -> x20 = result
        // UNREAD 0x1cdf5ef78 witness at [x25+0x30]; result w20 is compared to 1 at 0x1cdf5ef8c (enum-like/Bool result)

        // 0x1cdf5ef8c-0x1cdf5efd4 if result == 1 { x22 = 0x1c00 (task flags); if MainActor != nil { x20/x26 = MainActor.unownedExecutor (0x1cdf5efbc) } }
        //   else { x20 = buf27; w22 = 0x1c00 | UInt8(rawValue) }
        //   => Task priority (raw UInt8 in low byte) | 0x1c00 task flags
        // UNREAD 0x1cdf5efdc $sScP8rawValues5UInt8Vvg: rawValue getter of the value at buf27 (type not decoded)

        // 0x1cdf5efec-0x1cdf5f000 if MainActor == nil { x20 = 0; x26 = 0 }

        // 0x1cdf5f000-0x1cdf5f024 taskCtxA = swift_allocObject(0x1ee69f000+0x538, size 0x20); fnptr 0x1ce1ee920 (signed), ctx weakSelfA (x21)

        // 0x1cdf5f028-0x1cdf5f03c if (executor x20|x26 != 0) { options = (x20, x26) } else { options = nil }
        // 0x1cdf5f044-0x1cdf5f068 x2 = [dyld_v1 0x1e0169000+0x430] + 8  (type descriptor / result metadata)
        //   taskA = swift_task_create(flags = w22, options, resultType, fn = 0x1ce1ee948 signed, ctx = taskCtxA)   => x21 = taskA

        // 0x1cdf5f070-0x1cdf5f084 bl 0x1cdebd834(x0 = buf27, x1 = global 0x1e7913000+0x7e0, x2 = 0x1ce1f3000+0xfb0)
        // UNREAD 0x1cdebd834 target: called with a temp buffer and a global; not decoded

        // 0x1cdf5f088-0x1cdf5f0a0 cancellableMeta = $s7Combine14AnyCancellableCMa(0); w1 = [meta+0x30]; w2 = [meta+0x34]
        //   x20 = swift_allocObject(cancellableMeta, w1, w2)   (AnyCancellable box)
        // 0x1cdf5f0a4                swift_retain(taskA)
        // 0x1cdf5f0a8-0x1cdf5f0c0    cancelClosure = fnptr 0x1cdf5f538 (signed, pacia) ; AnyCancellable(cancel: cancelClosure) with x1 = taskA
        //   => cancellableA = AnyCancellable { taskA.cancel() }    (cancel closure body at 0x1cdf5f538, UNREAD)

        // 0x1cdf5f0c8-0x1cdf5f0d4 x0 = &tmpA (-0x98), x1 = cancellableA, x22 = &self.field_0xa0 (-0xc0), x20 = x22
        // UNREAD 0x1ce074d08 assignment/store helper (dst, value) on field_0xa0 storage (not decoded)
        // 0x1cdf5f0d8-0x1cdf5f0e4 release taskA / buf / tmpA (swift_release)
        // 0x1cdf5f0ec swift_endAccess(&self.field_0xa0)

        // 0x1cdf5f0f8-0x1cdf5f11c weakBox2 = swift_allocObject(0x1ee69f000+0x470, 0x18); swift_weakInit(&weakBox2.value, self)   (x26)
        //   release self (x19) - balanced retain

        // 0x1cdf5f124-0x1cdf5f134 x21 = MainActor.shared (0x1cdf5f128); x20 = [0x1e0169000+0xc68] metadata
        // 0x1cdf5f13c-0x1cdf5f158 closureCtxC = swift_allocObject(0x1ee69f000+0x560, size 0x28)
        //   .+0x10 = MainActor (x21); .+0x18 = x20; .+0x20 = weakBox2 (x26)
        // 0x1cdf5f15c-0x1cdf5f168 swift_beginAccess(&self.field_0xa0, modify, nil)

        // 0x1cdf5f170-0x1cdf5f18c witness (saved at -0xe8, discriminator x24) on buf28 (= x28 = buf27-equivalent), w1=1, w2=1, x3 = meta(x26)
        //   UNREAD same witness as 0x1cdf5ef24 invoked again; initializes second temp buffer

        // 0x1cdf5f190-0x1cdf5f1a4 closureCtxD = swift_allocObject(0x1ee69f000+0x588, size 0x30)
        //   .+0x10 = MainActor (x21); .+0x18 = x20; .+0x20 = fnptr 0x1ce1ee938 (signed); .+0x28 = closureCtxC (x23)

        // 0x1cdf5f1a8-0x1cdf5f1d4 witness (saved at -0xf0, discriminator x25) with (buf28, w1=1, x2=meta(x26)) -> x20 result
        // 0x1cdf5f1d8-0x1cdf5f1e0 retain/release (MainActor, closureCtxC)
        // 0x1cdf5f1e4-0x1cdf5f238 same branch as 0x1cdf5ef8c: if result == 1 -> w24 = 0x1c00 | flags, executor from MainActor;
        //   else x20 = buf28, w24 = 0x1c00 | UInt8(rawValue(buf28))   (UNREAD 0x1cdf5f234 rawValue getter, same as above)

        // 0x1cdf5f244-0x1cdf5f258 if MainActor == nil { x20 = 0; x25 = 0 }
        // 0x1cdf5f24c-0x1cdf5f270 taskCtxB = swift_allocObject(0x1ee69f000+0x5b0, size 0x20); fnptr 0x1ce1ee940 (signed); .+0x18 = closureCtxD... see note
        //   (actually .+0x18 = x22 = closureCtxD)
        // 0x1cdf5f278-0x1cdf5f2b8 options = (x20, x25) if executor present else nil
        //   taskB = swift_task_create(flags = w24, options, resultType = [0x1e0169000+0x430]+8, fn = 0x1ce1ee948 signed, ctx = taskCtxB)  => x21 = taskB

        // 0x1cdf5f2c0-0x1cdf5f2d4 bl 0x1cdebd834(x0 = buf28, x1 = global 0x1e7913000+0x7e0, x2 = 0x1ce1f3000+0xfb0)   (same as 0x1cdf5f070, UNREAD)
        // 0x1cdf5f2d8-0x1cdf5f2e4 w1/w2 = [cancellableMeta+0x30/0x34]; x20 = swift_allocObject(cancellableMeta, w1, w2)
        // 0x1cdf5f2e8-0x1cdf5f30c cancelClosure2 = fnptr 0x1cdf5f000+0xb44 (signed); cancellableB = AnyCancellable(cancel: cancelClosure2) with x1 = taskB
        //   UNREAD cancel closure body at 0x1cdf5f000+0xb44 = 0x1cdf5fb44 (not in this .s)

        // 0x1cdf5f310-0x1cdf5f334 assign cancellableB into self.field_0xa0 storage via 0x1ce074d08 (same helper as 0x1cdf5f0d4); swift_endAccess(&self.field_0xa0)
        // 0x1cdf5f338 release retained MainActor/ctx objects (balanced)

        // 0x1cdf5f33c-0x1cdf5f35c return x0 = self (x19); epilogue
        // UNREAD: which init fields the two AnyCancellable stores target (field_0xa0 is accessed twice; the second store replaces the first)
    }
}
#endif // wave 3

// ===== Wave 4 Haiku micro-ports (Nov 16 2026). Pseudo-Swift / notes, gated: never compiled until finished and checked.
#if MCUI_UNREAD
// ---- g-hcclosures: HostedContent closures 0x1cdffd504/52c (tracking) + 0x1cdffe54c/534 (withMutation): forwarders to 0x1cdffb278/0x1cdffb8ec/0x1cdffdf24/0x1cdffde10
// Partial port of 4 NowPlayingViewModel.HostedContent closures (MediaCoreUI, arm64).
// Bodies are NOT ported: each closure forwards to a callee that was not read.
// Register notes come from the disassembly only. No semantics inferred.

// 0x1cdffd504 (apply closure of withObservationTracking(.didSet), from 0x1cdffb04c)
// 0x1cdffd504 pacibsp / stp x29,x30 / mov x29,sp   (prologue, frame only)
// 0x1cdffd510 mov x3, x0                           (x0 incoming -> x3, the WindowProperties value)
// 0x1cdffd514 ldr x0, [x20, #0x10]                 (x20 = closure context; field at +0x10)
// 0x1cdffd518 ldrb w2, [x20, #0x19]                (context byte at +0x19 -> w2)
// 0x1cdffd51c ldrb w1, [x20, #0x18]                (context byte at +0x18 -> w1)
// 0x1cdffd520 bl 0x1cdffb278                       (call with x0=field, w1, w2, x3=value)
// 0x1cdffd524 ldp x29,x30 / 0x1cdffd528 retab      (epilogue)
// UNREAD 0x1cdffb278 callee body not read (tool budget). Its Swift meaning is unknown.
// UNREAD 0x1cdffd504 context layout: x20 is read as HostedContent-like at +0x10 here, but the task
//        describes the context as weak self + one byte. Confirm which object x20 is before porting.

// 0x1cdffd52c (onChange closure of withObservationTracking(.didSet))
// 0x1cdffd52c ldr x1, [x20, #0x10]                 (context field at +0x10 -> x1)
// 0x1cdffd530 ldrb w2, [x20, #0x18]                (context byte at +0x18 -> w2)
// 0x1cdffd534 b 0x1cdffb8ec                        (tail branch; x0 passed through unchanged)
// UNREAD 0x1cdffb8ec callee body not read (tool budget).
// UNREAD 0x1cdffd52c same context-layout question as 0x1cdffd504.

// 0x1cdffe54c (withMutation closure from HostedContent.init, sets _selectedContent at +0x28)
// 0x1cdffe54c pacibsp / stp / mov x29,sp           (prologue)
// 0x1cdffe558 bl 0x1cdffdf24                       (x0 passed through, no other args set)
// 0x1cdffe55c ldp x29,x30 / 0x1cdffe560 retab      (epilogue)
// UNREAD 0x1cdffdf24 callee body not read (tool budget). The write to +0x28 is not visible here.

// 0x1cdffe534 (withMutation closure from HostedContent.init, sets _defaultContent at +0x18)
// 0x1cdffe534 pacibsp / stp / mov x29,sp           (prologue)
// 0x1cdffe540 bl 0x1cdffde10                       (x0 passed through, no other args set)
// 0x1cdffe544 ldp x29,x30 / 0x1cdffe548 retab      (epilogue)
// UNREAD 0x1cdffde10 callee body not read (tool budget). The write to +0x18 is not visible here.
#endif // wave 4

// ===== Wave 5 Haiku micro-ports (Nov 16 2026). Pseudo-Swift / notes, gated.
#if MCUI_UNREAD
// ---- 1cdffb278: HostedContent layout reaction: on WindowProperties mode change, mode 0x300 + default set + nothing selected -> select(default, .layoutDependent); left that mode with a layoutDependent selection -> select(nil, .layoutDependent)
// Literal port of Apple arm64 function 0x1cdffb278 (MediaCoreUI): the body behind
// HostedContent's withObservationTracking closure. Source: d-1cdffb278.s (415 lines, fully read).
// Control flow is literal. Not compiled. Stand-in types are marked below.
// Convention: old/new are 1-byte optionals, raw 4 == nil (0x1cdffb3c8..0x1cdffb3f4).

// Stand-in: Reason raw values explicit=0, layoutDependent=1 (from the task; cmp #1 at 0x1cdffb6ec).
enum Reason: UInt8 { case explicit = 0, layoutDependent = 1 }

// Stand-in: ID? is two words. Nil test is on word1 (0x1cdffb46c, 0x1cdffb4c4, 0x1cdffb6a8).
// UNREAD 0x1cdebcb1c: ID -> String conversion used only for the os_log %{public}s argument.
struct ID { var word0: UInt; var word1: UInt }

final class WindowProperties {
    // +0x10 (8-byte load at 0x1cdffb3c4). Only byte1 (bits 8..15) is used by this function.
    var word10: UInt64 = 0
}

final class HostedContent {
    var defaultContent: ID?                         // +0x18 word0, +0x20 word1
    var selectedContent: ID?                        // +0x28 word0, +0x30 word1
    var selectedContentReason: Reason = .explicit   // +0x38
    var windowProperties = WindowProperties()       // +0x80

    // UNREAD 0x1cdff8f38: select body. Args: ID? by address (x0), w1 = Reason, w2 = flag (meaning UNREAD), x20 = self.
    func select(_ id: ID?, _ reason: Reason, _ flag: Bool) {}

    // UNREAD 0x1cdee44d4, 0x1cdeb1300, 0x1cdeb13fc: metadata and Logger accessors.
    // UNREAD 0x1cdff... keypaths 0x9a8 (on WindowProperties), 0xa00/0xa08/0xa30/0xa58 (on self): names unknown.
    // These are Observation Registrar.access calls (tracking only); modeled as no-ops.
    private func track(_ keyPathSlot: String) {}

    func react(_ old: UInt8, _ new: UInt8) {
        // 0x1cdffb278-0x1cdffb2ac: x22 = self, x26 = old (arg1), x24 = new (arg2), w19 = old & 0xff.
        // 0x1cdffb2b4-0x1cdffb2b8: x23 = Logger type metadata (log path only).
        // 0x1cdffb34c-0x1cdffb35c: props = self.windowProperties (+0x80). track(props, KP 0x9a8).

        // 0x1cdffb3c4-0x1cdffb3f4: early exit. Equal bytes (including nil == nil) return at 0x1cdffb888.
        if old == new { return }

        // 0x1cdffb3f8: mode = word10 & 0xff00. Compared as == 0x300 below.
        // Value 0x300 means byte1 == 3. The name "regular extended" comes only from the os_log strings.
        let mode = windowPropertiesMode()

        // 0x1cdffb3f8-0x1cdffb468: track(self, KP 0xa08) and track(self, KP 0xa00). No logic.

        // 0x1cdffb46c-0x1cdffb478: C-block when defaultContent != nil AND mode == 0x300.
        if let defaultContent, mode == 0x300 {
            // 0x1cdffb47c-0x1cdffb4b8: track(self, KP 0xa30). selectedContent word1 read at 0x1cdffb4b8.
            // 0x1cdffb4c4: if selectedContent != nil, skip to 0x1cdffb670 (no change).
            if selectedContent == nil {
                // 0x1cdffb4c8-0x1cdffb4e4: static Logger (lazy init via swift_once token at 0x1e790d000+0x268).
                // 0x1cdffb51c-0x1cdffb534: os_log_type_enabled(logObject, .default).
                //   If enabled, os_log_impl with format at 0x1ce274480:
                //   "Selecting default content (%{public}s) upon switch to regular extended."
                //   The %s argument is the defaultContent description (UNREAD 0x1cdebcb1c).
                // UNREAD 0x1cdffb62c-0x1cdffb658 / 0x1cdffb508-0x1cdffb628: Logger witness calls (keys 0xe3ba, 0x4f8). No logic.
                // 0x1cdffb658-0x1cdffb66c: select(defaultContent, reason: .layoutDependent (w1 = 1), flag: false (w2 = 0)).
                select(defaultContent, .layoutDependent, false)
            }
            // 0x1cdffb670-0x1cdffb674: release of retained defaultContent word1. Falls through to D.
        }

        // D-block, 0x1cdffb678-0x1cdffb6a8: track(self, KP 0xa30). Return if selectedContent == nil.
        guard selectedContent != nil else { return }

        // 0x1cdffb6ac-0x1cdffb6b0: return if mode == 0x300.
        if mode == 0x300 { return }

        // 0x1cdffb6b4-0x1cdffb6e8: track(self, KP 0xa58). selectedContent word0 loaded at 0x1cdffb6b4.
        // 0x1cdffb6ec-0x1cdffb6f4: return unless selectedContentReason == .layoutDependent (cmp #1).
        guard selectedContentReason == .layoutDependent else { return }

        // E-block, 0x1cdffb6f8-0x1cdffb86c: os_log when enabled.
        // Format at 0x1ce274400:
        //   "Clearing selected content (%{public}s) upon switch away from regular extended, as user didn't adjust content selection."
        // UNREAD 0x1cdffb720-0x1cdffb838: stack OSLogMessage buffer (size from metadata +0x40) and Logger witness calls.

        // 0x1cdffb870-0x1cdffb884: stp xzr, xzr = nil ID. select(nil, reason: .layoutDependent (w1 = 1), flag: false (w2 = 0)).
        select(nil, .layoutDependent, false)
        // 0x1cdffb888-0x1cdffb8a8: epilogue, return.
    }

    // 0x1cdffb3c4 / 0x1cdffb3f8: WindowProperties +0x10 word, bits 8..15 kept (and x25, x8, #0xff00).
    // Stand-in helper for the mode value. Actual source is the WindowProperties field, not a method.
    private func windowPropertiesMode() -> UInt64 {
        windowProperties.word10 & 0xff00
    }
}

// Decision logic (derived from the read code):
// 1. old == new (both nil or same byte): return.
// 2. mode == 0x300 AND defaultContent != nil AND selectedContent == nil: select(defaultContent, .layoutDependent, false).
// 3. selectedContent != nil AND mode != 0x300 AND selectedContentReason == .layoutDependent: select(nil, .layoutDependent, false).
// 4. Otherwise no change.
// UNREAD: select() body and flag meaning (0x1cdff8f38). Observation keypaths are not named.
// ---- g-hc2: 0x1cdffb8ec Task/closure shape; 0x1cdffdf24 -> 0x1cdf36f04, 0x1cdffde10 -> 0x1cdffdf8c (forwarders)
// Literal port of 3 MediaCoreUI arm64 functions from g-hc2.s.
// Argument types are not in the asm. Every unresolved target is marked UNREAD.
// Swift shapes below are literal line groups, not verified semantics.

// 0x1cdffb8ec  (asm 1cdffb8ec .. 1cdffba28, 82 lines)
//
// Register facts:
//   x1 -> saved x22 = arg1 (object). Retained by swift_retain_x22 at 1cdffb99c. Stored at ctx+0x20.
//   x2 -> saved x21 = arg2. Stored as one byte (strb w21) at ctx+0x28.
//
// 1cdffb8ec-1cdffb900: frame prologue (pacibsp, stp, add x29). No Swift semantics.
// 1cdffb904-1cdffb908: x21 = x2 (arg2); x22 = x1 (arg1).
// 1cdffb90c-1cdffb91c: x0 = &global(0x1e7913000+0x7e0); x1 = 0x1ce1f3000+0xfb0; bl 0x1cdeb0b54.
//     UNREAD 0x1cdeb0b54 why: once/accessor call; global and token not resolved.
// 1cdffb91c-1cdffb930: x0 = metadata returned by the call; x16 = [x0-8] (VWT, ptrauth 0x2e3f); x9 = [VWT+0x40] (size).
// 1cdffb934-1cdffb938: x8 = (size + 15) & ~15.
// 1cdffb93c-1cdffb94c: x17 = &ptr(0x1e8d38a30); blraa x16, x17 with x8 = aligned size.
//     UNREAD 0x1e8d38a30 why: indirect call, target not identified (likely a stack probe).
// 1cdffb94c-1cdffb954: x19 = sp - x8; sp = x19. Dynamic stack buffer of the type's size.
// 1cdffb958-1cdffb95c: x0 = 0; bl _$sScPMa. Result in x3.
//     UNREAD _$sScPMa why: metadata accessor, exact type not resolved from the mangled name.
// 1cdffb960-1cdffb97c: x8 = x0; x16 = [x8-8] (VWT); x8 = [x16+0x38] (slot 0x38).
// 1cdffb980-1cdffb98c: x0 = x19; w1 = 1; w2 = 1; blraa x8, x16 (discriminator 0xa0d1).
//     UNREAD slot 0x38 call why: VWT slot semantics not verified against this binary.
// 1cdffb990-1cdffb9a0: x0 = 0; bl _$sScMMa -> x20 (MainActor metadata); bl swift_retain_x22 (retain arg1).
// 1cdffb9a0-1cdffb9a4: bl _$sScM6sharedScMvgZ -> x20 = MainActor.shared (static getter).
// 1cdffb9a8-1cdffb9b8: x0 = class metadata 0x1ee6a5000+0xbd8; swift_allocObject(size 0x29, align mask 7) -> x23 = ctx.
// 1cdffb9bc-1cdffb9cc: ctx+0x10 = x20 (MainActor.shared); ctx+0x18 = [0x1e0169000+0xc68] (class word, "cls:").
// 1cdffb9cc-1cdffb9d0: ctx+0x20 = x22 (arg1); ctx+0x28 = byte x21 (arg2).
// 1cdffb9d4-1cdffb9e0: x5 = pacda(0x1ce1fa9e0, 0x720f). Task entry pointer.
//     UNREAD 0x1ce1fa9e0 why: closure body not read.
// 1cdffb9e8-1cdffb9f8: x0 = 0; x1 = 0; x2 = x19 (stack buffer); x3 = 0; x4 = 0; x6 = x23 (ctx).
// 1cdffb9fc-1cdffba00: bl 0x1cdffd96c.
//     UNREAD 0x1cdffd96c why: consumes (0, 0, buffer, 0, 0, entry, ctx). Presumably task creation, not verified.
// 1cdffba04-1cdffba08: swift_release_preservemost (no operand set in this group); swift_release_x23 (ctx).
//     UNREAD swift_release_preservemost operand why: which object it releases is not identified from these lines.
// 1cdffba0c-1cdffba10: x0 = x19; bl 0x1cdfb3c20.
//     UNREAD 0x1cdfb3c20 why: buffer teardown, not read.
// 1cdffba14-1cdffba28: epilogue. No Swift semantics.
//
// Shape only (mapping to Task not verified):
//   Task { @MainActor [arg1, arg2] in  /* UNREAD: entry 0x1ce1fa9e0 */ }
func port_1cdffb8ec(_ arg1: AnyObject /* UNREAD type of x1 */, _ arg2: Bool /* UNREAD type of x2 */) {
    // see line-group notes above
}

// 0x1cdffdf24  (asm 1cdffdf24 .. 1cdffdf38, 6 lines)
//
// 1cdffdf24-1cdffdf2c: prologue (pacibsp, stp x29/x30, mov x29, sp). No Swift semantics.
// 1cdffdf30: bl 0x1cdf36f04. No argument registers are changed, so x0..x7 pass through unchanged.
// 1cdffdf34-1cdffdf38: epilogue (ldp, retab). No Swift semantics.
// UNREAD 0x1cdf36f04 why: callee body and signature not read. Forwarder cannot be typed without them.
func port_1cdffdf24( /* UNREAD: parameters pass through to 0x1cdf36f04 */ ) {
    // forward to 0x1cdf36f04 (UNREAD)
}

// 0x1cdffde10  (asm 1cdffde10 .. 1cdffde24, 5 lines)
//
// 1cdffde10-1cdffde18: prologue. No Swift semantics.
// 1cdffde1c: bl 0x1cdffdf8c. No argument registers are changed, so x0..x7 pass through unchanged.
// 1cdffde20-1cdffde24: epilogue. No Swift semantics.
// UNREAD 0x1cdffdf8c why: callee body and signature not read. Forwarder cannot be typed without them.
func port_1cdffde10( /* UNREAD: parameters pass through to 0x1cdffdf8c */ ) {
    // forward to 0x1cdffdf8c (UNREAD)
}
#endif // wave 5

// ===== Wave 6 Haiku micro-ports (Nov 16 2026). Pseudo-Swift / notes, gated.
#if MCUI_UNREAD
// ---- 1cdff8f38: HostedContent.select(content:reason:flag:): early return if unchanged; else log, set _selectedContent + reason; if .explicit persist both UserDefaults keys + _defaultContent; tail 0x1cdff9874 (displayed/subject) UNREAD. NOTE: agent assumed 0x1cdeeeb38 is ==, wave 3 read it as != (1 = changed): recheck the withMutation branch polarity
// Port of arm64 0x1cdff8f38 (MediaCoreUI) HostedContent.select(content:reason:flag:)
// Source disassembly: /private/tmp/claude-503/-Users-ab/087d6bd8-adf2-4b98-8e0a-e744d5b23eb2/scratchpad/d-1cdff8f38.s
//
// ASSUMPTIONS (not proven inside this function):
//   ID = String. Evidence: content is loaded as two words (0x1cdff8fe4), the two-word
//   compare is the String == path (0x1cdff9098 _stringCompareWithSmolCheck), and the log
//   formats it with %{public}s.
//   ContentSelectionReason raw byte: explicit = 0, layoutDependent = 1 (given in the task).
//   Keypath objects, inferred from access-then-read ordering:
//     0x1ce1fa000+0xa30 = _selectedContent, 0xa58 = _selectedContentReason, 0xa08 = _defaultContent.
//   "==" on String? is the callee 0x1cdeeeb38 (bit set = equal). Its body is UNREAD.
//
// DECISION LOGIC
//   1. If content == _selectedContent AND reason == _selectedContentReason: return.
//      No log, no store, no tail call. The flag is ignored on this path.
//   2. Changed path. If os_log .default is enabled, log
//      "Updated selected content. <old ?? none> -> <new ?? none>. reason: <String(describing: reason)>"
//      before any store.
//   3. Store selected. If content == old selected: withMutation-wrapped store.
//      Otherwise: direct store.
//   4. Store reason if it differs: always withMutation-wrapped.
//   5. If the stored reason is explicit (raw 0); layoutDependent (raw 1) skips to 6:
//      a. UserDefaults nowPlayingSelectedContentID = _selectedContent (nil removes the key).
//      b. If _selectedContent is nil: go to 6.
//      c. UserDefaults nowPlayingLastSelectedContentID = _selectedContent.
//      d. If _defaultContent == _selectedContent: withMutation-wrapped store to _defaultContent.
//         Otherwise: direct store to _defaultContent.
//   6. Tail: 0x1cdff9874(self, flag). UNREAD (see bottom). This is the only place flag is used.
//
// Not referenced anywhere in this function: _contentAvailability (+0x10), _displayedContent (+0x40),
//   _displayedContentSubject (+0x50), _activeTransition (+0x58), transportControls (+0x78),
//   windowProperties (+0x80). Displayed-content updates must come from the UNREAD tail call.

extension HostedContent {
    func select(content: ID?, reason: ContentSelectionReason, flag: Bool) {
        // 0x1cdff8f38-0x1cdff8f68: prologue. x20 = self (swiftself), x0 = content (indirect), w1 = reason, x2 = flag -> x27.
        // 0x1cdff8f6c-0x1cdff8fdc: Logger metadata (0x1d013cc00), VWT size, stack temp for Logger copy.
        //   UNREAD 0x1e8d38a30 call (0x1cdff8fc4 blraa, no args): not read.
        // 0x1cdff8fe4-0x1cdff8fe8: content words loaded: word0 = x8, word1 = x25 (0 means nil). Saved to fp-0xa0.
        // 0x1cdff8fec-0x1cdff9058: _$observationRegistrar.access(self, keyPath: \._selectedContent). Read-tracking only.
        //   UNREAD observation key 0x1cdee44d4 (0x1cdff903c): not read.
        // 0x1cdff905c-0x1cdff90b8: selected word1 nil? content nil? both nil -> equal path.
        //   Non-nil both: bit-identical -> equal; otherwise 0x1cdff9098 _stringCompareWithSmolCheck (expecting 0).
        // 0x1cdff90c4-0x1cdff90ec: access(_selectedContentReason) (keypath 0xa58). Read-tracking only.
        // 0x1cdff90f0-0x1cdff90fc: reason byte compare: equal reason AND equal content -> 0x1cdff96d0 epilogue (return).
        if content == _selectedContent && reason == _selectedContentReason {
            return
        }

        // 0x1cdff9108-0x1cdff9124: changed path. Logger addressor 0x1cdeb13fc (UNREAD: which static Logger property; addressor at 0x1e7926000+0x7a0).
        // 0x1cdff9128-0x1cdff9160: Logger copy (initializeWithCopy witness), logObject getter 0x1d013cbe0 (value not decoded).
        // 0x1cdff9164-0x1cdff9178: OSLogType.default (0x1d013e0f0) and os_log_type_enabled(logObject, .default).
        if logger.isEnabled(type: .default) {
            // 0x1cdff9184-0x1cdff91c0: os_log argument and format buffers. The 4-byte constant at 0x1cdff91b0
            //   (ldr d0 from 0x1ce1ec300, str s0 to buffer) is UNREAD.
            // 0x1cdff91c4-0x1cdff91e0: observation read of _selectedContent (keypath 0xa30).
            // 0x1cdff91e4-0x1cdff9248: old = _selectedContent. Nil becomes the smol string "none" (0x656e6f6e, count 4).
            let oldText = _selectedContent ?? "none"
            // 0x1cdff9270-0x1cdff92b0: new = content. Nil becomes "none" (csel on content word1 == 0).
            //   0x1cdebcb1c (x2 = pointer to self) is the String-to-CVarArg boxing for os_log. UNREAD body.
            let newText = content ?? "none"
            // 0x1cdff92b8-0x1cdff92ec: reason text = String(describing: reason) (0x1d013d560).
            // 0x1cdff92f8-0x1cdff9318: os_log_impl, format "Updated selected content. %{public}s -> %{public}s. reason: %{public}s".
            logger.log(level: .default, "Updated selected content. \(oldText, privacy: .public) -> \(newText, privacy: .public). reason: \(String(describing: reason), privacy: .public)")
        }

        // 0x1cdff9378-0x1cdff93a4: equal = (_selectedContent == content) via 0x1cdeeeb38.
        // 0x1cdff93bc-0x1cdff9418 (tbz bit0 set = equal): withMutation(_selectedContent) { store content }.
        //   UNREAD closure 0x1cdffe54c (body not read; captures self and content).
        // 0x1cdff941c-0x1cdff9428 (not equal): direct store _selectedContent = content, releasing the old word1.
        if _selectedContent == content {
            _$observationRegistrar.withMutation(of: self, keyPath: \._selectedContent) {
                _selectedContent = content
            }
        } else {
            _selectedContent = content
        }

        // 0x1cdff942c-0x1cdff9438: if stored reason != new reason:
        // 0x1cdff9444-0x1cdff9484: withMutation(_selectedContentReason) { store reason }. UNREAD closure 0x1cdffe4e4.
        if _selectedContentReason != reason {
            _$observationRegistrar.withMutation(of: self, keyPath: \._selectedContentReason) {
                _selectedContentReason = reason
            }
        }
        // 0x1cdff9488-0x1cdff94ac: access(_selectedContentReason) (keypath 0xa58). Read-tracking only.

        // 0x1cdff94b0-0x1cdff94b4: cbnz on stored reason byte. Nonzero (layoutDependent) -> tail at 0x1cdff96c4.
        if _selectedContentReason == .explicit {
            // 0x1cdff94b8-0x1cdff94d4: UserDefaults.standard (objc_opt_self, standardUserDefaults).
            let defaults = UserDefaults.standard

            // 0x1cdff94e4-0x1cdff9500: access(_selectedContent) (keypath 0xa30). Read-tracking only.
            // 0x1cdff9504-0x1cdff9538: bridge _selectedContent to NSString; nil stays nil (0x1cdff952c).
            // 0x1cdff9540-0x1cdff9558: key = "com.apple.amp.MediaCoreUI.nowPlayingSelectedContentID" (length 0x35, 53 chars).
            // 0x1cdff9560-0x1cdff956c: setValue(value, forKey: key). A nil value removes the key.
            defaults.setValue(_selectedContent.map { $0 as NSString }, forKey: "com.apple.amp.MediaCoreUI.nowPlayingSelectedContentID")

            // 0x1cdff9580-0x1cdff95ac: access(_selectedContent) again. cbz on word1: nil -> 0x1cdff96c4 (tail).
            if let selected = _selectedContent {
                // 0x1cdff95b0-0x1cdff95d8: standardUserDefaults again. Value = bridge(selected).
                // 0x1cdff95d8-0x1cdff9618: key = "com.apple.amp.MediaCoreUI.nowPlayingLastSelectedContentID" (length 0x39, 57 chars).
                // 0x1cdff9620-0x1cdff9630: setValue(bridge(selected), forKey: lastKey).
                defaults.setValue(selected as NSString, forKey: "com.apple.amp.MediaCoreUI.nowPlayingLastSelectedContentID")

                // 0x1cdff9634-0x1cdff9650: _defaultContent (+0x18/+0x20) == selected via 0x1cdeeeb38.
                // 0x1cdff9664-0x1cdff96b0 (equal): withMutation(_defaultContent) { store selected }. UNREAD closure 0x1cdffe534.
                // 0x1cdff96b8-0x1cdff96c0 (not equal): direct store _defaultContent = selected, releasing the old word1 at +0x20.
                if _defaultContent == selected {
                    _$observationRegistrar.withMutation(of: self, keyPath: \._defaultContent) {
                        _defaultContent = selected
                    }
                } else {
                    _defaultContent = selected
                }
            }
        }

        // 0x1cdff96c4-0x1cdff96cc: tail. Reached from the explicit path, the layoutDependent path, the nil-selected path,
        //   and the changed path. Not reached from the early return at 0x1cdff96d0.
        // UNREAD 0x1cdff9874: called as (self, flag = w27 & 1). Callee not read. Body unknown; it is the only place displayed-content
        //   and subject logic can live, since this function does not touch +0x40, +0x50 or +0x58.
    }
}

// UNREAD summary (all callees and closures whose bodies were not read):
//   0x1cdff9874 (tail: self, flag); 0x1cdeb13fc (Logger addressor); 0x1cdee44d4 (observation key);
//   0x1cdeeeb38 (String? ==, assumed); 0x1cdebcb1c (os_log CVarArg boxing); 0x1cdffe54c, 0x1cdffe4e4, 0x1cdffe534
//   (withMutation closures, inferred stores); 0x1e8d38a30 (call with no args at 0x1cdff8fc0);
//   0x1ce1ec300 (4-byte constant in os_log buffer, 0x1cdff91b0).
// ---- g-w6hcmut: withMutation bodies: 0x1cdf36f04 sets _selectedContent (+0x28), 0x1cdffdf8c sets _defaultContent (+0x18)
// Literal word-level port of two MediaCoreUI arm64 withMutation closures from HostedContent.init.
// Source: g-w6hcmut.s. Shape comes only from the asm. UNREAD: Swift declarations of HostedContent
// fields and the Optional ID type were not read, so the 16-byte value is modeled as two raw words.
// Closure ctx (x20): +0x10 = HostedContent instance, +0x18 = newValue word0, +0x20 = newValue word1.

struct OptionalIDWords {
    var w0: UInt        // ctx+0x18 / field+0x0 : not retained or released by either body
    var w1: UInt        // ctx+0x20 / field+0x8 : bridge object, retained on store, old one released
}

// 0x1cdf36f04 - sets _selectedContent (host+0x28)
// 0x1cdf36f04-0x1cdf36f14: pacibsp, save x19/x29/x30, x19 = x21 (x21 restored at 0x1cdf36f38)
// 0x1cdf36f18-0x1cdf36f1c: x8 = ctx.host ; oldWord1 = x8[+0x30]
// 0x1cdf36f20-0x1cdf36f28: x0 = ctx.word1 ; q0 = ctx.16bytes ; host[+0x28..+0x37] = q0 (store)
// 0x1cdf36f2c: swift_bridgeObjectRetain(x0)   // retain new word1
// 0x1cdf36f30-0x1cdf36f34: swift_bridgeObjectRelease(oldWord1)
// 0x1cdf36f38-0x1cdf36f44: restore x21, x29/x30, x19, retab
func setSelectedContent_0x1cdf36f04(host: UnsafeMutableRawPointer, newValue: OptionalIDWords) {
    let oldWord1 = host.load(fromByteOffset: 0x30, as: UInt.self)     // ldr x21,[x8,#0x30]
    host.storeBytes(of: newValue.w0, toByteOffset: 0x28, as: UInt.self)  // stur q0,[x8,#0x28] (low half)
    host.storeBytes(of: newValue.w1, toByteOffset: 0x30, as: UInt.self)  // stur q0,[x8,#0x28] (high half)
    bridgeObjectRetain(newValue.w1)                                    // bl swift_bridgeObjectRetain
    bridgeObjectRelease(oldWord1)                                      // bl swift_bridgeObjectRelease
}

// 0x1cdffdf8c - sets _defaultContent (host+0x18)
// 0x1cdffdf8c-0x1cdffdf98: pacibsp, save x19/x29/x30, x19 = x21 (x21 restored at 0x1cdffdfc0)
// 0x1cdffdf9c-0x1cdffdfa4: x8 = ctx.host ; oldWord1 = x8[+0x20]
// 0x1cdffdfa8-0x1cdffdfb0: x0 = ctx.word1 ; q0 = ctx.16bytes ; host[+0x18..+0x27] = q0 (store)
// 0x1cdffdfb4: swift_bridgeObjectRetain(x0)   // retain new word1
// 0x1cdffdfb8-0x1cdffdfbc: swift_bridgeObjectRelease(oldWord1)
// 0x1cdffdfc0-0x1cdffdfcc: restore x21, x29/x30, x19, retab
func setDefaultContent_0x1cdffdf8c(host: UnsafeMutableRawPointer, newValue: OptionalIDWords) {
    let oldWord1 = host.load(fromByteOffset: 0x20, as: UInt.self)     // ldr x21,[x8,#0x20]
    host.storeBytes(of: newValue.w0, toByteOffset: 0x18, as: UInt.self)  // stur q0,[x8,#0x18] (low half)
    host.storeBytes(of: newValue.w1, toByteOffset: 0x20, as: UInt.self)  // stur q0,[x8,#0x18] (high half)
    bridgeObjectRetain(newValue.w1)                                    // bl swift_bridgeObjectRetain
    bridgeObjectRelease(oldWord1)                                      // bl swift_bridgeObjectRelease
}

// UNREAD: bridgeObjectRetain / bridgeObjectRelease are the runtime calls (sym _swift_bridgeObjectRetain /
// _swift_bridgeObjectRelease at 0x1d013fad0 / 0x1d013fab0); their Swift stubs are not written here.
// Hence the bodies above are the asm sequence, not compilable Swift.
// Note: the asm does not retain or release word0 in either body. Whether word0 is ever a reference was not read.
#endif // wave 6

#if MCUI_UNREAD
func wave9_viewModelInitPartA_0x1cdec849c() {
    let vm = self  // 0x1cdec84b8
    let primaryMetadata = PrimaryMetadata()  // 0x1cdec84d4
    vm[0x10] = primaryMetadata  // 0x1cdec84d8
    let metrics = Metrics()  // 0x1cdec84ec
    // UNREAD 0x1cdec84f8
    let metricsInner = ClassAt_0x1cdeee5d4()  // 0x1cdec8504
    // UNREAD 0x1cdec8518
    metricsInner[0x10] = Result_0x1cdef0360(ClassRef_0x1cdec8510)  // 0x1cdec851c
    metrics[0x10] = metricsInner  // 0x1cdec8520
    // UNREAD 0x1cdec8528
    metrics[Offset_0x1e790f000_0x938] = Observation.Registrar()  // 0x1cdec8530
    vm[0x18] = metrics  // 0x1cdec8534
    let presentation = Presentation()  // 0x1cdec8550
    vm[0x20] = presentation  // 0x1cdec8554
    // UNREAD 0x1cdec855c
    let objAt28 = ClassAt_0x1cdee9f48()  // 0x1cdec8568
    objAt28[0x10] = 5  // 0x1cdec8574
    // UNREAD 0x1cdec857c
    objAt28[Offset_0x1e790f000_0x778] = Observation.Registrar()  // 0x1cdec8584
    vm[0x28] = objAt28  // 0x1cdec8588
    // UNREAD 0x1cdec8590
    let objAt30 = ClassAt_0x1cdeeebbc()  // 0x1cdec859c
    // UNREAD 0x1cdec85a8
    let slotAt6c8 = objAt30.address(Offset_0x1e790d000_0x6c8)  // 0x1cdec85ac
    // UNREAD 0x1cdec85b4
    let initialValueE = Value_0x1e0169000_0x458  // 0x1cdec85b8
    // UNREAD 0x1cdec85cc
    let type_0x1cdec85cc = call_0x1cdeb0b54(Ptr_0x1e790c208, Ptr_0x1ce215b70)  // 0x1cdec85d0
    slotAt6c8 = Published<type_0x1cdec85cc>(initialValue: initialValueE)  // 0x1cdec85dc
    vm[0x30] = objAt30  // 0x1cdec85e0
    // UNREAD 0x1cdec85e8
    let objAt38 = ClassAt_0x1cdee62dc()  // 0x1cdec85f4
    // UNREAD 0x1cdec8600
    let slotAtD90 = objAt38.address(Offset_0x1e7910000_0xd90)  // 0x1cdec8604
    var tempSp30 = zeroBytes(40)  // 0x1cdec8610
    var tempSp8 = Stack_0x1cdec8628  // 0x1cdec8628
    // UNREAD 0x1cdec8634
    call_0x1cdf257ac(tempSp30, tempSp8, Ptr_0x1e790c010, Ptr_0x1ce1f53e0)  // 0x1cdec8634
    // UNREAD 0x1cdec8640
    let type_0x1cdec8640 = call_0x1cdeb0b54(Ptr_0x1e790c010, Ptr_0x1ce1f53e0)  // 0x1cdec8644
    // UNREAD 0x1cdec8648
    let initialValueF = tempSp8  // 0x1cdec8648
    slotAtD90 = Published<type_0x1cdec8640>(initialValue: initialValueF)  // 0x1cdec8650
    // UNREAD 0x1cdec8660
    call_0x1cdebd834(tempSp30, Ptr_0x1e790c010, Ptr_0x1ce1f53e0)  // 0x1cdec8660
    vm[0x38] = objAt38  // 0x1cdec8664
    // UNREAD 0x1cdec866c
    let objAt40 = ClassAt_0x1cdee6518()  // 0x1cdec8678
    vm[0x40] = Init_0x1cdee05a8(objAt40)  // 0x1cdec8684
    // UNREAD 0x1cdec868c
    let objH = ClassAt_0x1cded00f8()  // 0x1cdec8698
    objH[0x10] = 0  // 0x1cdec86a0
    // UNREAD 0x1cdec86bc
    objH[0x18] = Word_0x1e7926888_0  // 0x1cdec86c0
    objH[0x20] = Word_0x1e7926888_8  // 0x1cdec86c0
    objH[0x28] = 0  // 0x1cdec86c4
    objH[0x30] = 0  // 0x1cdec86c4
    objH[0x38] = 0x2fe  // 0x1cdec86cc
    objH[0x3a] = 1  // 0x1cdec86d4
    // UNREAD 0x1cdec86dc
    objH[0x40] = call_0x1cdef0260(ClassRef_0x1cdec8510)  // 0x1cdec86e0
    vm[0x58] = objH  // 0x1cdec86e4
    // UNREAD 0x1cdec86ec
    let objI = ClassAt_0x1cdedd664()  // 0x1cdec86f8
    objI[0x10] = 0  // 0x1cdec8700
    // UNREAD 0x1cdec8708
    let slotAtE58 = objI.address(Offset_0x1e7910000_0xe58)  // 0x1cdec870c
    slotAtE58 = Observation.Registrar()  // 0x1cdec871c
    vm[0x60] = objI  // 0x1cdec8720
    // UNREAD 0x1cdec8728
    let objJ = ClassAt_0x1cdeee720()  // 0x1cdec8734
    vm[0x68] = Init_0x1cdee451c(objJ)  // 0x1cdec8740
    // UNREAD 0x1cdec8748
    let objK = ClassAt_0x1ce11a3d8()  // 0x1cdec8754
    objK[0x10] = 0  // 0x1cdec8758
    vm[0x80] = objK  // 0x1cdec875c
    // UNREAD 0x1cdec8764
}
func wave9_viewModelInitPartB_0x1cdec8770() {
    var obj20 = allocObject(x0, x1, x2) // 0x1cdec8774
    var field22 = obj20 + offset0578 // 0x1cdec8780
    // UNREAD 0x1cdec8788
    field22.storeEnumTagSinglePayload(tag: 1, emptyCases: 1, type: unreadType3) // 0x1cdec87b8
    obj20.storeByte(offset0628, w24) // 0x1cdec87c4
    obj20.storeWord(offset0568, 0) // 0x1cdec87d0
    obj20.registrar570 = Registrar() // 0x1cdec87e0
    self19.sub88 = obj20 // 0x1cdec87e4
    // UNREAD 0x1cdec87ec
    var obj2 = allocObject(x0, x1, x2) // 0x1cdec87fc
    obj2.u16at10 = 0 // 0x1cdec8800
    obj2.u8at12 = 0 // 0x1cdec8804
    var temp30: UInt8 = 0 // 0x1cdec8814
    // UNREAD 0x1cdec8818
    obj2.publishedFd8 = Published(initialValue: temp30) // 0x1cdec8824
    self19.sub90 = obj2 // 0x1cdec8828
    // UNREAD 0x1cdec8830
    var obj3 = allocObject(x0, x1, x2) // 0x1cdec8840
    obj3.fieldAt10 = x21 // 0x1cdec8844
    obj3.zeroAt18 = 0 // 0x1cdec884c
    obj3.zeroAt28 = 0 // 0x1cdec8850
    obj3.zeroAt38 = 0 // 0x1cdec8854
    var w22: UInt16 = 0x00ff // 0x1cdec8858
    obj3.u16at40 = w22 // 0x1cdec885c
    obj3.zeroAt48 = 0 // 0x1cdec8860
    obj3.zeroAt58 = 0 // 0x1cdec8864
    obj3.registrar9c0 = Registrar() // 0x1cdec8874
    self19.sub98 = obj3 // 0x1cdec8878
    // UNREAD 0x1cdec8880
    var obj4 = allocObject(x0, x1, x2) // 0x1cdec8890
    var field21 = obj4 + offsetOf0f28 // 0x1cdec889c
    field21.storeEnumTagSinglePayload(tag: 1, emptyCases: 1, type: AppIntentsEntityIdentifier) // 0x1cdec88d4
    obj4.registrarF20 = Registrar() // 0x1cdec88e4
    self19.subA0 = obj4 // 0x1cdec88e8
    // UNREAD 0x1cdec88fc
    var obj5 = allocObject(x0, x1, x2) // 0x1cdec8908
    var subject5 = PassthroughSubject(obj5) // 0x1cdec8910
    self19.subB8 = subject5 // 0x1cdec8914
    self19.u16atC0 = 0 // 0x1cdec8918
    var obj6 = allocObject(VolumeControlMetadata) // 0x1cdec892c
    // UNREAD 0x1cdec8934
    self19.subC8 = unreadVolumeControlInit // 0x1cdec8938
    var field68 = self19.field68 // 0x1cdec893c
    var x23 = field68.field78 // 0x1cdec8940
    self19.subB0 = x23 // 0x1cdec8944
    // UNREAD 0x1cdec894c
    var obj7 = allocObject(x0, x1, x2) // 0x1cdec8958
    obj7.zeroAt10 = 0 // 0x1cdec8964
    obj7.u16at30 = w22 // 0x1cdec8968
    obj7.zeroAt38 = 0 // 0x1cdec896c
    obj7.zeroAt48 = 0 // 0x1cdec8970
    obj7.u16at58 = w22 // 0x1cdec8974
    obj7.u8at5a = 0 // 0x1cdec8978
    obj7.u8at5d = 0 // 0x1cdec897c
    obj7.u16at5b = 2 // 0x1cdec8984
    obj7.registrar3a0 = Registrar() // 0x1cdec899c
    // UNREAD 0x1cdec89a4
    var obj8 = allocObject(x0, x1, x2) // 0x1cdec89b0
    // UNREAD 0x1cdec89b8
    var sub8 = unreadSub8Init // 0x1cdec89bc
    // UNREAD 0x1cdec89c4
    var obj9 = allocObject(x0, x1, x2) // 0x1cdec89d0
    // UNREAD 0x1cdec89d8
    var sub9 = unreadSub9Init // 0x1cdec89dc
    // UNREAD 0x1cdec89e4
    var obj10 = allocObject(x0, x1, x2) // 0x1cdec89f4
    // UNREAD 0x1cdec8a04
    var field24 = unreadCallResult // 0x1cdec8a08
    // UNREAD 0x1cdec8a14
    var designatedSelf = allocObject(x0, x1, x2) // 0x1cdec8a24
    // UNREAD 0x1cdec8a40
    self19.sub48 = sub8 // 0x1cdec8a54
    self19.sub50 = finalResult // 0x1cdec8a54
    self19.sub70 = obj7 // 0x1cdec8a58
    self19.sub78 = field24 // 0x1cdec8a58
    self19.subA8 = sub9 // 0x1cdec8a5c
    let lazyGlobal = swiftOnce(token: 0x1e7910a28, fn: 0x1cdeb1508) // 0x1cdec8a94
    return self19 // 0x1cdec8a60
}
func wave9_backgroundArtworkInitPartA_0x1cdf5ed04() {
    var arg0Kept = arg0 // 0x1cdf5ed34
    let arg1Kept = arg1 // 0x1cdf5ed30
    let arg2Kept = arg2 // 0x1cdf5ed2c
    let selfIsa = self.isa // 0x1cdf5ed38
    // UNREAD 0x1cdeb0b54
    // UNREAD 0x1e8d38a30
    let tmpBuf = stackBuffer(sizeFrom: globalObjectWord40) // 0x1cdf5eda0
    self.f0x10 = nil // 0x1cdf5edd4
    self.f0x20 = nil // 0x1cdf5edd8
    weakInitUnknownObject(&self.f0x18, nil) // 0x1cdf5ede4
    self.f0x98 = nil // 0x1cdf5ede8
    // UNREAD 0x1e0169458
    self.f0xa0 = globalObject0458 // 0x1cdf5edf8
    self.zero16(at: 0x28) // 0x1cdf5ee00
    self.zero16(at: 0x38) // 0x1cdf5ee04
    self.zero16(at: 0x48) // 0x1cdf5ee08
    self.zero16(at: 0x58) // 0x1cdf5ee0c
    self.zero16(at: 0x68) // 0x1cdf5ee10
    self.zero16(at: 0x78) // 0x1cdf5ee14
    self.zero16(at: 0x81) // 0x1cdf5ee18
    // UNREAD 0x1d0143960
    // UNREAD 0x1e635f528
    let weakSelfBox = swift_allocObject(0x1ee69f470, 0x18, 7) // 0x1cdf5ee3c
    weakInit(&weakSelfBox.f0x10, self) // 0x1cdf5ee48
    // UNREAD 0x1d013dba0
    let mainActorMeta = metadataAccessor0(0) // 0x1cdf5ee54
    // UNREAD 0x1d013db90
    let mainActor = MainActor.shared // 0x1cdf5ee74
    let ctxA = swift_allocObject(0x1ee69f4e8, 0x48, 7) // 0x1cdf5ee8c
    // UNREAD 0x1e0169c68
    let globalC68 = loadGlobal0c68() // 0x1cdf5ee98
    ctxA.f0x10 = mainActor // 0x1cdf5ee9c
    ctxA.f0x18 = globalC68 // 0x1cdf5ee9c
    ctxA.f0x20 = arg0Kept // 0x1cdf5eea0
    ctxA.f0x28 = arg1Kept // 0x1cdf5eea0
    ctxA.f0x30 = arg2Kept // 0x1cdf5eea4
    ctxA.f0x38 = weakSelfBox // 0x1cdf5eea4
    ctxA.f0x40 = selfIsa // 0x1cdf5eeb0
    swift_beginAccess(&self.f0xa0, accessBuf, 0x21, nil) // 0x1cdf5eec8
    // UNREAD 0x1d013dbc0
    let t = protocolMetadata0() // 0x1cdf5eed4
    let wt = witnessTableOf(t) // 0x1cdf5eefc
    // UNREAD 0x1cdf5ef24
    let taskBody = swift_allocObject(0x1ee69f510, 0x30, 7) // 0x1cdf5ef38
    taskBody.f0x10 = mainActor // 0x1cdf5ef40
    taskBody.f0x18 = globalC68 // 0x1cdf5ef40
    // UNREAD 0x1ce1ee918
    taskBody.f0x20 = closureFn918 // 0x1cdf5ef54
    taskBody.f0x28 = ctxA // 0x1cdf5ef54
    // UNREAD 0x1cdf5ef78
    let r20 = witnessResult30 // 0x1cdf5ef7c
    var executorRef = nil // 0x1cdf5ef94
    var executorWitness = nil // 0x1cdf5ef94
    var taskFlags = 0 // 0x1cdf5ef94
    if r20 == 1 { // 0x1cdf5ef90
        taskFlags = 0x1c00 // 0x1cdf5ef94
    } else {
        executorRef = tmpBuf // 0x1cdf5efd8
        // UNREAD 0x1d013dbb0
        taskFlags = 0x1c00 | (rawValue0 & 0xff) // 0x1cdf5efe4
    }
    if mainActor != nil { // 0x1cdf5ef98
        let mainActorType = swift_getObjectType(mainActor) // 0x1cdf5ef9c
        // UNREAD 0x1d013dae0
        (executorRef, executorWitness) = unownedExecutor(mainActorType, globalC68, mainActor) // 0x1cdf5efc4
    } else {
        executorRef = nil // 0x1cdf5efec
        executorWitness = nil // 0x1cdf5eff0
    }
    let op = swift_allocObject(0x1ee69f538, 0x20, 7) // 0x1cdf5f00c
    // UNREAD 0x1ce1ee920
    op.f0x10 = closureFn920 // 0x1cdf5f024
    op.f0x18 = taskBody // 0x1cdf5f024
    // UNREAD 0x1cdf5f040
}
func wave9_backgroundArtworkInitPartB_0x1cdf5f030() {
    func partD(x19: inout UInt, x20: inout UInt, x22: inout UInt, x24: inout UInt, x25: inout UInt, x26: inout UInt, x27: inout UInt, fp: inout [Int: UInt], FP: UInt) -> UInt { // 0x1cdf5f030
    fp[-0x90] = 0 // 0x1cdf5f030
    fp[-0x88] = 0 // 0x1cdf5f030
    var x1: UInt = FP - 0x90 // 0x1cdf5f034
    fp[-0x80] = x20 // 0x1cdf5f038
    fp[-0x78] = x26 // 0x1cdf5f038
    x8 = 0x1e0169000 // 0x1cdf5f044
    x8 = ld(x8 + 0x430) // 0x1cdf5f048
    x16 = 0x1ce1ee000 // 0x1cdf5f04c
    x16 = x16 + 0x928 // 0x1cdf5f050
    x17 = 0x720f // 0x1cdf5f054
    x16 = pacda(x16, x17) // 0x1cdf5f058
    x3 = x16 // 0x1cdf5f05c
    x2 = x8 + 8 // 0x1cdf5f060
    x0 = x22 // 0x1cdf5f064
    x0 = swift_task_create(x0, x1, x2, x3) // 0x1cdf5f068
    x21 = x0 // 0x1cdf5f06c
    x1 = 0x1e7913000 // 0x1cdf5f070
    x1 = x1 + 0x7e0 // 0x1cdf5f074
    x2 = 0x1ce1f3000 // 0x1cdf5f078
    x2 = x2 + 0xfb0 // 0x1cdf5f07c
    x0 = x27 // 0x1cdf5f080
    // UNREAD 0x1cdebd834
    x27 = AnyCancellableMetadata // 0x1cdf5f090
    w1 = ldw(x27 + 0x30) // 0x1cdf5f094
    w2 = ldh(x27 + 0x34) // 0x1cdf5f098
    x0 = swift_allocObject(x27, w1, w2) // 0x1cdf5f09c
    x20 = x0 // 0x1cdf5f0a0
    x16 = 0x1cdf5f000 // 0x1cdf5f0a8
    x16 = x16 + 0x538 // 0x1cdf5f0ac
    x17 = 0xf08 // 0x1cdf5f0b0
    x16 = pacia(x16, x17) // 0x1cdf5f0b4
    x0 = x16 // 0x1cdf5f0b8
    x1 = x21 // 0x1cdf5f0bc
    x0 = AnyCancellable_init(x0, x1) // 0x1cdf5f0c0
    // UNREAD 0x1cdf5f538
    x1 = x0 // 0x1cdf5f0c4
    x0 = FP - 0x98 // 0x1cdf5f0c8
    x22 = fp[-0xc0] // 0x1cdf5f0cc
    x20 = x22 // 0x1cdf5f0d0
    // UNREAD 0x1ce074d08
    x0 = FP - 0x70 // 0x1cdf5f0e8
    swift_endAccess(x0) // 0x1cdf5f0ec
    x0 = 0x1ee69f000 // 0x1cdf5f0f8
    x0 = x0 + 0x470 // 0x1cdf5f0fc
    w1 = 0x18 // 0x1cdf5f100
    w2 = 7 // 0x1cdf5f104
    x0 = swift_allocObject(x0, w1, w2) // 0x1cdf5f108
    x26 = x0 // 0x1cdf5f10c
    x0 = x26 + 0x10 // 0x1cdf5f110
    x1 = x19 // 0x1cdf5f114
    swift_weakInit(x0, x1) // 0x1cdf5f118
    x20 = fp[-0xd0] // 0x1cdf5f124
    x0 = MainActor_shared() // 0x1cdf5f128
    x21 = x0 // 0x1cdf5f12c
    x0 = 0x1ee69f000 // 0x1cdf5f130
    x0 = x0 + 0x560 // 0x1cdf5f134
    w1 = 0x28 // 0x1cdf5f138
    w2 = 7 // 0x1cdf5f13c
    x0 = swift_allocObject(x0, w1, w2) // 0x1cdf5f140
    x23 = x0 // 0x1cdf5f144
    st(x21, x23 + 0x10) // 0x1cdf5f148
    x20 = 0x1e0169000 // 0x1cdf5f14c
    x20 = ld(x20 + 0xc68) // 0x1cdf5f150
    st(x20, x23 + 0x18) // 0x1cdf5f154
    st(x26, x23 + 0x20) // 0x1cdf5f154
    fp[-0xd0] = x26 // 0x1cdf5f158
    x1 = FP - 0x70 // 0x1cdf5f15c
    x0 = x22 // 0x1cdf5f160
    w2 = 0x21 // 0x1cdf5f164
    x3 = 0 // 0x1cdf5f168
    swift_beginAccess(x0, x1, w2, x3) // 0x1cdf5f16c
    x28 = fp[-0xc8] // 0x1cdf5f170
    x0 = x28 // 0x1cdf5f174
    w1 = 1 // 0x1cdf5f178
    w2 = 1 // 0x1cdf5f17c
    x26 = fp[-0xd8] // 0x1cdf5f180
    x3 = x26 // 0x1cdf5f184
    x8 = fp[-0xe8] // 0x1cdf5f188
    // UNREAD 0x1cdf5f18c
    x0 = 0x1ee69f000 // 0x1cdf5f190
    x0 = x0 + 0x588 // 0x1cdf5f194
    w1 = 0x30 // 0x1cdf5f198
    w2 = 7 // 0x1cdf5f19c
    x0 = swift_allocObject(x0, w1, w2) // 0x1cdf5f1a0
    x22 = x0 // 0x1cdf5f1a4
    st(x21, x22 + 0x10) // 0x1cdf5f1a8
    st(x20, x22 + 0x18) // 0x1cdf5f1a8
    x16 = 0x1ce1ee000 // 0x1cdf5f1ac
    x16 = x16 + 0x938 // 0x1cdf5f1b0
    x17 = 0xf08 // 0x1cdf5f1b4
    x16 = pacda(x16, x17) // 0x1cdf5f1b8
    st(x16, x22 + 0x20) // 0x1cdf5f1bc
    st(x23, x22 + 0x28) // 0x1cdf5f1bc
    // UNREAD 0x1ce1ee938
    x0 = x28 // 0x1cdf5f1c0
    w1 = 1 // 0x1cdf5f1c4
    x2 = x26 // 0x1cdf5f1c8
    x8 = fp[-0xf0] // 0x1cdf5f1cc
    // UNREAD 0x1cdf5f1d0
    x20 = x0 // 0x1cdf5f1d4
    if w20 == 1 { // 0x1cdf5f1e4
    w24 = 0x1c00 // 0x1cdf5f1ec
    } else { // 0x1cdf5f230
    x20 = x28 // 0x1cdf5f230
    // UNREAD 0x1d013dbb0
    w24 = 0x1c00 // 0x1cdf5f238
    x24 = (x24 & ~0xff) | (x0 & 0xff) // 0x1cdf5f23c
    } // 0x1cdf5f240
    if x21 != 0 { // 0x1cdf5f1f0
    x0 = x21 // 0x1cdf5f1f4
    x0 = swift_getObjectType(x0) // 0x1cdf5f1f8
    x25 = x0 // 0x1cdf5f1fc
    x0 = x21 // 0x1cdf5f200
    x1 = 0x1e0169000 // 0x1cdf5f208
    x1 = ld(x1 + 0xc68) // 0x1cdf5f20c
    x20 = x21 // 0x1cdf5f210
    x0 = x25 // 0x1cdf5f214
    // UNREAD 0x1d013dae0
    x20 = x0 // 0x1cdf5f21c
    x25 = x1 // 0x1cdf5f220
    } else { // 0x1cdf5f244
    x20 = 0 // 0x1cdf5f244
    x25 = 0 // 0x1cdf5f248
    } // 0x1cdf5f24c
    x0 = 0x1ee69f000 // 0x1cdf5f24c
    x0 = x0 + 0x5b0 // 0x1cdf5f250
    w1 = 0x20 // 0x1cdf5f254
    w2 = 7 // 0x1cdf5f258
    x0 = swift_allocObject(x0, w1, w2) // 0x1cdf5f25c
    x4 = x0 // 0x1cdf5f260
    x16 = 0x1ce1ee000 // 0x1cdf5f264
    x16 = x16 + 0x940 // 0x1cdf5f268
    x17 = 0x720f // 0x1cdf5f26c
    x16 = pacda(x16, x17) // 0x1cdf5f270
    st(x16, x4 + 0x10) // 0x1cdf5f274
    st(x22, x4 + 0x18) // 0x1cdf5f274
    // UNREAD 0x1ce1ee940
    x8 = x25 | x20 // 0x1cdf5f278
    if x8 != 0 { // 0x1cdf5f27c
    fp[-0xb8] = 0 // 0x1cdf5f280
    fp[-0xb0] = 0 // 0x1cdf5f280
    x1 = FP - 0xb8 // 0x1cdf5f284
    fp[-0xa8] = x20 // 0x1cdf5f288
    fp[-0xa0] = x25 // 0x1cdf5f288
    } else { // 0x1cdf5f290
    x1 = 0 // 0x1cdf5f290
    } // 0x1cdf5f294
    x16 = 0x1ce1ee000 // 0x1cdf5f294
    x16 = x16 + 0x948 // 0x1cdf5f298
    x17 = 0x720f // 0x1cdf5f29c
    x16 = pacda(x16, x17) // 0x1cdf5f2a0
    x3 = x16 // 0x1cdf5f2a4
    x8 = 0x1e0169000 // 0x1cdf5f2a8
    x8 = ld(x8 + 0x430) // 0x1cdf5f2ac
    x2 = x8 + 8 // 0x1cdf5f2b0
    x0 = x24 // 0x1cdf5f2b4
    // UNREAD 0x1ce1ee948
    x0 = swift_task_create(x0, x1, x2, x3) // 0x1cdf5f2b8
    x21 = x0 // 0x1cdf5f2bc
    x1 = 0x1e7913000 // 0x1cdf5f2c0
    x1 = x1 + 0x7e0 // 0x1cdf5f2c4
    x2 = 0x1ce1f3000 // 0x1cdf5f2c8
    x2 = x2 + 0xfb0 // 0x1cdf5f2cc
    x0 = x28 // 0x1cdf5f2d0
    // UNREAD 0x1cdebd834
    w1 = ldw(x27 + 0x30) // 0x1cdf5f2d8
    w2 = ldh(x27 + 0x34) // 0x1cdf5f2dc
    x0 = x27 // 0x1cdf5f2e0
    x0 = swift_allocObject(x0, w1, w2) // 0x1cdf5f2e4
    x20 = x0 // 0x1cdf5f2e8
    x16 = 0x1cdf5f000 // 0x1cdf5f2f0
    x16 = x16 + 0xb44 // 0x1cdf5f2f4
    x17 = 0xf08 // 0x1cdf5f2f8
    x16 = pacia(x16, x17) // 0x1cdf5f2fc
    x0 = x16 // 0x1cdf5f300
    x1 = x21 // 0x1cdf5f304
    x0 = AnyCancellable_init(x0, x1) // 0x1cdf5f308
    // UNREAD 0x1cdf5fb44
    x1 = x0 // 0x1cdf5f30c
    x0 = FP - 0x98 // 0x1cdf5f310
    x20 = fp[-0xc0] // 0x1cdf5f314
    // UNREAD 0x1ce074d08
    x0 = FP - 0x70 // 0x1cdf5f32c
    swift_endAccess(x0) // 0x1cdf5f330
    return x19 // 0x1cdf5f33c
    } // 0x1cdf5f358
}
final class Wave9_volumeControlInit_0x1ce13e9d4 {
    //   +0x10: pointer-size, initial 0 // 0x1ce13e9e8
    //   +0x18: Bool, initial true // 0x1ce13e9f0
    //   +0x20: reference to the object allocated at 0x1ce13ea04 (x19), initial that object // 0x1ce13ea2c
    //   +UNREAD 0x1ce13ea30: Observation.Registrar, initial Registrar() // 0x1ce13ea3c
    init() {
        self.p10 = 0
        self.p18 = true
        // 0x1ce13e9fc: w1 = metadata[+0x30] (instance size) // 0x1ce13e9fc
        // 0x1ce13ea00: w2 = metadata[+0x34] (alignment mask) // 0x1ce13ea00
        // UNREAD 0x1ce13ea04: bl swift_allocObject(metadata, w1, w2) -> x0 = new object, kept as x19 // 0x1ce13ea04
        //   +0x10: Bool, initial false // 0x1ce13ea0c
        //   +0x18: pointer-size, initial 0 // 0x1ce13ea10
        //   +0x20: UInt16, initial 1 // 0x1ce13ea14
        //   +0x22: Bool, initial false // 0x1ce13ea18
        //   +UNREAD 0x1ce13ea20 offset: Observation.Registrar (offset loaded from 0x1e7910000+0x8d8), initial Registrar() via bl 0x1d0143960 // 0x1ce13ea28
        // UNREAD 0x1ce13ea28: bl 0x1d0143960 (Observation.Registrar.init, sret x8 = x19 + offset) // 0x1ce13ea28
        self.p20 = x19
        // UNREAD 0x1ce13ea3c: bl 0x1d0143960 (Observation.Registrar.init, sret x8 = self + offset) // 0x1ce13ea3c
        self.observationRegistrar = Observation.Registrar() // 0x1ce13ea3c
        // 0x1ce13ea40: x0 = self (return value) // 0x1ce13ea40
    }

    init() {
        // UNREAD 0x1ce11a3e4: adrp+add -> class reference at 0x1e790fdf0 (name not in .s) // 0x1ce11a3e4
        // UNREAD 0x1ce11a3ec: bl objc_opt_self(classRef) -> result in x0, returned as-is // 0x1ce11a3ec
        // 0x1ce11a3f0: x1 = 0 (scratch, not returned) // 0x1ce11a3f0
    }
}
final class Wave9_timeControlInit_0x1cdee451c {
    init() { // 0x1cdee451c
        let x19 = self // 0x1cdee4530
        self.field0x10 = false
        let q0: (UInt64, UInt64) = (0, 0) // 0x1cdee4538
        self.field0x18 = q0
        self.field0x28 = q0
        self.field0x38 = q0
        self.field0x48 = 2
        self.field0x50 = 0
        self.field0x58 = true
        let obj60 = swiftAllocObject(meta60) // 0x1cdee456c
        self.field0x60 = obj60
        self.field0x68 = unread_1cdee4588
        self.field0x70 = PassthroughSubject() // 0x1cdee45d4
        self.field0x78 = PassthroughSubject() // 0x1cdee4600
        let obj80 = swiftAllocObject(meta80) // 0x1cdee4618
        let g0 = 0x1e790dbf0
        let g0b = 0x1e790dbf8
        obj80.field0x10 = g0 // 0x1cdee463c
        obj80.field0x18 = g0b // 0x1cdee4640
        obj80.field0x20 = 0 // 0x1cdee4644
        obj80.field0x28 = true // 0x1cdee4648
        obj80.field0x30 = 0 // 0x1cdee464c
        obj80.field0x38 = 0 // 0x1cdee464c
        obj80.field0x40 = true // 0x1cdee4650
        let ref48 = 0x1e0169458
        obj80.field0x48 = ref48 // 0x1cdee465c
        obj80.field0x50 = 0 // 0x1cdee465c
        let x21 = obj80 + fieldOffset_0x1e790fa38
        obj80.registrar = Observation.Registrar() // 0x1cdee4674
        self.field0x80 = obj80 // 0x1cdee4678
        self.field0x88 = 0 // 0x1cdee4678
        self.field0x90 = PassthroughSubject() // 0x1cdee46a4
        let x8 = self + fieldOffset_0x1e7910c98
        self.registrar = Observation.Registrar() // 0x1cdee46b4
        return self // 0x1cdee46b8
    }
}
func wave9_windowPropertiesInit_0x1cdff2790() {
    final class SubObject1cdff2790 { // 0x1cdff2790
        var f_0x10: Bool
        var f_0x11: Bool
        var f_0x18: (UInt64, UInt64)
        var f_0x28: (UInt64, UInt64)
        var f_0x38: UInt64
        var f_0x40: UInt64
        var f_0x48: UInt8
        var f_0x50: (UInt64, UInt64)
        var f_dyn248: UserInterfaceSizeClass?
        var f_dyn250: Bool
        var f_dyn258: UInt64
        var f_dyn260_0x00: (UInt64, UInt64)
        var f_dyn260_0x10: UInt64
        var f_dyn260_0x18: (UInt64, UInt64)
        var f_dyn260_0x28: (UInt64, UInt64)
        var f_dyn260_0x38: UInt8
        var f_dyn320: AnyObject
        var f_dyn7b0: ObservationRegistrar

        init() { // 0x1cdff2790
            f_0x10 = false // 0x1cdff27ac
            f_0x11 = false // 0x1cdff27ac
            f_0x18 = (UInt64(0), UInt64(0)) // 0x1cdff27b4
            f_0x28 = (UInt64(0), UInt64(0)) // 0x1cdff27b8
            f_0x38 = UInt64(0) // 0x1cdff27c0
            f_0x40 = UInt64(0x3ff0000000000000) // 0x1cdff27c0
            f_0x48 = UInt8(0) // 0x1cdff27c4
            f_0x50 = (UInt64(0), UInt64(0)) // 0x1cdff27c8
            _ = UserInterfaceSizeClass.self // 0x1cdff27dc
            f_dyn250 = false // 0x1cdff2818
            f_dyn258 = UInt64(0) // 0x1cdff2824
            f_dyn260_0x00 = (UInt64(0), UInt64(0)) // 0x1cdff2834
            let v500 = UInt64(0x500) // 0x1cdff2838
            f_dyn260_0x10 = v500 // 0x1cdff283c
            f_dyn260_0x18 = (UInt64(0), UInt64(0)) // 0x1cdff2844
            f_dyn260_0x28 = (UInt64(0), UInt64(0)) // 0x1cdff2848
            f_dyn260_0x38 = UInt8(0) // 0x1cdff284c
            var tmp_0x00: (UInt64, UInt64) = (UInt64(0), UInt64(0)) // 0x1cdff2858
            var tmp_0x10 = UInt64(0x500) // 0x1cdff285c
            var tmp_0x18: (UInt64, UInt64) = (UInt64(0), UInt64(0)) // 0x1cdff2860
            var tmp_0x28: (UInt64, UInt64) = (UInt64(0), UInt64(0)) // 0x1cdff2864
            var tmp_0x38 = UInt8(0) // 0x1cdff2868
            let size = returnedMetadataSize // 0x1cdff2880
            let alignMask = returnedMetadataAlignMask // 0x1cdff2884
            let allocated = swift_allocObject(returnedMetadata, size, alignMask) // 0x1cdff2888
            f_dyn320 = publisherFromCall // 0x1cdff2898
            f_dyn7b0 = ObservationRegistrar() // 0x1cdff28a8
            return // 0x1cdff28ac
        }
    }
}
#endif

#if MCUI_NEEDS_MCUI
extension MCUI {
    // 0x1ce24d7c4
    enum NowPlayingTimeControlMarkerKind: Hashable { case fixed, significantPlaybackPosition }
}

extension MCUI.NPVM {
    // 0x1ce248078
    enum PlayheadControlAction {
        case seekTo(Double)
        case markerTapped(kind: MCUI.NowPlayingTimeControlMarkerKind, position: Double)
        case leadingAccessoryTapped
        case trailingAccessoryTapped
    }
}
#endif
