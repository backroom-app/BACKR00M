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
    enum SubtitleStyle { case text, menu }
    // 0x1ce23ea88 enum HostedContent.ContentSelectionReason
    enum HostedContentSelectionReason { case explicit, layoutDependent }
    // 0x1ce23a7c8 enum Metrics.Event
    enum MetricsEvent { case toggle }
    // 0x1ce23a3d8 enum MiniPlayerMetadata.ContentState
    enum MiniPlayerMetadataContentState { case empty, loading, populated }
    // 0x1ce23a244 enum MiniPlayerSubtitle.CopyField
    enum MiniPlayerSubtitleCopyField { case primaryEyebrow, primarySubtitle }
    // 0x1ce23a384 enum MiniPlayerTitle.CopyField.Value ; 0x1ce23a20c struct MiniPlayerTitle.CopyField{value}
    enum MiniPlayerTitleCopyFieldValue { case primaryTitle }
    struct MiniPlayerTitleCopyField { var value: MiniPlayerTitleCopyFieldValue }
    // 0x1ce23a3a0 enum MiniPlayerTitle.Value ; 0x1ce23a1f0 struct MiniPlayerTitle{value}
    enum MiniPlayerTitleValue { case text(String), copy(MiniPlayerTitleCopyFieldValue) }
    struct MiniPlayerTitle { var value: MiniPlayerTitleValue }
    // 0x1ce23a368 MiniPlayerSubtitle.Value {text:String; customView:NowPlayingLookupID; copy:CopyField} -> needs NowPlayingLookupID (other file)
    // 0x1ce23a34c MiniPlayerSubtitle.Value.Resolved {text:String; customView:NowPlayingLookupID} -> needs NowPlayingLookupID
    // 0x1ce23a228 struct MiniPlayerSubtitle { value: MiniPlayerSubtitle.Value }  -> needs the above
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
    enum CenterTransportButtonState { case play, pause, stop }
    // 0x1ce249d1c Leading / 0x1ce249d38 TrailingTransportButtonConfiguration { image: TransportButtonImage } -> needs TransportButtonImage (other file)
    // 0x1ce248040 struct DurationSnapshot
    struct DurationSnapshot {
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
    enum LifecycleTransitionPhase {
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
    enum PlayerStyle { case mini, fullScreen }
    // 0x1ce238640 enum PresentationStyle
    enum PresentationStyle { case sheet, morphWithArtworkTranslation }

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
    @Observable final class Lifecycle {
        var transitionPhase: LifecycleTransitionPhase = .collapsed   // +0x10 = 5 (collapsed); +registrar
    }

    // NowPlayingArtworkTreatment protocol: the four conformance records in allconf.txt list NO witnesses
    // (Standard/BackgroundStatic/MPCVideoOutput/PlaybackSourceVideo), so it is declared without requirements.
    // INCOMPLETE, NEXT JOB: Apple's declaration (protocol descriptor 0x1ce23ce3c: 1 signature requirement, 2 requirements):
    //   protocol NowPlayingArtworkTreatment: Equatable {                           // base Equatable: PSQTb 0x1ce23ce60
    //       func placements(for: DeviceMetrics) -> Set<NowPlayingArtwork.Placement> // requirement Tq 0x1ce23ce68
    //   }
    // Needs DeviceMetrics + every conformer's placements witness read first; until then this empty stand-in only keeps the file compiling.
    protocol NowPlayingArtworkTreatment {}

    // 0x1ce23cea0 struct NowPlayingStandardArtworkTreatment (fields read; Equatable conformance unread, not declared)
    struct NowPlayingStandardArtworkTreatment: NowPlayingArtworkTreatment {
        var primaryArtwork: MCUI.NowPlayingLookupID?
        var miniPlayerArtwork: MCUI.NowPlayingLookupID?
        var metadataArtwork: MCUI.NowPlayingLookupID?
        var primaryArtworkIdealAspectRatio: CGFloat
    }

    // 0x1ce23f2f4 class Artwork, @Observable. init = 0x1cdedffa4 (called from NowPlayingViewModel.init 0x1cdec89b8)
    @Observable final class Artwork {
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
