
import SwiftUI
import Combine
import Observation
import AppIntents
import SwiftUIPrivate
import ObservationPrivate

extension MCUI {

    // 0x1ce23f93c, 0x1ce01e310, 0x1ce01e428
    struct NowPlayingTrackSection: Hashable {
        let title: String
        let startTime: Double
        let endTime: Double
    }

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
    enum RelativePlayheadPosition: Equatable { case inSection(index: Int), betweenSections(playedSectionCount: Int) }   // 0x1ce0175c8, 0x1ce01f2b8
    // 0x1ce240424
    enum TransportButtonAction { case tap, holdBegin, holdEnd }
    // 0x1ce24057c, 0x1ce240560
    struct TransportControlsAvailabilityFlags: Equatable { var leading: Bool; var center: Bool; var trailing: Bool }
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
    struct BackgroundArtworkViewGeometry: Equatable {   // 0x1cdf5e760
        var size: CGSize
        var displayScale: CGFloat
        var safeAreaInsets: EdgeInsets
        var layoutMargins: EdgeInsets
    }
    // 0x1ce239938
    enum BackgroundArtworkVariant: Equatable {   // 0x1cdf5e828
        case regular(metadataTopY: CGFloat), regularExtendedWithHostedContent(metadataTopY: CGFloat), compact, compactLandscape
    }
    // 0x1ce23991c
    struct BackgroundArtworkSnapshotInputs: Equatable {   // 0x1cdf5e6f0, 0x1cdf5ea00
        var image: UIImage
        var viewGeometry: BackgroundArtworkViewGeometry
        var variant: BackgroundArtworkVariant
    }
    // 0x1ee6b9720, 0x1ce217b40
    @MainActor protocol BackgroundArtworkSnapshotter: AnyObject {
        func fn_1ce1bca6c(_ inputs: BackgroundArtworkSnapshotInputs) async -> UIImage?
    }

@Observable final class BackgroundArtwork {
    var _snapshotImage: UIImage? = nil
    @ObservationIgnored weak var snapshotter: (any BackgroundArtworkSnapshotter)? = nil
    @ObservationIgnored var snapshotInputs: BackgroundArtworkSnapshotInputs? = nil
    @ObservationIgnored var snapshotTask: Task<Void, Never>? = nil
    @ObservationIgnored var cancellables: Set<AnyCancellable> = []

    // 0x1cdf5ed04
    @MainActor init(artwork: Artwork, hostedContent: HostedContent, windowProperties: WindowProperties) {
        _snapshotImage = nil   // 0x1cdf5edd4
        snapshotter = nil   // 0x1cdf5ede4
        snapshotTask = nil   // 0x1cdf5ede8
        cancellables = []   // 0x1cdf5edf8
        snapshotInputs = nil   // 0x1cdf5ee18
#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM
        // 0x1cdf5ee28
        let taskA = Task { @MainActor [weak self] in   // 0x1cdf5f068, 0x1ce1ee918, 0x1cdf5f360, 0x1cdf5ba10
            let observations = Observations { MCUI.NPVM.fn_1cdf5d69c(windowProperties, artwork, hostedContent) }   // 0x1cdf5bc90, 0x1cdf5f668
            for await inputs in observations.removeDuplicates() {   // 0x1cdf5bce0, 0x1cdf5bd2c, 0x1cdf5c030
                guard let self else { continue }   // 0x1cdf5c9d4, 0x1cdf5ca94
                self.snapshotInputs = inputs   // 0x1cdf5ca40
                fn_1cdf5b094(self)   // 0x1cdf5ca78
            }
        }
        cancellables.insert(AnyCancellable { taskA.cancel() })   // 0x1cdf5f0c0, 0x1cdf5f0d4
        let taskB = Task { @MainActor [weak self] in   // 0x1cdf5f2b8, 0x1ce1ee938, 0x1cdf5f580, 0x1cdf5cfcc
            for await _ in NotificationCenter.default.notifications(named: UIApplication.didBecomeActiveNotification, object: nil) {   // 0x1cdf5d13c, 0x1cdf5d15c, 0x1e015fd08, 0x1cdf5d170, 0x1cdf5d244
                if let self {   // 0x1cdf5d53c
                    fn_1cdf5b094(self)   // 0x1cdf5d548
                }
            }
        }
        cancellables.insert(AnyCancellable { taskB.cancel() })   // 0x1cdf5f30c, 0x1cdf5f334
#endif
    }
}

#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM
// 0x1cdf5d69c
@MainActor static func fn_1cdf5d69c(_ windowProperties: WindowProperties, _ artwork: Artwork, _ hostedContent: HostedContent) -> BackgroundArtworkSnapshotInputs? {
    guard !windowProperties.isInteractivelyResizing else { return nil }   // 0x1cdf5d74c, 0x1cdf5d758
    guard let treatment = artwork.displayedTreatment as? NowPlayingBackgroundStaticArtworkTreatment else { return nil }   // 0x1cdf5d7bc, 0x1cdf5d810
    guard treatment.placements(for: windowProperties.deviceMetrics!).contains(.background) else { return nil }   // 0x1cdf5d87c, 0x1cdf5d8cc, 0x1cdf5d8fc
    guard let image = treatment.image else { return nil }   // 0x1cdf5d910
    let size = windowProperties.deviceMetrics!.size!   // 0x1cdf5d940, 0x1cdf5d968
    let displayScale = windowProperties.displayScale   // 0x1cdf5d994, 0x1cdf5d99c
    let safeAreaInsets = windowProperties.safeAreaInsets   // 0x1cdf5d9c4, 0x1cdf5d9cc
    let layoutMargins = windowProperties.deviceMetrics!.layoutMargins   // 0x1cdf5d9f4, 0x1cdf5da0c
    let deviceMetrics = windowProperties.deviceMetrics!   // 0x1cdf5da38, 0x1cdf5da50
    let hasHostedContent = hostedContent.displayedContent != nil   // 0x1cdf5dad4, 0x1cdf5dae4
    let variant = BackgroundArtworkVariant.fn_1cdf5f7b0(deviceMetrics, hasHostedContent)   // 0x1cdf5daf8
    return BackgroundArtworkSnapshotInputs(
        image: image,
        viewGeometry: BackgroundArtworkViewGeometry(size: size, displayScale: displayScale, safeAreaInsets: safeAreaInsets, layoutMargins: layoutMargins),
        variant: variant)   // 0x1cdf5db38
}
#endif
@Observable final class TrackSections {
    var sections: [Cell] = []   // 0x1cdec8844
    var annotation: Text? = nil   // 0x1cdec884c
    var playheadPosition: RelativePlayheadPosition? = nil {   // 0x1cdec8854, 0x1cdec885c, 0x1ce01f28c
        didSet { fn_1ce01e9b8(oldValue) }   // 0x1ce01f324, 0x1ce02164c
    }
    var isExpanded: Bool = false   // 0x1cdec885c

    // 0x1ce01e9b8
    func fn_1ce01e9b8(_ oldValue: MCUI.NPVM.RelativePlayheadPosition?) {
        guard playheadPosition != oldValue else { return }   // 0x1ce01eb28, 0x1ce01eb30, 0x1ce01eb80
        switch playheadPosition {   // 0x1ce01eba8, 0x1ce01ebb8, 0x1ce01ebc0
        case nil:
            MCUI.nowPlayingLogger.log(level: .default, "TrackSections current section cleared.")   // 0x1ce01ebe8, 0x1ce01ec68
        case .betweenSections(let playedSectionCount)?:
            MCUI.nowPlayingLogger.log(level: .default, "TrackSections playhead position moved out of section, playedSectionCount=\(playedSectionCount).")   // 0x1ce01ecb0, 0x1ce01ed3c
        case .inSection(let index)?:
            if index < sections.count {   // 0x1ce01ed94, 0x1ce01edbc
                MCUI.nowPlayingLogger.log(level: .default, "TrackSections playhead position moved into section \"\(self.sections[index].section.title, privacy: .public)\".")   // 0x1ce01ee7c, 0x1ce01eea8, 0x1ce01eecc, 0x1ce01ef04
            } else {
                MCUI.nowPlayingLogger.log(level: .error, "TrackSections playhead position moved into invalid section index \(index) for sections count \(self.sections.count).")   // 0x1ce01efc4, 0x1ce01f028, 0x1ce01f06c
            }
        }
    }
#if MCUI_APPLE_INTERNAL
    // 0x1ce01f788
    func fn_1ce01f788(_ sections: [MCUI.NowPlayingTrackSection], _ annotation: Text?, _ snapshot: MCUI.NPVM.DurationSnapshot?) {
        let sectionsUnchanged = sections == self.sections.map { $0.section }   // 0x1ce1fda90, 0x1cded38dc
        let annotationUnchanged = annotation == self.annotation   // 0x1ce1fdab8, 0x1d0177fc0
        if sectionsUnchanged && annotationUnchanged { return }   // 0x1ce01fb8c, 0x1ce01fc1c
        let message = "TrackSections updated with \(sections.count) sections and annotation=\(annotation != nil)."   // 0x1ce01fc58, 0x1ce01fcac
        if sections.isEmpty {   // 0x1ce01fcf4
            MCUI.nowPlayingLogger.log(level: .default, "\(message, privacy: .public)")   // 0x1e79267a0, 0x1ce01ff98
        } else {
            MCUI.nowPlayingLogger.log(level: .default, "\(message, privacy: .public)\n\n\(sections.map { Self.fn_1ce0205bc($0) }.joined(separator: "\n"), privacy: .public)")   // 0x1e79267a0, 0x1ce0205bc, 0x1d013d370, 0x1ce0200f4
        }
        if isExpanded {   // 0x1ce1fdae0
            isExpanded = false   // 0x1ce02158c
        }
        if !sectionsUnchanged {   // 0x1ce020250
            let cells = sections.compactMap { Self.fn_1ce020890($0) }   // 0x1ce020890
            withAnimation(MCUI.global_1e7926640) {   // 0x1e79063b0, 0x1d0148680
                self.sections = cells   // 0x1ce02154c, 0x1ce020c68
            }
            var elapsed = 0.0
            if let snapshot {   // 0x1ce02035c
                let now = Date.now.timeIntervalSinceReferenceDate   // 0x1d013c870, 0x1d0153df0
                let position = snapshot.elapsedDuration + snapshot.rate * (now - snapshot.snapshotTime)
                let clamped = snapshot.duration < position ? snapshot.duration : position
                elapsed = clamped >= 0 ? clamped : 0
            }
            let position = fn_1ce01f4ac(elapsed)   // 0x1ce01f4ac
            if playheadPosition != position {   // 0x1ce1fdb08
                playheadPosition = position   // 0x1ce01f28c
            }
        }
        if !annotationUnchanged {   // 0x1ce02046c
            withAnimation(MCUI.global_1e7926640) {   // 0x1e79063b0, 0x1d0148680
                self.annotation = annotation   // 0x1ce021568, 0x1ce020da0
            }
        }
    }

    // 0x1ce0205bc
    static func fn_1ce0205bc(_ section: MCUI.NowPlayingTrackSection) -> String {
        let formatter = global_1e7908318   // 0x1e7908310
        let start = formatter.string(from: section.startTime) ?? "?"   // 0x1ce020610
        let duration = section.endTime - section.startTime
        let end = formatter.string(from: section.endTime) ?? "?"   // 0x1ce02064c
        let formattedDuration = formatter.string(from: duration) ?? "?"   // 0x1ce020684
        return "<title: \(section.title), startTime: \(section.startTime) (\(start)), endTime: \(section.endTime) (\(end)), duration: \(duration) (\(formattedDuration)))>"
    }

    // 0x1ce020890
    static func fn_1ce020890(_ section: MCUI.NowPlayingTrackSection) -> Cell? {
        let duration = section.endTime - section.startTime
        let widestFormattedTimeRemaining = MCUI.global_1e7906168.string(fromSeconds: duration)   // 0x1e7906160, 0x1d00e5440
        let formattedDuration = global_1e79060d8.string(from: duration)   // 0x1e79060d0, 0x1d0043750
        let axDurationFormatted = AXDurationStringForDurationWithSeconds(duration, false)   // 0x1d0178530
        guard let formattedDuration, let axDurationFormatted else {
            MCUI.nowPlayingLogger.log(level: .error, "Failed to format track section duration for section with title: \n\(section.title) and duration: \(duration)")   // 0x1e79267a0, 0x1ce020b64
            return nil
        }
        return Cell(section: section, widestFormattedTimeRemaining: widestFormattedTimeRemaining, formattedDuration: formattedDuration, axDurationFormatted: axDurationFormatted)   // 0x1cded3784
    }

    // 0x1ce021468
    nonisolated(unsafe) static let global_1e7908318: DateComponentsFormatter = {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute, .second]
        formatter.unitsStyle = .positional
        formatter.zeroFormattingBehavior = .dropLeading
        return formatter
    }()

    // 0x1ce021500
    nonisolated(unsafe) static let global_1e79060d8: DateComponentsFormatter = {
        let formatter = DateComponentsFormatter()
        formatter.unitsStyle = .abbreviated
        formatter.allowedUnits = [.minute, .second]
        return formatter
    }()
#endif
    @ObservationIgnored var platterFrame: CGRect = .zero   // 0x1cdec8860
    // 0x1ce23f9a0
    class Cell {
        let section: MCUI.NowPlayingTrackSection
        let widestFormattedTimeRemaining: String
        let formattedDuration: String
        let axDurationFormatted: String
        init(section: MCUI.NowPlayingTrackSection, widestFormattedTimeRemaining: String, formattedDuration: String, axDurationFormatted: String) {
            self.section = section
            self.widestFormattedTimeRemaining = widestFormattedTimeRemaining
            self.formattedDuration = formattedDuration
            self.axDurationFormatted = axDurationFormatted
        }
    }
}
@Observable final class AppIntents {
    var appEntityIdentifier: EntityIdentifier?   // 0x1ce24b70c, 0x1e7910f28
}

@MainActor class NowPlayingViewModel: ObservableObject {
    let primaryMetadata: PrimaryMetadata
    let metrics: Metrics
    let presentation: Presentation
    let lifecycle: Lifecycle
    let geometry: Geometry
    let currentItem: CurrentItem
    let backdrop: Backdrop
    let artwork: Artwork
    let backgroundArtwork: BackgroundArtwork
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
    let trackSections: TrackSections
    let appIntents: AppIntents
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
        trackSections = TrackSections() // 0x1cdec8830
        appIntents = AppIntents() // 0x1cdec88a4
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
        backgroundArtwork = BackgroundArtwork(artwork: artwork, hostedContent: hostedContent, windowProperties: windowProperties) // 0x1cdec8a40, 0x1cdf5ed04
    }
}
}

// 0x1ce238530
// 0x1ce238640
// 0x1ce23f9a0
// 0x1ce247f38
// 0x1ce247ba8

// 0x1ce24b440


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
        var baseTreatment: any NowPlayingArtworkTreatment {
            willSet {
                #if MCUI_NEEDS_NPVM
                fn_1cdedcc0c(newValue)   // 0x1cdee5c60, 0x1cdee5c88
                #endif
            }
        }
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
    // 0x1cdfd0668
    struct TrailingBadge {
        var accessibilityDescription: String
        var textView: Text

        // 0x1cdfd0714
        static let global_1e63616b0 = TrailingBadge(accessibilityDescription: String(localized: String.LocalizationValue("Dolby Atmos"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Supports Dolby Atmos."), textView: Text(Image("dolby", bundle: Bundle.mediaCoreUI)))
        // 0x1cdfd08a0
        static func fn_1cdfd08a0() -> TrailingBadge { global_1e63616b0 }
        // 0x1cdfd094c
        static let global_1e63616e8 = TrailingBadge(accessibilityDescription: String(localized: String.LocalizationValue("Lossless Audio"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Supports lossless audio."), textView: Text(Image("lossless", bundle: Bundle.mediaCoreUI)))
        // 0x1cdfd0ae0
        static func fn_1cdfd0ae0() -> TrailingBadge { global_1e63616e8 }
        // 0x1cdfd0b8c
        static let global_1e6361720 = TrailingBadge(accessibilityDescription: String(localized: String.LocalizationValue("Favorite"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Favorite."), textView: Text(Image(systemName: "star.fill")))
        // 0x1cdfd0d0c
        static func fn_1cdfd0d0c() -> TrailingBadge { global_1e6361720 }
        // 0x1cdfd0db8
        static let global_1e6361758 = TrailingBadge(accessibilityDescription: String(localized: String.LocalizationValue("Immersive"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Immersive."), textView: Text(Image("immersive", bundle: Bundle.mediaCoreUI)))
        // 0x1cdfd0f48
        static func fn_1cdfd0f48() -> TrailingBadge { global_1e6361758 }

        // 0x1cdfd0428
        static func fn_1cdfd0428() -> TrailingBadge {
            TrailingBadge(accessibilityDescription: String(localized: String.LocalizationValue("Explicit"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Explicit content."), textView: Text(Image(systemName: "e.square.fill")))
        }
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
    // 0x1cdec8774, 0x1cdec87e0
    // 0x1cdee9300
    func fn_1cdee9300() -> Any.Type { MiniPlayerNotice.self }
    // 0x1cdec8838, 0x1cdec8878
    // 0x1cdec8890, 0x1cdec88e8
    // 0x1cdff2790, 0x1ce23e0cc
    // 0x1ce13e9d4
    // 0x1cded0234
    // 0x1cdec894c, 0x1cdec899c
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
        nonisolated(unsafe) static let elapsedFormatter: AVTimeFormatter = { let f = AVTimeFormatter(); f.setStyle(1); return f }()
        // 0x1ce1314ec, 0x1e6367280
        nonisolated(unsafe) static let remainingFormatter: AVTimeFormatter = { let f = AVTimeFormatter(); f.setStyle(2); return f }()

        var totalDuration: String = "--:--"   // 0x2d2d3a2d2d
        var totalDurationAccessibilityLabel: String = TimeControlStrings.missingTimeAccessibilityLabel   // 0x1e7926898
        let timeElapsed = TimestampCache(format: { TimeControlStrings.elapsedFormatter.string(fromSeconds: $0) })   // 0x1ce134374, 0x1cdf14f64, 0x1ce1319f8
        let timeRemaining = TimestampCache(format: { TimeControlStrings.remainingFormatter.string(fromSeconds: $0) })   // 0x1ce1319d4
        let timeElapsedAX = TimestampCache(format: { AXDurationStringForDuration($0) ?? TimeControlStrings.missingTimeAccessibilityLabel })   // 0x1ce134378, 0x1ce131a78
        let totalDurationCache = TimestampCache(format: { TimeControlStrings.elapsedFormatter.string(fromSeconds: $0) })
        let totalDurationAccessibilityCache = TimestampCache(format: { AXDurationStringForDuration($0) ?? TimeControlStrings.missingTimeAccessibilityLabel })
    }

    // 0x1ce247fbc
    final class PlaybackPosition {
        unowned let timeControl: TimeControl
        init(timeControl: TimeControl) { self.timeControl = timeControl }
    }

    // 0x1ce24d77c, 0x1cdee451c, 0x1ce1e0840
    @Observable final class Markers: @unchecked Sendable {
        // 0x1ce1e0628, 0x1e790dbe8, 0x1e790dbf0
        static let defaultBehavior = MCUI.NowPlayingTimeControlMarkerBehavior(fixedMarkerPositions: [], showSignificantPlaybackPositionMarker: false)
        var behavior: MCUI.NowPlayingTimeControlMarkerBehavior = Markers.defaultBehavior
        var significantPosition: Double? = nil {   // 0x1ce1df65c
            didSet {
                if oldValue != significantPosition {   // 0x1ce1df78c
                    fn_1ce1df100()
                }
            }
        }
        @ObservationIgnored var potentialSignificantPositionScrub: MCUI.ActiveScrub? = nil
        @ObservationIgnored var visibleScrubbers: Set<UUID> = [] {   // 0x1ce1df880
            didSet {
                if oldValue.isEmpty != visibleScrubbers.isEmpty {   // 0x1ce1df8b0
                    fn_1ce1df100()
                }
            }
        }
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
    @MainActor @Observable final class MiniPlayerNotice {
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
                // 0x1ce1569b0
                fn_1ce1569b0(self, session, duration, animated)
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
        // 0x1ce1569b0
        @MainActor func fn_1ce1569b0(_ a: MiniPlayerNotice, _ b: NoticeSession, _ c: Duration, _ animated: Bool) {
            let task = Task<Void, Never> { @MainActor [weak a] in
                // 0x1ce156e50
                try? await Task.sleep(for: c)   // 0x1ce157030, 0x1ce19b9d0
                if Task.isCancelled {   // 0x1ce157228
                    MCUI.nowPlayingLogger.log(level: .default, "Not hiding mini player notice, timeout cancelled: \(b.description, privacy: .public)")   // 0x1ce157344
                } else {
                    MCUI.nowPlayingLogger.log(level: .default, "Hiding mini player notice following timeout: \(b.description, privacy: .public). animated: \(animated)")   // 0x1ce1574a0
                    a?.fn_1ce157a74(animated)   // 0x1ce157554
                }
            }
            fn_1ce156188(task)
        }
    }
    // 0x1ce1560d8
    @MainActor func fn_1ce1560d8(_ a: MiniPlayerNotice) -> Task<Void, Never>? {
        return a.hideTask
    }
    // 0x1ce23e0cc, 0x1cdff2790
    @MainActor @Observable final class WindowProperties {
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
        var isHidden: Bool = false { didSet { fn_1ce0371cc(oldValue) } }
        var hasCurrentItem: Bool = false
        var availabilityOverride: Availability? = nil

        // 0x1ce0371cc
        func fn_1ce0371cc(_ oldValue: Bool) {
            guard oldValue != isHidden else { return }   // 0x1ce0372dc, 0x1ce0372e8
            MCUI.nowPlayingLogger.log(level: .default, "TransportControls.isHidden changed from \(oldValue) to \(self.isHidden).")   // 0x1ce037310, 0x1ce0373b0, 0x1ce0373e4
        }
    }

    // 0x1ce248874, 0x1ce13e9d4
    @Observable final class VolumeControl {
        // 0x1ce13e9d4, 0x1ce13efc4
        // 0x1ce13ea0c, 0x1ce13ea18
        // 0x1ce2488c4, 0x1e79108d8
        @Observable final class MiniPlayer {
            var isPlatterExpanded: Bool = false   // 0x1ce13ea0c
            var buttonDragTranslation: CGFloat? = nil   // 0x1ce13ea10, 0x1ce13ea14
            var isButtonTouchedDown: Bool = false   // 0x1ce13ea14
            var touchDownDidExpandPlatter: Bool = false   // 0x1ce13ea18
        }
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
    // 0x1ce244718, 0x1ce24473c, 0x1ce0bfc1c, 0x1ce0be90c
    protocol NowPlayingHostedViewController: UIViewController {
        func willPresentHostedContent()
        func didPresentHostedContent()
        func willDismissHostedContent()
        func didDismissHostedContent()
        func didUpdateDeviceMetrics(_ deviceMetrics: DeviceMetrics)
    }
    // 0x1ce2446dc, 0x1e8a93a10
    final class NowPlayingHostedContentSession {
        // 0x1e63785c8, 0x1e63659c8, 0x1ce0bd288
        nonisolated(unsafe) static var global_1e63785c8: [String: NowPlayingHostedContentSession] = [:]
        weak var viewController: (any NowPlayingHostedViewController)?
    }
    // 0x1ce23e858, 0x1cdffd62c
    // 0x1ce14dc44, 0x1cdeeee24, 0x1cdeeeb38, 0x1cdffb04c
    @MainActor @Observable final class HostedContent {
        // 0x1ce23ea6c, 0x1cdffce00
        struct Transition: Equatable { var from: NowPlayingHostedContentID?; var to: NowPlayingHostedContentID? }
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
        func fn_1cdffb04c(_ oldLayout: MCUI.DeviceMetricsLayout?) {
            let layout = windowProperties.deviceMetrics?.layout   // 0x1cdffb0f0, 0x1cdffb154, 0x1cdffb164
            // 0x1cdffb184, 0x1cdffb1e8, 0x1cdffb1f4
            withObservationTracking(options: .didSet, {   // 0x1cdffb234, 0x1cdffd504
                self.fn_1cdffb278(oldLayout, layout)
            }, onChange: { [weak self] _ in   // 0x1cdffd52c, 0x1cdffb8ec
                _ = MCUI.fn_1cdffd96c(name: nil, priority: nil, executorPreference: nil) { @MainActor in   // 0x1cdffba00
                    self?.fn_1cdffb04c(layout)   // 0x1cdffba2c, 0x1cdffbb28
                }
            })
        }

        // 0x1cdffb278
        func fn_1cdffb278(_ oldLayout: MCUI.DeviceMetricsLayout?, _ newLayout: MCUI.DeviceMetricsLayout?) {
            let layout = windowProperties.deviceMetrics?.layout   // 0x1cdffb34c, 0x1cdffb3b0, 0x1cdffb3c4
            guard oldLayout != newLayout else { return }   // 0x1cdffb3c8, 0x1cdffb3f4
            if let defaultContent, layout == .regularExtended {   // 0x1cdffb464, 0x1cdffb470, 0x1cdffb478
                if selectedContent == nil {   // 0x1cdffb4b0, 0x1cdffb4c4
                    MCUI.nowPlayingLogger.log(level: .default, "Selecting default content (\(defaultContent.id, privacy: .public)) upon switch to regular extended.")   // 0x1cdffb4e4, 0x1cdffb5d0, 0x1cdffb62c
                    select(content: defaultContent, reason: .layoutDependent, flag: false)   // 0x1cdffb66c
                }
            }
            guard let selectedContent else { return }   // 0x1cdffb69c, 0x1cdffb6a8
            guard layout != .regularExtended else { return }   // 0x1cdffb6ac
            guard selectedContentReason == .layoutDependent else { return }   // 0x1cdffb6e4, 0x1cdffb6f0
            MCUI.nowPlayingLogger.log(level: .default, "Clearing selected content (\(selectedContent.id, privacy: .public)) upon switch away from regular extended, as user didn't adjust content selection.")   // 0x1cdffb714, 0x1cdffb7f0
            select(content: nil, reason: .layoutDependent, flag: false)   // 0x1cdffb884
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
            fn_1cdffb04c(nil)   // 0x1cdffd938, 0x1cdffd948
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
                fn_1cdff99dc(nil, flag) // 0x1cdff99bc
                return
            }
            if contentAvailability[selected] == true {
                fn_1cdff99dc(selected, flag) // 0x1cdff998c
            } else {
                fn_1cdff99dc(nil, flag) // 0x1cdff99bc
            }
        }

        // 0x1cdff99dc
        func fn_1cdff99dc(_ content: NowPlayingHostedContentID?, _ flag: Bool) {
            if content == displayedContent { return }   // 0x1cdff9d64, 0x1cdff9d80
            let oldContent = displayedContent   // 0x1cdff9dc8, 0x1cdff9dd0
            let logger = MCUI.nowPlayingLogger   // 0x1cdff9e14
            let oldText = oldContent?.id ?? "nil"
            let newText = content?.id ?? "nil"
            logger.log(level: .default, "Displayed content changing from \(oldText, privacy: .public) to \(newText, privacy: .public), animated=\(flag, privacy: .public)")   // 0x1cdff9fb4
            var session: NowPlayingHostedContentSession? = nil   // 0x1cdffa2b0
            if let oldContent {   // 0x1cdffa010, 0x1cdffa050
                session = NowPlayingHostedContentSession.global_1e63785c8[oldContent.id]   // 0x1cdffa054, 0x1cdffa068, 0x1cdffa088, 0x1cdffa094
            }
            if flag {   // 0x1cdffa0ac, 0x1cdffa2b4
                // 0x1cdffa2b8
                if activeTransition == nil {   // 0x1cdffa2e0, 0x1cdffa2f0
                    DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(600)) {   // 0x1cdffa334, 0x1cdffa348, 0x1cdffa34c, 0x1cdffa3d4, 0x1cdffa5a0
                        self.fn_1cdffab64(content, content)   // 0x1cdffdd28
                    }
                    session?.viewController?.willDismissHostedContent()   // 0x1cdffa620, 0x1cdffa648
                    if let viewController = session?.viewController {   // 0x1cdffa654
                        viewController.view!._setSafeAreaInsetsFrozen(true)   // 0x1cdffa668, 0x1cdffa67c, 0x1cdffa688
                    }
                    activeTransition = Transition(from: displayedContent, to: content)   // 0x1cdffa6d0, 0x1cdffa734, 0x1cdffa7a8, 0x1cdffa9a4
                    DispatchQueue.main.async {   // 0x1cdffa9d8, 0x1cdffaab4
                        self.fn_1cdffadac(content)   // 0x1cdffddcc
                    }
                } else {
                    // 0x1cdffa7c4
                    MCUI.nowPlayingLogger.log(level: .default, "Postponing update of displayed content to \(content?.id ?? "nil", privacy: .public) since a transition is in process")   // 0x1cdffa83c, 0x1cdffa904
                }
                return
            }
            session?.viewController?.willDismissHostedContent()   // 0x1cdffa0b8, 0x1cdffa0c0, 0x1cdffa0e8
            transportControls.isHidden = false   // 0x1cdffa0f4, 0x1cdffa198, 0x1cdffa1d4, 0x1cdffa1dc
            if _displayedContent != content {   // 0x1cdffa1e4, 0x1cdffa208
                _$observationRegistrar.withMutation(of: self, keyPath: \.displayedContent) {   // 0x1cdffa260
                    fn_1cdff8610(content)   // 0x1cdffdca8, 0x1cdffdec8
                }
            } else {
                fn_1cdff8610(content)   // 0x1cdffa280
            }
        }

        // 0x1cdffab64
        func fn_1cdffab64(_ a: NowPlayingHostedContentID?, _ b: NowPlayingHostedContentID?) {
            activeTransition = nil   // 0x1cdffabdc, 0x1cdffac98, 0x1cdffacb4, 0x1cdffe51c
            if a != nil, let b, let session = NowPlayingHostedContentSession.global_1e63785c8[b.id] {   // 0x1cdffacc8, 0x1cdffaccc, 0x1cdfface4, 0x1cdffad00, 0x1cdffad0c
                session.viewController?.didPresentHostedContent()   // 0x1cdffad20, 0x1cdffad48
            }
            fn_1cdff9874(true)   // 0x1cdffad68
        }

        // 0x1cdffadac
        func fn_1cdffadac(_ content: NowPlayingHostedContentID?) {
            MCUI.fn_1ce1b35e4(MCUI.global_1e7926640, 1) {   // 0x1cdffadd4, 0x1cdffae08
                fn_1cdffae5c(content)   // 0x1cdffddf0
            }
        }

        // 0x1cdffae5c
        func fn_1cdffae5c(_ content: NowPlayingHostedContentID?) {
            transportControls.isHidden = false   // 0x1cdffae90, 0x1cdffaf30, 0x1cdffaf40, 0x1cdffaf48
            if _displayedContent != content {   // 0x1cdffaf4c, 0x1cdffaf68
                _$observationRegistrar.withMutation(of: self, keyPath: \.displayedContent) {   // 0x1cdffb004
                    fn_1cdff8610(content)   // 0x1cdffe504
                }
            } else {
                fn_1cdff8610(content)   // 0x1cdffb028
            }
        }

        // 0x1cdff8610
        func fn_1cdff8610(_ content: NowPlayingHostedContentID?) {
            let old = _displayedContent
            _displayedContent = content
            _$observationRegistrar.access(self, keyPath: \.displayedContentSubject)
            _$observationRegistrar.access(self, keyPath: \.displayedContent)
            displayedContentSubject.send((old, _displayedContent))
        }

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
        // 0x1ce24d1a8, 0x1ce1d8eb4
        enum Value { case lookup(NowPlayingLookupID), trackDuration, currentTimeOfDay, timeAtEnd }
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

// 0x1ce14dc44, 0x1e0169448
// 0x1ce14dc44
// 0x1e0169450
// 0x1cdeb0b54, 0x1e6365000, 0x1ce210000
// 0x1ce14dc84, 0x1ce14dc90
// 0x1cded3bf0
// 0x1ce14dd4c
// 0x1ce14dd50
// 0x1e0169450
// 0x1d013e990, 0x1d0140050
// 0x1d013fad0, 0x1d013ff30

// 0x1ce14dd50
func fn_1ce14dd50<Value>(_ source: [URL: Value]) -> [URL: Value] {
    guard !source.isEmpty else {
        return [:]
    }
    // 0x1d013e990
    var copy: [URL: Value] = [:]
    copy.reserveCapacity(source.count)
    for (key, value) in source {
        // 0x1ce095d10
        // 0x1ce096728
        precondition(copy[key] == nil)
        copy[key] = value
    }
    return copy
}

// 0x1cdeb0b54
// 0x1d013e990
// 0x1cded3bf0
func fn_1cded3bf0<Value>(_ key: String, _ storage: [String: Value]) -> Bool {
    // 0x1cded3c08
    // 0x1cded3f28
    return storage[key] != nil
}
// 0x1e0169450
// 0x1d0140050
// 0x1d013ff30
// 0x1d013fad0

// 0x1ce14dc44
// 0x1cdeeee24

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

// 0x1cdffb240

#if MCUI_NEEDS_MCUI
extension MCUI.NPVM.BackgroundArtworkVariant {
    // 0x1cdf5f7b0
    static func fn_1cdf5f7b0(_ deviceMetrics: MCUI.NPVM.DeviceMetrics, _ hasHostedContent: Bool) -> Self {
        switch deviceMetrics.layout {   // 0x1cdf5f7d0
        case .compact:
            return .compact   // 0x1cdf5f8a4
        case .compactLandscape:
            return .compactLandscape   // 0x1cdf5f8a4
        case .regular:
            let base = deviceMetrics.fn_1cdf5e894()   // 0x1cdf5f8e8
            let size = deviceMetrics.size!   // 0x1cdf5f8fc
            let topY = size.height - deviceMetrics.layoutMargins.bottom - (base + 92 + 8 + MCUI.global_1e6378610.1)   // 0x1cdf5f908, 0x1e6366e30, 0x1e6378618
            return .regular(metadataTopY: topY >= 0 ? topY : 0)   // 0x1cdf5f93c
        case .regularExtended:
            let base = deviceMetrics.fn_1cdf5e894()   // 0x1cdf5f838
            let size = deviceMetrics.size!   // 0x1cdf5f84c
            let topY = size.height - deviceMetrics.layoutMargins.bottom - (base + 84 + 8 + MCUI.global_1e6378610.1)   // 0x1cdf5f854, 0x1e6366e30, 0x1e6378618
            let metadataTopY = topY >= 0 ? topY : 0   // 0x1cdf5f888
            return hasHostedContent ? .regularExtendedWithHostedContent(metadataTopY: metadataTopY) : .regular(metadataTopY: metadataTopY)   // 0x1cdf5f890
        case nil:
            return .compact   // 0x1cdf5f948
        }
    }
}
#endif

// 0x1ce1ee968, 0x1ce1ee970, 0x1d0178390
struct AsyncRemoveDuplicatesSequence<Base: AsyncSequence>: AsyncSequence where Base.Element: Sendable {
    typealias Element = Base.Element
    typealias Failure = Base.Failure
    let base: Base
    let predicate: @Sendable (Element, Element) async -> Bool

    struct Iterator: AsyncIteratorProtocol {
        var iterator: Base.AsyncIterator
        let predicate: @Sendable (Element, Element) async -> Bool
        var last: Element?

        // 0x1cdf5be18, 0x1cdf5c034, 0x1cdf5c130, 0x1cdf5c22c, 0x1cdf5c4a4, 0x1cdf5c590
        mutating func next(isolation actor: isolated (any Actor)?) async throws(Base.Failure) -> Element? {
            guard let last else {
                last = try await iterator.next(isolation: actor)
                return last
            }
            while let element = try await iterator.next(isolation: actor) {
                if await !predicate(last, element) {
                    self.last = element
                    return element
                }
            }
            return nil
        }

        mutating func next() async throws(Base.Failure) -> Element? {
            try await next(isolation: nil)
        }
    }

    func makeAsyncIterator() -> Iterator {
        Iterator(iterator: base.makeAsyncIterator(), predicate: predicate, last: nil)
    }
}

extension AsyncSequence where Element: Equatable & Sendable {
    // 0x1d0178390
    func removeDuplicates() -> AsyncRemoveDuplicatesSequence<Self> {
        AsyncRemoveDuplicatesSequence(base: self, predicate: { $0 == $1 })
    }
}
// 0x1cdee44d4
extension MCUI {
    // 0x1cdfb49a8, 0x1e79089e0
    static let global_1e79089e8 = Double(Float(bitPattern: 0x3c088889) / UIAnimationDragCoefficient())
    // 0x1cdfb4968, 0x1e79063a0
    static let global_1e7926640 = Animation.interpolatingSpring(mass: 1, stiffness: 450, damping: 45, initialVelocity: 0)

    // 0x1ce1b35e4
    static func fn_1ce1b35e4<Result>(_ animation: Animation?, _ reason: UInt8, _ body: () throws -> Result) rethrows -> Result {
        var transaction = Transaction(animation: animation)   // 0x1ce1b3620
#if MCUI_APPLE_INTERNAL
        transaction.animationFrameInterval = global_1e79089e8   // 0x1ce1b3648
        transaction.animationReasons = 0x290001 + UInt32(reason)   // 0x1ce1b364c, 0x1ce1b365c
#endif
        return try withTransaction(transaction, body)   // 0x1ce1b3684
    }

    // 0x1cdffd96c
    static func fn_1cdffd96c(name: String?, priority: TaskPriority?, executorPreference: (any TaskExecutor)?, operation: sending @escaping @isolated(any) () async -> Void) -> Task<Void, Never> {
        Task.immediate(name: name, priority: priority, executorPreference: executorPreference, operation: operation)   // 0x1cdffd9f4, 0x1cdffdb2c, 0x1cdffdb4c
    }
}
// 0x1cdf5ed04
// 0x1cdf5ed04
// 0x1cdf5f33c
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
        // 0x1cdf5ef24

        // 0x1cdf5ee8c
        // 0x1cdf5ef28, 0x1cdf5ef58, 0x1ee69f000
        // 0x1ce1ee918
        // 0x1cdf5ef58, 0x1cdf5ef78
        // 0x1cdf5ef78, 0x1cdf5ef8c

        // 0x1cdf5ef8c, 0x1cdf5efd4, 0x1cdf5efbc
        // 0x1cdf5efdc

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
        // 0x1cdf5ef24

        // 0x1cdf5f190, 0x1cdf5f1a4, 0x1ee69f000
        // 0x1ce1ee938

        // 0x1cdf5f1a8, 0x1cdf5f1d4
        // 0x1cdf5f1d8, 0x1cdf5f1e0
        // 0x1cdf5f1e4, 0x1cdf5f238, 0x1cdf5ef8c
        // 0x1cdf5f234

        // 0x1cdf5f244, 0x1cdf5f258
        // 0x1cdf5f24c, 0x1cdf5f270, 0x1ee69f000, 0x1ce1ee940
        // 0x1cdf5f278, 0x1cdf5f2b8
        // 0x1e0169000, 0x1ce1ee948

        // 0x1cdf5f2c0, 0x1cdf5f2d4, 0x1cdebd834, 0x1e7913000, 0x1ce1f3000, 0x1cdf5f070
        // 0x1cdf5f2d8, 0x1cdf5f2e4
        // 0x1cdf5f2e8, 0x1cdf5f30c, 0x1cdf5f000
        // 0x1cdf5f000, 0x1cdf5fb44

        // 0x1cdf5f310, 0x1cdf5f334, 0x1ce074d08, 0x1cdf5f0d4
        // 0x1cdf5f338

        // 0x1cdf5f33c, 0x1cdf5f35c

// 0x1cdebd834
// 0x1cdf257ac
// 0x1cdec8770
// 0x1cdf5ed04
// 0x1cdf5f030
// 0x1ce11a3e4
// 0x1cdee451c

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
