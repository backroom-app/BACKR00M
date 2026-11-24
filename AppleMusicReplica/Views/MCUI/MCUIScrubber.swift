// 0x1ce06db9c
// 0x1ce06db68, 0x1ce06d958
// 0x1ce06ec88, 0x1ce0614ac, 0x1ce073064

import Combine
import SwiftUI

// 0x1ce24217c, 0x1ce06ec88

extension MCUI {
    struct ScrubberBlendModeModifier: ViewModifier {
        @Environment(\.colorSchemeContrast) var contrast   // 0x1ce06ecb0

        func body(content: Content) -> some View {
            // 0x1ce06ed48, 0x1ce06ed5c, 0x1e0108590
            // 0x1ce06ed7c, 0x1ce06edfc
            // 0x1e010b4f8
            // 0x1e010b530
            content.blendMode(contrast == .standard ? .plusLighter : .normal)   // 0x1ce06ee24
        }
    }
}

extension MCUI {
    // 0x1ce241fd4, 0x1ce241fcc
    struct ScrubberWindowPropertiesModifier: ViewModifier {
        var viewModel: ScrubberViewModel

        // 0x1ce06d958, 0x1ce06d51c
        func body(content: Content) -> some View {
            // 0x1ce06d618, 0x1ce07b254, 0x1ce06d674
            @Bindable var interactionModel = viewModel.interactionModel
            // 0x1ce06d744, 0x1ce06d7b0, 0x1ce06d7d0, 0x1cdf257ac, 0x1cdebd834
            return content.background(alignment: .center) {
                // 0x1ce06d684, 0x1ce06d690, 0x1ce202c60, 0x1cdf09588
                // 0x1ce06d6fc, 0x1ce06d708, 0x1ce202c88, 0x1cdf095bc
                WindowPropertiesReader(windowWidth: $interactionModel.windowWidth, maximumFramesPerSecond: $interactionModel.maximumFramesPerSecond)
            }
        }
    }

    // 0x1ce241f70
    struct WindowPropertiesReader: UIViewControllerRepresentable {
        @Binding var windowWidth: CGFloat?
        @Binding var maximumFramesPerSecond: Int?

        // 0x1ce06da74, 0x1ce06d960
        func makeUIViewController(context: Context) -> WindowPropertiesReaderViewController {
            WindowPropertiesReaderViewController($windowWidth, $maximumFramesPerSecond)
        }

        // 0x1cdecfed8
        func updateUIViewController(_ uiViewController: WindowPropertiesReaderViewController, context: Context) {}
    }

    // 0x1ce241904
    final class WindowPropertiesReaderViewController: UIViewController {
        @Binding var windowWidth: CGFloat?
        @Binding var maximumFramesPerSecond: Int?

        // 0x1ce06d960, 0x1ce07c24c
        init(_ windowWidth: Binding<CGFloat?>, _ maximumFramesPerSecond: Binding<Int?>) {
            _windowWidth = windowWidth
            _maximumFramesPerSecond = maximumFramesPerSecond
            super.init(nibName: nil, bundle: nil)
        }

        // UNREAD 0x1ce241904
        required init?(coder: NSCoder) { fatalError("UNREAD 0x1ce241904") }
    }
}

// UNREAD 0x1ce06db68

// 0x1ce2418b0, 0x1ce0614ac, 0x1ce05dd60, 0x1ce0614b0
// 0x1ce05dcc0
// 0x1ce2418b0
// 0x1ce05d890, 0x1ce061704, 0x1ce079b20
// 0x1ce061564
// 0x1ce2011b0, 0x1d02011d2
// 0x1ce2011e8
// 0x1ce201210
// 0x1ce201238
// 0x1ce0614b0
// 0x1ce06162c, 0x1ce061658
//   loadingConfiguration = param (3 bytes + 8 bytes + 1 byte copied)                    // 0x1ce06165c..0x1ce06167c
//   playbackRate = param                                                                 // 0x1ce061688
//   sections = param                                                                     // 0x1ce061698
//   markers = [] (empty array storage constant, slot 0x1e0169448)                        // 0x1ce0616a8
//   field at +0x70 (customCenterAccessory) = result of calling a @ViewBuilder closure    // 0x1ce0616c0
// 0x1ce05d890
func fn_1ce05d890<T>(_ state: State<T>) -> T {
    // 0x1cdeb0b54
    return state.wrappedValue
}

// 0x1ce05dd60
// 0x1ce05ecd0
// UNREAD 0x1ce05e658, 0x1ce05e688, 0x1ce2012e8, 0x1ce05e5b8, 0x1ce05e624
// 0x1ce05e6e0, 0x1ce201, 0x1ce05e694
// 0x1ce060f68, 0x1ce05e730, 0x1ce05e794
// 0x1ce07aba4
// UNREAD 0x1ce05e8b0, 0x1ce05e7b8, 0x1ce05e7cc
//   .modifier(ScrubberStateChangeModifier(viewModel:duration:loadingConfiguration:playbackRate:sections:markers:proxy:))  // 0x1ce05ebd0
//   .onGeometryChange(for: CGFloat.self) { <UNREAD transform> } action: { <closure 0x1ce07ac60 thunk, UNREAD> }  // 0x1ce05eb28
// 0x1ce05ebd0
// 0x1ce201350
// UNREAD 0x1ce05ec6c
// 0x1ce060f68
// 0x1ce061040, 0x1ce06104c
// UNREAD 0x1ce080d78, 0x1ce06108c, 0x1ce0610c4
// 0x1ce061044

// 0x1ce07aa74
extension MCUI.Scrubber {
    // 0x1ce05ecd0
    @ViewBuilder
    func fn_1ce05ecd0(_ paused: Bool) -> some View {
        // 0x1cdeb0ba8, 0x1ce07a094, 0x1d0148ba0, 0x1d013fdf0, 0x1ce05dcc0, 0x1d016cab0
        // 0x1d016caa0
        // 0x1ce080d90, 0x1ce080da8, 0x1ce080e88, 0x1ce073730, 0x1ce07a130, 0x1d016c390
        TimelineView(AnimationTimelineSchedule(minimumInterval: nil, paused: paused)) { context in
            fn_1ce05fc54(context, self)
        }
        // 0x1ce05d890, 0x1ce060dfc
        MCUI.Scrubber<A, B, C>.CompanionViews(
            viewModel: viewModel,
            customLeadingAccessory: customLeadingAccessory,
            customCenterAccessory: customCenterAccessory,
            customTrailingAccessory: customTrailingAccessory
        )
        // 0x1ce05f6d4, 0x1ce07a848, 0x1d0143930, 0x1ce05f750, 0x1d014b940
        .offset(x: 0, y: viewModel.interactionModel.playhead.scrubState == .tracking ? 5 : 0)
        // 0x1ce05f7d0, 0x1ce05fc34, 0x1ce05f7f4, 0x1ce07b0a8, 0x1d014bad0
        .animation(global_1e6363d30, value: viewModel.interactionModel.playhead.scrubState)
        // 0x1ce05f8e0, 0x1ce05f958, 0x1d014c980, 0x1cdebcc50, 0x1d014b020
        .scaleEffect(viewModel.interactionModel.scrubberScale, anchor: .center)
        // 0x1ce05fa0c, 0x1d014bad0
        .animation(global_1e6363d30, value: viewModel.interactionModel.scrubberScale)
        // 0x1ce05fbac, 0x1cdec023c
    }
}

// 0x1ce07306c
let global_1e6363d30 = Animation.interpolatingSpring(mass: 1, stiffness: 438.6490844928604, damping: 41.88790204786391, initialVelocity: 0)

// 0x1ce05fc54
func fn_1ce05fc54<A: View, B: View, C: View>(_ context: TimelineViewDefaultContext, _ scrubber: MCUI.Scrubber<A, B, C>) -> some View {
    // 0x1ce05dcc0, 0x1ce05d890
    let viewModel = scrubber.viewModel
    let interactionModel = viewModel.interactionModel
    let playhead = interactionModel.playhead
    let sections = playhead.sections
    // 0x1ce060240..0x1ce0603b0, 0x1ce2028e0, 0x1ce202a78, 0x1ce202a18
    let areRaised: Bool
    if playhead.scrubState == .tracking {
        areRaised = true
    } else if interactionModel.showSectionDelimiters {
        areRaised = !sections.visibleSections.isEmpty
    } else {
        areRaised = false
    }
    // 0x1ce07a890, 0x1ce2011b0, 0x1ce201388
    return MCUI.MediaTimelineControl(viewModel: viewModel)
        // 0x1ce05ff40
        .modifier(MCUI.ScrubberAccessibilityModifier(viewModel: viewModel))
        // 0x1ce05ff68, 0x1ce202e00
        .allowsHitTesting(viewModel.isInteractionEnabled)
        // 0x1ce05fff0, 0x1ce060870
        .mask(alignment: .center) { fn_1ce060870(scrubber) }
        // 0x1ce060064, 0x1ce2028e0, 0x1ce0600f4, 0x1ce202ac0
        .modifier(MCUI.ScrubberHoverEffectModifier(isTracking: playhead.scrubState == .tracking, rubberbandingInsets: interactionModel.rubberbandingInsets))
        // 0x1ce0601b0, 0x1ce2030c0, 0x1cdeeeab4, 0x1cdeb48f4
        .modifier(MCUI.AutomationModifier(identifier: "playbackSlider", attributes: []))
        // 0x1ce0603d8, 0x1ce202840, 0x1ce060444
        .modifier(MCUI.MarkersModifier(areRaised: areRaised, scrubberDuration: sections.duration, markers: scrubber.markers, markerSize: 4))
        // 0x1ce0604a4, 0x1ce2029f0, 0x1d014c980
        .scaleEffect(interactionModel.scrubberScale, anchor: .center)
        // 0x1ce060520, 0x1ce202a40
        .modifier(MCUI.SectionDelimiterModifier(viewModel: viewModel))
        // 0x1ce06054c, 0x1ce07306c, 0x1ce060584
        .animation(global_1e6363d30, value: interactionModel.scrubberScale)
        // 0x1ce0605e0, 0x1ce2030e8
        .modifier(MCUI.ScrubberOverlayTextModifier())
        // 0x1ce060618, 0x1ce07a248, 0x1ce081120, 0x1ce06079c
        .onChange(of: context.date, initial: false) { fn_1ce060afc(scrubber, context) }
        // 0x1cdebd834, 0x1ce0607e8
        .padding(.vertical, -8)
}

// 0x1ce060870
func fn_1ce060870<A: View, B: View, C: View>(_ scrubber: MCUI.Scrubber<A, B, C>) -> MCUI.ScrubberBufferingMask {
    // 0x1ce05dcc0, 0x1ce05d890, 0x1ce202f70, 0x1ce202840, 0x1ce2028b8
    let viewModel = scrubber.viewModel
    let sections = viewModel.interactionModel.playhead.sections
    return MCUI.ScrubberBufferingMask(
        isActive: viewModel.availableDuration != nil,
        scrubberDuration: sections.duration,
        durationBuffered: viewModel.availableDuration,
        scrubberWidth: sections.scrubberWidth,
        scrubberCurrentTime: viewModel.interactionModel.playhead.currentTime
    )
}

// 0x1ce060afc
func fn_1ce060afc<A: View, B: View, C: View>(_ scrubber: MCUI.Scrubber<A, B, C>, _ context: TimelineViewDefaultContext) {
    // 0x1ce05dcc0, 0x1ce05d890, 0x1ce2028e0
    let viewModel = scrubber.viewModel
    if viewModel.interactionModel.playhead.scrubState == .idle {
        // 0x1ce060cf4, 0x1cdf257ac, 0x1cdebd834
        unread_1ce051860(viewModel.interactionModel, context.date)
    }
    // 0x1ce001224, 0x1cdef20bc, 0x1cdeb0388
    if let onTickHandler = scrubber.proxy.onTickHandler {
        onTickHandler(context.date)
    }
}

// UNREAD 0x1ce051860
func unread_1ce051860(_ interactionModel: MCUI.ScrubberInteractionViewModel, _ date: Date?) { fatalError("UNREAD 0x1ce051860") }

extension MCUI.Scrubber {
    // 0x1ce07aba4
    // 0x1ce0613bc
    func fn_1ce0613bc() {
        // 0x1ce05dcc0, 0x1ce05d890, 0x1cdedae08
        unread_1ce055d98(viewModel.interactionModel, tooltipMeasuresInterval)
    }
}

// UNREAD 0x1ce055d98
func unread_1ce055d98(_ interactionModel: MCUI.ScrubberInteractionViewModel, _ measuresInterval: Bool) { fatalError("UNREAD 0x1ce055d98") }

extension MCUI {
    // 0x1ce24214c
    struct MediaTimelineControl: View {
        var viewModel: ScrubberViewModel
        @Environment(\.colorSchemeContrast) var contrast
        @Environment(\.scrubberSensitivityInteractionDirection) var sensitivityInteractionDirection

        var body: some View {
            unread_1ce05d838(self)
        }
    }

    // 0x1ce242128
    struct ScrubberAccessibilityModifier: ViewModifier {
        var viewModel: ScrubberViewModel

        func body(content: Content) -> some View {
            unread_1ce073064(self, content)
        }
    }

    // 0x1ce242104
    struct ScrubberBufferingMask: View {
        var isActive: Bool
        var scrubberDuration: Double?
        var durationBuffered: Double?
        var scrubberWidth: Double?
        var scrubberCurrentTime: Double

        var body: some View {
            unread_1ce0692b4(self)
        }
    }

    // 0x1ce2420e0
    struct ScrubberHoverEffectModifier: ViewModifier {
        var isTracking: Bool
        var rubberbandingInsets: UIEdgeInsets

        func body(content: Content) -> some View {
            unread_1ce068a88(self, content)
        }
    }

    // 0x1ce2420bc
    struct MarkersModifier: ViewModifier {
        var areRaised: Bool
        var scrubberDuration: Double?
        var markers: [ScrubberMarker.Value]
        var markerSize: Double

        func body(content: Content) -> some View {
            unread_1ce06adc4(self, content)
        }
    }

    // 0x1ce242098
    struct SectionDelimiterModifier: ViewModifier {
        var viewModel: ScrubberViewModel
        @Environment(\.pixelLength) var pixelLength

        func body(content: Content) -> some View {
            unread_1ce069ff8(self, content)
        }
    }

    // 0x1ce24ce4c
    struct ScrubberOverlayTextModifier: ViewModifier {
        @Environment(\.scrubberOverlayText) var text

        func body(content: Content) -> some View {
            unread_1ce1c859c(self, content)
        }
    }

    // 0x1ce241a90
    struct ScrubberSensitivityInteractionDirection: OptionSet {
        var rawValue: UInt
    }

    // 0x1ce242218
    struct __Key_scrubberSensitivityInteractionDirection: EnvironmentKey {
        static let defaultValue = ScrubberSensitivityInteractionDirection(rawValue: 2)   // 0x1ce070768
    }

    // 0x1ce241a74
    struct ScrubberLoadingConfiguration {
        var disableInteraction: Bool
        var showPlaceholderLabels: Bool
        var showSpinner: Bool
        var availableDuration: Double?
    }

    // 0x1ce2421ac
    struct __Key_scrubberTooltipEnabled: EnvironmentKey {
        static let defaultValue = true   // 0x1cdf55010, 0x1cdeef33c
    }

    // 0x1ce2421f4
    struct __Key_scrubberTooltipMeasuresInterval: EnvironmentKey {
        static let defaultValue = false   // 0x1cdeef2a8
    }

    // 0x1ce24ce70
    struct __Key_scrubberOverlayText: EnvironmentKey {
        static let defaultValue: Text? = nil   // 0x1ce02138c
    }
}

extension EnvironmentValues {
    // 0x1cdf08470
    var scrubberSensitivityInteractionDirection: MCUI.ScrubberSensitivityInteractionDirection {
        get { self[MCUI.__Key_scrubberSensitivityInteractionDirection.self] }
        set { self[MCUI.__Key_scrubberSensitivityInteractionDirection.self] = newValue }
    }

    var scrubberTooltipEnabled: Bool {
        get { self[MCUI.__Key_scrubberTooltipEnabled.self] }
        set { self[MCUI.__Key_scrubberTooltipEnabled.self] = newValue }
    }

    var scrubberTooltipMeasuresInterval: Bool {
        get { self[MCUI.__Key_scrubberTooltipMeasuresInterval.self] }
        set { self[MCUI.__Key_scrubberTooltipMeasuresInterval.self] = newValue }
    }

    // 0x1cdf09854, 0x1ce1c9410
    var scrubberOverlayText: Text? {
        get { self[MCUI.__Key_scrubberOverlayText.self] }
        set { self[MCUI.__Key_scrubberOverlayText.self] = newValue }
    }
}

// UNREAD 0x1ce05d838
func unread_1ce05d838(_ control: MCUI.MediaTimelineControl) -> some View { fatalError("UNREAD 0x1ce05d838") }
// UNREAD 0x1ce073064
func unread_1ce073064(_ modifier: MCUI.ScrubberAccessibilityModifier, _ content: MCUI.ScrubberAccessibilityModifier.Content) -> some View { fatalError("UNREAD 0x1ce073064") }
// UNREAD 0x1ce0692b4
func unread_1ce0692b4(_ mask: MCUI.ScrubberBufferingMask) -> some View { fatalError("UNREAD 0x1ce0692b4") }
// UNREAD 0x1ce068a88
func unread_1ce068a88(_ modifier: MCUI.ScrubberHoverEffectModifier, _ content: MCUI.ScrubberHoverEffectModifier.Content) -> some View { fatalError("UNREAD 0x1ce068a88") }
// UNREAD 0x1ce06adc4
func unread_1ce06adc4(_ modifier: MCUI.MarkersModifier, _ content: MCUI.MarkersModifier.Content) -> some View { fatalError("UNREAD 0x1ce06adc4") }
// UNREAD 0x1ce069ff8
func unread_1ce069ff8(_ modifier: MCUI.SectionDelimiterModifier, _ content: MCUI.SectionDelimiterModifier.Content) -> some View { fatalError("UNREAD 0x1ce069ff8") }
// UNREAD 0x1ce1c859c
func unread_1ce1c859c(_ modifier: MCUI.ScrubberOverlayTextModifier, _ content: MCUI.ScrubberOverlayTextModifier.Content) -> some View { fatalError("UNREAD 0x1ce1c859c") }

// 0x1ce240e1c
extension MCUI {
    @Observable final class ScrubberViewModel {
        let interactionModel: ScrubberInteractionViewModel
        var markers: [ScrubberMarker.Value] = []
        var onScrub: (ScrubContext) -> Void = { _ in }   // 0x1cdecfed8
        var scrubSensitivity: ScrubSensitivity = ScrubSensitivity(rawValue: 0)   // 0x1ce06ee70
        @ObservationIgnored var proxySubscribers: Set<AnyCancellable> = []
        var isInteractionEnabled = false
        var showPlaceholderLabels = false
        var showSpinner = false
        var availableDuration: Double? = nil
        var availableDurationObserver: AnyCancellable? = nil   // 0x1ce04cf0c
        let availableDurationSubject = PassthroughSubject<Double?, Never>()
        var widestLeadingTimestamp = "--:--"
        var widestTrailingTimestamp = "--:--"

        // 0x1ce079b20
        init(_ onScrub: @escaping (ScrubContext) -> Void) {
            // 0x1ce07b254, 0x1ce057614
            interactionModel = ScrubberInteractionViewModel()
            // 0x1ce079da8, 0x1ce08474c, 0x1ce07d8b0, 0x1ce0812bc
            self.onScrub = onScrub
            // 0x1ce079e24, 0x1ce079ef0, 0x1ce079f60, 0x1ce07f684
            // 0x1ce079ffc, 0x1ce0812fc, 0x1ce04d2b4
            availableDurationObserver = availableDurationSubject
                .throttle(for: .seconds(0.5), scheduler: RunLoop.main, latest: true)
                .removeDuplicates()
                .sink { [weak self] value in
                    guard let self else { return }
                    unread_1ce0502dc(self, value)
                }
        }
    }

    // 0x1ce2410cc
    @Observable final class ScrubberInteractionViewModel {
        var windowWidth: CGFloat? = nil
        var rubberbandingInsets: UIEdgeInsets = .zero
        var scrubberScale: Double = 1
        @ObservationIgnored let playhead = ScrubberPlayhead()   // 0x1ce07aa54, 0x1ce059e10
        var animatedSeekTargetTime: Double? = nil
        var currentSection: ScrubberSection? = nil
        var showSectionDelimiters = false
        @ObservationIgnored var sectionDelimiterDismissalTimer: Timer? = nil
        var isTooltipPresented = false
        @ObservationIgnored var tooltipTimer: Timer? = nil
        @ObservationIgnored var latestJumpDate: Date = .distantPast
        var tooltipSession: TooltipSessionKind = .elapsedTime
        @ObservationIgnored var intervalMeasurementStartTime: Double? = nil
        var isMarqueeAnimating = false
        @ObservationIgnored var pauseDetectionTimer: Timer? = nil
        @ObservationIgnored var relativePointPositionAtLastTimerTick: CGFloat = 0
        @ObservationIgnored var hasPausedMidScrub = false

        // 0x1ce057614
        init() {}

        var maximumFramesPerSecond: Int? {
            // 0x1cdf095bc, 0x1ce06d8a8
            get { playhead.maximumFramesPerSecond }
            // 0x1cdf095c0, 0x1ce0578f0
            set { unread_1ce0578f0(self, newValue) }
        }

        // 0x1ce241f1c
        enum TooltipSessionKind {
            case jumpNotification(Double)
            case intervalMeasurement(Double)
            case elapsedTime
        }
    }

    // 0x1ce24144c
    @Observable final class ScrubberPlayhead {
        @ObservationIgnored var timelineUpdateInterval: Double? = nil
        var displayScale: CGFloat? = nil
        var maximumFramesPerSecond: Int? = nil
        var scrubState: ScrubState = .idle
        var leadingTimestampTime: Int = 0
        var playheadPositionTime: Double = 0
        @ObservationIgnored let sections = ScrubberSections()   // 0x1ce07c5a4
        var playbackRate: Double = 1
        @ObservationIgnored var currentTime: Double = 0
        @ObservationIgnored var playheadPositionTimeLastSet: Date = .distantPast
        @ObservationIgnored var latestDate: Date? = nil

        // 0x1ce059e10
        init() {
            unread_1ce059f98(self)
        }
    }

    // 0x1ce241aac
    @Observable final class ScrubberSections {
        var allSections: [ScrubberSection] = []
        var duration: Double? = nil
        var scrubberWidth: Double? = nil
        var visibleSections: [ScrubberSection] = []
    }

    // 0x1ce241a3c
    struct ScrubberSection {
        var title: String
        var startTime: Double
    }

    // 0x1ce2419f4
    @Observable final class ScrubberProxy {
        @ObservationIgnored let actionSubject: PassthroughSubject<Action, Never>
        @ObservationIgnored let seekSubject: CurrentValueSubject<SeekRequest, Never>
        @ObservationIgnored var onTickHandler: ((Date) -> Void)?

        // 0x1ce241f00
        enum Action {
            case jump(by: Double)
            case showSectionDelimiters(for: Double?, delay: Double)
            case _setInteractionStateForPPT(state: ScrubState)
        }

        // 0x1ce241ee4
        struct SeekRequest {
            var time: Double
            var animated: Bool
        }

        // UNREAD 0x1ce2419f4
        init() { fatalError("UNREAD 0x1ce2419f4") }
    }

    // 0x1ce241980
    struct ScrubContext {
        var time: Double
        var event: ScrubEvent
        var location: CGFloat?
    }

    // 0x1ce24199c
    enum ScrubEvent {
        case began
        case changed
        case ended
    }

    // 0x1ce241f38
    struct ScrubSensitivity: Equatable, RawRepresentable {
        var rawValue: UInt
    }

    // 0x1ce241a58
    struct ScrubberMarker {
        var value: Value

        // 0x1ce241f54
        struct Value {
            var time: Double
            var onTap: () -> Void
        }
    }
}

// UNREAD 0x1ce0578f0
func unread_1ce0578f0(_ interactionModel: MCUI.ScrubberInteractionViewModel, _ value: Int?) { fatalError("UNREAD 0x1ce0578f0") }

// UNREAD 0x1ce059f98
func unread_1ce059f98(_ playhead: MCUI.ScrubberPlayhead) { fatalError("UNREAD 0x1ce059f98") }

// UNREAD 0x1ce0502dc
func unread_1ce0502dc(_ model: MCUI.ScrubberViewModel, _ duration: Double?) { fatalError("UNREAD 0x1ce0502dc") }

extension MCUI {
    // 0x1ce241f8c
    struct ScrubberTapAction {
        var handler: () -> Void
    }
}

extension MCUI {
    // 0x1ce2421c8
    struct __Key_scrubberTimeLabelsVisible: EnvironmentKey {
        static let defaultValue = true
    }

    // 0x1ce24223c
    struct __Key_scrubberLeadingAccessoryAction: EnvironmentKey {
        static let defaultValue: ScrubberTapAction? = nil
    }

    // 0x1ce242258
    struct __Key_scrubberTrailingAccessoryAction: EnvironmentKey {
        static let defaultValue: ScrubberTapAction? = nil
    }
}

extension EnvironmentValues {
    var scrubberTimeLabelsVisible: Bool {
        get { self[MCUI.__Key_scrubberTimeLabelsVisible.self] }
        set { self[MCUI.__Key_scrubberTimeLabelsVisible.self] = newValue }
    }

    var scrubberLeadingAccessoryAction: MCUI.ScrubberTapAction? {
        get { self[MCUI.__Key_scrubberLeadingAccessoryAction.self] }
        set { self[MCUI.__Key_scrubberLeadingAccessoryAction.self] = newValue }
    }

    var scrubberTrailingAccessoryAction: MCUI.ScrubberTapAction? {
        get { self[MCUI.__Key_scrubberTrailingAccessoryAction.self] }
        set { self[MCUI.__Key_scrubberTrailingAccessoryAction.self] = newValue }
    }
}

extension MCUI {
    // 0x1ce2418b0
    struct Scrubber<A: View, B: View, C: View> {
        @State var viewModel: ScrubberViewModel
        // 0x1ce05dca0, 0x1ce061564
        @Environment(ScrubberProxy.self) var proxy
        // 0x1ce2011b0
        @Environment(\.colorSchemeContrast) var contrast
        // 0x1ce2011e8, 0x1cdf0826c
        @Environment(\.scrubberTooltipEnabled) var isTooltipEnabled
        // 0x1ce201210, 0x1cdf082cc
        @Environment(\.scrubberTimeLabelsVisible) var timeLabelsVisible
        // 0x1ce201238, 0x1cdf0832c
        @Environment(\.scrubberTooltipMeasuresInterval) var tooltipMeasuresInterval
        var duration: Double?
        var loadingConfiguration: ScrubberLoadingConfiguration
        var playbackRate: Double
        var sections: [ScrubberSection]
        var markers: [ScrubberMarker.Value]
        // 0x1ce05f5d0
        var customLeadingAccessory: A
        // 0x1ce05f60c
        var customCenterAccessory: B
        // 0x1ce05f644
        var customTrailingAccessory: C

        // 0x1ce24203c
        struct CompanionViews {
            var viewModel: ScrubberViewModel
            var customLeadingAccessory: A
            var customCenterAccessory: B
            var customTrailingAccessory: C
            @Environment(\.scrubberTimeLabelsVisible) var showTimeLabels
            @Environment(\.scrubberLeadingAccessoryAction) var leadingAction
            @Environment(\.scrubberTrailingAccessoryAction) var trailingAction
            @Namespace var namespace

            // 0x1ce060dfc
            init(viewModel: ScrubberViewModel, customLeadingAccessory: A, customCenterAccessory: B, customTrailingAccessory: C) {
                self.viewModel = viewModel
                self.customLeadingAccessory = customLeadingAccessory
                self.customCenterAccessory = customCenterAccessory
                self.customTrailingAccessory = customTrailingAccessory
            }
        }
    }
}

// 0x1ce202634
extension MCUI.Scrubber.CompanionViews: View {
    // 0x1ce064eb4, 0x1ce06172c
    var body: some View {
        // 0x1ce07f3d8, 0x1ce07f3f0, 0x1ce07f408, 0x1ce07f420, 0x1ce07f438, 0x1ce07f450, 0x1d014a620, 0x1d0148320
        // 0x1ce061de8, 0x1cdfa63c8, 0x1ce07f3c0, 0x1ce07f4bc
        MCUI.ScrubberCompanionViewLayout() {
            fn_1ce061e0c(self)
        }
    }
}

// 0x1ce061e0c
@ViewBuilder
func fn_1ce061e0c<A: View, B: View, C: View>(_ companion: MCUI.Scrubber<A, B, C>.CompanionViews) -> some View {
    // 0x1ce07f3d8, 0x1ce07f3f0, 0x1ce07f408, 0x1ce07f420, 0x1ce07f438, 0x1ce07a094, 0x1ce0013f0
    MCUI.Scrubber<A, B, C>.CompanionViews.AccessoryButton(action: companion.leadingAction, content: fn_1ce063474(companion))
    // 0x1ce062c88
    MCUI.Scrubber<A, B, C>.CompanionViews.CenterCompanionView(viewModel: companion.viewModel, customCenterAccessory: companion.customCenterAccessory)
        // 0x1ce062d10, 0x1ce07a848, 0x1ce06ee70
        .opacity(companion.viewModel.scrubSensitivity == global_1e6378370 ? 1 : 0)
        // 0x1ce062e10
        .disabled(companion.viewModel.scrubSensitivity != global_1e6378370)
        // 0x1ce062ec8
        .accessibilityHidden(companion.viewModel.scrubSensitivity != global_1e6378370)
        // 0x1ce062f94, 0x1ce0734a8
        .transition(global_1e6378378)
    // 0x1ce063040
    if companion.viewModel.scrubSensitivity != global_1e6378370 {
        // 0x1ce0630f4
        MCUI.Scrubber<A, B, C>.CompanionViews.SensitivityLabel(sensitivity: companion.viewModel.scrubSensitivity)
            .transition(global_1e6378378)
    }
    // 0x1ce06317c
    MCUI.Scrubber<A, B, C>.CompanionViews.AccessoryButton(action: companion.trailingAction, content: fn_1ce0641a4(companion))
    // 0x1cdec023c
}

// 0x1ce06ee70
let global_1e6378370 = MCUI.ScrubSensitivity(rawValue: 0)

// 0x1ce0734a8
let global_1e6378378 = AnyTransition.opacity.animation(.spring(response: 0.1, dampingFraction: 0.85, blendDuration: 0))

// 0x1ce063474
func fn_1ce063474<A: View, B: View, C: View>(_ companion: MCUI.Scrubber<A, B, C>.CompanionViews) -> some View {
    // 0x1ce07a094, 0x1ce063e78
    MCUI.Scrubber<A, B, C>.CompanionViews.ViewThatExists(
        subviews: MCUI.Scrubber<A, B, C>.CompanionViews.AccessoryViewsPriorityPool(position: .leading, viewModel: companion.viewModel, customAccessory: companion.customLeadingAccessory)
    )
    // 0x1ce0639dc
    .frame(maxWidth: .infinity, alignment: .leading)
    // 0x1ce063a84
    .matchedGeometryEffect(id: "leadingAccessory", in: companion.namespace, properties: .position, anchor: .leading, isSource: true)
    // 0x1ce063b64, 0x1cdedae08
    .opacity(companion.viewModel.showSpinner ? 0 : (companion.showTimeLabels ? 1 : 0))
    // 0x1ce063ca0, 0x1ce07f4a4
    .overlay(alignment: .leading) { fn_1ce063f30(companion) }
    // 0x1ce063d88
    .transition(global_1e6378378)
}

// 0x1ce063f30
@ViewBuilder
func fn_1ce063f30<A: View, B: View, C: View>(_ companion: MCUI.Scrubber<A, B, C>.CompanionViews) -> some View {
    if companion.viewModel.showSpinner {
        ProgressView()
            .controlSize(.small)
    }
}

// 0x1ce0641a4
func fn_1ce0641a4<A: View, B: View, C: View>(_ companion: MCUI.Scrubber<A, B, C>.CompanionViews) -> some View {
    // 0x1ce07a094, 0x1ce063e78
    MCUI.Scrubber<A, B, C>.CompanionViews.ViewThatExists(
        subviews: MCUI.Scrubber<A, B, C>.CompanionViews.AccessoryViewsPriorityPool(position: .trailing, viewModel: companion.viewModel, customAccessory: companion.customTrailingAccessory)
    )
    // 0x1ce064590
    .frame(maxWidth: .infinity, alignment: .trailing)
    // 0x1ce06462c
    .matchedGeometryEffect(id: "trailingAccessory", in: companion.namespace, properties: .position, anchor: .trailing, isSource: true)
    // 0x1ce064718
    .transition(global_1e6378378)
}

extension MCUI.Scrubber.CompanionViews {
    // 0x1ce2425f8
    struct AccessoryButton<D: View>: View {
        var action: MCUI.ScrubberTapAction?
        var content: D

        // 0x1ce064da0
        var body: some View {
            unread_1ce064da0(self)
        }
    }

    // 0x1ce2423fc
    struct CenterCompanionView: View {
        var viewModel: MCUI.ScrubberViewModel
        var customCenterAccessory: B

        // 0x1ce066454
        var body: some View {
            unread_1ce066454(self)
        }
    }

    // 0x1ce242370
    struct SensitivityLabel: View {
        var sensitivity: MCUI.ScrubSensitivity
        @Environment(\.scrubberCanDisplaySensitivityOnMultipleLines) var multipleLinesAllowed
        @Environment(\.dynamicTypeSize) var dynamicTypeSize

        // 0x1ce0640e0
        init(sensitivity: MCUI.ScrubSensitivity) {
            self.sensitivity = sensitivity
        }

        // 0x1ce0660b0
        var body: some View {
            unread_1ce0660b0(self)
        }
    }

    // 0x1ce242598
    struct ViewThatExists<D: View>: View {
        var subviews: D

        // 0x1ce06523c
        var body: some View {
            unread_1ce06523c(self)
        }
    }

    // 0x1ce242494
    struct AccessoryViewsPriorityPool<D: View>: View {
        var position: Position
        var viewModel: MCUI.ScrubberViewModel
        var customAccessory: D
        @Environment(\.scrubberTimeLabelsVisible) var showTimeLabels

        // 0x1ce063e78
        init(position: Position, viewModel: MCUI.ScrubberViewModel, customAccessory: D) {
            self.position = position
            self.viewModel = viewModel
            self.customAccessory = customAccessory
        }

        // 0x1ce067b3c
        var body: some View {
            unread_1ce067b3c(self)
        }

        // 0x1ce2424f4
        enum Position: Hashable {
            case leading
            case trailing
        }
    }
}

// UNREAD 0x1ce06523c
func unread_1ce06523c<A: View, B: View, C: View, D: View>(_ view: MCUI.Scrubber<A, B, C>.CompanionViews.ViewThatExists<D>) -> some View { fatalError("UNREAD 0x1ce06523c") }
// UNREAD 0x1ce067b3c
func unread_1ce067b3c<A: View, B: View, C: View, D: View>(_ pool: MCUI.Scrubber<A, B, C>.CompanionViews.AccessoryViewsPriorityPool<D>) -> some View { fatalError("UNREAD 0x1ce067b3c") }

// UNREAD 0x1ce064da0
func unread_1ce064da0<A: View, B: View, C: View, D: View>(_ button: MCUI.Scrubber<A, B, C>.CompanionViews.AccessoryButton<D>) -> some View { fatalError("UNREAD 0x1ce064da0") }
// UNREAD 0x1ce066454
func unread_1ce066454<A: View, B: View, C: View>(_ view: MCUI.Scrubber<A, B, C>.CompanionViews.CenterCompanionView) -> some View { fatalError("UNREAD 0x1ce066454") }
// UNREAD 0x1ce0660b0
func unread_1ce0660b0<A: View, B: View, C: View>(_ label: MCUI.Scrubber<A, B, C>.CompanionViews.SensitivityLabel) -> some View { fatalError("UNREAD 0x1ce0660b0") }

extension MCUI {
    // 0x1ce242284
    struct __Key_scrubberCanDisplaySensitivityOnMultipleLines: EnvironmentKey {
        static let defaultValue = true   // 0x1cdf55010
    }
}

extension EnvironmentValues {
    // 0x1cdf085e4
    var scrubberCanDisplaySensitivityOnMultipleLines: Bool {
        get { self[MCUI.__Key_scrubberCanDisplaySensitivityOnMultipleLines.self] }
        set { self[MCUI.__Key_scrubberCanDisplaySensitivityOnMultipleLines.self] = newValue }
    }
}

extension MCUI {
    // 0x1ce242ec8
    struct ScrubberCompanionViewLayout: Layout {
        // 0x1ce0872e8
        func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
            unread_1ce0872e8(self, proposal, subviews)
        }

        // 0x1ce0872ec
        func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
            unread_1ce0872ec(self, bounds, proposal, subviews)
        }
    }
}

// UNREAD 0x1ce0872e8
func unread_1ce0872e8(_ layout: MCUI.ScrubberCompanionViewLayout, _ proposal: ProposedViewSize, _ subviews: LayoutSubviews) -> CGSize { fatalError("UNREAD 0x1ce0872e8") }
// UNREAD 0x1ce0872ec
func unread_1ce0872ec(_ layout: MCUI.ScrubberCompanionViewLayout, _ bounds: CGRect, _ proposal: ProposedViewSize, _ subviews: LayoutSubviews) { fatalError("UNREAD 0x1ce0872ec") }

// 0x1ce064eb4
// UNREAD 0x1ce2425f8, 0x1ce064da0, 0x1ce06523c, 0x1ce0654a4
// 0x1ce0660b0, 0x1ce066454, 0x1ce067b3c, 0x1ce066b28
// 0x1ce068a84, 0x1ce067b40, 0x1ce068a88, 0x1ce068e44, 0x1ce0692b4
// 0x1ce069ff8, 0x1ce069dfc, 0x1ce06adc4, 0x1ce06ab9c
// 0x1ce06c438, 0x1ce06c5d8, 0x1ce06c994, 0x1ce06d4e0, 0x1ce06eec4, 0x1ce06f4d4
