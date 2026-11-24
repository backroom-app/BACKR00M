// 0x1ce06db9c
// 0x1ce06db68, 0x1ce06d958
// 0x1ce06ec88, 0x1ce0614ac, 0x1ce073064

import Combine
import SwiftUI
import os
#if MCUI_APPLE_INTERNAL
import SwiftUIPrivate
#endif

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

        // 0x1ce06db68
        required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    }
}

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

// 0x1ce07aa74
extension MCUI.Scrubber {
    // 0x1ce05ecd0
    @MainActor @ViewBuilder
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
@MainActor func fn_1ce05fc54<A: View, B: View, C: View>(_ context: TimelineViewDefaultContext, _ scrubber: MCUI.Scrubber<A, B, C>) -> some View {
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
        viewModel.interactionModel.fn_1ce051860(context.date)
    }
    // 0x1ce001224, 0x1cdef20bc, 0x1cdeb0388
    if let onTickHandler = scrubber.proxy?.onTickHandler {
        onTickHandler(context.date)
    }
}

// 0x1ce073104
let logger_1e6378348 = Logger(subsystem: "com.apple.amp.MediaCoreUI", category: "Scrubber")

// 0x1ce0730d0
let global_1e6364120 = Animation.spring(response: 0.15, dampingFraction: 1, blendDuration: 0)

// 0x1ce0730a4
let global_1e63640f0 = Animation.spring(response: 0.25, dampingFraction: 1, blendDuration: 0)

// 0x1ce06e52c
let global_1e63783d8 = Animation.easeIn(duration: 0.3)

extension MCUI.ScrubberInteractionViewModel {
    // 0x1ce051860
    func fn_1ce051860(_ date: Date?) {
        // 0x1cdf257ac, 0x1ce07fab4, 0x1ce059b04, 0x1cdebd834
        playhead.latestDate = date
        if let intervalMeasurementStartTime {
            let elapsed = playhead.currentTime - intervalMeasurementStartTime
            // 0x1ce08124c
            withAnimation(nil) {
                // 0x1ce056480
                self.tooltipSession = .intervalMeasurement(elapsed)
            }
        }
    }

    // 0x1ce055d98
    func fn_1ce055d98(_ measuresInterval: Bool) {
        guard measuresInterval == (intervalMeasurementStartTime == nil) else { return }
        // 0x1cdeb13fc, 0x1cdebcb1c, 0x1cdebcad8
        logger_1e6378348.log("ScrubberInteractionViewModel interval measurement mode \(measuresInterval ? "enabled" : "disabled", privacy: .public)")
        if measuresInterval {
            intervalMeasurementStartTime = playhead.currentTime
            // 0x1ce202da0
            if !isTooltipPresented {
                let presented = true
                // 0x1ce080744, 0x1ce080764
                withAnimation(global_1e63640f0, completionCriteria: .logicallyComplete) {
                    // 0x1ce054c68
                    self.isTooltipPresented = presented
                } completion: {
                    // 0x1ce054d5c
                    if !presented {
                        self.isMarqueeAnimating = false
                    }
                }
            }
            tooltipTimer?.invalidate()
            tooltipTimer = nil
            // 0x1ce2028e0
            if playhead.scrubState != .tracking {
                sectionDelimiterDismissalTimer?.invalidate()
                sectionDelimiterDismissalTimer = nil
                // 0x1ce080770
                withAnimation(global_1e63783d8) {
                    // 0x1ce054070
                    self.showSectionDelimiters = true
                }
                sectionDelimiterDismissalTimer?.invalidate()
                sectionDelimiterDismissalTimer = nil
            }
        } else {
            intervalMeasurementStartTime = nil
            // 0x1ce080714
            withAnimation(nil) {
                // 0x1ce056374, 0x1ce080804, 0x1ce08126c
                self.tooltipSession = .elapsedTime
            }
            fn_1ce054e50()
            fn_1ce054168(3.5)
        }
    }

    // 0x1ce054e50
    func fn_1ce054e50() {
        tooltipTimer?.invalidate()
        tooltipTimer = nil
        // 0x1cdfb154c
        tooltipTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: false) { [weak self] timer in
            // 0x1ce08083c
            fn_1ce054f64(timer, self)
        }
    }

    // 0x1ce054168
    func fn_1ce054168(_ interval: TimeInterval) {
        // 0x1cdfb154c
        sectionDelimiterDismissalTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] timer in
            // 0x1ce08087c
            fn_1ce054290(timer, self, interval)
        }
    }
}

// 0x1ce054f64
func fn_1ce054f64(_ timer: Timer, _ interactionModel: MCUI.ScrubberInteractionViewModel?) {
    timer.invalidate()
    guard let interactionModel else { return }
    // 0x1ce202da0
    if interactionModel.isTooltipPresented {
        let presented = false
        // 0x1ce0730a4, 0x1ce084588, 0x1ce08461c
        withAnimation(global_1e63640f0, completionCriteria: .logicallyComplete) {
            // 0x1ce080744, 0x1ce054c68
            interactionModel.isTooltipPresented = presented
        } completion: {
            // 0x1ce080764, 0x1ce054d5c
            if !presented {
                interactionModel.isMarqueeAnimating = false
            }
        }
    }
}

// 0x1ce054290
func fn_1ce054290(_ timer: Timer, _ interactionModel: MCUI.ScrubberInteractionViewModel?, _ interval: TimeInterval) {
    // 0x1ce2028e0
    guard let interactionModel, interactionModel.playhead.scrubState != .tracking else {
        // 0x1cdeb13fc
        logger_1e6378348.log("ScrubberInteractionViewModel ignoring section delimiter dismissal because the scrubber is tracking.")
        return
    }
    // 0x1cdeb13fc
    logger_1e6378348.log("ScrubberInteractionViewModel dismissing section delimiters because \(interval) seconds elapsed.")
    // 0x1ce080888
    withAnimation(global_1e63783e0) {
        // 0x1ce05469c
        interactionModel.showSectionDelimiters = false
    }
}

// 0x1ce06e508
let global_1e63783e0 = Animation.easeOut(duration: 0.75)

extension MCUI.Scrubber {
    // 0x1ce07aba4
    // 0x1ce0613bc
    func fn_1ce0613bc() {
        // 0x1ce05dcc0, 0x1ce05d890, 0x1cdedae08
        viewModel.interactionModel.fn_1ce055d98(tooltipMeasuresInterval)
    }
}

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
@MainActor func unread_1ce05d838(_ control: MCUI.MediaTimelineControl) -> some View { fatalError("UNREAD 0x1ce05d838") }
// UNREAD 0x1ce073064
@MainActor func unread_1ce073064(_ modifier: MCUI.ScrubberAccessibilityModifier, _ content: MCUI.ScrubberAccessibilityModifier.Content) -> some View { fatalError("UNREAD 0x1ce073064") }
// UNREAD 0x1ce0692b4
@MainActor func unread_1ce0692b4(_ mask: MCUI.ScrubberBufferingMask) -> some View { fatalError("UNREAD 0x1ce0692b4") }
// UNREAD 0x1ce068a88
@MainActor func unread_1ce068a88(_ modifier: MCUI.ScrubberHoverEffectModifier, _ content: MCUI.ScrubberHoverEffectModifier.Content) -> some View { fatalError("UNREAD 0x1ce068a88") }
// UNREAD 0x1ce06adc4
@MainActor func unread_1ce06adc4(_ modifier: MCUI.MarkersModifier, _ content: MCUI.MarkersModifier.Content) -> some View { fatalError("UNREAD 0x1ce06adc4") }
// UNREAD 0x1ce069ff8
@MainActor func unread_1ce069ff8(_ modifier: MCUI.SectionDelimiterModifier, _ content: MCUI.SectionDelimiterModifier.Content) -> some View { fatalError("UNREAD 0x1ce069ff8") }
// UNREAD 0x1ce1c859c
@MainActor func unread_1ce1c859c(_ modifier: MCUI.ScrubberOverlayTextModifier, _ content: MCUI.ScrubberOverlayTextModifier.Content) -> some View { fatalError("UNREAD 0x1ce1c859c") }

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
        var availableDuration: Double? = nil {
            didSet {
                // 0x1ce04fd88, 0x1ce202f70, 0x1cdebcb1c, 0x1cdebcad8
                logger_1e6378348.log("ScrubberViewModel.availableDuration changed to \(String(describing: self.availableDuration), privacy: .public)")
            }
        }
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
                    self.fn_1ce0502dc(value)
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
        var showSectionDelimiters = false {
            didSet { fn_1ce053754(oldValue) }
        }
        @ObservationIgnored var sectionDelimiterDismissalTimer: Timer? = nil
        var isTooltipPresented = false {
            didSet { fn_1ce054790(oldValue) }
        }
        @ObservationIgnored var tooltipTimer: Timer? = nil
        @ObservationIgnored var latestJumpDate: Date = .distantPast
        var tooltipSession: TooltipSessionKind = .elapsedTime {
            didSet { fn_1ce055200(oldValue) }
        }
        @ObservationIgnored var intervalMeasurementStartTime: Double? = nil
        var isMarqueeAnimating = false {
            didSet { fn_1ce0565a8(oldValue) }
        }
        @ObservationIgnored var pauseDetectionTimer: Timer? = nil
        @ObservationIgnored var relativePointPositionAtLastTimerTick: CGFloat = 0
        @ObservationIgnored var hasPausedMidScrub = false

        // 0x1ce057614
        init() {}

        var maximumFramesPerSecond: Int? {
            // 0x1cdf095bc, 0x1ce06d8a8
            get { playhead.maximumFramesPerSecond }
            // 0x1cdf095c0, 0x1ce0578f0, 0x1ce202cc8, 0x1ce07fb1c, 0x1ce080644
            set { playhead.maximumFramesPerSecond = newValue }
        }

        // 0x1ce241f1c, 0x1ce0564c4
        enum TooltipSessionKind: Equatable {
            case jumpNotification(Double)
            case intervalMeasurement(Double)
            case elapsedTime
        }
    }

    // 0x1ce24144c
    @Observable final class ScrubberPlayhead {
        @ObservationIgnored var timelineUpdateInterval: Double? = nil
        var displayScale: CGFloat? = nil
        var maximumFramesPerSecond: Int? = nil {
            didSet { fn_1ce059f98() }
        }
        var scrubState: ScrubState = .idle
        var leadingTimestampTime: Int = 0
        var playheadPositionTime: Double = 0
        @ObservationIgnored let sections = ScrubberSections()   // 0x1ce07c5a4
        var playbackRate: Double = 1
        @ObservationIgnored var currentTime: Double = 0 {
            didSet { fn_1ce059540(oldValue) }
        }
        @ObservationIgnored var playheadPositionTimeLastSet: Date = .distantPast
        @ObservationIgnored var latestDate: Date? = nil {
            didSet {
                // 0x1ce059b04, 0x1cdf257ac
                guard let latestDate, let oldValue else { return }
                // 0x1ce202840
                if let duration = sections.duration {
                    let elapsed = latestDate.timeIntervalSince(oldValue)
                    // 0x1ce2012e8
                    currentTime = min(max(currentTime + elapsed * playbackRate, 0), duration)
                }
            }
        }

        // 0x1ce059e10
        init() {
            fn_1ce059f98()
        }

        // 0x1ce059f98
        func fn_1ce059f98() {
            // 0x1ce202cc8
            var interval: Double
            if let maximumFramesPerSecond {
                interval = 1 / Double(maximumFramesPerSecond)
            } else {
                interval = 0.008333333333333333
            }
            // 0x1ce202840, 0x1ce2028b8, 0x1ce202c28, 0x1ce2012e8
            if let duration = sections.duration, let scrubberWidth = sections.scrubberWidth, let displayScale {
                let secondsPerPoint = duration / (scrubberWidth * Double(displayScale))
                interval = max(secondsPerPoint * (1 / playbackRate) * 0.5, interval)
            }
            timelineUpdateInterval = interval
        }
    }

    // 0x1ce241aac
    @Observable final class ScrubberSections {
        var allSections: [ScrubberSection] = []
        var duration: Double? = nil
        var scrubberWidth: Double? = nil {
            didSet { fn_1ce0710c0(oldValue) }
        }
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
        struct SeekRequest: Equatable {
            var time: Double
            var animated: Bool

            // 0x1ce06f4d8
            static func == (lhs: SeekRequest, rhs: SeekRequest) -> Bool {
                lhs.time == rhs.time && lhs.animated == rhs.animated
            }
        }

        // 0x1ce06f1d8
        init() {
            actionSubject = PassthroughSubject()
            seekSubject = CurrentValueSubject(SeekRequest(time: 0, animated: false))
            onTickHandler = nil
        }

        // 0x1ce06f508
        func fn_1ce06f508(_ interval: Double) {
            // 0x1ce073104, 0x1cdeb13fc, 0x1d013d560, 0x1cdebcb1c
            logger_1e6378348.log("ScrubberReader proxy \(String(describing: self), privacy: .public) notifying jumped by interval \(interval)")
            // 0x1d0147530
            actionSubject.send(.jump(by: interval))
        }

        // 0x1ce06fa40
        func fn_1ce06fa40(_ state: ScrubState) {
            // 0x1ce073104, 0x1cdeb13fc, 0x1d013d560, 0x1cdebcb1c
            logger_1e6378348.log("ScrubberReader proxy \(String(describing: self), privacy: .public) changing interaction state to \(state.rawValue)")
            // 0x1d0147530
            actionSubject.send(._setInteractionStateForPPT(state: state))
        }

        // 0x1ce06f764
        func showSectionDelimiters(forDuration duration: Double?, delay: Double) {
            // 0x1ce073104, 0x1cdeb13fc, 0x1d013d560, 0x1cdebcb1c
            logger_1e6378348.log("ScrubberReader proxy \(String(describing: self), privacy: .public) showing section delimiters for \(String(describing: duration), privacy: .public) seconds, delay: \(delay)")
            // 0x1d0147530
            actionSubject.send(.showSectionDelimiters(for: duration, delay: delay))
        }

        // 0x1ce06fd4c
        func fn_1ce06fd4c(_ time: Double, _ animated: Bool) {
            // 0x1ce073104, 0x1cdeb13fc, 0x1d013d560, 0x1cdebcb1c
            logger_1e6378348.log("ScrubberReader proxy \(String(describing: self), privacy: .public) seeking to time \(time), animated: \(animated)")
            // 0x1d015e710
            seekSubject.send(SeekRequest(time: time, animated: animated))
        }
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

extension MCUI.ScrubberInteractionViewModel {
    // 0x1ce053754
    func fn_1ce053754(_ oldValue: Bool) {
        // 0x1ce202a78
        guard oldValue != showSectionDelimiters else { return }
        // 0x1cdeb13fc
        logger_1e6378348.log("ScrubberInteractionViewModel.showSectionDelimiters changed to \(self.showSectionDelimiters)")
    }

    // 0x1ce054790
    func fn_1ce054790(_ oldValue: Bool) {
        // 0x1ce202da0
        guard oldValue != isTooltipPresented else { return }
        // 0x1cdeb13fc
        logger_1e6378348.log("ScrubberInteractionViewModel.isTooltipPresented changed to \(self.isTooltipPresented)")
    }

    // 0x1ce055200
    func fn_1ce055200(_ oldValue: TooltipSessionKind) {
        // 0x1ce202ef8, 0x1ce0564c4
        guard oldValue != tooltipSession else { return }
        // 0x1cdeb13fc, 0x1cdebcb1c, 0x1cdebcad8
        logger_1e6378348.log("ScrubberInteractionViewModel.tooltipSession changed to \(String(describing: self.tooltipSession), privacy: .public)")
    }

    // 0x1ce0565a8
    func fn_1ce0565a8(_ oldValue: Bool) {
        // 0x1ce202ea8
        guard oldValue != isMarqueeAnimating else { return }
        // 0x1cdeb13fc
        logger_1e6378348.log("ScrubberInteractionViewModel.isMarqueeAnimating changed from \(oldValue) to \(self.isMarqueeAnimating)")
    }
}

extension MCUI.ScrubberPlayhead {
    // 0x1ce059540
    func fn_1ce059540(_ oldValue: Double) {
        // 0x1ce202840
        guard let duration = sections.duration, let timelineUpdateInterval, currentTime != oldValue else { return }
        // 0x1ce2028e0
        if scrubState != .idle {
            // 0x1ce07d8d8
            leadingTimestampTime = Int(currentTime)
            // 0x1ce07d8c8
            playheadPositionTime = currentTime
            return
        }
        // 0x1ce202930
        if currentTime < 9223372036854775808.0, Int(currentTime) != leadingTimestampTime {
            let leadingTime = Int(min(currentTime, duration).rounded(.down))
            if leadingTimestampTime != leadingTime {
                // 0x1ce084604
                leadingTimestampTime = leadingTime
            }
        }
        if timelineUpdateInterval < Date().timeIntervalSince(playheadPositionTimeLastSet) {
            // 0x1ce0845ec
            playheadPositionTime = currentTime
            playheadPositionTimeLastSet = .now
        }
    }
}

extension MCUI.ScrubberViewModel {
    // 0x1ce0502dc
    func fn_1ce0502dc(_ value: Double?) {
        // 0x1ce202f70, 0x1ce080a44, 0x1ce080ac0
        if availableDuration == nil {
            availableDuration = 0
        }
        // 0x1ce080a5c, 0x1ce080a80
        withAnimation(global_1e6364120, completionCriteria: .logicallyComplete) { [weak self] in
            // 0x1ce05058c, 0x1ce202840, 0x1ce084734
            self?.availableDuration = value ?? self?.interactionModel.playhead.sections.duration
        } completion: { [weak self] in
            // 0x1ce050894, 0x1ce202840, 0x1ce202f70, 0x1ce084734
            guard let self, let duration = self.interactionModel.playhead.sections.duration, let availableDuration = self.availableDuration, duration <= availableDuration else { return }
            self.availableDuration = nil
        }
    }
}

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
        nonisolated(unsafe) static let defaultValue: ScrubberTapAction? = nil
    }

    // 0x1ce242258
    struct __Key_scrubberTrailingAccessoryAction: EnvironmentKey {
        nonisolated(unsafe) static let defaultValue: ScrubberTapAction? = nil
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

    // 0x1ce06c350, 0x1ce06c370, 0x1ce07adcc
    var scrubberTooltipPinsToWindow: Bool {
        get { self[MCUI.__Key_scrubberTooltipPinsToWindow.self] }
        set { self[MCUI.__Key_scrubberTooltipPinsToWindow.self] = newValue }
    }
}

extension MCUI {
    // 0x1ce241fb0
    struct __Key_scrubberTooltipPinsToWindow: EnvironmentKey {
        static let defaultValue = true   // 0x1cdf55010
    }
}

#if MCUI_APPLE_INTERNAL
extension MCUI {
    // 0x1ce242014, 0x1ce07ca6c
    struct ScrubberTooltipModifier: ViewModifier {
        var viewModel: ScrubberInteractionViewModel
        var scrubberX: CGFloat
        @LazyState var tooltipWidth: Double = 0   // 0x1cdee21d4
        @Environment(\.colorScheme) var colorScheme   // 0x1ce203050
        @Environment(\.colorSchemeContrast) var contrast   // 0x1ce2011b0
        @Environment(\.scrubberTooltipPinsToWindow) var pinToWindow   // 0x1ce203080

        // 0x1ce06c438
        func body(content: Content) -> some View {
            content.overlay(alignment: .topLeading) {
                fn_1ce06b39c(self)
            }
        }

        // 0x1ce242674
        struct ContentView: View {
            var viewModel: ScrubberInteractionViewModel

            // 0x1ce06c994
            var body: some View {
                // 0x1ce202ea8
                ScrubberTooltipContent(mainText: fn_1ce06c734, sectionTitle: fn_1ce06c88c, isMarqueeAnimating: viewModel.isMarqueeAnimating)
            }
        }

        // 0x1ce242658
        struct NonAnimatingOffset: GeometryEffect {
            var x: CGFloat
            var y: CGFloat

            // 0x1ce06c50c
            func effectValue(size: CGSize) -> ProjectionTransform {
                ProjectionTransform(CGAffineTransform(translationX: x, y: y))
            }
        }
    }

    // 0x1ce2428f4
    struct ScrubberTooltipContent: View {
        var mainText: String
        var sectionTitle: String?
        var isMarqueeAnimating: Bool

        var body: some View {
            fn_1ce06d4e0(self)
        }
    }

    // 0x1ce23ce20
    struct ScrubberTooltipShape: Shape {
        var arrowHeight: CGFloat
        var offsetFromCenter: CGFloat

        // 0x1cdfcbd0c, 0x1cdfcbd18, 0x1cdfcbd24
        var animatableData: CGFloat {
            get { offsetFromCenter }
            set { offsetFromCenter = newValue }
        }

        // 0x1cdfcbcbc, 0x1cdfcb5c4
        func path(in rect: CGRect) -> Path {
            let cornerRadius: CGFloat = 17
            let scale = arrowHeight / 10
            let halfArrowWidth = scale * 13
            let bodyHeight = rect.height - arrowHeight
            let arrowX = offsetFromCenter + rect.midX
            let rightOvershoot = (halfArrowWidth + arrowX - (rect.width + -17)) / 17
            let leftOvershoot = (halfArrowWidth - arrowX + 17) / 17
            let arrowRightBase = CGPoint(x: scale * 5 + arrowX, y: scale * 5.4 + bodyHeight)
            let arrowLeftBase = CGPoint(x: arrowX - scale * 5, y: scale * 5.4 + bodyHeight)
            // 0x1cdfcbf28
            return Path { path in
                fn_1cdfcb728(&path, cornerRadius, rect, bodyHeight, self, rightOvershoot, arrowRightBase, scale, arrowX, arrowLeftBase, leftOvershoot)
            }
        }
    }
}

// 0x1cdfcb728
func fn_1cdfcb728(_ path: inout Path, _ cornerRadius: CGFloat, _ rect: CGRect, _ bodyHeight: CGFloat, _ shape: MCUI.ScrubberTooltipShape, _ rightOvershoot: CGFloat, _ arrowRightBase: CGPoint, _ scale: CGFloat, _ arrowX: CGFloat, _ arrowLeftBase: CGPoint, _ leftOvershoot: CGFloat) {
    path.move(to: CGPoint(x: 0, y: cornerRadius))
    path.addArc(center: CGPoint(x: cornerRadius, y: cornerRadius), radius: cornerRadius, startAngle: .radians(3.141592653589793), endAngle: .radians(4.71238898038469), clockwise: false)
    path.addLine(to: CGPoint(x: rect.width - cornerRadius, y: 0))
    path.addArc(center: CGPoint(x: rect.width - cornerRadius, y: cornerRadius), radius: cornerRadius, startAngle: .radians(4.71238898038469), endAngle: .radians(0), clockwise: false)
    path.addLine(to: CGPoint(x: rect.width, y: bodyHeight - cornerRadius))
    let width = rect.width
    let rightControl1: CGPoint
    if rightOvershoot > 0 {
        let t = min(rightOvershoot, 1)
        let rightEndY = bodyHeight + cornerRadius * -0.14 * t
        let rightControlY = bodyHeight - cornerRadius * (t * 0.1523 + 0.4477)
        let rightEndX = width - (-0.78 * t + 1.0) * cornerRadius
        let rightControl2X = width - (-0.3477 * t + 0.4477) * cornerRadius
        let rightControl2Y = bodyHeight + cornerRadius * -0.35 * t
        path.addCurve(to: CGPoint(x: rightEndX, y: rightEndY), control1: CGPoint(x: width, y: rightControlY), control2: CGPoint(x: rightControl2X, y: rightControl2Y))
        let dx = rightEndX - rightControl2X
        let dy = rightEndY - rightControl2Y
        let length = hypot(dx, dy)
        let handle = scale * (t + t + 2)
        rightControl1 = CGPoint(x: rightEndX + handle * (dx / length), y: rightEndY + handle * (dy / length))
    } else {
        path.addArc(center: CGPoint(x: width - cornerRadius, y: bodyHeight - cornerRadius), radius: cornerRadius, startAngle: .radians(0), endAngle: .radians(1.5707963267948966), clockwise: false)
        path.addLine(to: CGPoint(x: arrowX + scale * 13, y: bodyHeight))
        rightControl1 = CGPoint(x: arrowX + scale * 11, y: bodyHeight)
    }
    path.addCurve(to: arrowRightBase, control1: rightControl1, control2: CGPoint(x: arrowX + scale * 7, y: bodyHeight + scale * 3))
    let arrowHeight = shape.arrowHeight
    path.addCurve(to: CGPoint(x: arrowX + scale * 2.7, y: bodyHeight + scale * 8.4), control1: CGPoint(x: arrowX + scale * 4, y: bodyHeight + scale * 6.6), control2: CGPoint(x: arrowX + scale * 3.4, y: bodyHeight + scale * 7.7))
    path.addCurve(to: CGPoint(x: arrowX, y: bodyHeight + arrowHeight), control1: CGPoint(x: arrowX + scale * 2, y: bodyHeight + scale * 9.1), control2: CGPoint(x: arrowX + scale * 1.3, y: bodyHeight + arrowHeight))
    path.addCurve(to: CGPoint(x: arrowX - scale * 2.7, y: bodyHeight + scale * 8.4), control1: CGPoint(x: arrowX - scale * 1.3, y: bodyHeight + arrowHeight), control2: CGPoint(x: arrowX - scale * 2, y: bodyHeight + scale * 9.1))
    path.addCurve(to: arrowLeftBase, control1: CGPoint(x: arrowX - scale * 3.4, y: bodyHeight + scale * 7.7), control2: CGPoint(x: arrowX - scale * 4, y: bodyHeight + scale * 6.6))
    if leftOvershoot > 0 {
        let t = min(leftOvershoot, 1)
        let leftStartY = bodyHeight + cornerRadius * -0.14 * t
        let leftControlX = (-0.3477 * t + 0.4477) * cornerRadius
        let leftStartX = (-0.78 * t + 1.0) * cornerRadius
        let leftControlY = bodyHeight + cornerRadius * -0.35 * t
        let dx = leftControlX - leftStartX
        let dy = leftControlY - leftStartY
        let length = hypot(dx, dy)
        let handle = scale * (t + t + 2)
        path.addCurve(to: CGPoint(x: leftStartX, y: leftStartY), control1: CGPoint(x: arrowX + scale * -7, y: bodyHeight + scale * 3), control2: CGPoint(x: leftStartX - handle * (dx / length), y: leftStartY - handle * (dy / length)))
        path.addCurve(to: CGPoint(x: 0, y: bodyHeight - cornerRadius), control1: CGPoint(x: leftControlX, y: leftControlY), control2: CGPoint(x: 0, y: bodyHeight - cornerRadius * (t * 0.1523 + 0.4477)))
    } else {
        path.addCurve(to: CGPoint(x: arrowX + scale * -13, y: bodyHeight), control1: CGPoint(x: arrowX + scale * -7, y: bodyHeight + scale * 3), control2: CGPoint(x: arrowX + scale * -11, y: bodyHeight))
        path.addLine(to: CGPoint(x: cornerRadius, y: bodyHeight))
        path.addArc(center: CGPoint(x: cornerRadius, y: bodyHeight - cornerRadius), radius: cornerRadius, startAngle: .radians(1.5707963267948966), endAngle: .radians(3.141592653589793), clockwise: false)
    }
    path.addLine(to: CGPoint(x: 0, y: cornerRadius))
}

// 0x1ce06d4e0
@MainActor func fn_1ce06d4e0(_ content: MCUI.ScrubberTooltipContent) -> some View {
    fn_1ce06ca78(content)
}

// 0x1ce06ca78
@MainActor func fn_1ce06ca78(_ content: MCUI.ScrubberTooltipContent) -> some View {
    VStack(alignment: .center, spacing: 2) {
        fn_1ce06cc38(content)
    }
    .padding(.top, content.sectionTitle == nil ? 6 : 7)
    .padding(.bottom, 6)
    .padding(.horizontal, 14)
}

// 0x1ce06cc38
@MainActor @ViewBuilder func fn_1ce06cc38(_ content: MCUI.ScrubberTooltipContent) -> some View {
    if let sectionTitle = content.sectionTitle, !sectionTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        // 0x1ce201190
        MCUI.Marquee(content: Text(sectionTitle),
                     isActive: true,
                     configuration: MCUI.MarqueeConfiguration(spacing: 20, rate: 30, delay: 0,
                                                              isAnimating: content.isMarqueeAnimating,
                                                              preferredFrameRateRange: nil,
                                                              loggingContext: "nil"),
                     legacyFeathering: nil)
            // 0x1ce14defc, 0x1ee6aa5e0
            .environment(\.marqueeFeathering, [.leading: 12, .trailing: 12])
            .environment(\.marqueeAnimationDirection, sectionTitle.isNaturallyRTL ? .right : .left)
            .environment(\.marqueeCanExtendContentBeyondFrame, false)
            // 0x1ce203d10
            .environment(\.font, Font.caption.bold())
    }
    Text(content.mainText)
        .monospacedDigit()
        .font(Font.body.weight(.semibold))
}

extension MCUI.ScrubberTooltipModifier.ContentView {
    // 0x1ce06c734
    var fn_1ce06c734: String {
        // 0x1ce202ef8
        switch viewModel.tooltipSession {
        case .jumpNotification(let seconds), .intervalMeasurement(let seconds):
            var text = seconds < 0 ? "" : "+"
            // 0x1ce04c5ec, 0x1d00e5440
            text.append(global_1e63783e8.string(fromSeconds: seconds))
            return text
        case .elapsedTime:
            return viewModel.fn_1ce0516d0()
        }
    }

    // 0x1ce06c88c
    var fn_1ce06c88c: String? {
        // 0x1ce202ef8
        switch viewModel.tooltipSession {
        case .jumpNotification, .intervalMeasurement:
            return nil
        case .elapsedTime:
            // 0x1ce202ed0
            return viewModel.currentSection?.title
        }
    }
}

extension MCUI.ScrubberInteractionViewModel {
    // 0x1ce05771c
    func fn_1ce05771c() -> Float? {
        // 0x1ce202840
        guard let duration = playhead.sections.duration else { return nil }
        // 0x1ce202908
        return Float(playhead.playheadPositionTime / duration)
    }
}

// 0x1ce06af04
@MainActor func fn_1ce06af04(_ modifier: MCUI.ScrubberTooltipModifier) -> _Glass {
    if modifier.contrast == .standard {
        return .regular
    }
    return .explicit(._glass(Material._GlassVariant.regular.adaptive(colorScheme: modifier.colorScheme == .dark ? .light : .dark)))
}

// 0x1ce06b39c
@MainActor func fn_1ce06b39c(_ modifier: MCUI.ScrubberTooltipModifier) -> (some View)? {
    let viewModel = modifier.viewModel
    // 0x1ce2028b8
    return viewModel.playhead.sections.scrubberWidth.flatMap { scrubberWidth in
        viewModel.fn_1ce05771c().map { position in
            fn_1ce06b39c_present(modifier, viewModel, scrubberWidth, position)
        }
    }
}

@MainActor func fn_1ce06b39c_present(_ modifier: MCUI.ScrubberTooltipModifier, _ viewModel: MCUI.ScrubberInteractionViewModel, _ scrubberWidth: Double, _ position: Float) -> some View {
    // 0x1ce2029f0
    let scrubberScale = viewModel.scrubberScale
    let lowerBound: Double
    let upperBound: Double
    // 0x1cdedae08, 0x1ce202c60
    if modifier.pinToWindow, let windowWidth = viewModel.windowWidth {
        lowerBound = 8 - modifier.scrubberX
        upperBound = windowWidth - modifier.scrubberX - modifier.tooltipWidth + -8
    } else {
        upperBound = scrubberWidth + 32 - modifier.tooltipWidth
        lowerBound = -32
    }
    let range = lowerBound...max(lowerBound, upperBound)
    let scaleOffset = (Double(position + position) + -1) * ((scrubberWidth * scrubberScale - scrubberWidth) * 0.5)
    let origin = scrubberWidth * Double(position) + modifier.tooltipWidth * -0.5
    let x = scaleOffset + origin
    let clampedX = max(min(x, range.upperBound), range.lowerBound)
    let clampedOrigin = max(min(origin, range.upperBound), range.lowerBound)
    let offsetX = clampedX - clampedOrigin
    var rubberbandOffset: Double = 0
    if let position = viewModel.fn_1ce05771c() {
        // 0x1ce202ac0
        if position < 0.5 {
            rubberbandOffset = viewModel.rubberbandingInsets.left
        } else {
            rubberbandOffset = -viewModel.rubberbandingInsets.right
        }
    }
    let overshoot = x - clampedX + rubberbandOffset
    let arrowLimit = modifier.tooltipWidth * 0.5 + -13
    let arrowOffset = min(max(-arrowLimit, overshoot), arrowLimit)
    // 0x1ce07fb88, 0x1ce07fdd8, 0x1cdf53e80, 0x1ce07fe34, 0x1ce0802cc, 0x1ce06c2d8, 0x1ce2028e0
    let content = MCUI.ScrubberTooltipModifier.ContentView(viewModel: viewModel)
        .frame(maxWidth: 300)
        .fixedSize()
        .padding(.bottom, 10)
        .allowsHitTesting(false)
        .onGeometryChange(for: Int.self) { proxy in
            Int(proxy.size.width)
        } action: { newValue in
            withAnimation(nil) {
                modifier.tooltipWidth = Double(newValue)
            }
        }
        .animation(nil, value: viewModel.playhead.scrubState == .tracking)
    // 0x1ce07fed8, 0x1cdfcbf70, 0x1d014b070
    return content._glassEffect(fn_1ce06af04(modifier), in: MCUI.ScrubberTooltipShape(arrowHeight: 10, offsetFromCenter: arrowOffset))
        .animation(nil, value: rubberbandOffset)
        // 0x1ce202da0
        .opacity(viewModel.isTooltipPresented ? 1 : 0)
        .scaleEffect(viewModel.isTooltipPresented ? 1 : 0.5, anchor: UnitPoint(x: arrowOffset / modifier.tooltipWidth + 0.5, y: 1.25))
        .modifier(MCUI.ScrubberTooltipModifier.NonAnimatingOffset(x: clampedOrigin, y: -12))
        .offset(x: offsetX)
        // 0x1ce2028e0
        .animation(nil, value: (viewModel.playhead.scrubState == .tracking ? 0 : 5) as CGFloat)
        // 0x1cdee8fe4, 0x1ce07306c
        .animation(global_1e6363d30, value: viewModel.playhead.scrubState == .tracking)
        // 0x1ce201180
        .modifier(MCUI.OffsetEffect(offset: CGSize(width: 0, height: -1)))
}

// 0x1ce0610f8
@MainActor func fn_1ce0610f8<A: View, B: View, C: View>(_ proxy: GeometryProxy, _ scrubber: MCUI.Scrubber<A, B, C>) -> some View {
    // 0x1ce05dcc0, 0x1ce05d890, 0x1d014a140, 0x1ce07fdd8
    Color.clear.modifier(MCUI.ScrubberTooltipModifier(viewModel: scrubber.viewModel.interactionModel, scrubberX: proxy.frame(in: .global).minX))
}
#endif

extension MCUI {
    // 0x1ce2418b0
    struct Scrubber<A: View, B: View, C: View> {
        @State var viewModel: ScrubberViewModel
        // 0x1ce05dca0, 0x1ce061564
        @Environment(ScrubberProxy.self) var proxy: ScrubberProxy?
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

extension MCUI.Scrubber {
    // 0x1ce05d8f8
    init(duration: Double?, loadingConfiguration: MCUI.ScrubberLoadingConfiguration, playbackRate: Double, sections: [MCUI.ScrubberSection], markers: [MCUI.ScrubberMarker.Value], customLeadingAccessory: () -> A, customCenterAccessory: () -> B, customTrailingAccessory: () -> C, onScrub: @escaping (MCUI.ScrubContext) -> Void) {
        // 0x1ce05dca0, 0x1ce07a848, 0x1d0177990
        _proxy = Environment(MCUI.ScrubberProxy.self)
        // 0x1ce05dcc0, 0x1ce2011b0
        _contrast = Environment(\.colorSchemeContrast)
        // 0x1ce2011e8
        _isTooltipEnabled = Environment(\.scrubberTooltipEnabled)
        // 0x1ce201210
        _timeLabelsVisible = Environment(\.scrubberTimeLabelsVisible)
        // 0x1ce201238
        _tooltipMeasuresInterval = Environment(\.scrubberTooltipMeasuresInterval)
        // 0x1ce05daa4
        if let duration, duration > 0 {
            self.duration = duration
        } else {
            self.duration = nil
        }
        self.loadingConfiguration = loadingConfiguration
        self.playbackRate = playbackRate
        self.sections = sections
        // 0x1ce0739b8
        self.markers = markers.map { MCUI.ScrubberMarker.Value(time: $0.time, onTap: $0.onTap) }
        self.customLeadingAccessory = customLeadingAccessory()
        self.customCenterAccessory = customCenterAccessory()
        self.customTrailingAccessory = customTrailingAccessory()
        // 0x1ce0739d8, 0x1ce079b20
        _viewModel = State(wrappedValue: MCUI.ScrubberViewModel(onScrub))
    }
}

// 0x1ce0614ac
extension MCUI.Scrubber: View {
    var body: some View { fn_1ce05dd60(self) }
}

// 0x1ce05dd60
@MainActor func fn_1ce05dd60<A: View, B: View, C: View>(_ scrubber: MCUI.Scrubber<A, B, C>) -> some View {
    // 0x1ce05d890, 0x1ce2012e8
    let paused = scrubber.viewModel.interactionModel.playhead.playbackRate == 0
    // 0x1ce05e688, 0x1ce07aa74
    return VStack(alignment: .center, spacing: 4) {
        scrubber.fn_1ce05ecd0(paused)
    }
    // 0x1ce07a074, 0x1ce2011b0, 0x1ce05e6e0
    .modifier(MCUI.ScrubberBlendModeModifier())
    // 0x1ce05e794, 0x1ce07aae0
    .overlay(alignment: .center) {
        fn_1ce060f68(scrubber)
    }
    // 0x1cdedae08, 0x1ce05e8b0, 0x1ce07aba4
    .onChange(of: scrubber.tooltipMeasuresInterval, initial: false) {
        scrubber.fn_1ce0613bc()
    }
    // 0x1ce001224, 0x1ce201320, 0x1ce05e9dc
    .modifier(MCUI.ScrubberStateChangeModifier(viewModel: scrubber.viewModel, duration: scrubber.duration, loadingConfiguration: scrubber.loadingConfiguration, playbackRate: scrubber.playbackRate, sections: scrubber.sections, markers: scrubber.markers, proxy: scrubber.proxy))
    // 0x1ce05eb28, 0x1cdf3ad24, 0x1ce00dd74, 0x1ce07ac60
    .onGeometryChange(for: CGFloat.self) { proxy in
        proxy.size.width
    } action: { width in
        fn_1ce061440(width, scrubber)
    }
    // 0x1ce05d890, 0x1ce05ebd0
    .modifier(MCUI.ScrubberWindowPropertiesModifier(viewModel: scrubber.viewModel))
    // 0x1ce201350, 0x1ce05ec6c
    .environment(\.layoutDirection, .leftToRight)
}

// 0x1ce060f68
@MainActor @ViewBuilder
func fn_1ce060f68<A: View, B: View, C: View>(_ scrubber: MCUI.Scrubber<A, B, C>) -> some View {
    // 0x1cdedae08
    if scrubber.isTooltipEnabled {
        // 0x1ce080d78
        GeometryReader { proxy in
            #if MCUI_APPLE_INTERNAL
            fn_1ce0610f8(proxy, scrubber)
            #endif
        }
    }
}

// 0x1ce061440
@MainActor func fn_1ce061440<A: View, B: View, C: View>(_ width: CGFloat, _ scrubber: MCUI.Scrubber<A, B, C>) {
    // 0x1ce05dcc0, 0x1ce05d890
    scrubber.viewModel.interactionModel.playhead.fn_1ce058ce0(Double(width))
}

extension MCUI.ScrubberPlayhead {
    // 0x1ce058ce0
    func fn_1ce058ce0(_ scrubberWidth: Double?) {
        // 0x1ce0846a4, 0x1ce08039c, 0x1ce0805b4
        sections.scrubberWidth = scrubberWidth
        fn_1ce059f98()
    }
}

extension MCUI.ScrubberSections {
    // 0x1ce0710c0
    func fn_1ce0710c0(_ oldValue: Double?) {
        guard scrubberWidth != oldValue else { return }
        // 0x1ce073104, 0x1cdeb13fc, 0x1cdebcb1c
        logger_1e6378348.log("ScrubberSections.scrubberWidth changed from \(String(describing: oldValue), privacy: .public) to \(String(describing: self.scrubberWidth), privacy: .public)")
        fn_1ce071ca8()
    }

    // 0x1ce071ca8
    func fn_1ce071ca8() {
        // 0x1ce202868, 0x1ce202840, 0x1ce2028b8
        if !allSections.isEmpty, let duration, duration > 0, let scrubberWidth, scrubberWidth > 0 {
            // 0x1ce07da84
            var sorted = fn_1ce07da84(duration)
            // 0x1ce0788c8
            fn_1ce0788c8(&sorted)
            var kept: [MCUI.ScrubberSection] = []
            for section in sorted {
                if scrubberWidth * abs(duration - section.startTime) / duration > 9.5, scrubberWidth * abs(section.startTime) / duration > 7.5 {
                    kept.append(section)
                }
            }
            if let last = kept.last {
                var visible = [last]
                var reference = last.startTime
                for index in stride(from: kept.count - 2, through: 0, by: -1) {
                    let candidate = kept[index]
                    if !(scrubberWidth * abs(reference - candidate.startTime) / duration < 6.0) {
                        visible.append(candidate)
                        reference = candidate.startTime
                    }
                }
                // 0x1ce07361c, 0x1ce0794b4
                fn_1ce071b90(Array(visible.reversed()))
                return
            }
        }
        // 0x1ce202a18
        if !visibleSections.isEmpty {
            fn_1ce071b90([])
        }
    }

    // 0x1ce07da84
    func fn_1ce07da84(_ duration: Double) -> [MCUI.ScrubberSection] {
        // 0x1ce202868
        var seen: Set<Double> = []
        var result: [MCUI.ScrubberSection] = []
        for section in allSections {
            if section.startTime >= 0, section.startTime < duration, !seen.contains(section.startTime) {
                seen.insert(section.startTime)
                result.append(section)
            }
        }
        return result
    }

    // 0x1ce0788c8
    func fn_1ce0788c8(_ sections: inout [MCUI.ScrubberSection]) {
        sections.sort { $0.startTime < $1.startTime }
    }

    // 0x1ce071b90
    func fn_1ce071b90(_ new: [MCUI.ScrubberSection]) {
        // 0x1ce0a78f8
        if visibleSections != new {
            visibleSections = new
        }
    }

    // 0x1ce070994
    func fn_1ce070994(_ new: [MCUI.ScrubberSection]) {
        // 0x1ce0a78f8
        if allSections != new {
            allSections = new
        }
        fn_1ce071ca8()
    }
}

extension MCUI.ScrubberSection: Equatable {}

extension MCUI.ScrubberLoadingConfiguration: Equatable {}

extension MCUI.ScrubberMarker.Value: Equatable {
    // 0x1cdf24064
    static func == (lhs: MCUI.ScrubberMarker.Value, rhs: MCUI.ScrubberMarker.Value) -> Bool {
        lhs.time == rhs.time
    }
}

extension MCUI.ScrubberProxy: Equatable {
    // 0x1cdf25d20
    static func == (lhs: MCUI.ScrubberProxy, rhs: MCUI.ScrubberProxy) -> Bool {
        lhs === rhs
    }
}

extension MCUI {
    // 0x1ce241ff8
    struct ScrubberStateChangeModifier: ViewModifier {
        var viewModel: ScrubberViewModel
        var duration: Double?
        var loadingConfiguration: ScrubberLoadingConfiguration
        var playbackRate: Double
        var sections: [ScrubberSection]
        var markers: [ScrubberMarker.Value]
        var proxy: ScrubberProxy?
        // 0x1ce201320
        @Environment(\.displayScale) var displayScale

        // 0x1ce068a84
        func body(content: Content) -> some View {
            fn_1ce067b40(self, content)
        }
    }
}

// 0x1ce067b40
@MainActor func fn_1ce067b40(_ modifier: MCUI.ScrubberStateChangeModifier, _ content: MCUI.ScrubberStateChangeModifier.Content) -> some View {
    // 0x1d014ba60, 0x1ce07f644, 0x1ce07f700, 0x1ce07f780, 0x1ce07f788, 0x1ce07f814, 0x1ce07f91c, 0x1ce07fa58
    content
        .onChange(of: modifier.duration, initial: true) {
            fn_1ce068724(modifier.viewModel, modifier.duration)
        }
        .onChange(of: modifier.loadingConfiguration, initial: true) {
            fn_1ce04f648(modifier.loadingConfiguration, modifier.viewModel)
        }
        .onChange(of: modifier.playbackRate, initial: true) {
            fn_1ce068824(modifier.viewModel, modifier.playbackRate)
        }
        .onChange(of: modifier.sections, initial: true) {
            fn_1ce06891c(modifier.viewModel, modifier.sections)
        }
        .onChange(of: modifier.markers, initial: true) {
            fn_1ce04c8f0(modifier.viewModel, modifier.markers)
        }
        .onChange(of: modifier.proxy, initial: true) {
            fn_1ce04e050(modifier.proxy, modifier.viewModel)
        }
        .onChange(of: modifier.displayScale, initial: true) {
            fn_1ce06896c(modifier.viewModel, modifier.displayScale)
        }
}

// 0x1ce068724
func fn_1ce068724(_ viewModel: MCUI.ScrubberViewModel, _ duration: Double?) {
    // 0x1ce202840
    if viewModel.interactionModel.playhead.sections.duration != duration {
        // 0x1ce058e10
        viewModel.interactionModel.playhead.fn_1ce058e10(duration)
        fn_1ce051364(viewModel)
    }
}

extension MCUI.ScrubberPlayhead {
    // 0x1ce058e10
    func fn_1ce058e10(_ duration: Double?) {
        let oldValue = sections.duration
        if oldValue != duration {
            sections.duration = duration
        }
        fn_1ce070aa8(sections, oldValue)
        fn_1ce059f98()
    }
}

// 0x1ce04f648
func fn_1ce04f648(_ loadingConfiguration: MCUI.ScrubberLoadingConfiguration, _ viewModel: MCUI.ScrubberViewModel) {
    let isInteractionEnabled = !loadingConfiguration.disableInteraction
    if viewModel.isInteractionEnabled != isInteractionEnabled {
        viewModel.isInteractionEnabled = isInteractionEnabled
        logger_1e6378348.log("ScrubberViewModel.isInteractionEnabled changed to \(isInteractionEnabled, privacy: .public)")
    }
    let showPlaceholderLabels = loadingConfiguration.showPlaceholderLabels
    if viewModel.showPlaceholderLabels != showPlaceholderLabels {
        viewModel.showPlaceholderLabels = showPlaceholderLabels
        logger_1e6378348.log("ScrubberViewModel.showPlaceholderLabels changed to \(showPlaceholderLabels, privacy: .public)")
    }
    let showSpinner = loadingConfiguration.showSpinner
    if viewModel.showSpinner != showSpinner {
        viewModel.showSpinner = showSpinner
        logger_1e6378348.log("ScrubberViewModel.showSpinner changed to \(showSpinner, privacy: .public)")
    }
    // 0x1d0147530
    if viewModel.availableDuration != loadingConfiguration.availableDuration {
        viewModel.availableDurationSubject.send(loadingConfiguration.availableDuration)
    }
}

// 0x1ce068824
func fn_1ce068824(_ viewModel: MCUI.ScrubberViewModel, _ playbackRate: Double) {
    let playhead = viewModel.interactionModel.playhead
    // 0x1ce07fa78
    let oldValue = playhead.playbackRate
    playhead.playbackRate = playbackRate
    fn_1ce058f40(playhead, oldValue)
}

// 0x1ce06891c
func fn_1ce06891c(_ viewModel: MCUI.ScrubberViewModel, _ sections: [MCUI.ScrubberSection]) {
    // 0x1ce070994
    viewModel.interactionModel.playhead.sections.fn_1ce070994(sections)
    fn_1ce0534ec(sections, viewModel.interactionModel)
}

// 0x1ce04c8f0
func fn_1ce04c8f0(_ viewModel: MCUI.ScrubberViewModel, _ markers: [MCUI.ScrubberMarker.Value]) {
    viewModel.markers = markers
}

// 0x1ce06896c
func fn_1ce06896c(_ viewModel: MCUI.ScrubberViewModel, _ displayScale: CGFloat) {
    let playhead = viewModel.interactionModel.playhead
    // 0x1ce080680
    if playhead.displayScale != displayScale {
        playhead.displayScale = displayScale
    }
    playhead.fn_1ce059f98()
}

// 0x1ce04e050
func fn_1ce04e050(_ proxy: MCUI.ScrubberProxy?, _ viewModel: MCUI.ScrubberViewModel) {
    viewModel.proxySubscribers = []
    guard let proxy else { return }
    // 0x1ce080b64, 0x1ce04e624
    proxy.seekSubject
        .receive(on: DispatchQueue.main)
        .sink { [weak proxy, weak viewModel] request in
            fn_1ce04e624(request, proxy, viewModel)
        }
        .store(in: &viewModel.proxySubscribers)
    // 0x1ce080b1c, 0x1ce04e914
    proxy.actionSubject
        .receive(on: DispatchQueue.main)
        .sink { [weak proxy, weak viewModel] action in
            fn_1ce04e914(action, proxy, viewModel)
        }
        .store(in: &viewModel.proxySubscribers)
}

// 0x1ce04e624
func fn_1ce04e624(_ request: MCUI.ScrubberProxy.SeekRequest, _ proxy: MCUI.ScrubberProxy?, _ viewModel: MCUI.ScrubberViewModel?) {
    // 0x1cdeb13fc
    logger_1e6378348.log("ScrubberViewModel seeking to time \(request.time), animated: \(request.animated) requested by proxy \(String(describing: proxy), privacy: .public)")
    if let viewModel {
        // 0x1ce050a60
        unread_1ce050a60(viewModel, request.animated, request.time)
    }
}

// 0x1ce04e914
func fn_1ce04e914(_ action: MCUI.ScrubberProxy.Action, _ proxy: MCUI.ScrubberProxy?, _ viewModel: MCUI.ScrubberViewModel?) {
    switch action {
    case .jump(let interval):
        // 0x1cdeb13fc
        logger_1e6378348.log("ScrubberViewModel notifying jumped by \(interval) requested by proxy \(String(describing: proxy), privacy: .public)")
        if let viewModel {
            // 0x1ce055808
            unread_1ce055808(viewModel.interactionModel, interval)
        }
    case .showSectionDelimiters(let duration, let delay):
        logger_1e6378348.log("ScrubberViewModel showing section delimiters for \(String(describing: duration), privacy: .public) seconds requested by proxy \(String(describing: proxy), privacy: .public)")
        if let viewModel {
            // 0x1ce053c2c
            unread_1ce053c2c(viewModel.interactionModel, duration, delay)
        }
    case ._setInteractionStateForPPT(let state):
        logger_1e6378348.log("ScrubberViewModel scrubState changed to \(state.rawValue) requested by proxy \(String(describing: proxy), privacy: .public)")
        if let viewModel {
            let interactionModel = viewModel.interactionModel
            // 0x1ce2028e0
            if interactionModel.playhead.scrubState != state {
                // 0x1ce0587bc
                interactionModel.playhead.fn_1ce0587bc(state)
                // 0x1ce051c44
                unread_1ce051c44(interactionModel)
            }
        }
    }
}

extension MCUI.ScrubberPlayhead {
    // 0x1ce0587bc
    func fn_1ce0587bc(_ state: MCUI.ScrubState) {
        let oldValue = scrubState
        scrubState = state
        // 0x1ce057f04
        unread_1ce057f04(self, oldValue)
    }
}

// UNREAD 0x1ce050a60
func unread_1ce050a60(_ viewModel: MCUI.ScrubberViewModel, _ animated: Bool, _ time: Double) { fatalError("UNREAD 0x1ce050a60") }

// UNREAD 0x1ce055808
func unread_1ce055808(_ interactionModel: MCUI.ScrubberInteractionViewModel, _ interval: Double) { fatalError("UNREAD 0x1ce055808") }

// UNREAD 0x1ce053c2c
func unread_1ce053c2c(_ interactionModel: MCUI.ScrubberInteractionViewModel, _ duration: Double?, _ delay: Double) { fatalError("UNREAD 0x1ce053c2c") }

// UNREAD 0x1ce051c44
func unread_1ce051c44(_ interactionModel: MCUI.ScrubberInteractionViewModel) { fatalError("UNREAD 0x1ce051c44") }

// UNREAD 0x1ce057f04
func unread_1ce057f04(_ playhead: MCUI.ScrubberPlayhead, _ oldValue: MCUI.ScrubState) { fatalError("UNREAD 0x1ce057f04") }

// 0x1ce051364
func fn_1ce051364(_ viewModel: MCUI.ScrubberViewModel) {
    // 0x1ce202840
    guard let duration = viewModel.interactionModel.playhead.sections.duration else {
        // 0x1ce04d05c, 0x1ce04d188
        viewModel.widestLeadingTimestamp = "--:--"
        viewModel.widestTrailingTimestamp = "--:--"
        return
    }
    // 0x1ce04c5ec, 0x1ce04c62c, 0x1d00e5440, 0x1d013d4c0
    viewModel.widestLeadingTimestamp = global_1e63783e8.string(fromSeconds: duration)
    viewModel.widestTrailingTimestamp = global_1e63783f0.string(fromSeconds: duration)
}

// 0x1ce070aa8
func fn_1ce070aa8(_ sections: MCUI.ScrubberSections, _ oldValue: Double?) {
    // 0x1ce202840
    guard sections.duration != oldValue else { return }
    // 0x1ce073104, 0x1cdeb13fc, 0x1cdebcb1c
    logger_1e6378348.log("ScrubberSections.duration changed from \(String(describing: oldValue), privacy: .public) to \(String(describing: sections.duration), privacy: .public)")
    sections.fn_1ce071ca8()
}

// 0x1ce058f40
func fn_1ce058f40(_ playhead: MCUI.ScrubberPlayhead, _ oldValue: Double) {
    // 0x1cdeb13fc, 0x1d013cbe0
    logger_1e6378348.log("ScrubberViewModel.playbackRate changed from \(oldValue) to \(playhead.playbackRate)")
    playhead.fn_1ce059f98()
    // 0x1cdf257ac, 0x1ce07fab4, 0x1ce059b04
    playhead.latestDate = nil
}

// 0x1ce0534ec
func fn_1ce0534ec(_ sections: [MCUI.ScrubberSection], _ interactionModel: MCUI.ScrubberInteractionViewModel) {
    // 0x1ce202908
    var section: MCUI.ScrubberSection? = nil
    for candidate in sections.reversed() where candidate.startTime <= interactionModel.playhead.playheadPositionTime {
        section = candidate
        break
    }
    // 0x1ce202ed0, 0x1ce07d9d0, 0x1ce053338
    let current = interactionModel.currentSection
    if current?.title == section?.title && current?.startTime == section?.startTime { return }
    interactionModel.currentSection = section
    if let section {
        // 0x1d0151ff0
        UIAccessibility.post(notification: .announcement, argument: section.title)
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
@MainActor func fn_1ce061e0c<A: View, B: View, C: View>(_ companion: MCUI.Scrubber<A, B, C>.CompanionViews) -> some View {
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
nonisolated(unsafe) let global_1e6378378 = AnyTransition.opacity.animation(.spring(response: 0.1, dampingFraction: 0.85, blendDuration: 0))

// 0x1ce063474
@MainActor func fn_1ce063474<A: View, B: View, C: View>(_ companion: MCUI.Scrubber<A, B, C>.CompanionViews) -> some View {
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
@MainActor func fn_1ce063f30<A: View, B: View, C: View>(_ companion: MCUI.Scrubber<A, B, C>.CompanionViews) -> some View {
    if companion.viewModel.showSpinner {
        ProgressView()
            .controlSize(.small)
    }
}

// 0x1ce0641a4
@MainActor func fn_1ce0641a4<A: View, B: View, C: View>(_ companion: MCUI.Scrubber<A, B, C>.CompanionViews) -> some View {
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
            fn_1ce064da0(self)
        }
    }

    // 0x1ce2423fc
    struct CenterCompanionView: View {
        var viewModel: MCUI.ScrubberViewModel
        var customCenterAccessory: B

        // 0x1ce066454
        var body: some View {
            fn_1ce066454(self)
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
            fn_1ce0660b0(self)
        }
    }

    // 0x1ce242598
    struct ViewThatExists<D: View>: View {
        var subviews: D

        // 0x1ce06523c
        var body: some View {
            fn_1ce06523c(self)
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
            fn_1ce067b3c(self)
        }

        // 0x1ce2424f4
        enum Position: Hashable {
            case leading
            case trailing
        }
    }
}

// 0x1ce06523c, 0x1ce064eb8
@MainActor func fn_1ce06523c<A: View, B: View, C: View, D: View>(_ view: MCUI.Scrubber<A, B, C>.CompanionViews.ViewThatExists<D>) -> some View {
    // 0x1d016d0b0
    Group(subviews: view.subviews) { collection in
        // 0x1ce065004, 0x1ce04c0b0, 0x1d016d1d0
        collection.first.id(collection.first?.id)
    }
}

// 0x1ce064da0, 0x1ce064800
@ViewBuilder
@MainActor func fn_1ce064da0<A: View, B: View, C: View, D: View>(_ button: MCUI.Scrubber<A, B, C>.CompanionViews.AccessoryButton<D>) -> some View {
    if let action = button.action {
        // 0x1d014c150, 0x1cdf2b5d4, 0x1ce083228
        Button(action: action.handler) {
            fn_1ce064d08(button)
        }
        // 0x1d0148d80, 0x1d014af40
        .buttonStyle(PlainButtonStyle())
    } else {
        button.content
    }
}

// 0x1ce064d08
@MainActor func fn_1ce064d08<A: View, B: View, C: View, D: View>(_ button: MCUI.Scrubber<A, B, C>.CompanionViews.AccessoryButton<D>) -> some View {
    // 0x1ce07f408, 0x1ce083260, 0x1d014b090
    button.content.contentShape(Rectangle().inset(by: -10), eoFill: false)
}

// 0x1ce066454, 0x1ce0660b4
@MainActor func fn_1ce066454<A: View, B: View, C: View>(_ view: MCUI.Scrubber<A, B, C>.CompanionViews.CenterCompanionView) -> some View {
    // 0x1d016d0b0
    Group(subviews: view.customCenterAccessory) { collection in
        fn_1ce066314(collection)
    }
    // 0x1ce083088, 0x1d014ba30
    .modifier(MCUI.Scrubber<A, B, C>.CompanionViews.CustomAccessoriesStyle())
}

// 0x1ce066314
@ViewBuilder
@MainActor func fn_1ce066314(_ collection: SubviewsCollection) -> some View {
    if !collection.isEmpty {
        // 0x1d0149600
        HStack(alignment: .firstTextBaseline, spacing: nil) {
            collection
        }
    }
}

extension MCUI.Scrubber.CompanionViews {
    // 0x1ce2428a0
    struct CustomAccessoriesStyle: ViewModifier {
        // 0x1ce0654a4, 0x1ce065240
        func body(content: Content) -> some View {
            // 0x1ce06e9a4, 0x1d014a890, 0x1d014b840
            content
                .font(global_1e6378408.0.monospacedDigit())
                // 0x1ce06e558, 0x1cdf7e198, 0x1d014b280
                .foregroundStyle(global_1e6378420)
        }
    }
}

// 0x1cdfe7f30
let global_1e6378290 = Color.white

// 0x1cdfe7f64, 0x1cdfe7f78
let global_1e6378268 = Color.white.opacity(0.18)

// 0x1ce06e9a4
let global_1e6378408: (Font, AnyShapeStyle, AnyShapeStyle) = (
    Font.caption.bold(),
    AnyShapeStyle(MCUI.ContrastSensitiveShapeStyle(regularContrast: AnyShapeStyle(global_1e6378290), highContrast: AnyShapeStyle(HierarchicalShapeStyle.primary))),
    AnyShapeStyle(MCUI.ContrastSensitiveShapeStyle(regularContrast: AnyShapeStyle(global_1e6378268), highContrast: AnyShapeStyle(HierarchicalShapeStyle.secondary)))
)

// 0x1ce06e558
let global_1e6378420 = MCUI.ContrastSensitiveShapeStyle(regularContrast: AnyShapeStyle(Color.white.opacity(0.25).blendMode(.plusLighter)), highContrast: AnyShapeStyle(HierarchicalShapeStyle.secondary))

// 0x1ce06eb7c
let global_1e63783f8: (Font, AnyShapeStyle) = (
    Font.caption.bold(),
    AnyShapeStyle(MCUI.ContrastSensitiveShapeStyle(regularContrast: AnyShapeStyle(global_1e6378268), highContrast: AnyShapeStyle(HierarchicalShapeStyle.primary)))
)

// 0x1ce0660b0, 0x1ce0654b8
@MainActor func fn_1ce0660b0<A: View, B: View, C: View>(_ label: MCUI.Scrubber<A, B, C>.CompanionViews.SensitivityLabel) -> some View {
    Group {
        // 0x1ce065650
        fn_1ce065650(label)
    }
    // 0x1ce06eb7c
    .font(global_1e63783f8.0)
    .foregroundStyle(global_1e63783f8.1)
    .fixedSize(horizontal: false, vertical: true)
}

// 0x1ce065650
@ViewBuilder
@MainActor func fn_1ce065650<A: View, B: View, C: View>(_ label: MCUI.Scrubber<A, B, C>.CompanionViews.SensitivityLabel) -> some View {
    // 0x1cdedae08
    if label.multipleLinesAllowed {
        // 0x1d014a730, 0x1d014a750, 0x1d014a740, 0x1ce065b28, 0x1d0178120
        unread_1d0178120(
            ViewThatFits(in: [.horizontal, .vertical]) {
                fn_1ce065b28(label.sensitivity)
            }
            .lineLimit(2)
            .multilineTextAlignment(.center),
            0.8
        )
    } else {
        // 0x1ce07f438, 0x1cdffe964, 0x1e01074e0, 0x1d013d3a0, 0x1d014ace0
        Text(label.dynamicTypeSize <= .xLarge ? fn_1ce04d8f0(label.sensitivity) : fn_1ce065cb4(label.sensitivity))
            .lineLimit(1)
    }
}

// UNREAD 0x1d0178120
@MainActor func unread_1d0178120<V: View>(_ view: V, _ multiple: CGFloat) -> some View { fatalError("UNREAD 0x1d0178120") }

// 0x1ce065b28
@ViewBuilder
@MainActor func fn_1ce065b28(_ sensitivity: MCUI.ScrubSensitivity) -> some View {
    // 0x1d014ace0
    Text(fn_1ce04d8f0(sensitivity))
    Text(fn_1ce065cb4(sensitivity))
}

// 0x1ce06ee7c
let global_1e63783c0 = MCUI.ScrubSensitivity(rawValue: 1)
// 0x1ce06ee8c
let global_1e63783c8 = MCUI.ScrubSensitivity(rawValue: 2)
// 0x1ce06ee9c
let global_1e63783d0 = MCUI.ScrubSensitivity(rawValue: 3)

// 0x1ce04d8f0
func fn_1ce04d8f0(_ sensitivity: MCUI.ScrubSensitivity) -> String {
    // 0x1d013d470, 0x1d013c960, 0x1d015f380
    if sensitivity == global_1e6378370 {
        return String(localized: String.LocalizationValue("Regular-Speed Scrubbing"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Scrubbing through media at the normal sensitivity")
    }
    if sensitivity == global_1e63783c0 {
        return String(localized: String.LocalizationValue("Half-Speed Scrubbing"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Scrubbing through media at half sensitivity")
    }
    if sensitivity == global_1e63783c8 {
        return String(localized: String.LocalizationValue("Quarter-Speed Scrubbing"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Scrubbing through media at one quarter sensitivity")
    }
    if sensitivity == global_1e63783d0 {
        return String(localized: String.LocalizationValue("Fine-Speed Scrubbing"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Scrubbing through media at a very low sensitivity")
    }
    return ""
}

// 0x1ce065cb4
func fn_1ce065cb4(_ sensitivity: MCUI.ScrubSensitivity) -> String {
    // 0x1d013d470, 0x1d013c960, 0x1d015f380
    if sensitivity == global_1e6378370 {
        return String(localized: String.LocalizationValue("Regular-Speed"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Scrubbing through media at the normal sensitivity")
    }
    if sensitivity == global_1e63783c0 {
        return String(localized: String.LocalizationValue("Half-Speed"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Scrubbing through media at half sensitivity")
    }
    if sensitivity == global_1e63783c8 {
        return String(localized: String.LocalizationValue("Quarter-Speed"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Scrubbing through media at one quarter sensitivity")
    }
    if sensitivity == global_1e63783d0 {
        return String(localized: String.LocalizationValue("Fine-Speed"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Scrubbing through media at a very low sensitivity")
    }
    return ""
}

// 0x1ce067b3c, 0x1ce066c34
@ViewBuilder
@MainActor func fn_1ce067b3c<A: View, B: View, C: View, D: View>(_ pool: MCUI.Scrubber<A, B, C>.CompanionViews.AccessoryViewsPriorityPool<D>) -> some View {
    // 0x1ce2028e0
    if pool.viewModel.interactionModel.playhead.scrubState != .tracking {
        // 0x1d016d0b0, 0x1ce0831f4
        Group(subviews: pool.customAccessory) { collection in
            MCUI.Scrubber<A, B, C>.CompanionViews.fn_1ce067720(collection)
        }
    }
    let alignment: Alignment = pool.position == .trailing ? .trailing : .leading
    let identifier = pool.position == .trailing ? "playbackSlider.trailingTimestamp" : "playbackSlider.leadingTimestamp"
    ZStack(alignment: alignment) {
        // 0x1ce067990
        fn_1ce067990(pool)
    }
    // 0x1cdedae08
    .opacity(pool.showTimeLabels ? 1 : 0)
    // 0x1ce2030c0, 0x1cdeeeab4, 0x1e0169448
    .modifier(MCUI.AutomationModifier(identifier: identifier, attributes: []))
    // 0x1d014a430, 0x1d014b5b0
    .accessibilityElement(children: .combine)
    // 0x1ce06651c, 0x1d014b430
    .accessibilityLabel(MCUI.Scrubber<A, B, C>.CompanionViews.AccessoryViewsPriorityPool<D>.fn_1ce06651c(pool.position))
    // 0x1ce066884, 0x1ce0666f8, 0x1d0148b30
    .accessibilityValue(pool.position == .trailing ? pool.viewModel.fn_1ce066884() : pool.viewModel.fn_1ce0666f8())
    // 0x1d0148b50
    .accessibilityHidden(!pool.showTimeLabels)
}

extension MCUI.Scrubber.CompanionViews {
    // 0x1ce067720
    @ViewBuilder
    static func fn_1ce067720(_ collection: SubviewsCollection) -> some View {
        if !collection.isEmpty {
            // 0x1d0149600, 0x1ce083088, 0x1d014ba30
            HStack(alignment: .firstTextBaseline, spacing: nil) {
                collection
            }
            .modifier(CustomAccessoriesStyle())
        }
    }
}

// 0x1ce067990
@ViewBuilder
@MainActor func fn_1ce067990<A: View, B: View, C: View, D: View>(_ pool: MCUI.Scrubber<A, B, C>.CompanionViews.AccessoryViewsPriorityPool<D>) -> some View {
    // 0x1ce203c90, 0x1ce203cb8, 0x1ce202f20, 0x1ce202f48
    let textKeyPath: KeyPath<MCUI.ScrubberViewModel, String> = pool.position == .trailing ? \.fn_1ce04d5b8 : \.fn_1ce051614
    let widestKeyPath: KeyPath<MCUI.ScrubberViewModel, String> = pool.position == .trailing ? \.widestTrailingTimestamp : \.widestLeadingTimestamp
    // 0x1d013fce0, 0x1ce2028e0
    MCUI.TimedView(text: pool.viewModel[keyPath: textKeyPath], isActive: pool.viewModel.interactionModel.playhead.scrubState == .tracking)
    MCUI.TimedView(text: pool.viewModel[keyPath: widestKeyPath], isActive: pool.viewModel.interactionModel.playhead.scrubState == .tracking)
        .hidden()
}

extension MCUI.Scrubber.CompanionViews.AccessoryViewsPriorityPool {
    // 0x1ce06651c
    static func fn_1ce06651c(_ position: Position) -> String {
        // 0x1d013d470, 0x1d013c960, 0x1d015f380
        if position == .trailing {
            return String(localized: String.LocalizationValue("Time remaining"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Accessibility label for the media scrubber's remaining time label.")
        }
        return String(localized: String.LocalizationValue("Time elapsed"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Accessibility label for the media scrubber's elapsed time label.")
    }
}

extension MCUI {
    // 0x1ce24284c
    struct TimedView: View {
        var text: String
        var isActive: Bool

        // 0x1ce068e44
        var body: some View {
            unread_1ce068e44(self)
        }
    }
}

// UNREAD 0x1ce068e44
@MainActor func unread_1ce068e44(_ view: MCUI.TimedView) -> some View { fatalError("UNREAD 0x1ce068e44") }

// 0x1ce04c5ec
nonisolated(unsafe) let global_1e63783e8: AVTimeFormatter = {
    let formatter = AVTimeFormatter()
    formatter.setStyle(1)
    return formatter
}()

// 0x1ce04c62c
nonisolated(unsafe) let global_1e63783f0: AVTimeFormatter = {
    let formatter = AVTimeFormatter()
    formatter.setStyle(2)
    return formatter
}()

// 0x1ce04c66c
let global_1e6378360 = String(localized: String.LocalizationValue("Zero"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Accessibility label representing missing time value.")

extension MCUI.ScrubberViewModel {
    // 0x1ce051614, 0x1ce066458, 0x1cdf0a5e0, 0x1ce202fc8
    var fn_1ce051614: String {
        showPlaceholderLabels ? "--:--" : interactionModel.fn_1ce0516d0()
    }

    // 0x1ce04d5b8, 0x1cdf0a5b4
    var fn_1ce04d5b8: String {
        // 0x1ce202840
        guard let duration = interactionModel.playhead.sections.duration else { return "--:--" }
        // 0x1ce202fc8
        if showPlaceholderLabels { return "--:--" }
        // 0x1ce202930, 0x1d00e5440, 0x1d013d4c0
        return global_1e63783f0.string(fromSeconds: duration - Double(interactionModel.playhead.leadingTimestampTime))
    }

    // 0x1ce066884
    func fn_1ce066884() -> String {
        // 0x1ce202fc8
        if showPlaceholderLabels { return global_1e6378360 }
        // 0x1ce202840
        guard let duration = interactionModel.playhead.sections.duration else { return global_1e6378360 }
        // 0x1ce202930
        let remaining = duration - Double(interactionModel.playhead.leadingTimestampTime)
        // 0x1d0178520
        return AXDurationStringForDuration(remaining >= 0 ? remaining : 0) ?? global_1e6378360
    }

    // 0x1ce0666f8
    func fn_1ce0666f8() -> String {
        // 0x1ce202fc8
        if showPlaceholderLabels { return global_1e6378360 }
        // 0x1ce202930, 0x1d0178520
        return AXDurationStringForDuration(Double(interactionModel.playhead.leadingTimestampTime)) ?? global_1e6378360
    }
}

extension MCUI.ScrubberInteractionViewModel {
    // 0x1ce0516d0
    func fn_1ce0516d0() -> String {
        // 0x1ce202840
        if playhead.sections.duration == nil { return "--:--" }
        // 0x1ce04c5ec, 0x1ce202930, 0x1d00e5440, 0x1d013d4c0
        return global_1e63783e8.string(fromSeconds: Double(playhead.leadingTimestampTime))
    }
}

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
        // 0x1ce0872e8, 0x1ce0875a8
        func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
            guard let companion = CompanionSubviews.fn_1ce086f9c(subviews) else {
                // 0x1ce088214
                return CGSize(width: proposal.width ?? 10, height: proposal.height ?? 10)
            }
            // 0x1ce088274
            let labelWidth = max(companion.leadingLabel.sizeThatFits(.unspecified).width, companion.trailingLabel.sizeThatFits(.unspecified).width)
            var centerWidth: CGFloat = 0
            if let centerView = companion.centerView {
                centerWidth = centerView.main.sizeThatFits(.unspecified).width + companion.fn_1ce0873c4()
            }
            var height = max(companion.leadingLabel.sizeThatFits(.unspecified).height, companion.trailingLabel.sizeThatFits(.unspecified).height)
            let width: CGFloat
            if let proposedWidth = proposal.width {
                width = max(proposedWidth, max(companion.leadingLabel.sizeThatFits(.unspecified).width, companion.trailingLabel.sizeThatFits(.unspecified).width) * 2)
                // 0x1ce0882d0
                if let centerView = companion.centerView {
                    let availableWidth = max(0, proposedWidth - max(companion.leadingLabel.sizeThatFits(.unspecified).width, companion.trailingLabel.sizeThatFits(.unspecified).width) * 2 - companion.fn_1ce0873c4())
                    let centerSize = centerView.main.sizeThatFits(ProposedViewSize(width: availableWidth, height: nil))
                    // 0x1ce08832c, 0x1ce0881d4
                    if availableWidth < centerSize.width {
                        height += centerSize.height
                    }
                }
            } else {
                width = labelWidth * 2 + centerWidth
            }
            // 0x1ce08832c, 0x1ce0881f4
            return CGSize(width: width, height: height)
        }

        // 0x1ce0872ec, 0x1ce087a28
        func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
            guard let companion = CompanionSubviews.fn_1ce086f9c(subviews) else {
                // 0x1ce088214
                return
            }
            // 0x1ce088274
            companion.leadingLabel.place(at: CGPoint(x: bounds.minX, y: bounds.minY), anchor: .topLeading, proposal: ProposedViewSize(width: max(companion.leadingLabel.sizeThatFits(.unspecified).width, companion.trailingLabel.sizeThatFits(.unspecified).width), height: nil))
            companion.trailingLabel.place(at: CGPoint(x: bounds.maxX, y: bounds.minY), anchor: .topTrailing, proposal: ProposedViewSize(width: max(companion.leadingLabel.sizeThatFits(.unspecified).width, companion.trailingLabel.sizeThatFits(.unspecified).width), height: nil))
            // 0x1ce0882d0
            guard let centerView = companion.centerView else { return }
            let availableWidth = max(0, bounds.width - max(companion.leadingLabel.sizeThatFits(.unspecified).width, companion.trailingLabel.sizeThatFits(.unspecified).width) * 2 - companion.fn_1ce0873c4())
            if availableWidth < centerView.main.sizeThatFits(ProposedViewSize(width: availableWidth, height: nil)).width {
                let point = CGPoint(x: bounds.midX, y: bounds.minY + max(companion.leadingLabel.sizeThatFits(.unspecified).height, companion.trailingLabel.sizeThatFits(.unspecified).height))
                centerView.main.place(at: point, anchor: .top, proposal: ProposedViewSize(width: bounds.width, height: nil))
                if let transient = centerView.transient {
                    transient.place(at: point, anchor: .top, proposal: ProposedViewSize(width: bounds.width, height: nil))
                }
            } else {
                let leadingBaseline = companion.leadingLabel.dimensions(in: .unspecified)[.firstTextBaseline]
                let midX = bounds.midX
                let baselineY = leadingBaseline + bounds.minY
                centerView.main.place(at: CGPoint(x: midX, y: baselineY - centerView.main.dimensions(in: ProposedViewSize(width: availableWidth, height: nil))[.firstTextBaseline]), anchor: .top, proposal: ProposedViewSize(width: availableWidth, height: nil))
                if let transient = centerView.transient {
                    transient.place(at: CGPoint(x: midX, y: baselineY - transient.dimensions(in: ProposedViewSize(width: availableWidth, height: nil))[.firstTextBaseline]), anchor: .top, proposal: ProposedViewSize(width: availableWidth, height: nil))
                }
            }
            // 0x1ce08832c, 0x1ce0881d4, 0x1ce0881f4
        }
    }
}

extension MCUI.ScrubberCompanionViewLayout {
    // 0x1ce242eec, 0x1ce0881f4
    struct CompanionSubviews {
        var leadingLabel: LayoutSubview
        var trailingLabel: LayoutSubview
        var centerView: CenterView?

        // 0x1ce086f9c
        static func fn_1ce086f9c(_ subviews: LayoutSubviews) -> CompanionSubviews? {
            switch subviews.count {
            case 2:
                return CompanionSubviews(leadingLabel: subviews[0], trailingLabel: subviews[1], centerView: nil)
            case 3:
                return CompanionSubviews(leadingLabel: subviews[0], trailingLabel: subviews[2], centerView: CenterView(main: subviews[1], transient: nil))
            case 4:
                return CompanionSubviews(leadingLabel: subviews[0], trailingLabel: subviews[3], centerView: CenterView(main: subviews[1], transient: subviews[2]))
            default:
                return nil
            }
        }

        // 0x1ce0873c4
        func fn_1ce0873c4() -> CGFloat {
            guard let centerView else { return 0 }
            return leadingLabel.spacing.distance(to: centerView.main.spacing, along: .horizontal) + centerView.main.spacing.distance(to: trailingLabel.spacing, along: .horizontal)
        }
    }

    // 0x1ce242f1c, 0x1ce0881d4
    struct CenterView {
        var main: LayoutSubview
        var transient: LayoutSubview?
    }
}

// 0x1ce064eb4
// 0x1ce2425f8, 0x1ce064da0, 0x1ce06523c, 0x1ce0654a4
// 0x1ce0660b0, 0x1ce066454, 0x1ce067b3c, 0x1ce066b28
// 0x1ce068a84, 0x1ce067b40, 0x1ce068a88, 0x1ce068e44, 0x1ce0692b4
// 0x1ce069ff8, 0x1ce069dfc, 0x1ce06adc4, 0x1ce06ab9c
// 0x1ce06c438, 0x1ce06c5d8, 0x1ce06c994, 0x1ce06d4e0, 0x1ce06eec4, 0x1ce06f4d4

#if MCUI_APPLE_INTERNAL
extension MCUI {
    // 0x1ce2419b8
    struct ScrubberReader<Content: View>: View {
        var content: (ScrubberProxy) -> Content
        var __proxy: LazyState<ScrubberProxy>

        // 0x1ce06f29c
        init(content: @escaping (ScrubberProxy) -> Content) {
            // 0x1ce07ae20, 0x1ce06ef50
            __proxy = Self.fn_1ce06ef50(nil)
            self.content = content
        }

        // 0x1ce06ef50
        static func fn_1ce06ef50(_ state: State<ScrubberProxy>?) -> LazyState<ScrubberProxy> {
            guard let state else {
                // 0x1ce06f1d8, 0x1d014c870
                return LazyState(wrappedValue: ScrubberProxy())
            }
            // 0x1ce080cf8, 0x1d014c0f0
            let value = state.wrappedValue
            // 0x1cdf257ac, 0x1cdebd834, 0x1ce080d38
            return fn_lazyState(value)
        }

        // 0x1ce06f4d4, 0x1ce06f328
        var body: some View {
            // 0x1d014c880
            content(__proxy.wrappedValue)
                // 0x1d014c880, 0x1ce05dca0, 0x1ce07a848, 0x1d014af70
                .environment(__proxy.wrappedValue)
        }
    }
}
#endif
