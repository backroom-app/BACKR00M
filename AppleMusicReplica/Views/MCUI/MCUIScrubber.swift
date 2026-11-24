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

// 0x1ce241fd4, 0x1ce241fcc, 0x1ce06d958, 0x1ce06d51c


            // 0x1ce06d618, 0x1ce06d674
            // 0x1ce06d690, 0x1ce202c60, 0x1cdf09588
            // 0x1ce06d708, 0x1ce202c88, 0x1cdf095bc
            // 0x1ce06d744, 0x1ce06d7b0
            // 0x1ce202c88
            // UNREAD 0x1ce06d7d0

// 0x1ce241f70, 0x1ce06da74
// UNREAD 0x1ce06da74, 0x1ce241904, 0x1ce06db68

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
// UNREAD 0x1ce07aba4, 0x1ce05e8b0, 0x1ce05e7b8, 0x1ce05e7cc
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
            unread_1ce05fc54(context, self)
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

// UNREAD 0x1ce05fc54
func unread_1ce05fc54<A: View, B: View, C: View>(_ context: TimelineViewDefaultContext, _ scrubber: MCUI.Scrubber<A, B, C>) -> some View { fatalError("UNREAD 0x1ce05fc54") }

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

    // 0x1ce241bfc
    enum ScrubState {
        case idle
        case tracking
        case decelerating
        case animating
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
    struct ScrubSensitivity {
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
    var body: some View {
        unread_1ce064eb4(self)
    }
}

// UNREAD 0x1ce064eb4
func unread_1ce064eb4<A: View, B: View, C: View>(_ companion: MCUI.Scrubber<A, B, C>.CompanionViews) -> some View { fatalError("UNREAD 0x1ce064eb4") }

// UNREAD 0x1ce064eb4, 0x1ce2425f8, 0x1ce064da0, 0x1ce06523c, 0x1ce0654a4
// 0x1ce0660b0, 0x1ce066454, 0x1ce067b3c, 0x1ce066b28
// 0x1ce068a84, 0x1ce067b40, 0x1ce068a88, 0x1ce068e44, 0x1ce0692b4
// 0x1ce069ff8, 0x1ce069dfc, 0x1ce06adc4, 0x1ce06ab9c
// 0x1ce06c438, 0x1ce06c5d8, 0x1ce06c994, 0x1ce06d4e0, 0x1ce06eec4, 0x1ce06f4d4
