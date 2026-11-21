
import SwiftUI
import Combine
import Observation


extension MCUI {

enum NPVM {
    // 0x1ce239234
    struct MetadataButtonAction {
        // 0x1ce239250
        enum Source { case title, subtitle }
        var source: Source?
        var sourceFrameInWindow: CGRect?
    }
    // 0x1ce23a0bc
    enum SubtitleStyle: Equatable { case text, menu }
    // 0x1ce23ea88
    enum HostedContentSelectionReason { case explicit, layoutDependent }
    // 0x1ce23a7c8
    enum MetricsEvent: Hashable { case toggle }
    // 0x1ce23a3d8
    enum MiniPlayerMetadataContentState: Hashable { case empty, loading, populated }
    // 0x1ce23a244
    enum MiniPlayerSubtitleCopyField: Hashable { case primaryEyebrow, primarySubtitle }   // 0x1cdf37604
    // 0x1ce23a384, 0x1ce23a20c
    enum MiniPlayerTitleCopyFieldValue { case primaryTitle }
    struct MiniPlayerTitleCopyField { var value: MiniPlayerTitleCopyFieldValue }
    // 0x1ce23a3a0, 0x1ce23a1f0
    enum MiniPlayerTitleValue { case text(String), copy(MiniPlayerTitleCopyFieldValue) }
    struct MiniPlayerTitle { var value: MiniPlayerTitleValue }
    // 0x1ce23a368, 0x1cdf7b368
    enum MiniPlayerSubtitleValue: Equatable { case text(String), customView(NowPlayingLookupID), copy(MiniPlayerSubtitleCopyField) }
    // 0x1ce23a34c, 0x1cdf7b364
    enum MiniPlayerSubtitleValueResolved: Equatable { case text(String), customView(NowPlayingLookupID) }
    // 0x1ce23a228, 0x1cdf7b3e8
    struct MiniPlayerSubtitle: Equatable { var value: MiniPlayerSubtitleValue }
    // 0x1ce23a3bc, 0x1ce23a1d4
    // 0x1ce23ea6c
    // 0x1ce23f9e8
    enum RelativePlayheadPosition { case inSection(index: Int), betweenSections(playedSectionCount: Int) }
    // 0x1ce240424
    enum TransportButtonAction { case tap, holdBegin, holdEnd }
    // 0x1ce24057c, 0x1ce240560
    struct TransportControlsAvailabilityFlags { var leading: Bool; var center: Bool; var trailing: Bool }
    struct TransportControlsAvailability { var override: TransportControlsAvailabilityFlags? }
    // 0x1ce249d70
    enum CenterTransportButtonState: String, Hashable { case play, pause, stop }
    // 0x1ce249d1c, 0x1ce249d38
    // 0x1ce248040
    struct DurationSnapshot: Equatable {   // 0x1ce132d3c
        var elapsedDuration: Double
        var duration: Double
        var bufferedDuration: Double?
        var snapshotTime: Double
        var rate: Double
        var isLoading: Bool
    }
    // 0x1ce24805c
    enum TimeControlAction { case seekTo(Double) }
    // 0x1ce248078
    // 0x1ce248928, 0x1ce24890c
    struct VolumeValue { var _value: Float }
    enum VolumeControlAction { case valueChanged(VolumeValue), editingBegan, editingEnded }
    // 0x1ce24b7f4
    enum TransitionDestination { case fullScreenPlayer(animated: Bool), miniPlayer(animated: Bool) }
    // 0x1ce24b810
    enum LifecycleTransitionPhase: String, Hashable {
        case expanding, expandingAfterCancelledDismissal, expanded, dismissingInteractively, collapsing, collapsed
    }
    // 0x1ce239954
    struct BackgroundArtworkViewGeometry {
        var size: CGSize
        var displayScale: CGFloat
        var safeAreaInsets: EdgeInsets
        var layoutMargins: EdgeInsets
    }
    // 0x1ce239938
    enum BackgroundArtworkVariant {
        case regular(metadataTopY: CGFloat), regularExtendedWithHostedContent(metadataTopY: CGFloat), compact, compactLandscape
    }
    // 0x1ce23991c
    struct BackgroundArtworkSnapshotInputs {
        var image: UIImage
        var viewGeometry: BackgroundArtworkViewGeometry
        var variant: BackgroundArtworkVariant
    }
    // UNREAD 0x1ce247f80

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
        trackSections = TrackSections() // 0x1cdec8830
        appIntents = AppIntents() // 0x1cdec88a4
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
        // 0x1cdec8a40
        #endif
    }
}
}

// 0x1ce238530
// 0x1ce238640
// 0x1ce23f9a0
// 0x1ce247f38
// 0x1ce247ba8

// 0x1ce24b440
// UNREAD 0x1ce24b440


// 0x1ce2398a8
// 0x1ce23a0d8
// 0x1ce23a260
// 0x1ce23a750
// 0x1ce23de30
// 0x1ce23e858
// 0x1ce23f2f4
// 0x1ce23f958
// 0x1ce2403dc
// 0x1ce2437e8
// 0x1ce244450
// 0x1ce247230
// 0x1ce247ef0
// 0x1ce247fbc
// 0x1ce248874
// 0x1ce2499d0
// 0x1ce24b2d8
// 0x1ce24b694
// 0x1ce24b70c
// 0x1ce24d77c

}

extension MCUI.NPVM {
    // 0x1ce238530
    enum PlayerStyle: Hashable { case mini, fullScreen }
    // 0x1ce238640
    enum PresentationStyle: Hashable { case sheet, morphWithArtworkTranslation }

    // 0x1ce23854c, 0x1cdee7020, 0x1cdec849c
    @Observable final class Presentation {
        var hasBeenPresented: Bool
        var isMiniPlayerInstalled: Bool
        var playerStyle: PlayerStyle
        @ObservationIgnored let playerStyleSubject: PassthroughSubject<PlayerStyle, Never>
        var isEnabled: Bool
        var overrideIcon: String?
        var primaryActionHandler: (@MainActor () -> Void)?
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

    // 0x1ce24b5ec, 0x1cdec8570
    @Observable final class Lifecycle: ObservableObject {
        @ObservationIgnored var transitionPhase: LifecycleTransitionPhase = .collapsed

        // 0x1ce18f6c8
        func fn_1ce18f6c8(_ newValue: LifecycleTransitionPhase) {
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

    // 0x1ce238bbc
    enum DeviceMetricsSizeClass: Hashable { case class1, class2, class3, class4, class5, class6, class7, class8, class9 }
    // 0x1ce238b84
    // 0x1ce237778
    struct DeviceMetrics {
        var size: CGSize?
        var layout: MCUI.DeviceMetricsLayout?
        var layoutMargins: EdgeInsets
        var sizeClass: DeviceMetricsSizeClass?
    }
    // 0x1ce23ce3c, 0x1ce23ce60
    // 0x1ce23ce68, 0x1ce23f478
    protocol NowPlayingArtworkTreatment: Equatable {
        func placements(for deviceMetrics: DeviceMetrics) -> Set<MCUI.ArtworkPlacement>
    }

    // 0x1ce23cea0, 0x1cdfcc190, 0x1cded649c
    struct NowPlayingStandardArtworkTreatment: NowPlayingArtworkTreatment {
        var primaryArtwork: MCUI.NowPlayingLookupID?
        var miniPlayerArtwork: MCUI.NowPlayingLookupID?
        var metadataArtwork: MCUI.NowPlayingLookupID?
        var primaryArtworkIdealAspectRatio: CGFloat

        // 0x1cdfcc184, 0x1ee6a3720, 0x1cdee21dc
        func placements(for deviceMetrics: DeviceMetrics) -> Set<MCUI.ArtworkPlacement> {
            [.default, .header, .miniPlayer]
        }

        // 0x1cdeedc80
        static func == (l: Self, r: Self) -> Bool {
            l.primaryArtwork == r.primaryArtwork && l.miniPlayerArtwork == r.miniPlayerArtwork
                && l.metadataArtwork == r.metadataArtwork
                && l.primaryArtworkIdealAspectRatio == r.primaryArtworkIdealAspectRatio
        }
    }

    // 0x1ce23f2f4, 0x1cdedffa4, 0x1cdec89b8
    @Observable final class Artwork: ObservableObject {
        // 0x1ce23f494, 0x1cdee013c
        @Observable final class MiniPlayerAppearance {
            var isSubdued: Bool = false
            var isFloating: Bool = false
            var showsExpansionIndicator: Bool = false
            var isHidden: Bool = false
        }
        // 0x1ce23f414, 0x1cdee0170
        @Observable final class Transition {
            // 0x1ce23f520
            enum Context { case none, videoVisibilityChange }
            var context: Context = .none
        }
        // 0x1ce23fdb8, 0x1cdee010c
        @Observable final class DefaultArtwork {
            var isExpanded: Bool = false
        }

        // 0x1cdedfff4, 0x1cdee0040
        var baseTreatment: any NowPlayingArtworkTreatment
        @ObservationIgnored var contrast: UIAccessibilityContrast
        @ObservationIgnored var isAccessibilityTextSize: Bool
        var displayedTreatment: any NowPlayingArtworkTreatment   // 0x1cdee0068, 0x1cdee008c
        @ObservationIgnored let displayedTreatmentSubject: CurrentValueSubject<any NowPlayingArtworkTreatment, Never>   // 0x1cdee00ec
        @ObservationIgnored let `default`: DefaultArtwork
        @ObservationIgnored let miniPlayerAppearance: MiniPlayerAppearance
        @ObservationIgnored let transition: Transition

        // 0x1cdedffa4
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

// 0x1ce24a0e8, 0x1ce23a0d8
extension MCUI {
    // 0x1ce24a0e8, 0x1ce16490c, 0x1ce164958
    // 0x1ce1641d4, 0x1ce1643a4
    @propertyWrapper struct PublishedOnChange<Value: Equatable> {
        var value: Value   // 0x1ce1649ac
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

    // 0x1ce23a3bc, 0x1cdf7b228
    // 0x1ce23a1d4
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
    // 0x1ce239344, 0x1ce239218, 0x1ce239360
    // 0x1ce2391fc, 0x1cdece1c0, 0x1cdf55080, 0x1cdf55100
    enum MetadataInteractionButtonValue: Hashable { case singleAction, splitAction }
    struct MetadataInteractionButton: Equatable { var value: MetadataInteractionButtonValue }
    enum MetadataInteractionValue: Equatable { case button(MetadataInteractionButton), none }
    struct MetadataInteraction: Equatable { var value: MetadataInteractionValue }

    // 0x1ce23cfdc
    // 0x1cdfd172c
    // UNREAD 0x1cdfd0428, 0x1cdfd0668, 0x1cdfd08a0, 0x1cdfd0ae0, 0x1cdfd0d0c, 0x1cdfd0f48
    struct TrailingBadge {
        var accessibilityDescription: String
        var textView: Text
    }

    // 0x1cdeb1574, 0x1e7a6bc8
    static let notPlayingTitle = String(localized: "Not Playing", bundle: .main, comment: "Metadata label indicating no current playing item.")

    // 0x1ce23a0d8, 0x1cdeb147c
    final class PrimaryMetadata: ObservableObject {
        @MCUI.PublishedOnChange var eyebrowConfiguration: EyebrowConfigurationValue = .empty
        @MCUI.PublishedOnChange var title: String = MCUI.NPVM.notPlayingTitle
        #if MCUI_APPLE_INTERNAL
        @MCUI.PublishedOnChange var titleBadges: [TrailingBadge] = []
        #endif
        @MCUI.PublishedOnChange var subtitle: String? = nil
        @MCUI.PublishedOnChange var subtitleStyle: SubtitleStyle = .text
        @MCUI.PublishedOnChange var interaction: MetadataInteraction = MetadataInteraction(value: .none)
        @MCUI.PublishedOnChange var showsAccessories: Bool = false
    }

    // 0x1ce246594
    struct NowPlayingGeometryIdentifier: Hashable { var matchedGeometryEffectID: String }

    // 0x1ce2465b0
    // 0x1cdec85e8, 0x1cdeeebbc
    final class Geometry: ObservableObject {
        @Published var visibleViews: Set<NowPlayingGeometryIdentifier> = []
    }

    // 0x1ce24b694, 0x1cdec8664
    final class CurrentItem: ObservableObject {
        @Published var id: AnyHashable? = nil
    }

    // 0x1ce24b2d8, 0x1cdee05a8
    final class Backdrop: ObservableObject {
        @Published var image: UIImage? = nil
        @Published var isPaused: Bool = false
        @Published var isLegibilityOverlayShown: Bool = false
    }

    // 0x1ce23e820, 0x1cdff78c4, 0x1cded25a4
    struct NowPlayingHostedContentID: Hashable {
        var id: String
        // 0x1cded45c4
        static var queue: NowPlayingHostedContentID { NowPlayingHostedContentID(id: "queue") }
    }

    // 0x1ce247ba8, 0x1cdec84fc, 0x1cdec851c
    final class HostedContentToggleButtonMetrics {
        var handlers: [NowPlayingHostedContentID: [MetricsEvent: (Bool) -> Void]] = [:]
    }

    // 0x1ce23a750, 0x1cdec84e0, 0x1cdec8530
    @Observable final class Metrics {
        @ObservationIgnored var hostedContentToggleButton = HostedContentToggleButtonMetrics()
        // 0x1cded39f8
        func on(_ event: MetricsEvent, for id: NowPlayingHostedContentID, handler: @escaping (Bool) -> Void) {
            hostedContentToggleButton.handlers[id, default: [:]][event] = handler
        }
    }

    // 0x1ce23de30, 0x1cdec8700, 0x1cdedd664
    @Observable final class ContextMenu {
        var isVisible: Bool = false
    }

    // 0x1ce247230, 0x1cdec8758
    final class Banner: ObservableObject {
        @MCUI.PublishedOnChange var isVisible: Bool = false
    }

    // 0x1ce244450, 0x1cdec87e8, 0x1cdec8828
    // 0x1cdec8814, 0x1cdec8824
    final class Debug: ObservableObject {
        @MCUI.PublishedOnChange var isEnabled: Bool = false
        @MCUI.PublishedOnChange var showGradientMasks: Bool = false
        @MCUI.PublishedOnChange var showFooterBaseline: Bool = false
        @Published var showRedBackdrop: Bool = false
    }

    // 0x1cdec849c
    // 0x1cdee451c
    // 0x1cded00f8
    // UNREAD 0x1cdeb1508
    // 0x1cdef0260
    func fn_1cdef0260(_ pairs: [(MiniPlayerSubtitleCopyField, String?)]) -> [MiniPlayerSubtitleCopyField: String?] {
        Dictionary(uniqueKeysWithValues: pairs)
    }
    // UNREAD 0x1cdec8774, 0x1cdec87e0
    // 0x1cdee9300
    func fn_1cdee9300() -> Any.Type { MiniPlayerNotice.self }
    // 0x1cdec8838, 0x1cdec8878
    // UNREAD 0x1cdec8890, 0x1cdec88e8
    // 0x1cdff2790, 0x1ce23e0cc
    // 0x1ce13e9d4
    // UNREAD 0x1cded0234, 0x1cdec894c, 0x1cdec899c
    // 0x1cdffd62c
    // UNREAD 0x1cdf5ed04
    // 0x1ce247ef0
    #if MCUI_APPLE_INTERNAL
    // 0x1ce247f80, 0x1ce131c78
    final class TimestampCache {
        var second: Int? = nil
        var string: String? = nil
        var format: (Double) -> String
        init(format: @escaping (Double) -> String) { self.format = format }
    }

    // 0x1ce247f38, 0x1ce131c20
    @Observable final class TimeControlStrings {
        // 0x1ce131440, 0x1e7910c90, 0x1e7926848, 0x1cdfe9080
        // 0x1cdfe9080
        static let missingTimeAccessibilityLabel = String(localized: "Zero", bundle: .main, comment: "Accessibility label representing missing time value.")
        // 0x1ce1314ac, 0x1e7910c80, 0x1e7910c88
        static let elapsedFormatter: AVTimeFormatter = { let f = AVTimeFormatter(); f.setStyle(1); return f }()
        // 0x1ce1314ec, 0x1e6367280
        static let remainingFormatter: AVTimeFormatter = { let f = AVTimeFormatter(); f.setStyle(2); return f }()

        var totalDuration: String = "--:--"   // 0x2d2d3a2d2d
        var totalDurationAccessibilityLabel: String = TimeControlStrings.missingTimeAccessibilityLabel   // 0x1e7926898
        let timeElapsed = TimestampCache(format: { TimeControlStrings.elapsedFormatter.string(fromSeconds: $0) })   // 0x1ce134374, 0x1cdf14f64, 0x1ce1319f8
        let timeRemaining = TimestampCache(format: { TimeControlStrings.remainingFormatter.string(fromSeconds: $0) })   // 0x1ce1319d4
        let timeElapsedAX = TimestampCache(format: { AXDurationStringForDuration($0) ?? TimeControlStrings.missingTimeAccessibilityLabel })   // 0x1ce134378, 0x1ce131a78
        let totalDurationCache = TimestampCache(format: { TimeControlStrings.elapsedFormatter.string(fromSeconds: $0) })
        let totalDurationAccessibilityCache = TimestampCache(format: { AXDurationStringForDuration($0) ?? TimeControlStrings.missingTimeAccessibilityLabel })
    }

    // UNREAD 0x1ce247fbc
    final class PlaybackPosition {
        unowned let timeControl: TimeControl
        init(timeControl: TimeControl) { self.timeControl = timeControl }
    }

    // 0x1ce24d77c, 0x1cdee451c, 0x1ce1e0840
    @Observable final class Markers {
        // 0x1ce1e0628, 0x1e790dbe8, 0x1e790dbf0
        static let defaultBehavior = MCUI.NowPlayingTimeControlMarkerBehavior(fixedMarkerPositions: [], showSignificantPlaybackPositionMarker: false)
        var behavior: MCUI.NowPlayingTimeControlMarkerBehavior = Markers.defaultBehavior
        var significantPosition: Double? = nil
        @ObservationIgnored var potentialSignificantPositionScrub: MCUI.ActiveScrub? = nil
        @ObservationIgnored var visibleScrubbers: Set<UUID> = []
        @ObservationIgnored var clearSignificantPositionTask: Task<Void, Never>? = nil
    }

    // 0x1ce247ef0, 0x1cdee451c
    @Observable final class TimeControl {
        var isLive: Bool = false
        var snapshot: DurationSnapshot? = nil
        var lastKnownUnpausedRate: Double? = nil
        let strings = TimeControlStrings()   // 0x1ce131c20
        var customAccessories: [MCUI.NowPlayingTimeControlAccessory.Position.Value: MCUI.NowPlayingTimeControlAccessory] = [:]   // 0x1ce14e320
        let pptScrubberInteractionState = PassthroughSubject<MCUI.ScrubState, Never>()
        let activeScrubPositionSubject = PassthroughSubject<Double?, Never>()
        let markers = Markers()
        @ObservationIgnored lazy var playbackPosition = PlaybackPosition(timeControl: self)
        let jumpSubject = PassthroughSubject<Double, Never>()
        // 0x1ce1309ec
    }
    #endif
    // 0x1ce23a260, 0x1cded00f8
    // 0x1cdec8688, 0x1cdec86e4
    final class MiniPlayerMetadata: ObservableObject {
        @MCUI.PublishedOnChange var contentState: MiniPlayerMetadataContentState = .empty
        @MCUI.PublishedOnChange var title: String = MCUI.NPVM.notPlayingTitle   // 0x1e7926888
        @MCUI.PublishedOnChange var subtitle: MiniPlayerSubtitleValueResolved? = nil
        @MCUI.PublishedOnChange var interaction: MetadataInteraction = MetadataInteraction(value: .none)
        @MCUI.PublishedOnChange var canMarquee: Bool = true
        var copyFields: [MiniPlayerSubtitleCopyField: String?] = [:]   // 0x1cdef0260
    }
    // 0x1ce249a20
    enum MiniPlayerContentPosition: Hashable { case above, `default`, below }
    // 0x1ce249a44, 0x1ce249a3c
    struct NoticeSession: CustomStringConvertible {
        var id: UUID
        var lookupID: MCUI.NowPlayingLookupID
        var duration: Duration
        // 0x1ce155b14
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
    // 0x1ce2499d0, 0x1cdec8774, 0x1cdec87e0
    @Observable final class MiniPlayerNotice {
        var noticeSession: NoticeSession? = nil
        var miniPlayerContentPosition: MiniPlayerContentPosition = .default
        var hideTask: Task<Void, Never>? = nil
        // UNREAD 0x1ce156378
        // UNREAD 0x1ce1560d8, 0x1ce158
    }
    // 0x1ce23e0cc, 0x1cdff2790
    @Observable final class WindowProperties {
        var isViewTransitioning: Bool = false
        var isInteractivelyResizing: Bool = false
        var grabberTopPadding: CGFloat = 0
        var safeAreaInsets: EdgeInsets = EdgeInsets() { didSet { fn_1cdfefc94(oldValue) } }
        var displayScale: CGFloat = 1   // 0x3ff0000000000000
        var miniPlayerPosition: MCUI.NowPlayingMiniPlayerPosition = .regular
        var miniPlayerContainerSize: CGSize = .zero
        var miniPlayerHorizontalSizeClass: UserInterfaceSizeClass? = nil
        var isFullscreen: Bool = false
        var toolbarHeight: CGFloat = 0
        var deviceMetrics: DeviceMetrics? = nil { didSet { fn_1cdeb21f0(oldValue) } }
        @ObservationIgnored let deviceMetricsPublisher = CurrentValueSubject<DeviceMetrics?, Never>(nil)   // 0x1d015e720
    }
    // 0x1ce249d1c, 0x1ce249d38
    // 0x1ce249d54
    struct LeadingTransportButtonConfiguration { var image: MCUI.TransportButtonImage }
    struct TrailingTransportButtonConfiguration { var image: MCUI.TransportButtonImage }
    // 0x1ce2403dc, 0x1cdec894c, 0x1cdec899c, 0x1cded0234
    @Observable final class TransportControls {
        typealias Availability = TransportControlsAvailabilityFlags   // 0x1ce24057c
        var leading: LeadingTransportButtonConfiguration? = nil
        var center: CenterTransportButtonState = .play
        var trailing: TrailingTransportButtonConfiguration? = nil
        var isHidden: Bool = false
        var hasCurrentItem: Bool = false
        var availabilityOverride: Availability? = nil
    }

    // 0x1ce248874, 0x1ce13e9d4
    @Observable final class VolumeControl {
        // 0x1ce13e9d4, 0x1ce13efc4
        // 0x1ce13ea0c, 0x1ce13ea18
        // UNREAD 0x1e79108d8
        @Observable final class MiniPlayer {}
        var volume: Float = 0   // 0x1ce13e9e8
        var preMuteVolume: Float? = nil   // 0x1ce13e9ec
        var miniPlayer = MiniPlayer()   // 0x1ce13ea2c
        // 0x1ce13ea3c, 0x1e7910898
    }
    // 0x1ce23e858, 0x1cdffd62c
    // 0x1ce14dc44, 0x1cdeeee24, 0x1cdeeeb38, 0x1cdffb04c
    #if MCUI_UNREAD
    @Observable final class HostedContent {
        // 0x1cdffd62c
        // UNREAD 0x1e7910000
        init(transportControls: TransportControls, windowProperties: WindowProperties) {
            // 0x1cdffd644, 0x1cdffd654

            // 0x1cdffd658, 0x1cdffd664
            // UNREAD 0x1ce14dc44, 0x1e0169000
            _contentAvailability = fn_1ce14dc44(/* metatype @0x1e0169000+0x448 */)

            // 0x1cdffd668, 0x1cdffd67c
            // 0x1cdffd92c
            // 0x1cdffd7e4
            _defaultContent = nil
            _selectedContent = nil
            _selectedContentReason = .explicit
            _displayedContent = nil

            // 0x1cdffd67c, 0x1cdffd6a0
            // UNREAD 0x1cdeb0b54, 0x1e790d000, 0x1ce1fa000
            // 0x1d0147540
            _displayedContentSubject = PassthroughSubject<(NowPlayingHostedContentID?, NowPlayingHostedContentID?), Never>()

            // 0x1cdffd6a4, 0x1cdffd6b4
            // UNREAD 0x1ce1f4550
            _activeTransition = UNREAD_0x1ce1f4550 /* 16B constant; 0x68 zeroed; Optional<Transition> encoding not decoded */

            // 0x1cdffd6b8, 0x1cdffd6c4, 0x1e7910000
            // 0x1d0143960
            _$observationRegistrar = ObservationRegistrar()   // UNREAD 0x1e7910000

            // 0x1cdffd6c8
            self.transportControls = transportControls
            self.windowProperties = windowProperties

            // 0x1cdffd6cc, 0x1cdffd7dc
            // 0x1cdffd6cc, 0x1cdffd6e4
            // UNREAD 0x1cdffd6e8, 0x1cdffd704, 0x1cdeeee24
            // 0x1cdffd708, 0x1cdffd70c
            let candA = fn_1cdeeee24(standardUserDefaults)  // 0x1cdeeee24
            // UNREAD 0x1cdffd710, 0x1cdffd730, 0x1cdeeb38
            // 0x1cdffd744, 0x1cdffd7e0
            // 0x1cdffd7e0, 0x1cdffd7e4
            // UNREAD 0x1cdffd748, 0x1cdffd7dc, 0x1ce1fa000
            // UNREAD 0x1cdee44d4, 0x1cdeeb38, 0x1d0143920
            _selectedContent = candA   // 0x1cdffd7e4

            // 0x1cdffd7f0, 0x1cdffd934
            // 0x1cdffd7f0, 0x1cdffd808
            // 0x1cdffd828, 0x1cdffd838
            // 0x1cdffd840, 0x1cdffd868, 0x1cdeeee24
            let candB: String? = UserDefaults.standard.string(forKey: "com.apple.amp.MediaCoreUI.nowPlayingLastSelectedContentID")
            // 0x1cdeeee24
            // 0x1cdffd86c-0x1cdffd898
            // 0x1cdffd898, 0x1cdffd92c, 0x1cdffd930
            // UNREAD 0x1cdffd89c, 0x1cdffd928, 0x1ce1fa000
            // 0x1ce1fa000, 0x1e7910000
            _defaultContent = candB

            // 0x1cdffd938, 0x1cdffd940
            var tag4: UInt8 = 4
            func unread_1cdffb04c(_ p: UnsafePointer<UInt8>) { fatalError("UNREAD 0x1cdffb04c") }
            withUnsafePointer(to: &tag4) { p in unread_1cdffb04c(p) }   // 0x1cdffd948
            // 0x1cdffd94c, 0x1cdffd968

            // 0x1cdffd94c, 0x1cdffd968
        }
    }
    #endif
}

// 0x1ce073424, 0x1ce1d8f28
extension MCUI {
    // 0x1ce23e364
    enum NowPlayingMiniPlayerPosition { case regular, inline }
    // 0x1ce241bfc
    enum ScrubState: String, Hashable { case idle, tracking, decelerating, animating }
    // 0x1ce24d170, 0x1ce24d18c
    struct NowPlayingTimeControlAccessory {
        // UNREAD 0x1ce24d1a8, 0x1ce1d8eb4
        enum Value { case lookup, trackDuration, currentTimeOfDay, timeAtEnd }
        struct Position {
            // 0x1ce24d1c4, 0x1ce1d8f28
            enum Value: String, Hashable { case leading, center, trailing }
            var value: Value
        }
        var value: Value?
    }
    // 0x1ce24d7e0
    struct NowPlayingTimeControlMarkerBehavior {
        var fixedMarkerPositions: [Double]
        var showSignificantPlaybackPositionMarker: Bool
    }
    // 0x1ce24d804
    struct ActiveScrub {
        var startPlaybackPosition: Double
        var startLocation: CGFloat
    }
}

#if MCUI_APPLE_INTERNAL
extension MCUI.NPVM.TrailingBadge: Equatable {                                  // 0x1cdfd172c
    static func == (l: Self, r: Self) -> Bool {
        guard l.accessibilityDescription == r.accessibilityDescription else { return false }
        return l.textView == r.textView
    }
}
#endif

#if MCUI_UNREAD
// 0x1ce14dc44, 0x1e0169448
// 0x1ce14dc44
// 0x1e0169450
// UNREAD 0x1cdeb0b54, 0x1e6365000, 0x1ce210000
// 0x1ce14dc84, 0x1ce14dc90
// 0x1cded3bf0
// 0x1ce14dd4c
// UNREAD 0x1ce14dd50
// UNREAD 0x1e0169450
// 0x1d013e990, 0x1d0140050
// 0x1d013fad0, 0x1d013ff30

import Foundation

typealias RawPtr = UnsafeMutableRawPointer

@_silgen_name("swift_getTypeByMangledNameInContext2")
func swift_getTypeByMangledNameInContext2(_ name: UnsafeRawPointer?, _ length: Int, _ context: UnsafeRawPointer?, _ args: UnsafeRawPointer?) -> RawPtr?

func fn_1cdeb0b54(_ cache: UnsafeMutablePointer<RawPtr?>, _ nameRef: UnsafeRawPointer) -> RawPtr? {
    let cached = cache.pointee
    if cached != nil, UInt(bitPattern: cached) & 1 == 0 { return cached } // 0x1cdeb0b78
    let word = nameRef.load(as: Int64.self) // 0x1cdeb0b7c
    let name = nameRef + Int(Int32(truncatingIfNeeded: word)) // 0x1cdeb0b84
    cache.pointee = swift_getTypeByMangledNameInContext2(name, Int(word >> 32), nil, nil) // 0x1cdeb0b94
    return cache.pointee
}
func storageAllocate_1d013e990(capacity: Int) -> RawPtr { fatalError("0x1d013e990 DictionaryStorage.allocate") }
func unread_1cded3f28(_ key: String, _ hashValue: Int) -> (bucket: Int, found: Bool) { fatalError("UNREAD 0x1cded3f28") }
func fn_1cded3f28(_ storage: RawPtr, _ key: String, _ hashValue: Int) -> (bucket: Int, found: Bool) {  // 0x1cded3f28
    let scale = storage.load(fromByteOffset: 0x20, as: UInt8.self)
    let bucketMask = (1 << Int(scale)) - 1
    var bucket = hashValue & bucketMask
    let occupancyWords = storage + 0x40
    let keys = storage.load(fromByteOffset: 0x30, as: RawPtr.self)
    while true {
        let word = occupancyWords.load(fromByteOffset: (bucket >> 3) & ~7, as: UInt.self)
        if (word >> (bucket & 63)) & 1 == 0 { return (bucket, false) }
        let stored = (keys + bucket * 16).load(as: String.self)
        if stored == key { return (bucket, true) }
        bucket = (bucket + 1) & bucketMask
    }
}
func fn_1cded3bf0(_ key: String, seed: Int) -> (bucket: Int, found: Bool) {
    var hasher = Hasher(_seed: seed) // 0x1cded3c38
    key.hash(into: &hasher) // 0x1cded3c48
    return unread_1cded3f28(key, hasher._finalize()) // 0x1cded3c50
}
func emptySingleton_1e0169450() -> RawPtr { fatalError("UNREAD global 0x1e0169450") }
func retain(_ p: RawPtr) {}   // 0x1d0140050
func release(_ p: RawPtr) {}   // 0x1d013ff30
func bridgeRetain(_ w: UInt) {}   // 0x1d013fad0

func fn_1ce14dc44(_ x0: RawPtr) -> RawPtr {
    // 0x1ce14dc64
    var x19 = x0.load(fromByteOffset: 0x10, as: Int.self)
    // 0x1ce14dc68, 0x1ce14dd1c
    if x19 == 0 {
        // 0x1ce14dd1c, 0x1e0169000, 0x1ce14dd24
        // 0x1ce14dd28, 0x1ce14dd2c
        let x20 = emptySingleton_1e0169450()
        retain(x20); release(x20)
        return x20
    }
    // 0x1ce14dc6c
    let x21 = x0
    // 0x1ce14dc70, 0x1ce14dc80, 0x1cdeb0b54
    // UNREAD 0x1ce14dc84
    _ = fn_1cdeb0b54(UnsafeMutablePointer<RawPtr?>(bitPattern: 0x1e6365cb0)!, UnsafeRawPointer(bitPattern: 0x1ce210d10)!)
    // 0x1ce14dc8c
    // 0x1ce14dc90
    var x20 = storageAllocate_1d013e990(capacity: x19)
    // 0x1ce14dc94
    let x23 = x21 + 0x20
    // 0x1ce14dc98
    let x24 = x20 + 0x40
    // 0x1ce14dc9c
    retain(x20)
    // 0x1ce14dca0, 0x1ce14dca4
    var x25 = 0
    let w26: UInt = 1
    repeat {
        // 0x1ce14dca8, 0x1ce14dcac
        let x9 = x23 + x25 * 24
        // 0x1ce14dcb0, 0x1ce14dcb4
        let k0 = x9.load(as: UInt.self)
        let k1 = x9.load(fromByteOffset: 8, as: UInt.self)
        let w27 = x9.load(fromByteOffset: 0x10, as: UInt8.self)
        // 0x1ce14dcb8
        bridgeRetain(k1)
        // 0x1ce14dcc0, 0x1ce14dcc8, 0x1cded3bf0
        let (bucket, found) = fn_1cded3bf0(String(k0, k1), seed: x20.load(fromByteOffset: 0x28, as: Int.self))
        // 0x1ce14dccc, 0x1ce14dd4c
        if found {
            fatalError("Dictionary literal contains duplicate keys") // 0x1ce14dd4c
        }
        // 0x1ce14dcd0, 0x1ce14dcd4, 0x1ffffffffffffff8
        let wordOff = (bucket >> 3) & 0x1ffffffffffffff8
        // 0x1ce14dcd8
        let bit = w26 << UInt(bucket & 63)
        // 0x1ce14dcdc, 0x1ce14dce0, 0x1ce14dce4
        let word = (x24 + wordOff).load(as: UInt.self)
        (x24 + wordOff).storeBytes(of: word | bit, as: UInt.self)
        // 0x1ce14dce8, 0x1ce14dcec
        let keys = x20.load(fromByteOffset: 0x30, as: RawPtr.self)
        // 0x1ce14dcf0
        (keys + bucket * 16).storeBytes(of: k0, as: UInt.self)
        (keys + bucket * 16 + 8).storeBytes(of: k1, as: UInt.self)
        // 0x1ce14dcf4, 0x1ce14dcf8
        let values = x20.load(fromByteOffset: 0x38, as: RawPtr.self)
        (values + bucket).storeBytes(of: w27, as: UInt8.self)
        // UNREAD 0x1ce14dcfc, 0x1ce14dd00, 0x1ce14dd04, 0x1ce14dd50
        let count = x20.load(fromByteOffset: 0x10, as: Int.self)
        let next = count + 1 // 0x1ce14dd50
        // 0x1ce14dd08
        x20.storeBytes(of: next, toByteOffset: 0x10, as: Int.self)
        // 0x1ce14dd0c
        x25 += 1
        // 0x1ce14dd10, 0x1ce14dd14, 0x1ce14dca8
        x19 -= 1
    } while x19 != 0
    // 0x1ce14dd18, 0x1ce14dd28
    // 0x1ce14dd28
    release(x20)
    // 0x1ce14dd2c
    return x20
}
// 0x1cdeeee24
import Foundation

// 0x1cdeeee24
// 0x1cdeeeee4, 0x1cdeeeee8
func fn_1cdeeee24(_ x20: UserDefaults) -> String? {
    // 0x1cdeeee24, 0x1cdeeee34
    // 0x1cdeeee38, 0x1cdeeee54, 0xd000000000000035
    // 0x1cdeeee40, 0x1cdeeee4c, 0x8000000000000000
    // 0x1cdeeee58, 0x1cdeeee5c
    let key1 = "com.apple.amp.MediaCoreUI.nowPlayingSelectedContentID"

    // 0x1cdeeee60, 0x1cdeeee78
    var x19 = x20.string(forKey: key1)

    // 0x1cdeeee7c, 0x1cdeeeebc
    if x19 == nil {
        // 0x1cdeeee80, 0x1cdeeee8c, 0xd000000000000038, 0x8000000000000000
        let key2 = "com.apple.amp.MediaCoreUI.nowPlayingSelectedFooterButton"

        // 0x1cdeeee94, 0x1cdeeeeb4
        x19 = x20.string(forKey: key2)

        // 0x1cdeeeeb8, 0x1cdeeeee8
        guard let found = x19 else {
            return nil // 0x1cdeeeee8
        }
        // 0x1cdeeeebc
        return found
    }

    // 0x1cdeeeebc, 0x1cdeeeecc
    // 0x1cdeeeed0, 0x1cdeeeee4
    return x19
}
// 0x1cdeeeb38
// 0x1cdeeeb38
// 0x1d013ed40
// 0x1d013fad0, 0x1d013fab0

func fn_1cdeeeb38(
    x0: UInt, x1: UInt, x2: UInt, x3: UInt,
    stringCompare: (_ l0: UInt, _ l1: UInt, _ r0: UInt, _ r1: UInt, _ expecting: UInt32) -> Bool
) -> UInt32 {
    // 0x1cdeeeb38, 0x1cdeeeb48, 0x1cdeeeb70
    if x1 == 0 {
        // 0x1cdeeeb70, 0x1cdeeeb9c
        if x3 == 0 {
            // 0x1cdeeeb9c, 0x1cdeeeba4
            return 0
        }
        // 0x1cdeeeb74, 0x1cdeeeb78
        return 1
    }
    // 0x1cdeeeb4c, 0x1cdeeeb74
    if x3 == 0 {
        return 1
    }
    // 0x1cdeeeb50
    let x19 = x1
    // 0x1cdeeeb54, 0x1cdeeeb58, 0x1cdeeeb7c
    if x0 == x2 {
        // 0x1cdeeeb5c, 0x1cdeeeb60, 0x1cdeeeb7c
        if x19 == x3 {
            // 0x1cdeeeb64, 0x1cdeeeb6c, 0x1cdeeeba0
            // 0x1cdeeeba0
            return 0
        }
    }
    // 0x1cdeeeb7c, 0x1cdeeeb84
    let eq = stringCompare(x0, x19, x2, x3, 0)
    // 0x1cdeeeb88
    // 0x1cdeeeb8c, 0x1cdeeeb90
    // 0x1cdeeeb94
    let w20: UInt32 = eq ? 0 : 1
    // 0x1cdeeeba4, 0x1cdeeebb0
    return w20 & 1
}

// 0x1cdffb04c
// 0x1cdffb04c

import Observation

// UNREAD 0x1ce1fa9a8
// UNREAD 0x1cdffb1e8, 0x1e0168000
// UNREAD 0x1cdffb1f4, 0x1e0169430
// 0x1cdffb240

extension HostedContent {
    func port_1cdffb04c(_ p: UnsafePointer<UInt8>) {
        // 0x1cdffb06c, 0x1cdffb070
        let x21 = self
        let x20 = p

        // 0x1cdffb078, 0x1cdffb080
        let x19: Any.Type = Observation.Tracking.Options.self

        // 0x1cdffb084, 0x1cdffb0ac
        // 0x1cdffb0b0, 0x1cdffb0c0
        let size = MemoryLayout<Observation.Tracking.Options>.size

        // 0x1cdffb0cc
        // 0x1cdffb0d8, 0x1cdffb0e4
        let x23 = UnsafeMutableRawPointer.allocate(byteCount: size, alignment: 16)
        defer { x23.deallocate() }

        // 0x1cdffb0ec
        let w25: UInt8 = x20.pointee

        // 0x1cdffb0f0
        let x26 = x21.windowProperties

        // 0x1cdffb0f4, 0x1cdffb100, 0x1ce1fa9a8
        // UNREAD 0x1ce1fa9a8
        let x24: AnyKeyPath = unreadKeyPath_1ce1fa9a8()

        // 0x1cdffb104, 0x1cdffb110, 0x1e7911000
        let x20registrar = registrarAddress(of: x26)   // 0x1e7911000

        // 0x1cdffb110, 0x1cdffb11c
        var tmpSubject: AnyObject = x26

        let x2witness = fn_1cdee44d4() // 0x1cdee44d4

        // 0x1cdffb148, 0x1cdffb158
        x20registrar.access(&tmpSubject, keyPath: x24, witness: x2witness)

        // 0x1cdffb158
        _ = x24

        // 0x1cdffb15c, 0x1cdffb174, 0x1e6362000
        let raw = fieldRaw64(of: x26, at: 0x10)   // 0x1e6362000
        // 0x1cdffb174, 0x1cdffb17c
        let w26: UInt8 = (raw & 0xff00) == 0x500 ? 4 : UInt8(truncatingIfNeeded: raw >> 8)

        // 0x1cdffb180, 0x1cdffb184
        x23.storeBytes(of: Observation.Tracking.Options.didSet, as: Observation.Tracking.Options.self)

        // 0x1cdffb188, 0x1cdffb190
        _ = (x21, w25, w26)

        // 0x1cdffb194, 0x1cdffb1a4, 0x1ee6a5000
        let boxA = AllocBoxA()

        // 0x1cdffb1ac, 0x1cdffb1b4
        boxA.weakSelf = x21

        // 0x1cdffb1b8, 0x1cdffb1d4, 0x1ee6a5000
        let boxB = AllocBoxB(boxA: boxA, flag: w26)

        // 0x1cdffb1d8
        _ = boxA

        // 0x1cdffb1dc, 0x1cdffb234
        // 0x1cdffd52c
        // UNREAD 0x1e0169430
        var swifterror: Error? = nil
        _ = swifterror
        Observation.withObservationTracking(
            { fn_1cdffd504(HostedContentApplyContext(hostedContent: x21, old: w25, new: w26), x26) },   // 0x1cdffd504
            options: x23.load(as: Observation.Tracking.Options.self),
            onChange: { fn_1cdffb8ec(boxB.boxA, boxB.flag != 0) }   // 0x1cdffd52c
        )

        // 0x1cdffb23c
        _ = boxB
        // 0x1cdffb240, 0x1cdffb254
        x23.load(as: Observation.Tracking.Options.self)
        // 0x1cdffb258
        _ = boxA
    }
}

private func unreadKeyPath_1ce1fa9a8() -> AnyKeyPath { fatalError("UNREAD 0x1ce1fa9a8") }
private func fn_1cdee44d4() -> WindowProperties.Type { WindowProperties.self } // 0x1cdee44d4
private func registrarAddress(of obj: AnyObject) -> Observation.Registrar { fatalError("UNREAD ivar 0x1e7911000+0x7b0") }
private func fieldRaw64(of obj: AnyObject, at off: Int) -> UInt64 { fatalError("UNREAD ivar 0x1e6362000+0x260") }
private final class AllocBoxA { var weakSelf: AnyObject? = nil }
private final class AllocBoxB { let boxA: AllocBoxA; let flag: UInt8; init(boxA: AllocBoxA, flag: UInt8) { self.boxA = boxA; self.flag = flag } }
// 0x1cdf5ed04
// 0x1cdf5ed04
// 0x1cdf5f33c

@MainActor func unread_1ce1ee948(_ backgroundArtwork: NowPlayingViewModel.BackgroundArtwork?, _ artwork: Artwork, _ hostedContent: HostedContent, _ windowProperties: WindowProperties) async { fatalError("UNREAD 0x1ce1ee918") }
@MainActor func unread_1ce1ee948(_ backgroundArtwork: NowPlayingViewModel.BackgroundArtwork?) async { fatalError("UNREAD 0x1ce1ee938") }

extension NowPlayingViewModel.BackgroundArtwork {
    init(artwork: Artwork, hostedContent: HostedContent, windowProperties: WindowProperties) {
        _snapshotImage = nil // 0x1cdf5edd4
        snapshotter = nil // 0x1cdf5ede4
        snapshotTask = nil // 0x1cdf5ede8
        cancellables = [] // 0x1cdf5edf8
        snapshotInputs = nil // 0x1cdf5ee18
        _$observationRegistrar = Observation.Registrar() // 0x1cdf5ee28
        let taskA = Task<Void, Never>(priority: nil) { @MainActor [weak self] in // 0x1cdf5f068
            await unread_1ce1ee948(self, artwork, hostedContent, windowProperties) // 0x1ce1ee918
        }
        cancellables.insert(AnyCancellable { taskA.cancel() }) // 0x1cdf5f538
        let taskB = Task<Void, Never>(priority: nil) { @MainActor [weak self] in // 0x1cdf5f2b8
            await unread_1ce1ee948(self) // 0x1ce1ee938
        }
        cancellables.insert(AnyCancellable { taskB.cancel() }) // 0x1cdf5fb44

        // 0x1cdf5ed60, 0x1cdf5ed70, 0x1cdeb0b54, 0x1e7913000, 0x1ce1f3000
        // UNREAD 0x1cdeb0b54, 0x1e7913000
        // 0x1cdf5ed74, 0x1cdf5ed9c, 0x1e8d38a30
        // UNREAD 0x1cdf5ed98
        // 0x1cdf5edc8, 0x1cdf5edd0
        // 0x1cdf5edc4

        // 0x1cdf5edd4, 0x1cdf5edd8
        // 0x1cdf5edd8, 0x1cdf5ede4
        // 0x1cdf5ede8

        // 0x1cdf5edec, 0x1cdf5edf8, 0x1e0169000

        // 0x1cdf5edfc, 0x1cdf5ee18

        // 0x1cdf5ee1c, 0x1cdf5ee28, 0x1e635f000

        // 0x1cdf5ee2c, 0x1cdf5ee4c, 0x1ee69f000

        // 0x1cdf5ee50, 0x1cdf5ee58
        // 0x1cdf5ee5c, 0x1cdf5ee70
        // 0x1cdf5ee70

        // 0x1cdf5ee74

        // 0x1cdf5ee8c, 0x1cdf5eec0, 0x1ee69f000
        // 0x1e0169000
        // 0x1cdf5ed38

        // 0x1cdf5eeb4, 0x1cdf5eec0

        // 0x1cdf5eecc, 0x1cdf5eef0
        // UNREAD 0x1cdf5ef24

        // 0x1cdf5ee8c
        // 0x1cdf5ef28, 0x1cdf5ef58, 0x1ee69f000
        // 0x1ce1ee918
        // 0x1cdf5ef58, 0x1cdf5ef78
        // UNREAD 0x1cdf5ef78, 0x1cdf5ef8c

        // 0x1cdf5ef8c, 0x1cdf5efd4, 0x1cdf5efbc
        // UNREAD 0x1cdf5efdc

        // 0x1cdf5efec, 0x1cdf5f000

        // 0x1cdf5f000, 0x1cdf5f024, 0x1ee69f000, 0x1ce1ee920

        // 0x1cdf5f028, 0x1cdf5f03c
        // 0x1cdf5f044, 0x1cdf5f068, 0x1e0169000
        // 0x1ce1ee948

        // 0x1cdf5f070, 0x1cdf5f084, 0x1cdebd834, 0x1e7913000, 0x1ce1f3000
        // 0x1cdebd834

        // 0x1cdf5f088, 0x1cdf5f0a0
        // 0x1cdf5f0a4
        // 0x1cdf5f0a8, 0x1cdf5f0c0, 0x1cdf5f538
        // UNREAD 0x1cdf5f538

        // 0x1cdf5f0c8, 0x1cdf5f0d4
        // UNREAD 0x1ce074d08
        // 0x1cdf5f0d8, 0x1cdf5f0e4
        // 0x1cdf5f0ec

        // 0x1cdf5f0f8, 0x1cdf5f11c, 0x1ee69f000

        // 0x1cdf5f124, 0x1cdf5f134, 0x1cdf5f128, 0x1e0169000
        // 0x1cdf5f13c, 0x1cdf5f158, 0x1ee69f000
        // 0x1cdf5f15c, 0x1cdf5f168

        // 0x1cdf5f170, 0x1cdf5f18c
        // UNREAD 0x1cdf5ef24

        // 0x1cdf5f190, 0x1cdf5f1a4, 0x1ee69f000
        // 0x1ce1ee938

        // 0x1cdf5f1a8, 0x1cdf5f1d4
        // 0x1cdf5f1d8, 0x1cdf5f1e0
        // 0x1cdf5f1e4, 0x1cdf5f238, 0x1cdf5ef8c
        // UNREAD 0x1cdf5f234

        // 0x1cdf5f244, 0x1cdf5f258
        // 0x1cdf5f24c, 0x1cdf5f270, 0x1ee69f000, 0x1ce1ee940
        // 0x1cdf5f278, 0x1cdf5f2b8
        // 0x1e0169000, 0x1ce1ee948

        // UNREAD 0x1cdf5f2c0, 0x1cdf5f2d4, 0x1cdebd834, 0x1e7913000, 0x1ce1f3000, 0x1cdf5f070
        // 0x1cdf5f2d8, 0x1cdf5f2e4
        // 0x1cdf5f2e8, 0x1cdf5f30c, 0x1cdf5f000
        // UNREAD 0x1cdf5f000, 0x1cdf5fb44

        // 0x1cdf5f310, 0x1cdf5f334, 0x1ce074d08, 0x1cdf5f0d4
        // 0x1cdf5f338

        // 0x1cdf5f33c, 0x1cdf5f35c
    }
}
#endif

#if MCUI_UNREAD
// 0x1cdffd504, 0x1cdffe54c, 0x1cdffb278, 0x1cdffb8ec, 0x1cdffdf24, 0x1cdffde10

// 0x1cdffd504, 0x1cdffb04c
// 0x1cdffd504
// 0x1cdffd510
// 0x1cdffd514
// 0x1cdffd518
// 0x1cdffd51c
// 0x1cdffd520, 0x1cdffb278
// 0x1cdffd524, 0x1cdffd528
final class HostedContentApplyContext { var hostedContent: HostedContent; var old: UInt8; var new: UInt8; init(hostedContent: HostedContent, old: UInt8, new: UInt8) { self.hostedContent = hostedContent; self.old = old; self.new = new } }
func fn_1cdffd504(_ context: HostedContentApplyContext, _ value: WindowProperties) { context.hostedContent.react(context.old, context.new) } // 0x1cdffd504

// 0x1cdffd52c
// 0x1cdffd52c
// 0x1cdffd530
// 0x1cdffd534, 0x1cdffb8ec
// 0x1cdffb8ec
// 0x1cdffd52c
// UNREAD 0x1cdffd504

// 0x1cdffe54c
// 0x1cdffe54c
// 0x1cdffe558, 0x1cdffdf24
// 0x1cdffe55c, 0x1cdffe560
final class HostedContentSelectedMutationContext { var hostedContent: HostedContent; var newValue: ID?; init(hostedContent: HostedContent, newValue: ID?) { self.hostedContent = hostedContent; self.newValue = newValue } }
func fn_1cdffdf24(_ context: HostedContentSelectedMutationContext) { context.hostedContent.selectedContent = context.newValue } // 0x1cdffdf24
func fn_1cdffe54c(_ context: HostedContentSelectedMutationContext) { fn_1cdffdf24(context) } // 0x1cdffe54c

// 0x1cdffe534
// 0x1cdffe534
// 0x1cdffe540, 0x1cdffde10
// 0x1cdffe544, 0x1cdffe548
// 0x1cdffde10
#endif

#if MCUI_UNREAD
// 0x1cdffb278
// 0x1cdffb3c8, 0x1cdffb3f4

// 0x1cdffb6ec
enum Reason: UInt8 { case explicit = 0, layoutDependent = 1 }

// 0x1cdffb46c, 0x1cdffb4c4, 0x1cdffb6a8
// UNREAD 0x1cdebcb1c
struct ID { var word0: UInt; var word1: UInt }

final class WindowProperties {
    // 0x1cdffb3c4
    var word10: UInt64 = 0
}

final class HostedContent {
    var defaultContent: ID?
    var selectedContent: ID?
    var selectedContentReason: Reason = .explicit
    var windowProperties = WindowProperties()

    // UNREAD 0x1cdff8f38
    func select(_ id: ID?, _ reason: Reason, _ flag: Bool) {}

    // UNREAD 0x1cdee44d4, 0x1cdeb1300, 0x1cdeb13fc
    private func track(_ keyPathSlot: String) {}

    func react(_ old: UInt8, _ new: UInt8) {
        // 0x1cdffb278, 0x1cdffb2ac
        // 0x1cdffb2b4, 0x1cdffb2b8
        // 0x1cdffb34c, 0x1cdffb35c

        // 0x1cdffb3c4, 0x1cdffb3f4, 0x1cdffb888
        if old == new { return }

        // 0x1cdffb3f8
        let mode = windowPropertiesMode()

        // 0x1cdffb3f8, 0x1cdffb468

        // 0x1cdffb46c, 0x1cdffb478
        if let defaultContent, mode == 0x300 {
            // 0x1cdffb47c, 0x1cdffb4b8
            // 0x1cdffb4c4, 0x1cdffb670
            if selectedContent == nil {
                // 0x1cdffb4c8, 0x1cdffb4e4, 0x1e790d000
                // 0x1cdffb51c, 0x1cdffb534
                // 0x1ce274480
                // UNREAD 0x1cdebcb1c
                // UNREAD 0x1cdffb62c, 0x1cdffb658, 0x1cdffb508, 0x1cdffb628
                // 0x1cdffb658, 0x1cdffb66c
                select(defaultContent, .layoutDependent, false)
            }
            // 0x1cdffb670, 0x1cdffb674
        }

        // 0x1cdffb678, 0x1cdffb6a8
        guard selectedContent != nil else { return }

        // 0x1cdffb6ac, 0x1cdffb6b0
        if mode == 0x300 { return }

        // 0x1cdffb6b4, 0x1cdffb6e8
        // 0x1cdffb6ec, 0x1cdffb6f4
        guard selectedContentReason == .layoutDependent else { return }

        // 0x1cdffb6f8, 0x1cdffb86c
        // 0x1ce274400
        // 0x1cdffb6f8-0x1cdffb838
        MCUI.nowPlayingLogger.log(level: .default, "Clearing selected content (\(selectedContent!, privacy: .public)) upon switch away from regular extended, as user didn't adjust content selection.") // 0x1cdffb720

        // 0x1cdffb870, 0x1cdffb884
        select(nil, .layoutDependent, false)
        // 0x1cdffb888, 0x1cdffb8a8
    }

    // 0x1cdffb3c4, 0x1cdffb3f8
    private func windowPropertiesMode() -> UInt64 {
        windowProperties.word10 & 0xff00
    }
}

// UNREAD 0x1cdff8f38
// 0x1cdffb8ec, 0x1cdffdf24, 0x1cdf36f04, 0x1cdffde10, 0x1cdffdf8c

// 0x1cdffb8ec
// 0x1e7913000, 0x1ce1f3000, 0x1cdeb0b54
// UNREAD 0x1cdeb0b54
// 0x1e8d38a30
// 0x1e8d38a30
// 0x1ee6a5000
// 0x1e0169000
// 0x1ce1fa9e0
// UNREAD 0x1ce1fa9e0
// 0x1cdffd96c
// 0x1cdffd9f4
func fn_1cdffd96c(priority: TaskPriority?, operation: @escaping @MainActor () async -> Void) -> Task<Void, Never> {
    // 0x1cdffd9ac, 0x1cdffd9b0, 0x1cdffd9b4
    // 0x1cdffd9f4, 0x1cdffd9f8, 0x1cdffda0c
    let isCurrent: Bool = unread_1cdffd9f4()
    // 0x1cdffdaa0, 0x1cdffdb2c
    let task = Task(priority: priority, operation: operation)
    // 0x1cdffdb38, 0x1cdffdb4c
    if isCurrent {
        unread_1cdffdb4c(task)
    }
    // 0x1cdffdb50
    return task
}

private func unread_1cdffd9f4() -> Bool { fatalError("UNREAD 0x1cdffd9f4") }
private func unread_1cdffdb4c(_ task: Task<Void, Never>) { fatalError("UNREAD 0x1cdffdb4c") }

// 0x1cdfb3c20
// UNREAD 0x1cdfb3c20
// UNREAD 0x1ce1fa9e0
func unread_1ce1fa9e0(_ arg1: AnyObject, _ arg2: Bool) { fatalError("UNREAD 0x1ce1fa9e0") }
func fn_1cdffb8ec(_ arg1: AnyObject, _ arg2: Bool) {
    _ = Task<Void, Never>(priority: nil) { @MainActor in unread_1ce1fa9e0(arg1, arg2) } // 0x1cdffba00
}

// 0x1cdffdf24
// 0x1cdf36f04
func port_1cdffdf24(_ context: HostedContentSelectedMutationContext) {
    fn_1cdffdf24(context) // 0x1cdffdf30
}

// 0x1cdffde10
// 0x1cdffdf8c
func fn_1cdffde10(host: UnsafeMutableRawPointer, newValue: OptionalIDWords) {
    setDefaultContent_0x1cdffdf8c(host: host, newValue: newValue) // 0x1cdffde1c
}
#endif

#if MCUI_UNREAD
// UNREAD 0x1cdff9874, 0x1cdeeeb38
// 0x1cdff8f38
// 0x1cdff8fe4
// 0x1cdff9098
// 0x1ce1fa000
// UNREAD 0x1cdeeeb38
// 0x1cdff9874

extension HostedContent {
    func select(content: ID?, reason: ContentSelectionReason, flag: Bool) {
        // 0x1cdff8f38, 0x1cdff8f68
        // 0x1cdff8f6c, 0x1cdff8fdc, 0x1d013cc00
        // 0x1e8d38a30
        // UNREAD 0x1cdff8fc4
        // 0x1cdff8fe4, 0x1cdff8fe8
        // 0x1cdff8fec, 0x1cdff9058
        // UNREAD 0x1cdee44d4, 0x1cdff903c
        // 0x1cdff905c, 0x1cdff90b8
        // 0x1cdff9098
        // 0x1cdff90c4, 0x1cdff90ec
        // 0x1cdff90f0, 0x1cdff90fc, 0x1cdff96d0
        if content == _selectedContent && reason == _selectedContentReason {
            return
        }

        // UNREAD 0x1cdff9108, 0x1cdff9124, 0x1cdeb13fc, 0x1e7926000
        // 0x1cdff9128, 0x1cdff9160, 0x1d013cbe0
        // 0x1cdff9164, 0x1cdff9178, 0x1d013e0f0
        if logger.isEnabled(type: .default) {
            // 0x1cdff9184, 0x1cdff91c0, 0x1cdff91b0
            // UNREAD 0x1ce1ec300
            // 0x1cdff91c4, 0x1cdff91e0
            // 0x1cdff91e4, 0x1cdff9248, 0x656e6f6e
            let oldText = _selectedContent ?? "none"
            // 0x1cdff9270, 0x1cdff92b0
            // UNREAD 0x1cdebcb1c
            let newText = content ?? "none"
            // 0x1cdff92b8, 0x1cdff92ec, 0x1d013d560
            // 0x1cdff92f8, 0x1cdff9318
            logger.log(level: .default, "Updated selected content. \(oldText, privacy: .public) -> \(newText, privacy: .public). reason: \(String(describing: reason), privacy: .public)")
        }

        // 0x1cdff9378, 0x1cdff93a4, 0x1cdeeeb38
        // 0x1cdff93bc, 0x1cdff9418
        // UNREAD 0x1cdffe54c
        // 0x1cdff941c, 0x1cdff9428
        if _selectedContent == content {
            _$observationRegistrar.withMutation(of: self, keyPath: \._selectedContent) {
                _selectedContent = content
            }
        } else {
            _selectedContent = content
        }

        // 0x1cdff942c, 0x1cdff9438
        // UNREAD 0x1cdff9444, 0x1cdff9484, 0x1cdffe4e4
        if _selectedContentReason != reason {
            _$observationRegistrar.withMutation(of: self, keyPath: \._selectedContentReason) {
                _selectedContentReason = reason
            }
        }
        // 0x1cdff9488, 0x1cdff94ac

        // 0x1cdff94b0, 0x1cdff94b4, 0x1cdff96c4
        if _selectedContentReason == .explicit {
            // 0x1cdff94b8, 0x1cdff94d4
            let defaults = UserDefaults.standard

            // 0x1cdff94e4, 0x1cdff9500
            // 0x1cdff9504, 0x1cdff9538, 0x1cdff952c
            // 0x1cdff9540, 0x1cdff9558
            // 0x1cdff9560, 0x1cdff956c
            defaults.setValue(_selectedContent.map { $0 as NSString }, forKey: "com.apple.amp.MediaCoreUI.nowPlayingSelectedContentID")

            // 0x1cdff9580, 0x1cdff95ac, 0x1cdff96c4
            if let selected = _selectedContent {
                // 0x1cdff95b0, 0x1cdff95d8
                // 0x1cdff95d8, 0x1cdff9618
                // 0x1cdff9620, 0x1cdff9630
                defaults.setValue(selected as NSString, forKey: "com.apple.amp.MediaCoreUI.nowPlayingLastSelectedContentID")

                // 0x1cdff9634, 0x1cdff9650, 0x1cdeeeb38
                // 0x1cdff9664, 0x1cdff96b0
                // 0x1cdff96b8, 0x1cdff96c0
                if _defaultContent == selected {
                    _$observationRegistrar.withMutation(of: self, keyPath: \._defaultContent) {
                        _defaultContent = selected
                    }
                } else {
                    _defaultContent = selected
                }
            }
        }

        // 0x1cdff96c4, 0x1cdff96cc
        // 0x1cdff96d0
        fn_1cdff9874(flag) // 0x1cdff9874
    }

    func fn_1cdff9874(_ flag: Bool) {
        _$observationRegistrar.access(self, keyPath: \.selectedContent) // 0x1cdff9900
        guard let selected = selectedContent else {
            unread_1cdff99dc(nil, flag) // 0x1cdff99bc
            return
        }
        _$observationRegistrar.access(self, keyPath: \.contentAvailability) // 0x1cdff993c
        if contentAvailability[selected] == true {
            unread_1cdff99dc(selected, flag) // 0x1cdff998c
        } else {
            unread_1cdff99dc(nil, flag) // 0x1cdff99bc
        }
    }
}

func unread_1cdff99dc(_ content: ID?, _ flag: Bool) { fatalError("UNREAD 0x1cdff99dc") }

// 0x1cdff9874, 0x1cdeb13fc, 0x1cdee44d4
// 0x1cdeeeb38, 0x1cdebcb1c, 0x1cdffe54c, 0x1cdffe4e4, 0x1cdffe534
// 0x1e8d38a30, 0x1cdff8fc0
// 0x1ce1ec300, 0x1cdff91b0
// 0x1cdf36f04, 0x1cdffdf8c

struct OptionalIDWords {
    var w0: UInt
    var w1: UInt
}

// 0x1cdf36f04
// 0x1cdf36f04, 0x1cdf36f14, 0x1cdf36f38
// 0x1cdf36f18, 0x1cdf36f1c
// 0x1cdf36f20, 0x1cdf36f28
// 0x1cdf36f2c
// 0x1cdf36f30, 0x1cdf36f34
// 0x1cdf36f38, 0x1cdf36f44
func setSelectedContent_0x1cdf36f04(host: UnsafeMutableRawPointer, newValue: OptionalIDWords) {
    let oldWord1 = host.load(fromByteOffset: 0x30, as: UInt.self)
    host.storeBytes(of: newValue.w0, toByteOffset: 0x28, as: UInt.self)
    host.storeBytes(of: newValue.w1, toByteOffset: 0x30, as: UInt.self)
    bridgeObjectRetain(newValue.w1)
    bridgeObjectRelease(oldWord1)
}

// 0x1cdffdf8c
// 0x1cdffdf8c, 0x1cdffdf98, 0x1cdffdfc0
// 0x1cdffdf9c, 0x1cdffdfa4
// 0x1cdffdfa8, 0x1cdffdfb0
// 0x1cdffdfb4
// 0x1cdffdfb8, 0x1cdffdfbc
// 0x1cdffdfc0, 0x1cdffdfcc
func setDefaultContent_0x1cdffdf8c(host: UnsafeMutableRawPointer, newValue: OptionalIDWords) {
    let oldWord1 = host.load(fromByteOffset: 0x20, as: UInt.self)
    host.storeBytes(of: newValue.w0, toByteOffset: 0x18, as: UInt.self)
    host.storeBytes(of: newValue.w1, toByteOffset: 0x20, as: UInt.self)
    bridgeObjectRetain(newValue.w1)
    bridgeObjectRelease(oldWord1)
}

// 0x1d013fad0, 0x1d013fab0
#endif

#if MCUI_UNREAD
@discardableResult
func fn_1cdebd834<T>(_ buf: UnsafeMutablePointer<T>) -> UnsafeMutablePointer<T> {
    buf.deinitialize(count: 1)  // 0x1cdebd878
    return buf  // 0x1cdebd87c
}
@discardableResult
func fn_1cdf257ac<T>(_ src: UnsafePointer<T>, _ dest: UnsafeMutablePointer<T>) -> UnsafeMutablePointer<T> {
    dest.initialize(to: src.pointee)  // 0x1cdf257f8
    return dest  // 0x1cdf257fc
}
func wave9_viewModelInitPartA_0x1cdec849c() {
    let vm = self  // 0x1cdec84b8
    let primaryMetadata = PrimaryMetadata()  // 0x1cdec84d4
    vm[0x10] = primaryMetadata  // 0x1cdec84d8
    let metrics = Metrics()  // 0x1cdec84ec
    // 0x1cdec84f8
    let metricsInner = ClassAt_0x1cdeee5d4()  // 0x1cdec8504
    metricsInner.handlers = [:]  // 0x1cdec8518
    // 0x1cdec851c
    metrics[0x10] = metricsInner  // 0x1cdec8520
    metrics.registrar = Observation.Registrar()  // 0x1cdec8530
    vm[0x18] = metrics  // 0x1cdec8534
    let presentation = Presentation()  // 0x1cdec8550
    vm[0x20] = presentation  // 0x1cdec8554
    // 0x1cdec855c
    let objAt28 = Lifecycle()  // 0x1cdec8568
    objAt28[0x10] = 5  // 0x1cdec8574
    // 0x1cdec857c
    objAt28[Offset_0x1e790f000_0x778] = Observation.Registrar()  // 0x1cdec8584
    vm[0x28] = objAt28  // 0x1cdec8588
    let objAt30 = Geometry()  // 0x1cdec8590
    let slotAt6c8 = objAt30.address(Offset_0x1e790d000_0x6c8)  // 0x1cdec85a8
    // 0x1cdec85b4
    let initialValueE: Set<NowPlayingGeometryIdentifier> = []  // 0x1cdec85b8
    // 0x1cdec85cc
    let type_0x1cdec85cc = call_0x1cdeb0b54(Ptr_0x1e790c208, Ptr_0x1ce215b70)  // 0x1cdec85d0
    slotAt6c8 = Published<type_0x1cdec85cc>(initialValue: initialValueE)  // 0x1cdec85dc
    vm[0x30] = objAt30  // 0x1cdec85e0
    let objAt38 = CurrentItem()  // 0x1cdec85e8
    let slotAtD90 = objAt38.address(Offset_0x1e7910000_0xd90)  // 0x1cdec8600
    var tempSp30 = zeroBytes(40)  // 0x1cdec8610
    var tempSp8 = Stack_0x1cdec8628  // 0x1cdec8628
    fn_1cdf257ac(tempSp30, tempSp8)  // 0x1cdec8634
    // 0x1cdec8640
    let type_0x1cdec8640 = call_0x1cdeb0b54(Ptr_0x1e790c010, Ptr_0x1ce1f53e0)  // 0x1cdec8644
    let initialValueF: CurrentItem.ID? = nil  // 0x1cdec8648
    slotAtD90 = Published<type_0x1cdec8640>(initialValue: initialValueF)  // 0x1cdec8650
    fn_1cdebd834(tempSp30)  // 0x1cdec8660
    vm[0x38] = objAt38  // 0x1cdec8664
    // 0x1cdec866c
    let objAt40 = Backdrop()  // 0x1cdec8678
    vm[0x40] = Init_0x1cdee05a8(objAt40)  // 0x1cdec8684
    // 0x1cdec868c
    let objH = ClassAt_0x1cded00f8()  // 0x1cdec8698
    objH[0x10] = 0  // 0x1cdec86a0
    // 0x1cdec86bc
    objH[0x18] = Word_0x1e7926888_0  // 0x1cdec86c0
    objH[0x20] = Word_0x1e7926888_8  // 0x1cdec86c0
    objH[0x28] = 0  // 0x1cdec86c4
    objH[0x30] = 0  // 0x1cdec86c4
    objH[0x38] = 0x2fe  // 0x1cdec86cc
    objH[0x3a] = 1  // 0x1cdec86d4
    objH[0x40] = [MiniPlayerSubtitle.CopyField: String?]()  // 0x1cdec86dc
    vm[0x58] = objH  // 0x1cdec86e4
    // 0x1cdec86ec
    let objI = ContextMenu()  // 0x1cdec86f8
    objI[0x10] = 0  // 0x1cdec8700
    // 0x1cdec8708
    let slotAtE58 = objI.address(Offset_0x1e7910000_0xe58)  // 0x1cdec870c
    slotAtE58 = Observation.Registrar()  // 0x1cdec871c
    vm[0x60] = objI  // 0x1cdec8720
    let objJ = TimeControl.self  // 0x1cdec8728
    // 0x1cdec8734
    vm[0x68] = Init_0x1cdee451c(objJ)  // 0x1cdec8740
    let objK = ClassAt_0x1ce11a3d8()  // 0x1cdec8748
    objK[0x10] = 0  // 0x1cdec8758
    vm[0x80] = objK  // 0x1cdec875c
    // 0x1cdec8764
    let objAt88Type = MiniPlayerNotice.self  // 0x1cdec8764
}
func wave9_viewModelInitPartB_0x1cdec8770() {
    var obj20 = allocObject(x0, x1, x2) // 0x1cdec8774
    var field22 = obj20 + offset0578 // 0x1cdec8780
    // 0x1cdec8788
    field22.storeEnumTagSinglePayload(tag: 1, emptyCases: 1, type: unreadType3) // 0x1cdec87b8
    obj20.storeByte(offset0628, w24) // 0x1cdec87c4
    obj20.storeWord(offset0568, 0) // 0x1cdec87d0
    obj20.registrar570 = Registrar() // 0x1cdec87e0
    self19.sub88 = obj20 // 0x1cdec87e4
    var obj2 = Debug() // 0x1cdec87ec
    obj2.u16at10 = 0 // 0x1cdec8800
    obj2.u8at12 = 0 // 0x1cdec8804
    var temp30: UInt8 = 0 // 0x1cdec8814
    obj2.publishedFd8 = Published<Bool>(initialValue: false) // 0x1cdec8818
    self19.sub90 = obj2 // 0x1cdec8828
    // 0x1cdec8830
    var obj3 = TrackSections() // 0x1cdec8840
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
    // 0x1cdec8880
    var obj4 = allocObject(x0, x1, x2) // 0x1cdec8890
    var field21 = obj4 + offsetOf0f28 // 0x1cdec889c
    field21.storeEnumTagSinglePayload(tag: 1, emptyCases: 1, type: AppIntentsEntityIdentifier) // 0x1cdec88d4
    obj4.registrarF20 = Registrar() // 0x1cdec88e4
    self19.subA0 = obj4 // 0x1cdec88e8
    var obj5 = allocObject(x0, x1, x2) // 0x1cdec88fc
    var subject5 = PassthroughSubject(obj5) // 0x1cdec8910
    self19.subB8 = subject5 // 0x1cdec8914
    self19.u16atC0 = 0 // 0x1cdec8918
    var obj6 = allocObject(VolumeControlMetadata) // 0x1cdec892c
    // 0x1cdec8934
    self19.subC8 = VolumeControl() // 0x1cdec8938
    var field68 = self19.field68 // 0x1cdec893c
    var x23 = field68.field78 // 0x1cdec8940
    self19.subB0 = x23 // 0x1cdec8944
    // 0x1cdec894c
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
    var obj8 = Artwork.self // 0x1cdec89a4
    var sub8 = Artwork() // 0x1cdec89b8
    // 0x1cdec89c4
    var obj9 = WindowProperties.self // 0x1cdec89d0
    // 0x1cdec89d8
    var sub9 = unreadSub9Init // 0x1cdec89dc
    var obj10 = HostedContent.self // 0x1cdec89e4
    var field24 = HostedContent(transportControls: obj7, windowProperties: sub9) // 0x1cdec8a04
    // 0x1cdec8a14
    var designatedSelf = BackgroundArtwork.self // 0x1cdec8a24
    // 0x1cdec8a40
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
    // 0x1e8d38a30
    let tmpBuf = stackBuffer(sizeFrom: globalObjectWord40) // 0x1cdf5eda0
    self.f0x10 = nil // 0x1cdf5edd4
    self.f0x20 = nil // 0x1cdf5edd8
    weakInitUnknownObject(&self.f0x18, nil) // 0x1cdf5ede4
    self.f0x98 = nil // 0x1cdf5ede8
    // 0x1e0169458
    self.f0xa0 = globalObject0458 // 0x1cdf5edf8
    self.zero16(at: 0x28) // 0x1cdf5ee00
    self.zero16(at: 0x38) // 0x1cdf5ee04
    self.zero16(at: 0x48) // 0x1cdf5ee08
    self.zero16(at: 0x58) // 0x1cdf5ee0c
    self.zero16(at: 0x68) // 0x1cdf5ee10
    self.zero16(at: 0x78) // 0x1cdf5ee14
    self.zero16(at: 0x81) // 0x1cdf5ee18
    self.registrar = Observation.Registrar() // 0x1e635f528
    let weakSelfBox = swift_allocObject(0x1ee69f470, 0x18, 7) // 0x1cdf5ee3c
    weakInit(&weakSelfBox.f0x10, self) // 0x1cdf5ee48
    // 0x1d013dba0
    let mainActorMeta = metadataAccessor0(0) // 0x1cdf5ee54
    let mainActor = MainActor.shared // 0x1d013db90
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
        // 0x1d013dbb0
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
    // 0x1cdebd834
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
    // 0x1d013dbb0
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
    // 0x1cdebd834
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
    //   registrar (offset cell 0x1e7910000+0x8d8 is the inner object's; this one via 0x1ce13ea30): initial Registrar() // 0x1ce13ea30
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
        // 0x1ce13ea20
        let innerRegistrar = Observation.Registrar() // 0x1ce13ea28
        self.p20 = x19
        self.observationRegistrar = Observation.Registrar() // 0x1ce13ea3c
        // 0x1ce13ea40: x0 = self (return value) // 0x1ce13ea40
    }

    init() {
        // UNREAD 0x1ce11a3e4: adrp+add -> class reference at 0x1e790fdf0 (name not in .s) // 0x1ce11a3e4
        // 0x1ce11a3ec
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
