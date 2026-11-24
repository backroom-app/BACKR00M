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

// 0x1ce079b20
func fn_1ce079b20(_ owner: Any, _ source: Any) -> Any {
    // 0x1ce079b44
    // 0x1ce079cc8, 0x1ce07b254, 0x1ce057614
    let interactionModel = unread_1ce079b20_makeInteractionModel()
    // 0x1ce079cdc, 0x1ce079ce4
    unread_1ce079b20_storeInteractionModelAndEmptyMarkers(owner, interactionModel)
    // 0x1ce079cf8
    unread_1ce079b20_storeDefaultOnScrub(owner)
    // 0x1ce079d0c
    unread_1ce079b20_storeGlobalPair(owner)
    // 0x1ce079d20
    unread_1ce079b20_storeFlags(owner)
    // 0x1ce079d28, 0x1ce079d30
    unread_1ce079b20_storeAvailableDurationNil(owner)
    // 0x1ce079d34
    unread_1ce079b20_storeAvailableDurationObserverNil(owner)
    // 0x1ce079d4c
    let subject = unread_1ce079b20_makeAvailableDurationSubject()
    // 0x1ce079d64
    unread_1ce079b20_storeAvailableDurationSubject(owner, subject)
    // 0x1ce079d6c
    unread_1ce079b20_storeWidestTimestamps(owner)
    // 0x1ce079d88
    let registrar = ObservationRegistrar()
    unread_1ce079b20_storeObservationRegistrar(owner, registrar)
    // 0x1ce079d98
    let observedKeyPath = unread_1ce079b20_observedKeyPath()
    // 0x1ce079da8
    unread_1ce079b20_withMutation(registrar, observedKeyPath, owner, source)
    // 0x1ce079e24
    let stride = RunLoop.SchedulerTimeType.Stride.seconds(0.5)
    // 0x1ce079e40
    let runLoop = RunLoop.main
    // 0x1ce079ea4
    let observedPublisher = unread_1ce079b20_observedPublisher(observedKeyPath, owner)
    // 0x1ce079ed4
    let throttled = unread_1ce079b20_throttle(observedPublisher, stride, runLoop)
    // 0x1ce079f44
    let deduplicated = unread_1ce079b20_removeDuplicates(throttled)
    // 0x1ce079f80
    let weakOwner = unread_1ce079b20_makeWeakOwnerBox(owner)
    // 0x1ce07a000
    let cancellable = unread_1ce079b20_sink(deduplicated, weakOwner)
    // 0x1ce07a02c
    unread_1ce079b20_storeCancellable(owner, cancellable)
    return owner
}
// UNREAD 0x1ce079b20
func unread_1ce079b20_makeInteractionModel() -> Any { fatalError("UNREAD 0x1ce079b20") }
// UNREAD 0x1ce079b20
func unread_1ce079b20_storeInteractionModelAndEmptyMarkers(_ owner: Any, _ interactionModel: Any) { fatalError("UNREAD 0x1ce079b20") }
// UNREAD 0x1ce079b20
func unread_1ce079b20_storeDefaultOnScrub(_ owner: Any) { fatalError("UNREAD 0x1ce079b20") }
// UNREAD 0x1ce079b20
func unread_1ce079b20_storeGlobalPair(_ owner: Any) { fatalError("UNREAD 0x1ce079b20") }
// UNREAD 0x1ce079b20
func unread_1ce079b20_storeFlags(_ owner: Any) { fatalError("UNREAD 0x1ce079b20") }
// UNREAD 0x1ce079b20
func unread_1ce079b20_storeAvailableDurationNil(_ owner: Any) { fatalError("UNREAD 0x1ce079b20") }
// UNREAD 0x1ce079b20
func unread_1ce079b20_storeAvailableDurationObserverNil(_ owner: Any) { fatalError("UNREAD 0x1ce079b20") }
// UNREAD 0x1ce079b20
func unread_1ce079b20_makeAvailableDurationSubject() -> Any { fatalError("UNREAD 0x1ce079b20") }
// UNREAD 0x1ce079b20
func unread_1ce079b20_storeAvailableDurationSubject(_ owner: Any, _ subject: Any) { fatalError("UNREAD 0x1ce079b20") }
// UNREAD 0x1ce079b20
func unread_1ce079b20_storeWidestTimestamps(_ owner: Any) { fatalError("UNREAD 0x1ce079b20") }
// UNREAD 0x1ce079b20
func unread_1ce079b20_storeObservationRegistrar(_ owner: Any, _ registrar: ObservationRegistrar) { fatalError("UNREAD 0x1ce079b20") }
// UNREAD 0x1ce079b20
func unread_1ce079b20_observedKeyPath() -> Any { fatalError("UNREAD 0x1ce079b20") }
// UNREAD 0x1ce079b20
func unread_1ce079b20_withMutation(_ registrar: ObservationRegistrar, _ keyPath: Any, _ owner: Any, _ source: Any) { fatalError("UNREAD 0x1ce079b20") }
// UNREAD 0x1ce079b20
func unread_1ce079b20_observedPublisher(_ keyPath: Any, _ owner: Any) -> Any { fatalError("UNREAD 0x1ce079b20") }
// UNREAD 0x1ce079b20
func unread_1ce079b20_throttle(_ publisher: Any, _ stride: Any, _ runLoop: Any) -> Any { fatalError("UNREAD 0x1ce079b20") }
// UNREAD 0x1ce079b20
func unread_1ce079b20_removeDuplicates(_ publisher: Any) -> Any { fatalError("UNREAD 0x1ce079b20") }
// UNREAD 0x1ce079b20
func unread_1ce079b20_makeWeakOwnerBox(_ owner: Any) -> Any { fatalError("UNREAD 0x1ce079b20") }
// UNREAD 0x1ce079b20
func unread_1ce079b20_sink(_ publisher: Any, _ weakOwner: Any) -> AnyCancellable { fatalError("UNREAD 0x1ce079b20") }
// UNREAD 0x1ce079b20
func unread_1ce079b20_storeCancellable(_ owner: Any, _ cancellable: AnyCancellable) { fatalError("UNREAD 0x1ce079b20") }
// 0x1ce05dd60
// UNREAD 0x1ce05ecd0, 0x1ce05e658, 0x1ce05e688, 0x1ce2012e8, 0x1ce05e5b8, 0x1ce05e624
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
// UNREAD 0x1ce05ecd0

// 0x1ce05ecd0
func fn_1ce05ecd0<A, B, C, D, E, F>(_ a: Bool, _ b: Any, _ c: A.Type, _ d: B.Type, _ e: C.Type, _ f: D.Type, _ g: E.Type, _ h: F.Type) -> Any {
    // 0x1cdeb0ba8, 0x1ce07a094, 0x1d0148ba0, 0x1d013fdf0, 0x1e8d38a30
    let schedule = AnimationTimelineSchedule(minimumInterval: nil, paused: a)
    // UNREAD 0x1ce080d90
    let timeline = TimelineView(schedule) { _ in unread_1ce080d90() }
    // UNREAD 0x1ce05f750
    let flag: Bool = unread_1ce05f750_flag(b)
    // UNREAD 0x1ce05f958
    let scale: CGFloat = unread_1ce05f958_scale(b)
    // UNREAD 0x1ce05fc34
    let animation: Animation? = unread_1ce05fc34_animation()
    // 0x1ce07a848, 0x1ce07b0a8, 0x1cdebcc50
    let offset = timeline.offset(x: 0, y: flag ? 5 : 0)
    let animatedOffset = offset.animation(animation, value: flag)
    let scaled = animatedOffset.scaleEffect(scale, anchor: .center)
    let animatedScale = scaled.animation(animation, value: scale)
    // UNREAD 0x1ce05fbac
    // 0x1cdec023c
    return TupleView((animatedOffset, animatedScale))
}

// UNREAD 0x1ce080d90
func unread_1ce080d90() -> some View { fatalError("UNREAD 0x1ce080d90") }

// UNREAD 0x1ce05f750
func unread_1ce05f750_flag(_ model: Any) -> Bool { fatalError("UNREAD 0x1ce05f750") }

// UNREAD 0x1ce05f958
func unread_1ce05f958_scale(_ model: Any) -> CGFloat { fatalError("UNREAD 0x1ce05f958") }

// UNREAD 0x1ce05fc34
func unread_1ce05fc34_animation() -> Animation? { fatalError("UNREAD 0x1ce05fc34") }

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
            interactionModel = unread_1ce057614()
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
    final class ScrubberInteractionViewModel {}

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

// UNREAD 0x1ce057614
func unread_1ce057614() -> MCUI.ScrubberInteractionViewModel { fatalError("UNREAD 0x1ce057614") }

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
    struct Scrubber {
        // 0x1ce24203c
        struct CompanionViews<A, B, C, D, E, F> {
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

// UNREAD 0x1ce064eb4, 0x1ce2425f8, 0x1ce064da0, 0x1ce06523c, 0x1ce0654a4
// 0x1ce0660b0, 0x1ce066454, 0x1ce067b3c, 0x1ce066b28
// 0x1ce068a84, 0x1ce067b40, 0x1ce068a88, 0x1ce068e44, 0x1ce0692b4
// 0x1ce069ff8, 0x1ce069dfc, 0x1ce06adc4, 0x1ce06ab9c
// 0x1ce06c438, 0x1ce06c5d8, 0x1ce06c994, 0x1ce06d4e0, 0x1ce06eec4, 0x1ce06f4d4
