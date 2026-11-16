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
    enum MiniPlayerMetadataContentState { case empty, loading, populated }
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
    enum CenterTransportButtonState { case play, pause, stop }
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

    // 0x1ce238bbc enum DeviceMetrics.SizeClass (field-record order)
    enum DeviceMetricsSizeClass { case class1, class2, class3, class4, class5, class6, class7, class8, class9 }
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

// ===== PublishedOnChange (struct 0x1ce24a0e8, MediaCoreUI's own; fields: value) + PrimaryMetadata (0x1ce23a0d8)
extension MCUI {
    /// 0x1ce24a0e8. wrappedValue get/set are Apple's assertionFailure("Fatal error", PublishedOnChange.swift:43/44) (0x1ce16490c/0x1ce164958);
    /// the live path is `_enclosingInstance` (get 0x1ce1641d4, set 0x1ce1643a4): the setter reads the old value, and only when `old != new`
    /// sends `objectWillChange` (dynamicCast to ObservableObjectPublisher, .send()), then writes the storage keypath.
    @propertyWrapper struct PublishedOnChange<Value: Equatable> {
        var value: Value                                                     // 0x1ce1649ac init(wrappedValue:)
        init(wrappedValue: Value) { value = wrappedValue }
        var wrappedValue: Value {
            get { fatalError("PublishedOnChange.swift:43") }                // Apple: assertionFailure + trap, literal
            set { fatalError("PublishedOnChange.swift:44") }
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
        var safeAreaInsets: EdgeInsets = EdgeInsets()                           // +0x20..0x3f zero
        var displayScale: CGFloat = 1                                           // +0x40 = 0x3ff0000000000000
        var miniPlayerPosition: MCUI.NowPlayingMiniPlayerPosition = .regular    // +0x48 strb wzr
        var miniPlayerContainerSize: CGSize = .zero                             // +0x50 stp xzr,xzr
        var miniPlayerHorizontalSizeClass: UserInterfaceSizeClass? = nil        // storeEnumTagSinglePayload(1, 1) = nil
        var isFullscreen: Bool = false                                          // strb wzr
        var toolbarHeight: CGFloat = 0                                          // str xzr
        // deviceMetrics value = zeroed block with +0x11 = 5 = Optional<DeviceMetrics>.nil (Layout? has 4 cases; 5 is the outer extra inhabitant)
        var deviceMetrics: DeviceMetrics? = nil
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
