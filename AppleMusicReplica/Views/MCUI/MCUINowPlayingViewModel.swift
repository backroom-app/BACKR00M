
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

@Observable final class BackgroundArtwork {
    weak var snapshotter: UIViewController? = nil
    var _snapshotImage: UIImage? = nil
    var snapshotInputs: BackgroundArtworkSnapshotInputs? = nil
    var snapshotTask: Task<Void, Never>? = nil
    var cancellables: Set<AnyCancellable> = []
}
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
    let hostedContent: HostedContent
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
        let hostedContent = HostedContent(transportControls: transportControls, windowProperties: windowProperties) // 0x1cdec8a04
        self.hostedContent = hostedContent
        #if MCUI_UNREAD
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
        // 0x1cdf35470
        func fn_1cdf35470_store(_ value: PlayerStyle) {
            _playerStyle = value
        }
        // 0x1cdf35360
        func fn_1cdf35360_storedStyle() -> PlayerStyle {
            _playerStyle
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
    // 0x1cdeb1508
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
    // 0x1cded0234
    // UNREAD 0x1cdec894c, 0x1cdec899c
    // 0x1cdffd62c
    // 0x1cdf5ed04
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
    // 0x1cdee451c
    func fn_1cdee451c(_ type: TimeControl.Type) -> TimeControl { TimeControl() }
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
        // 0x1ce156378
        func fn_1ce156378(_ lookupID: MCUI.NowPlayingLookupID, _ duration: Duration, _ animated: Bool) {
            if Duration.zero < duration {
                let session = NoticeSession(id: UUID(), lookupID: lookupID, duration: duration)
                MCUI.nowPlayingLogger.log(level: .default, "Showing mini player notice: \(session.description, privacy: .public). animated: \(animated, privacy: .public)")
                if animated {
                    withAnimation(Animation.default) {
                        // 0x1ce158970
                        fn_1ce158970(self, session)
                    }
                } else {
                    // 0x1ce156c60
                    fn_1ce156c60(session)
                }
                // UNREAD 0x1ce1569b0
                unread_1ce1569b0(self, session, duration)
            } else {
                MCUI.nowPlayingLogger.log(level: .default, "Ignoring request to show mini player notice as duration is negative. lookupID: \(String(describing: lookupID), privacy: .public). duration: \(duration.description). animated: \(animated, privacy: .public)")
            }
        }
        // 0x1ce158970
        func fn_1ce158970(_ a: MiniPlayerNotice, _ b: NoticeSession) {
            // 0x1ce156c60
            a.fn_1ce156c60(b)
        }
        // 0x1ce156c60
        func fn_1ce156c60(_ session: NoticeSession) {
            noticeSession = session
            if miniPlayerContentPosition != .below {
                miniPlayerContentPosition = .below
            }
        }
        // 0x1ce1580c4
        func fn_1ce1580c4() {
            noticeSession = nil
            if miniPlayerContentPosition != .default {
                miniPlayerContentPosition = .default
            }
        }
        // 0x1ce157a74
        func fn_1ce157a74(_ flag: Bool) {
            guard let session = noticeSession else {
                MCUI.nowPlayingLogger.log(level: .default, "Not hiding mini player notice as no notice is shown.")
                return
            }
            // 0x1ce156188
            fn_1ce156188(nil)
            MCUI.nowPlayingLogger.log(level: .default, "Hiding mini player notice: \(session.description, privacy: .public). animated: \(flag, privacy: .public)")
            if flag {
                if miniPlayerContentPosition != .above {
                    miniPlayerContentPosition = .above
                }
                withAnimation(Animation.default) {
                    // 0x1ce15877c
                    fn_1ce1580c4()
                }
            } else {
                fn_1ce1580c4()
            }
        }
        // 0x1ce156188
        func fn_1ce156188(_ task: Task<Void, Never>?) {
            guard let old = _hideTask else {
                if task == nil {
                    _hideTask = nil
                } else {
                    hideTask = task
                }
                return
            }
            guard let task else {
                hideTask = nil
                return
            }
            if old == task {
                _hideTask = task
                old.cancel()
            } else {
                hideTask = task
            }
        }
        // UNREAD 0x1ce1569b0
        func unread_1ce1569b0(_ a: MiniPlayerNotice, _ b: NoticeSession, _ c: Duration) {
            fatalError("UNREAD 0x1ce1569b0")
        }
        // UNREAD 0x1ce158
    }
    // 0x1ce1560d8
    func fn_1ce1560d8(_ a: MiniPlayerNotice) -> Task<Void, Never>? {
        return a.hideTask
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
        // 0x1ce13e9d4
        func fn_1ce13e9d4() {
            volume = 0
            preMuteVolume = nil
            miniPlayer = MiniPlayer()
        }
    }
    // 0x1ce23e858, 0x1cdffd62c
    // 0x1ce14dc44, 0x1cdeeee24, 0x1cdeeeb38, 0x1cdffb04c
    @Observable final class HostedContent {
        // 0x1ce23ea6c
        struct Transition { var from: NowPlayingHostedContentID?; var to: NowPlayingHostedContentID? }
        var contentAvailability: [NowPlayingHostedContentID: Bool]   // 0x1cdffd664
        var defaultContent: NowPlayingHostedContentID?   // 0x1cdffd66c
        var selectedContent: NowPlayingHostedContentID?   // 0x1cdffd670
        var selectedContentReason: HostedContentSelectionReason   // 0x1cdffd674
        var displayedContent: NowPlayingHostedContentID?   // 0x1cdffd678
        var displayedContentSubject: PassthroughSubject<(NowPlayingHostedContentID?, NowPlayingHostedContentID?), Never>   // 0x1cdffd6a4
        var activeTransition: Transition?   // 0x1cdffd6b0
        @ObservationIgnored let transportControls: TransportControls   // 0x1cdffd6c8
        @ObservationIgnored let windowProperties: WindowProperties   // 0x1cdffd6c8

        // 0x1cdffb04c
        func fn_1cdffb04c(_ reason: UInt8) {
            let windowProperties = self.windowProperties
            unread_1cdffb154(registrarAddress(of: windowProperties), windowProperties, unreadKeyPath_1ce1fa9a8())
            let boxA = AllocBoxA()
            boxA.weakSelf = self
            let boxB = AllocBoxB(boxA: boxA, flag: unread_1cdffb164(windowProperties))
            unread_1cdffb234(0, boxB, windowProperties)
        }

        // 0x1cdffd62c
        init(transportControls: TransportControls, windowProperties: WindowProperties) {
            contentAvailability = HostedContent.fn_1ce14dc44([(NowPlayingHostedContentID, Bool)]())   // 0x1cdffd660
            defaultContent = nil   // 0x1cdffd668
            selectedContent = nil   // 0x1cdffd670
            selectedContentReason = .explicit   // 0x1cdffd674
            displayedContent = nil   // 0x1cdffd678
            displayedContentSubject = PassthroughSubject<(NowPlayingHostedContentID?, NowPlayingHostedContentID?), Never>()   // 0x1cdffd6a0
            activeTransition = nil   // 0x1cdffd6b0
            self.transportControls = transportControls   // 0x1cdffd6c8
            self.windowProperties = windowProperties   // 0x1cdffd6c8
            selectedContent = HostedContent.fn_1cdeeee24(UserDefaults.standard).map { NowPlayingHostedContentID(id: $0) }   // 0x1cdffd6f8, 0x1cdffd72c
            defaultContent = UserDefaults.standard.string(forKey: "com.apple.amp.MediaCoreUI.nowPlayingLastSelectedContentID").map { NowPlayingHostedContentID(id: $0) }   // 0x1cdffd82c, 0x1cdffd888
            fn_1cdffb04c(4)   // 0x1cdffd948
        }

        // 0x1cdff8f38
        func select(content: NowPlayingHostedContentID?, reason: HostedContentSelectionReason, flag: Bool) {
            // 0x1cdff9098, 0x1cdff90bc, 0x1cdff90f0, 0x1cdff90fc
            if content == selectedContent && reason == selectedContentReason {
                return
            }

            // 0x1cdff9108, 0x1cdff9128, 0x1cdff9178
            let logger = MCUI.nowPlayingLogger
            // 0x1cdff9184, 0x1cdff92b8
            let oldText = selectedContent?.id ?? "none"
            let newText = content?.id ?? "none"
            // 0x1cdff92f8, 0x1cdff9318
            logger.log(level: .default, "Updated selected content. \(oldText, privacy: .public) -> \(newText, privacy: .public). reason: \(String(describing: reason), privacy: .public)")

            // 0x1cdff9378, 0x1cdff93a4, 0x1cdeeeb38
            if selectedContent != content {
                // 0x1cdff93c0, 0x1cdff9418
                _$observationRegistrar.withMutation(of: self, keyPath: \.selectedContent) {
                    selectedContent = content
                }
            } else {
                // 0x1cdff941c
                selectedContent = content
            }

            // 0x1cdff9428, 0x1cdff9444
            if selectedContentReason != reason {
                _$observationRegistrar.withMutation(of: self, keyPath: \.selectedContentReason) {
                    selectedContentReason = reason
                }
            }

            // 0x1cdff94b0, 0x1cdff94b8
            if selectedContentReason == .explicit {
                // 0x1cdff94d4, 0x1cdff9538
                let defaults = UserDefaults.standard
                // 0x1cdff9504, 0x1cdff9538, 0x1cdff956c
                defaults.setValue(selectedContent.map { $0.id as NSString }, forKey: "com.apple.amp.MediaCoreUI.nowPlayingSelectedContentID")

                // 0x1cdff95a8, 0x1cdff95ac
                if let selected = selectedContent {
                    // 0x1cdff95d0, 0x1cdff9620
                    defaults.setValue(selected.id as NSString, forKey: "com.apple.amp.MediaCoreUI.nowPlayingLastSelectedContentID")

                    // 0x1cdff9634, 0x1cdff9660
                    if defaultContent != selected {
                        // 0x1cdff9664, 0x1cdff96b4
                        _$observationRegistrar.withMutation(of: self, keyPath: \.defaultContent) {
                            defaultContent = selected
                        }
                    } else {
                        // 0x1cdff96b8
                        defaultContent = selected
                    }
                }
            }

            // 0x1cdff96c4, 0x1cdff96c8
            fn_1cdff9874(flag)
        }

        // 0x1cdff9874
        func fn_1cdff9874(_ flag: Bool) {
            guard let selected = selectedContent else {
                unread_1cdff99dc(nil, flag) // 0x1cdff99bc
                return
            }
            if contentAvailability[selected] == true {
                unread_1cdff99dc(selected, flag) // 0x1cdff998c
            } else {
                unread_1cdff99dc(nil, flag) // 0x1cdff99bc
            }
        }

        func unread_1cdff99dc(_ content: NowPlayingHostedContentID?, _ flag: Bool) { fatalError("UNREAD 0x1cdff99dc") }

        // 0x1ce14dc44
        static func fn_1ce14dc44(_ pairs: [(NowPlayingHostedContentID, Bool)]) -> [NowPlayingHostedContentID: Bool] {
            // 0x1cdeb0b54
            return Dictionary(uniqueKeysWithValues: pairs)
        }

        // 0x1cdeeee24
        static func fn_1cdeeee24(_ defaults: UserDefaults) -> String? {
            defaults.string(forKey: "com.apple.amp.MediaCoreUI.nowPlayingSelectedContentID") ?? defaults.string(forKey: "com.apple.amp.MediaCoreUI.nowPlayingSelectedFooterButton")   // 0x1cdeeee68, 0x1cdeeeea4
        }

        // 0x1cdff9710
        func fn_1cdff9710(_ value: NowPlayingHostedContentID) {
            guard defaultContent == nil else { return }   // 0x1cdff97b0
            defaultContent = value   // 0x1cdff97d8, 0x1cdff983c
        }
    }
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
// 0x1ce14dd50
// UNREAD 0x1e0169450
// 0x1d013e990, 0x1d0140050
// 0x1d013fad0, 0x1d013ff30

import Foundation

// 0x1ce14dd50
func fn_1ce14dd50(_ source: Any) -> Any {
    let count = unread_1ce14dd50_count(source)
    guard count != 0 else {
        return unread_1ce14dd50_emptySingleton()
    }
    // 0x1cdeb0b54
    let newStorage = unread_1d013e990(count)
    // 0x1d0140050
    // 0x1cdeb0b54
    var index = 0
    while index < count {
        let keySlot = unread_1ce14dd50_keySlot(source, index)
        // 0x1ce095d10
        let (bucket, found) = unread_1ce095d10_bucketFor(keySlot)
        precondition(!found)
        unread_1ce14dd50_setOccupied(newStorage, bucket)
        // 0x1d013c680
        unread_1ce14dd50_copyKey(keySlot, newStorage, bucket)
        unread_1ce14dd50_copyValue(keySlot, newStorage, bucket)
        unread_1ce14dd50_incrementCount(newStorage)
        // 0x1d013fad0
        index += 1
    }
    // 0x1d013ff30
    return newStorage
}

// UNREAD 0x1ce14dd50
func unread_1ce14dd50_count(_ storage: Any) -> Int { fatalError("UNREAD 0x1ce14dd50") }
// UNREAD 0x1ce14dd50
func unread_1ce14dd50_emptySingleton() -> Any { fatalError("UNREAD 0x1ce14dd50") }
// UNREAD 0x1ce14dd50
func unread_1ce14dd50_keySlot(_ source: Any, _ index: Int) -> Any { fatalError("UNREAD 0x1ce14dd50") }
// UNREAD 0x1ce14dd50
func unread_1ce14dd50_setOccupied(_ storage: Any, _ bucket: Int) { fatalError("UNREAD 0x1ce14dd50") }
// UNREAD 0x1ce14dd50
func unread_1ce14dd50_copyKey(_ keySlot: Any, _ storage: Any, _ bucket: Int) { fatalError("UNREAD 0x1ce14dd50") }
// UNREAD 0x1ce14dd50
func unread_1ce14dd50_copyValue(_ keySlot: Any, _ storage: Any, _ bucket: Int) { fatalError("UNREAD 0x1ce14dd50") }
// UNREAD 0x1ce14dd50
func unread_1ce14dd50_incrementCount(_ storage: Any) { fatalError("UNREAD 0x1ce14dd50") }
// UNREAD 0x1ce095d10
func unread_1ce095d10_bucketFor(_ keySlot: Any) -> (bucket: Int, found: Bool) { fatalError("UNREAD 0x1ce095d10") }
// UNREAD 0x1d013e990
func unread_1d013e990(_ capacity: Int) -> Any { fatalError("UNREAD 0x1d013e990") }
// 0x1ce095d10
func fn_1ce095d10(_ keySlot: Any, _ storage: Any) -> (bucket: Int, found: Bool) {
    let seed = unread_1ce095d10_seed(storage)
    let hash = unread_1ce095d10_rawHash(keySlot, seed)
    return fn_1ce096728(keySlot, hash, storage)
}
// UNREAD 0x1ce095d10
func unread_1ce095d10_seed(_ storage: Any) -> Int { fatalError("UNREAD 0x1ce095d10") }
// UNREAD 0x1ce095d10
func unread_1ce095d10_rawHash(_ keySlot: Any, _ seed: Int) -> Int { fatalError("UNREAD 0x1ce095d10") }
// 0x1ce096728
func fn_1ce096728(_ keySlot: Any, _ hash: Int, _ storage: Any) -> (bucket: Int, found: Bool) {
    let mask = ~(-1 << unread_1ce096728_byte20(storage))
    var bucket = hash & mask
    guard unread_1ce096728_occupied(storage, bucket) else { return (bucket, false) }
    while true {
        if unread_1ce096728_keyEquals(storage, bucket, keySlot) { return (bucket, true) }
        bucket = (bucket + 1) & mask
        guard unread_1ce096728_occupied(storage, bucket) else { return (bucket, false) }
    }
}
// UNREAD 0x1ce096728
func unread_1ce096728_byte20(_ storage: Any) -> Int { fatalError("UNREAD 0x1ce096728") }
// UNREAD 0x1ce096728
func unread_1ce096728_occupied(_ storage: Any, _ bucket: Int) -> Bool { fatalError("UNREAD 0x1ce096728") }
// UNREAD 0x1ce096728
func unread_1ce096728_keyEquals(_ storage: Any, _ bucket: Int, _ keySlot: Any) -> Bool { fatalError("UNREAD 0x1ce096728") }

// 0x1cdeb0b54
// UNREAD 0x1d013e990
// 0x1cded3bf0
func fn_1cded3bf0(_ key: String, _ storage: Any) -> (bucket: Int, found: Bool) {
    return fn_1cded3c08(key, storage, fn_1cded3f28)
}

// 0x1cded3c08
func fn_1cded3c08(_ key: String, _ storage: Any, _ find: (String, Int, Any) -> (bucket: Int, found: Bool)) -> (bucket: Int, found: Bool) {
    let seed = unread_1cded3c08_seed(storage)
    // UNREAD 0x1cded3c08
    var hasher = unread_1cded3c08_hasher(seed)
    key.hash(into: &hasher)
    let hash = unread_1cded3c08_finalize(&hasher)
    return find(key, hash, storage)
}

// UNREAD 0x1cded3c08
func unread_1cded3c08_seed(_ storage: Any) -> Int { fatalError("UNREAD 0x1cded3c08") }
// UNREAD 0x1cded3c08
func unread_1cded3c08_hasher(_ seed: Int) -> Hasher { fatalError("UNREAD 0x1cded3c08") }
// UNREAD 0x1cded3c08
func unread_1cded3c08_finalize(_ hasher: inout Hasher) -> Int { fatalError("UNREAD 0x1cded3c08") }

// 0x1cded3f28
func fn_1cded3f28(_ key: String, _ hash: Int, _ storage: Any) -> (bucket: Int, found: Bool) {
    let scale = unread_1cded3f28_scale(storage)
    let notMask = -1 << Int(scale)
    let mask = ~notMask
    var bucket = hash & mask
    while unread_1cded3f28_isOccupied(storage, bucket) {
        if unread_1cded3f28_keyAt(storage, bucket) == key {
            return (bucket: bucket, found: true)
        }
        bucket = (bucket + 1) & mask
    }
    return (bucket: bucket, found: false)
}

// UNREAD 0x1cded3f28
func unread_1cded3f28_scale(_ storage: Any) -> UInt8 { fatalError("UNREAD 0x1cded3f28") }
// UNREAD 0x1cded3f28
func unread_1cded3f28_isOccupied(_ storage: Any, _ bucket: Int) -> Bool { fatalError("UNREAD 0x1cded3f28") }
// UNREAD 0x1cded3f28
func unread_1cded3f28_keyAt(_ storage: Any, _ bucket: Int) -> String { fatalError("UNREAD 0x1cded3f28") }
// UNREAD 0x1e0169450
// UNREAD 0x1d0140050
// UNREAD 0x1d013ff30
// UNREAD 0x1d013fad0

// UNREAD 0x1ce14dc44
// 0x1cdeeee24
import Foundation

// 0x1cdeeee24
// 0x1cdeeeee4, 0x1cdeeeee8
// 0x1cdeeee24
// 0x1cdeeeb38
// 0x1cdeeeb38
// 0x1d013ed40
// 0x1d013fad0, 0x1d013fab0

// 0x1cdeeeb38

// 0x1cdffb04c
// 0x1cdffb04c

import Observation

// UNREAD 0x1ce1fa9a8
// UNREAD 0x1cdffb1e8, 0x1e0168000
// UNREAD 0x1cdffb1f4, 0x1e0169430
// 0x1cdffb240

extension HostedContent {
    // UNREAD 0x1cdffb04c
}

#endif
private func unreadKeyPath_1ce1fa9a8() -> AnyKeyPath { fatalError("UNREAD 0x1ce1fa9a8") }
// 0x1cdee44d4
private func registrarAddress(of obj: AnyObject) -> Any { fatalError("UNREAD ivar 0x1e7911000+0x7b0") }
private func fieldRaw64(of obj: AnyObject, at off: Int) -> UInt64 { fatalError("UNREAD ivar 0x1e6362000+0x260") }
private final class AllocBoxA { weak var weakSelf: AnyObject? = nil }
private func unread_1cdffb154(_ registrar: Any, _ subject: AnyObject, _ keyPath: AnyKeyPath) { fatalError("UNREAD 0x1cdffb154") }
private func unread_1cdffb164(_ windowProperties: AnyObject) -> UInt8 { fatalError("UNREAD 0x1cdffb164") }
private func unread_1cdffb234(_ options: Int, _ boxB: AllocBoxB, _ windowProperties: AnyObject) { fatalError("UNREAD 0x1cdffb234") }
private final class AllocBoxB { let boxA: AllocBoxA; let flag: UInt8; init(boxA: AllocBoxA, flag: UInt8) { self.boxA = boxA; self.flag = flag } }
#if MCUI_UNREAD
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
        _$observationRegistrar = Any() // 0x1cdf5ee28
        let taskA = Task<Void, Never>(priority: nil) { @MainActor [weak self] in // 0x1cdf5f068
            await unread_1ce1ee948(self, artwork, hostedContent, windowProperties) // 0x1ce1ee918
        }
        cancellables.insert(AnyCancellable { taskA.cancel() }) // 0x1cdf5f538
        let taskB = Task<Void, Never>(priority: nil) { @MainActor [weak self] in // 0x1cdf5f2b8
            await unread_1ce1ee948(self) // 0x1ce1ee938
        }
        cancellables.insert(AnyCancellable { taskB.cancel() }) // 0x1cdf5fb44

        // 0x1cdf5ed60, 0x1cdf5ed70, 0x1cdeb0b54, 0x1e7913000, 0x1ce1f3000
        // 0x1cdeb0b54, 0x1e7913000
        // 0x1cdf5ed74, 0x1cdf5ed9c, 0x1e8d38a30
        // 0x1cdf5ed98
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

        // 0x1cdf5f0c8, 0x1cdf5f0d4
        // 0x1ce074d08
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
func fn_1cdffd504(_ context: HostedContentApplyContext) { context.hostedContent.react(context.old, context.new) } // 0x1cdffd504

// 0x1cdffd52c
// 0x1cdffd52c
// 0x1cdffd530
// 0x1cdffd534, 0x1cdffb8ec
// 0x1cdffb8ec
// 0x1cdffd52c

// 0x1cdffe54c
// 0x1cdffe54c
// 0x1cdffe558, 0x1cdffdf24
// 0x1cdffe55c, 0x1cdffe560
final class HostedContentSelectedMutationContext { var hostedContent: HostedContent; var newValue: ID?; init(hostedContent: HostedContent, newValue: ID?) { self.hostedContent = hostedContent; self.newValue = newValue } }
func fn_1cdffdf24(_ context: HostedContentSelectedMutationContext) { context.hostedContent.selectedContent = context.newValue } // 0x1cdffdf24, 0x1cdf36f04
func fn_1cdffe54c(_ context: HostedContentSelectedMutationContext) { fn_1cdffdf24(context) } // 0x1cdffe54c

// 0x1cdffdf8c
func fn_1cdffdf8c(_ context: HostedContentSelectedMutationContext) {
    context.hostedContent.selectedContent = context.newValue // 0x1cdffdfa0, 0x1cdffdfa4, 0x1cdffdfa8, 0x1cdffdfac, 0x1cdffdfb0, 0x1cdffdfb4, 0x1cdffdfb8, 0x1cdffdfbc
}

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

    // 0x1cdff8f38
    func select(_ id: ID?, _ reason: Reason, _ flag: Bool) {
        // 0x1cdff9098, 0x1cdff90bc, 0x1cdff90f0
        if id == selectedContent {
            // 0x1cdff90fc
            if reason == selectedContentReason { return }
        }

        // 0x1cdff9108, 0x1cdff9128, 0x1cdff9178
        let logger = MCUI.nowPlayingLogger
        if logger.isEnabled(type: .default) {
            // 0x1cdff9184, 0x1cdff92b8
            let oldText = selectedContent ?? "none"
            let newText = id ?? "none"
            // 0x1cdff92f8, 0x1cdff9318
            logger.log(level: .default, "Updated selected content. \(oldText, privacy: .public) -> \(newText, privacy: .public). reason: \(String(describing: reason), privacy: .public)")
        }

        // 0x1cdff9378, 0x1cdff93a4
        if fn_1cdeeeb38(selectedContent?.id, id) {
            // 0x1cdff93c0, 0x1cdff9418
            _$observationRegistrar.withMutation(of: self, keyPath: \.selectedContent) {
                selectedContent = id
            }
        } else {
            // 0x1cdff941c
            selectedContent = id
        }

        // 0x1cdff9428, 0x1cdff9444
        if selectedContentReason != reason {
            _$observationRegistrar.withMutation(of: self, keyPath: \.selectedContentReason) {
                selectedContentReason = reason
            }
        }

        // 0x1cdff94b0, 0x1cdff94b8
        if selectedContentReason == .explicit {
            // 0x1cdff94d4, 0x1cdff9538
            let defaults = UserDefaults.standard
            defaults.setValue(selectedContent.map { $0 as NSString }, forKey: "com.apple.amp.MediaCoreUI.nowPlayingSelectedContentID")

            // 0x1cdff95a8, 0x1cdff95ac
            if let selected = selectedContent {
                // 0x1cdff95d0, 0x1cdff9620
                defaults.setValue(selected as NSString, forKey: "com.apple.amp.MediaCoreUI.nowPlayingLastSelectedContentID")

                // 0x1cdff9634, 0x1cdff9660
                let lastSelected = defaultContent
                if fn_1cdeeeb38(lastSelected?.id, selected) {
                    // 0x1cdff9664, 0x1cdff96b4
                    _$observationRegistrar.withMutation(of: self, keyPath: \.defaultContent) {
                        defaultContent = selected
                    }
                } else {
                    // 0x1cdff96b8
                    defaultContent = selected
                }
            }
        }

        // 0x1cdff96c4, 0x1cdff96c8
        fn_1cdff9874(flag)
    }

    // 0x1cdeeeb38
    private func fn_1cdeeeb38(_ a: String?, _ b: String?) -> Bool {
        guard let a else { return b != nil }
        guard let b else { return true }
        return a != b
    }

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

// 0x1cdff8f38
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
func fn_1cdfb3c20(_ a: Any) -> Any {
    // 0x1cdfb3c44
    // 0x1cdfb3c6c
    return a
}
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
func fn_1cdffde10(_ context: HostedContentSelectedMutationContext) { fn_1cdffdf8c(context) } // 0x1cdffde1c
#endif

#if MCUI_UNREAD
// UNREAD 0x1cdeeeb38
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
            fn_1cdff99dc(nil, flag) // 0x1cdff99bc
            return
        }
        _$observationRegistrar.access(self, keyPath: \.contentAvailability) // 0x1cdff993c
        if contentAvailability[selected] == true {
            fn_1cdff99dc(selected, flag) // 0x1cdff998c
        } else {
            fn_1cdff99dc(nil, flag) // 0x1cdff99bc
        }
    }

    // 0x1cdff99dc
    func fn_1cdff99dc(_ content: ID?, _ flag: Bool) {
        // 0x1cdff9d50, 0x1cdff9d64
        let oldContent = _displayedContent
        // 0x1cdff9d80, 0x1cdff9d8c, 0x1cdffa1a4, 0x1cdffa1c8, 0x1cdffa28c
        if oldContent == content {
            return
        }
        // 0x1cdff9e14, 0x1cdff9e68, 0x1cdff9e80
        let logger = MCUI.nowPlayingLogger
        let oldText = oldContent ?? "nil"
        let newText = content ?? "nil"
        // 0x1cdff9e90, 0x1cdff9fb4
        if logger.isEnabled(type: .default) {
            logger.log(level: .default, "Displayed content changing from \(oldText, privacy: .public) to \(newText, privacy: .public), animated=\(flag, privacy: .public)")
        }
        // 0x1cdffa010, 0x1cdffa050, 0x1cdffa054
        var target: AnyObject? = nil
        if let oldContent {
            target = unread_1cdffa054_target(oldContent)
        }
        if flag {
            // 0x1cdffa2b8
            unread_1cdffa2b8_flagged(target, content)
            return
        }
        // 0x1cdffa0b0, 0x1cdffa0b8
        unread_1cdffa0b8_delegateCall(target)
        // 0x1cdffa0f0, 0x1cdffa0f4
        if unread_1cdffa0f4_transportFlag() {
            // 0x1cdffa10c
            unread_1cdffa10c_setFlag()
        } else {
            // 0x1cdffa1d4, 0x1cdffa1dc
            unread_1cdffa1d4_clearFlag()
        }
        // 0x1cdffa1e4, 0x1cdffa208, 0x1cdeeeb38
        if fn_1cdeeeb38(_displayedContent, content) {
            // 0x1cdffa21c
            _$observationRegistrar.withMutation(of: self, keyPath: \._displayedContent) {
                _displayedContent = content
            }
        } else {
            // 0x1cdffa274, 0x1cdff8610
            unread_1cdff8610(content)
        }
    }

    // 0x1cdff8610
    func unread_1cdff8610(_ content: ID?) { fatalError("UNREAD 0x1cdff8610") }
}

func unread_1cdffa054_target(_ key: ID) -> AnyObject? { fatalError("UNREAD 0x1cdffa054") }
func unread_1cdffa2b8_flagged(_ target: AnyObject?, _ content: ID?) { fatalError("UNREAD 0x1cdffa2b8") }
func unread_1cdffa0b8_delegateCall(_ target: AnyObject?) { fatalError("UNREAD 0x1cdffa0b8") }
func unread_1cdffa0f4_transportFlag() -> Bool { fatalError("UNREAD 0x1cdffa0f4") }
func unread_1cdffa10c_setFlag() { fatalError("UNREAD 0x1cdffa10c") }
func unread_1cdffa1d4_clearFlag() { fatalError("UNREAD 0x1cdffa1d4") }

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
// 0x1cdf36f04

// 0x1cdffdf8c
// 0x1cdffdf8c, 0x1cdffdf98, 0x1cdffdfc0
// 0x1cdffdf9c, 0x1cdffdfa4
// 0x1cdffdfa8, 0x1cdffdfb0
// 0x1cdffdfb4
// 0x1cdffdfb8, 0x1cdffdfbc
// 0x1cdffdfc0, 0x1cdffdfcc
// UNREAD 0x1cdffdf8c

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
    metrics.registrar = Any()  // 0x1cdec8530
    vm[0x18] = metrics  // 0x1cdec8534
    let presentation = Presentation()  // 0x1cdec8550
    vm[0x20] = presentation  // 0x1cdec8554
    // 0x1cdec855c
    let objAt28 = Lifecycle()  // 0x1cdec8568
    objAt28[0x10] = 5  // 0x1cdec8574
    // 0x1cdec857c
    objAt28[Offset_0x1e790f000_0x778] = Any()  // 0x1cdec8584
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
    slotAtE58 = Any()  // 0x1cdec871c
    vm[0x60] = objI  // 0x1cdec8720
    let objJ = TimeControl.self  // 0x1cdec8728
    // 0x1cdec8734
    vm[0x68] = fn_1cdee451c(objJ)  // 0x1cdec8740
    let objK = ClassAt_0x1ce11a3d8()  // 0x1cdec8748
    objK[0x10] = 0  // 0x1cdec8758
    vm[0x80] = objK  // 0x1cdec875c
    // 0x1cdec8764
    let objAt88Type = MiniPlayerNotice.self  // 0x1cdec8764
}
// UNREAD 0x1cdec8770
// UNREAD 0x1cdf5ed04
// UNREAD 0x1cdf5f030
// UNREAD 0x1ce11a3e4
// 0x1cdee451c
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
