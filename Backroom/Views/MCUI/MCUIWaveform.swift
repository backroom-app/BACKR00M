import SwiftUI
import UIKit
import Combine
import os
import QuartzCore
import Accelerate
import AVFoundation
import CoreImage
#if MCUI_APPLE_INTERNAL
import SwiftUIPrivate

extension MCUI {
    // 0x1ce1617f8
    static let waveformLogger = Logger(subsystem: "com.apple.amp.MediaCoreUI", category: "Waveform")

    // 0x1ce13f1b4
    static let audioTapLogger = Logger(subsystem: "com.apple.amp.MediaCoreUI", category: "AudioTap")

    // 0x1ce23865c
    enum WaveformState: Equatable, CustomStringConvertible {
        case playing(SamplingMode)
        case hidden
        case paused
        case buffering

        // 0x1ce238678
        enum SamplingMode: Equatable, CustomStringConvertible {
            case custom(ValueProvider)
            case live
            case unavailable

            // 0x1ce238694
            class ValueProvider: ObservableObject, Equatable {
                @Published var value: WaveformData = .fiveBars((0, 0, 0, 0, 0))
                var subscriptions: [AnyCancellable] = []

                // 0x1cdf37834
                init(value: (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)) {
                    self.value = .fiveBars(value)
                }

                // 0x1cdf37a6c
                init(fiveBarProvider: FiveBar) {
                    fiveBarProvider.$value.map { WaveformData.fiveBars($0) }.assign(to: &$value)   // 0x1cdf38864
                }

                // 0x1cdf37b24
                init(sixBarProvider: SixBar) {
                    sixBarProvider.$value.map { WaveformData.sixBars($0) }.assign(to: &$value)   // 0x1cdf38ce8
                }

                // 0x1cdf379d4
                func update(to value: (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)) {
                    self.value = .fiveBars(value)
                }

                // 0x1cdf38028
                static func == (lhs: ValueProvider, rhs: ValueProvider) -> Bool {
                    lhs === rhs
                }

                // 0x1ce238724
                final class FiveBar {
                    @Published var value: (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)

                    // 0x1cdf37c90
                    init(value: (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)) {
                        _value = Published(initialValue: value)
                    }

                    // 0x1cdf37cf4
                    func update(to value: (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)) {
                        self.value = value
                    }
                }

                // 0x1ce23876c
                final class SixBar {
                    @Published var value: (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)

                    // 0x1cdf37eec
                    init(value: (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)) {
                        _value = Published(initialValue: value)
                    }

                    // 0x1cdf37f50
                    func update(to value: (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)) {
                        self.value = value
                    }
                }
            }

            // 0x1cdf381a0
            static func == (lhs: SamplingMode, rhs: SamplingMode) -> Bool {
                switch (lhs, rhs) {
                case (.live, .live), (.unavailable, .unavailable): return true
                case (.custom(let a), .custom(let b)): return a == b
                default: return false
                }
            }

            // 0x1cdf383ec
            var description: String {
                switch self {
                case .live: return ".live"
                case .unavailable: return ".unavailable"
                case .custom: return ".custom"
                }
            }
        }

        // 0x1cdf382b8
        static func == (lhs: WaveformState, rhs: WaveformState) -> Bool {
            switch (lhs, rhs) {
            case (.hidden, .hidden), (.paused, .paused), (.buffering, .buffering): return true
            case (.playing(let a), .playing(let b)): return a == b
            default: return false
            }
        }

        // 0x1cdf382c0
        var description: String {
            switch self {
            case .hidden: return ".hidden"
            case .paused: return ".paused"
            case .buffering: return ".buffering"
            case .playing(let mode): return ".playing(" + mode.description + ")"
            }
        }
    }

    // 0x1ce2441a8
    enum WaveformData: Equatable {
        case fiveBars((CGFloat, CGFloat, CGFloat, CGFloat, CGFloat))
        case sixBars((CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat))

        // 0x1ce24418c
        enum Kind: Hashable, CaseIterable, CustomStringConvertible {
            case fiveBars
            case sixBars

            // 0x1ce0b79dc
            var description: String {
                switch self {
                case .fiveBars: return ".fiveBars"
                case .sixBars: return ".sixBars"
                }
            }
        }

        // 0x1ce0b78b0
        static func == (lhs: WaveformData, rhs: WaveformData) -> Bool {
            switch (lhs, rhs) {
            case (.fiveBars(let a), .fiveBars(let b)):
                return a.0 == b.0 && a.1 == b.1 && a.2 == b.2 && a.3 == b.3 && a.4 == b.4
            case (.sixBars(let a), .sixBars(let b)):
                return a.0 == b.0 && a.1 == b.1 && a.2 == b.2 && a.3 == b.3 && a.4 == b.4 && a.5 == b.5
            default:
                return false
            }
        }

        // 0x1ce0b77f4
        func fn_1ce0b77f4() -> [CGFloat] {
            switch self {
            case .sixBars(let v): return [v.0, v.1, v.2, v.3, v.4, v.5]
            case .fiveBars(let v): return [v.0, v.1, v.2, v.3, v.4]
            }
        }
    }

    // 0x1ce2451e0
    struct WaveformTheme {
        let theme: Theme

        // 0x1ce24526c
        enum Theme {
            case color(WaveformColorPalette)
            case artwork(UIImage)
            case automatic
        }

        // 0x1ce245250
        struct ArtworkTreatment {
            var lighteningScrimOpacity: Double
            var darkeningScrimOpacity: Double
            var saturation: Double
        }

        // 0x1ce0cbccc
        static func color(palette: WaveformColorPalette) -> WaveformTheme {
            WaveformTheme(theme: .color(palette))
        }

        // 0x1ce0cbd24
        static func artwork(image: UIImage) -> WaveformTheme {
            WaveformTheme(theme: .artwork(image))
        }

        // 0x1ce0cbd34
        static var automatic: WaveformTheme {
            WaveformTheme(theme: .automatic)
        }
    }

    // 0x1ce245290
    struct __Key_waveformTheme: EnvironmentKey {
        // 0x1ce0cc03c
        static var defaultValue: WaveformTheme.Theme { .automatic }
    }

    // 0x1ce245874
    struct WaveformColorPalette: Equatable {
        var playingColor: Color
        var pausedColor: Color
        var bufferingColorMin: Color
        var bufferingColorMax: Color

        // 0x1ce0e35c4
        init(playingColor: Color, pausedColor: Color, bufferingColorMin: Color, bufferingColorMax: Color) {
            self.playingColor = playingColor
            self.pausedColor = pausedColor
            self.bufferingColorMin = bufferingColorMin
            self.bufferingColorMax = bufferingColorMax
        }

        // 0x1ce0e35d8
        static let accent = WaveformColorPalette(playingColor: .accentColor,
                                                 pausedColor: Color.primary.opacity(0.35),
                                                 bufferingColorMin: Color.primary.opacity(0.2),
                                                 bufferingColorMax: Color.primary.opacity(0.6))

        // 0x1ce0e3710
        static let white = WaveformColorPalette(playingColor: .white,
                                                pausedColor: .white,
                                                bufferingColorMin: Color.white.opacity(0.2),
                                                bufferingColorMax: Color.white.opacity(0.6))
    }

    // 0x1ce245910
    struct WaveformColorPaletteKey: EnvironmentKey {
        // 0x1ce0e3830
        static let global_1e7908100: WaveformColorPalette = .accent

        // 0x1ce0e38c8
        static var defaultValue: WaveformColorPalette { global_1e7908100 }
    }

    // 0x1ce2458ec
    struct WaveformColorPaletteModifier: ViewModifier {
        let colorPalette: WaveformColorPalette

        // 0x1ce0e3a0c
        func body(content: Content) -> some View {
            content.environment(\.waveformColorPalette, colorPalette)   // 0x1ce2098f0
        }
    }

    // 0x1ce246410
    struct WaveformFramerateSettings: Equatable {
        var isEnabled: Bool
        var minimum: Float
        var maximum: Float
        var lowPowerMaximum: Float
        var threshold: CGFloat

        // 0x1ce0fa094
        static let `default` = WaveformFramerateSettings(isEnabled: false, minimum: 5, maximum: 48, lowPowerMaximum: 30, threshold: 0.25)

        // 0x1ce0fa140
        static var adaptive: WaveformFramerateSettings {
            WaveformFramerateSettings(isEnabled: true, minimum: 5, maximum: 48, lowPowerMaximum: 30, threshold: 0.25)
        }

        // 0x1ce0fa168
        static func custom(range: ClosedRange<Float>, lowPowerMaximum: Float) -> WaveformFramerateSettings {
            WaveformFramerateSettings(isEnabled: true, minimum: range.lowerBound, maximum: range.upperBound, lowPowerMaximum: lowPowerMaximum, threshold: 0.25)
        }
    }

    // 0x1ce246488
    struct WaveformFramerateSettingsKey: EnvironmentKey {
        // 0x1ce0fa18c
        static let global_1e7907cf0: WaveformFramerateSettings = .default

        // 0x1ce0fa204
        static var defaultValue: WaveformFramerateSettings { global_1e7907cf0 }
    }

    // 0x1ce249860
    struct WaveformBarLayout: Hashable {
        let dataKind: WaveformData.Kind

        // 0x1ce1532f0
        static var fiveBars: WaveformBarLayout { WaveformBarLayout(dataKind: .fiveBars) }

        // 0x1ce1532f8
        static var sixBars: WaveformBarLayout { WaveformBarLayout(dataKind: .sixBars) }

        // 0x1ce153664
        static var automatic: WaveformBarLayout { .fiveBars }
    }

    // 0x1ce2498d8
    struct __Key_waveformBarLayout: EnvironmentKey {
        // 0x1cdeef2a8
        static var defaultValue: WaveformBarLayout { WaveformBarLayout(dataKind: .fiveBars) }
    }

    // 0x1ce24d8c8
    struct WaveformSize: Hashable {
        let size: CGSize

        // 0x1ce1e11cc
        static func == (lhs: WaveformSize, rhs: WaveformSize) -> Bool {
            lhs.size.width == rhs.size.width && lhs.size.height == rhs.size.height
        }

        // 0x1ce1e1100
        func hash(into hasher: inout Hasher) {
            hasher.combine(size.width)
            hasher.combine(size.height)
        }

        // 0x1ce1e1070
        @MainActor static let app: WaveformSize = {
            let idiom = UIDevice.current.userInterfaceIdiom
            var side: CGFloat = idiom == .tv ? 35 : 16
            if idiom == .vision { side = 26 }
            return WaveformSize(size: CGSize(width: side, height: side))
        }()

        // 0x1ce1e1560
        static var liveActivity: WaveformSize { WaveformSize(size: CGSize(width: 22, height: 22)) }

        // 0x1ce1e1434
        static func custom(_ side: CGFloat) -> WaveformSize {
            WaveformSize(size: CGSize(width: side, height: side))
        }
    }

    // 0x1ce24d994
    struct __Key_waveformSize: EnvironmentKey {
        // 0x1ce1e1328
        static var defaultValue: WaveformSize { MainActor.assumeIsolated { .app } }
    }
}

extension EnvironmentValues {
    // 0x1ce1f8388
    var waveformTheme: MCUI.WaveformTheme.Theme {
        get { self[MCUI.__Key_waveformTheme.self] }
        set { self[MCUI.__Key_waveformTheme.self] = newValue }
    }

    // 0x1ce2128f0
    var waveformColorPalette: MCUI.WaveformColorPalette {
        get { self[MCUI.WaveformColorPaletteKey.self] }
        set { self[MCUI.WaveformColorPaletteKey.self] = newValue }
    }

    // 0x1ce212968
    var waveformFramerateSettings: MCUI.WaveformFramerateSettings {
        get { self[MCUI.WaveformFramerateSettingsKey.self] }
        set { self[MCUI.WaveformFramerateSettingsKey.self] = newValue }
    }

    // 0x1ce212940
    var waveformBarLayout: MCUI.WaveformBarLayout {
        get { self[MCUI.__Key_waveformBarLayout.self] }
        set { self[MCUI.__Key_waveformBarLayout.self] = newValue }
    }

    // 0x1ce212918
    var waveformSize: MCUI.WaveformSize {
        get { self[MCUI.__Key_waveformSize.self] }
        set { self[MCUI.__Key_waveformSize.self] = newValue }
    }
}

extension MCUI {
    // 0x1ce249d8c
    struct WaveformView: View {
        let state: WaveformState
        @Environment(\.waveformTheme) var theme: WaveformTheme.Theme

        // 0x1ce160144
        init(state: WaveformState) {
            self.state = state
            _theme = Environment(\.waveformTheme)   // 0x1ce1f8388
        }

        // 0x1ce160918
        var body: some View { fn_1ce1602d8() }

        // 0x1ce1602d8
        @ViewBuilder
        func fn_1ce1602d8() -> some View {
            switch theme {
            case .automatic:
                MCUI.WaveformLayerView(state: state)
            case .color(let palette):
                MCUI.WaveformLayerView(state: state)
                    .modifier(MCUI.WaveformColorPaletteModifier(colorPalette: palette))
            case .artwork(let image):
                MCUI.ArtworkBackdropView(image: image)
                    .mask(alignment: .center) {   // 0x1d014c730
                        MCUI.WaveformLayerView(state: state)
                            .modifier(MCUI.WaveformColorPaletteModifier(colorPalette: .white))   // 0x1ce0e3710
                    }
            }
        }
    }

    // 0x1ce249dec
    struct ArtworkBackdropView: View {
        let image: UIImage
        var __treatment: LazyState<WaveformTheme.ArtworkTreatment> = LazyState(wrappedValue: WaveformTheme.ArtworkTreatment(lighteningScrimOpacity: 0, darkeningScrimOpacity: 0, saturation: 1.25))   // 0x1ce16091c
        var _treatment: WaveformTheme.ArtworkTreatment { get { __treatment.wrappedValue } nonmutating set { __treatment.wrappedValue = newValue } }
        @Environment(\.waveformSize.size) var size: CGSize

        init(image: UIImage) {
            self.image = image
            __treatment = LazyState(wrappedValue: WaveformTheme.ArtworkTreatment(lighteningScrimOpacity: 0, darkeningScrimOpacity: 0, saturation: 1.25))   // 0x1ce16091c
            _size = Environment(\.waveformSize.size)   // 0x1ce212888
        }

        // 0x1ce161554
        var body: some View { fn_1ce16092c() }

        // 0x1ce16092c
        func fn_1ce16092c() -> some View {
            MCUI.PlatformImageView(platformImage: image)
                .frame(width: size.width, height: size.height, alignment: .center)   // 0x1ce002530, 0x1d01483e0
                .aspectRatio(1, contentMode: .fill)
                .saturation(_treatment.saturation)   // 0x1d014c880
                .overlay(alignment: .center) { Color.black.opacity(_treatment.darkeningScrimOpacity) }   // 0x1d014bdf0, 0x1d014be70
                .overlay(alignment: .center) { Color.white.opacity(_treatment.lighteningScrimOpacity) }   // 0x1d014be30, 0x1d014be70
                .compositingGroup()
                .blur(radius: 6, opaque: true)
                .task(id: image, priority: .userInitiated) { @MainActor in   // 0x1ce1620d4, 0x1ce1611a0
                    if let treatment = await MCUI.WaveformTheme.ArtworkTreatment.fn_1ce0cd110(image) {   // 0x1ce1612e4
                        _treatment = treatment   // 0x1ce1613fc
                    }
                }
        }
    }

    // 0x1ce249e24
    struct PlatformImageView: View {
        let platformImage: UIImage

        // 0x1ce161870
        var body: some View {
            Image(uiImage: platformImage)   // 0x1d014bf60
                .resizable(capInsets: EdgeInsets(), resizingMode: .stretch)   // 0x1d014c030
        }
    }

    // 0x1ce24a89c
    struct WaveformLayerView: View {
        let state: WaveformState
        @Environment(\.self) var environment: EnvironmentValues
        @Environment(\.waveformColorPalette) var colorPalette: WaveformColorPalette
        @Environment(\.waveformSize) var sizeSpecs: WaveformSize
        @Environment(\.waveformBarLayout) var barLayout: WaveformBarLayout
        @Environment(\.waveformFramerateSettings) var framerateSettings: WaveformFramerateSettings
        @LazyState2 var controller: WaveformDataController = WaveformDataController()   // 0x1ce161994
        var __isLowPowerModeEnabled: LazyState<Bool> = LazyState(wrappedValue: ProcessInfo.processInfo.isLowPowerModeEnabled)   // 0x1ce17cc28
        var _isLowPowerModeEnabled: Bool { get { __isLowPowerModeEnabled.wrappedValue } nonmutating set { __isLowPowerModeEnabled.wrappedValue = newValue } }

        init(state: WaveformState) {
            self.state = state
            _environment = Environment(\.self)   // 0x1ce2128d0
            _colorPalette = Environment(\.waveformColorPalette)   // 0x1ce2128f0
            _sizeSpecs = Environment(\.waveformSize)   // 0x1ce212918
            _barLayout = Environment(\.waveformBarLayout)   // 0x1ce212940
            _framerateSettings = Environment(\.waveformFramerateSettings)   // 0x1ce212968
            _controller = LazyState2(wrappedValue: WaveformDataController())   // 0x1ce161994
            __isLowPowerModeEnabled = LazyState(wrappedValue: ProcessInfo.processInfo.isLowPowerModeEnabled)   // 0x1ce17cc28
        }

        // 0x1ce17de44
        var body: some View { fn_1ce17cc7c() }

        // 0x1ce17cc7c
        func fn_1ce17cc7c() -> some View {
            _CALayerView(type: MCUI.WaveformLayer.self) { layer in fn_1ce17d50c(layer) }   // 0x1ce17df78
                .frame(width: sizeSpecs.size.width, height: sizeSpecs.size.height, alignment: .center)   // 0x1ce0028d8, 0x1d01483e0
                .accessibilityValue(fn_1ce17d92c() ?? "")   // 0x1d014b440
                .task(id: state, priority: .userInitiated) { @MainActor in   // 0x1ce17e2e4, 0x1ce17db9c
                    controller.fn_1cdfa42ec(state)   // 0x1ce17dc34
                }
                .onChange(of: barLayout, initial: true) {   // 0x1ce17e480, 0x1d014ba60
                    controller.fn_1cdfa5244(barLayout.dataKind)   // 0x1ce17dcd0
                }
                .onDisappear {   // 0x1ce17e524
                    controller.fn_1cdfa5b44()   // 0x1ce17dd58
                }
                .onReceive(NotificationCenter.default.publisher(for: Notification.Name.NSProcessInfoPowerStateDidChange, object: nil)) { _ in   // 0x1d01783e0, 0x1d014d3a0, 0x1ce17e5b0
                    _isLowPowerModeEnabled = ProcessInfo.processInfo.isLowPowerModeEnabled   // 0x1ce17ddb8
                }
        }

        // 0x1ce17d50c
        func fn_1ce17d50c(_ layer: MCUI.WaveformLayer) {
            layer.controller = controller   // 0x1cdfeade4
            let palette = colorPalette   // 0x1ce002c70
            let environment = self.environment   // 0x1cdee07b4
            layer.colorPalette = MCUI.WaveformLayer.ColorPalette(playing: palette.playingColor.resolve(in: environment).cgColor,
                                                                 paused: palette.pausedColor.resolve(in: environment).cgColor,
                                                                 bufferingMin: palette.bufferingColorMin.resolve(in: environment).cgColor,
                                                                 bufferingMax: palette.bufferingColorMax.resolve(in: environment).cgColor)   // 0x1cdfec330
            layer.sizeSpecs = sizeSpecs   // 0x1ce0028d8
            layer.barLayout = barLayout   // 0x1ce002aa8
            let settings = framerateSettings   // 0x1ce0026f0
            let isLowPowerModeEnabled = _isLowPowerModeEnabled
            layer.framerateSettings = WaveformFramerateSettings(isEnabled: settings.isEnabled,
                                                                minimum: settings.minimum,
                                                                maximum: settings.isEnabled && isLowPowerModeEnabled ? settings.lowPowerMaximum : settings.maximum,
                                                                lowPowerMaximum: settings.lowPowerMaximum,
                                                                threshold: settings.threshold)
            layer.state = state   // 0x1cdfeabcc
        }

        // 0x1ce17d92c
        func fn_1ce17d92c() -> String? {
            switch state {
            case .hidden:
                return nil
            case .buffering:
                return String(localized: "Buffering", bundle: .mediaCoreUI, locale: .current,
                              comment: "Accessibility value for a waveform view that is buffering.")   // 0x1d013d470, 0x1d015f380
            case .paused:
                return String(localized: "Paused", bundle: .mediaCoreUI, locale: .current,
                              comment: "Accessibility value for a waveform view that is paused.")   // 0x1d013d470, 0x1d015f380
            default:
                return String(localized: "Now Playing", bundle: .mediaCoreUI, locale: .current,
                              comment: "Accessibility value for a waveform view that is playing.")   // 0x1d013d470, 0x1d015f380
            }
        }
    }
}

extension MCUI {
    // 0x1cdfeaf38
    nonisolated(unsafe) static let global_1e7926760: Set<String> = ["bounds", "position", "cornerRadius"]
    // 0x1cdfeaed4
    nonisolated(unsafe) static let global_1e7926758 = CAMediaTimingFunction(name: .easeOut)
    // 0x1ce197e38
    nonisolated(unsafe) static let global_1e7926750 = CAMediaTimingFunction(controlPoints: 0.33, 1, 0.67, 1)
    // 0x1ce197da8
    nonisolated(unsafe) static let global_1e790b8b0 = CAMediaTimingFunction(controlPoints: 0.32, 0, 0.67, 0)
    // 0x1ce197df4
    nonisolated(unsafe) static let global_1e790b880 = CAMediaTimingFunction(controlPoints: 0.5, 1, 0.89, 1)
    // 0x1ce19b8d8
    nonisolated(unsafe) static let global_1e790b870 = CAMediaTimingFunction(controlPoints: 0.5, 1, 0.89, 1)
    // 0x1ce19b894
    nonisolated(unsafe) static let global_1e790b890 = CAMediaTimingFunction(controlPoints: 0.11, 0, 0.5, 0)

    // 0x1ce23dd5c
    final class WaveformLayer: CALayer, CALayerDelegate, @unchecked Sendable {
        // 0x1ce23dd88
        struct ColorPalette: Equatable {
            var playing: CGColor
            var paused: CGColor
            var bufferingMin: CGColor
            var bufferingMax: CGColor

            // 0x1cdfea614
            static func == (lhs: ColorPalette, rhs: ColorPalette) -> Bool {
                lhs.playing == rhs.playing && lhs.paused == rhs.paused && lhs.bufferingMin == rhs.bufferingMin && lhs.bufferingMax == rhs.bufferingMax
            }
        }

        var colorPalette = ColorPalette(playing: CGColor(gray: 0, alpha: 1), paused: CGColor(gray: 0, alpha: 1),
                                        bufferingMin: CGColor(gray: 0, alpha: 1), bufferingMax: CGColor(gray: 0, alpha: 1)) {
            // 0x1cdfec330
            didSet {
                if oldValue != colorPalette { fn_1cdfea6dc() }
            }
        }
        var sizeSpecs: WaveformSize = MainActor.assumeIsolated { .app } {
            // 0x1ce17d75c
            didSet {
                if oldValue != sizeSpecs {
                    CATransaction.begin()
                    CATransaction.setDisableActions(true)
                    setNeedsLayout()
                    layoutIfNeeded()
                    CATransaction.commit()
                }
            }
        }
        var barLayout = WaveformBarLayout(dataKind: .fiveBars) {
            // 0x1ce17d7e0
            didSet {
                if oldValue != barLayout {
                    waveformData = barLayout.dataKind == .sixBars ? .sixBars((0, 0, 0, 0, 0, 0)) : .fiveBars((0, 0, 0, 0, 0))
                    fn_1cdfea878()
                    setNeedsLayout()
                }
            }
        }
        var waveformData: WaveformData = .fiveBars((0, 0, 0, 0, 0)) {
            // 0x1cdfeab14
            didSet {
                if oldValue != waveformData { setNeedsLayout() }
            }
        }
        var state: WaveformState = .hidden {
            // 0x1cdfeabcc
            didSet {
                if oldValue != state {
                    fn_1cdfeaca4()
                    fn_1ce197630(from: oldValue, to: state)
                }
            }
        }
        var controller: WaveformDataController? {
            // 0x1cdfeade4
            didSet {
                guard let controller, controller !== oldValue else { return }
                controller.onDataChange = { [weak self] old, new in
                    self?.fn_1cdfeb9f4(old, new)   // 0x1cdfec4bc
                }
            }
        }
        var framerateSettings: WaveformFramerateSettings = .default
        var currentPreferredFramerate: Float?
        var bars: [CALayer] = []
        var sampleAnimationDuration: Double = 0.08
        var isRunningBufferingPulse = false
        var pulseLoopTask: Task<Void, Never>?
        var currentPulseTask: Task<Void, Never>?
        var transitionTask: Task<Void, Never>?
        var cannedAnimationAsset: BouncyBarsAsset? {
            // 0x1cdfeb0bc
            didSet {
                if cannedAnimationAsset != nil, state == .playing(.unavailable) { fn_1ce1961d0() }
            }
        }

        // 0x1cdfeb134
        override init() {
            super.init()
            fn_1cdfea878()
            let layer = MCUI.UncheckedWeak(value: self)
            Task { @MainActor in   // 0x1cdfec728, 0x1cdfeb87c
                layer.value?.cannedAnimationAsset = BouncyBarsAsset.shared   // 0x1cdfeb914
            }
        }

        // 0x1cdfeb5a8
        override init(layer: Any) {
            super.init(layer: layer)
        }

        // 0x1cdfec4c4
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        // 0x1cdfea6dc
        @discardableResult
        func fn_1cdfea6dc() -> CGColor {
            let color: CGColor
            switch state {
            case .hidden: color = CGColor(gray: 0, alpha: 0)
            case .paused: color = colorPalette.paused
            case .buffering: color = colorPalette.bufferingMin
            default: color = colorPalette.playing
            }
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            for bar in bars { bar.backgroundColor = color }
            CATransaction.commit()
            return color
        }

        // 0x1cdfea878
        func fn_1cdfea878() {
            for bar in bars { bar.removeFromSuperlayer() }
            bars = []
            let count = barLayout.dataKind == .sixBars ? 6 : 5
            var newBars: [CALayer] = []
            newBars.reserveCapacity(count)
            for _ in 0..<count {
                let bar = CALayer()
                bar.cornerCurve = .continuous
                bar.allowsEdgeAntialiasing = true
                bar.delegate = self
                newBars.append(bar)
            }
            bars = newBars
            for bar in bars { addSublayer(bar) }
            fn_1cdfea6dc()
            fn_1cdfeaca4()
        }

        // 0x1cdfeaca4
        func fn_1cdfeaca4() {
            let opacity: Float = state == .hidden ? 0 : 1
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            for bar in bars { bar.opacity = opacity }
            CATransaction.commit()
        }

        // 0x1cdfeb9f4
        func fn_1cdfeb9f4(_ old: WaveformData, _ new: WaveformData) {
            if framerateSettings.isEnabled {
                let oldValues = old.fn_1ce0b77f4()
                let newValues = new.fn_1ce0b77f4()
                var maxDelta: CGFloat = 0
                if oldValues.count == newValues.count {
                    maxDelta = fn_1cdfea44c(oldValues, newValues).max() ?? 0
                }
                let settings = framerateSettings
                currentPreferredFramerate = settings.minimum + (settings.maximum - settings.minimum) * Float(min(maxDelta / settings.threshold, 1))
            } else {
                currentPreferredFramerate = nil
            }
            waveformData = new
        }

        // 0x1cdfea44c
        func fn_1cdfea44c(_ a: [CGFloat], _ b: [CGFloat]) -> [CGFloat] {
            zip(a, b).map { abs($0 - $1) }
        }

        // 0x1cdfec1dc
        override func layoutSublayers() {
            super.layoutSublayers()
            fn_1cdfebbc4()
        }

        // 0x1cdfebbc4
        func fn_1cdfebbc4() {
            if isRunningBufferingPulse { return }
            let values = waveformData.fn_1ce0b77f4()
            let scale = contentsScale
            guard bars.count == values.count else {
                MCUI.waveformLogger.fault("WaveformLayer bar count mismatch: bars=\(self.bars.count) values=\(values.count)")
                return
            }
            guard bounds.width > 0, bounds.height > 0 else { return }
            let edges: [Float] = barLayout.dataKind == .sixBars
                ? [20, 81, 170, 527, 1500, 4500, 10000]
                : [20, 170, 527, 1500, 4500, 10000]
            for (index, (value, bar)) in zip(values, bars).enumerated() {
                let width = sizeSpecs.size.width
                let baseWidth = barLayout.dataKind == .sixBars ? width * 0.125 * 5 / 6 : width * 0.125
                let height = bounds.height
                let barHeight = max(baseWidth, value < 1 ? value * height : height)
                let barWidth = baseWidth * (value * 0.12 + 1)
                bar.cornerRadius = (scale * (barWidth * 0.5)).rounded(.toNearestOrAwayFromZero) / scale
                var spacing: CGFloat = 0
                if edges.count >= 3 {
                    spacing = (width + baseWidth * -1.12 * CGFloat(edges.count - 1)) / CGFloat(edges.count - 2)
                }
                let x = (baseWidth * 1.12 + spacing) * CGFloat(index) + (baseWidth * 1.12 - barWidth) * 0.5
                let y = (sizeSpecs.size.height - barHeight) * 0.5
                bar.frame = CGRect(x: x, y: y, width: barWidth, height: barHeight)
            }
        }

        // 0x1ce1972d4
        func action(for layer: CALayer, forKey event: String) -> (any CAAction)? {
            fn_1ce196e64(layer, event)
        }

        // 0x1ce196e64
        func fn_1ce196e64(_ layer: CALayer, _ key: String) -> (any CAAction)? {
            guard MCUI.global_1e7926760.contains(key), layer.presentation() != nil else { return NSNull() }
            switch state {
            case .playing(.unavailable):
                if layer.animation(forKey: "cannedHeightAnimation") != nil { return NSNull() }
                return fn_1ce196fb8(layer, key)
            case .hidden, .buffering:
                return NSNull()
            case .paused:
                return fn_1ce197358(layer, key)
            default:
                return fn_1ce196fb8(layer, key)
            }
        }

        // 0x1ce196fb8
        func fn_1ce196fb8(_ layer: CALayer, _ key: String) -> CABasicAnimation {
            let animation = CABasicAnimation(keyPath: key)
            animation.duration = 0.08
            animation.timingFunction = MCUI.global_1e7926758
            if let preferred = currentPreferredFramerate {
                animation.preferredFrameRateRange = CAFrameRateRange(minimum: framerateSettings.minimum, maximum: framerateSettings.maximum, preferred: preferred)
            }
            animation.fromValue = layer.presentation()?.value(forKey: key) ?? layer.value(forKey: key)
            return animation
        }

        // 0x1ce197358
        func fn_1ce197358(_ layer: CALayer, _ key: String) -> CABasicAnimation {
            let animation = CABasicAnimation(keyPath: key)
            animation.duration = 0.9
            animation.timingFunction = MCUI.global_1e7926750
            animation.fromValue = layer.presentation()?.value(forKey: key) ?? layer.value(forKey: key)
            return animation
        }

        // 0x1ce197630
        func fn_1ce197630(from oldState: WaveformState, to newState: WaveformState) {
            MCUI.waveformLogger.log("WaveformLayer transition: \(oldState) → \(newState)")
            transitionTask?.cancel()
            if oldState == .buffering { fn_1ce198f60() }
            if newState == .buffering { fn_1ce19916c() }
            nonisolated(unsafe) let oldState = oldState
            nonisolated(unsafe) let newState = newState
            let layer = MCUI.UncheckedWeak(value: self)
            transitionTask = Task { @MainActor in   // 0x1ce198e60, 0x1ce197e84
                if let currentPulseTask = layer.value?.currentPulseTask {
                    _ = await currentPulseTask.result
                }
                guard let strong = layer.value, !Task.isCancelled else { return }   // 0x1ce197f20
                if oldState == .playing(.unavailable) {
                    strong.fn_1ce196968()
                } else if oldState == .hidden {
                    _ = strong.fn_1cdfea6dc()
                    strong.fn_1ce198838()
                }
                switch newState {
                case .hidden, .buffering:
                    return
                case .paused:
                    strong.fn_1ce198af4(strong.colorPalette.paused, 0.9, MCUI.global_1e7926750, "toPausedColor")
                default:
                    strong.fn_1ce198af4(strong.colorPalette.playing, 0.15, MCUI.global_1e790b880, "toPlayingColor")
                    if newState == .playing(.unavailable) { strong.fn_1ce1961d0() }
                }
            }
        }

        // 0x1ce198838
        func fn_1ce198838() {
            for (index, bar) in bars.enumerated() {
                let last = bars.count - 1
                let distance = last / 2 - min(last - index, index)
                let animation = CABasicAnimation(keyPath: "opacity")
                animation.fromValue = 0
                animation.toValue = 1
                animation.duration = 0.5
                animation.timingFunction = MCUI.global_1e790b8b0
                animation.beginTime = CACurrentMediaTime() + Double(distance) * 0.03
                animation.fillMode = .backwards
                bar.add(animation, forKey: "fadeIn")
                bar.opacity = 1
            }
        }

        // 0x1ce198af4
        func fn_1ce198af4(_ color: CGColor, _ duration: Double, _ timingFunction: CAMediaTimingFunction, _ key: String) {
            for bar in bars {
                let animation = CABasicAnimation(keyPath: "backgroundColor")
                animation.fromValue = bar.presentation()?.backgroundColor ?? bar.backgroundColor
                animation.toValue = color
                animation.duration = duration
                animation.timingFunction = timingFunction
                bar.add(animation, forKey: key)
                bar.backgroundColor = color
            }
        }

        // 0x1ce1961d0
        func fn_1ce1961d0() {
            guard let asset = cannedAnimationAsset else {
                MCUI.waveformLogger.log("WaveformLayer canned animations skipped: asset not loaded")
                return
            }
            let variant = BouncyBarsAsset.Variant.allCases.randomElement()!   // 0x1ce196ca0
            for (index, bar) in bars.prefix(5).enumerated() {
                guard let (height, width, corner) = asset.fn_1cdf6ca70(variant, index, sizeSpecs.size) else { continue }
                bar.add(height, forKey: "cannedHeightAnimation")
                bar.add(width, forKey: "cannedWidthAnimation")
                bar.add(corner, forKey: "cannedCornerAnimation")
                guard let barWidth = width.values?.first as? CGFloat,
                      let barHeight = height.values?.first as? CGFloat,
                      let cornerRadius = corner.values?.first as? CGFloat else { continue }
                let frame = bar.frame
                bar.frame = CGRect(x: frame.origin.x, y: sizeSpecs.size.height * 0.5 - barHeight * 0.5, width: barWidth, height: barHeight)
                bar.cornerRadius = cornerRadius
            }
            MCUI.waveformLogger.log("WaveformLayer canned animations attached")
        }

        // 0x1ce196968
        func fn_1ce196968() {
            MCUI.waveformLogger.log("WaveformLayer canned animations removed")
            for bar in bars {
                if let presentation = bar.presentation() {
                    bar.frame = presentation.frame
                    bar.cornerRadius = presentation.cornerRadius
                }
                bar.removeAnimation(forKey: "cannedHeightAnimation")
                bar.removeAnimation(forKey: "cannedWidthAnimation")
                bar.removeAnimation(forKey: "cannedCornerAnimation")
            }
        }

        // 0x1ce198f60
        func fn_1ce198f60() {
            MCUI.waveformLogger.log("WaveformLayer pulse loop stopped")
            pulseLoopTask?.cancel()
            pulseLoopTask = nil
        }

        // 0x1ce19916c
        func fn_1ce19916c() {
            guard pulseLoopTask == nil else { return }
            MCUI.waveformLogger.log("WaveformLayer pulse loop started")
            fn_1ce199550()
            let layer = MCUI.Unchecked(value: self)
            pulseLoopTask = Task { @MainActor in   // 0x1ce19b91c
                await layer.value.fn_1ce199834()
            }
        }

        // 0x1ce199550
        func fn_1ce199550() {
            var barWidth = sizeSpecs.size.width * 0.125
            if barLayout.dataKind == .sixBars { barWidth = barWidth * 5 / 6 }
            let color = colorPalette.bufferingMin
            for bar in bars {
                let currentHeight = bar.presentation()?.bounds.height ?? bar.bounds.height
                let currentColor = bar.presentation()?.backgroundColor ?? bar.backgroundColor
                bar.add(fn_1ce19c168(currentHeight, barWidth), forKey: "toBufferingHeight")
                bar.add(fn_1ce19c268(currentColor, color), forKey: "toBufferingColor")
                var bounds = bar.bounds
                bounds.size.height = barWidth
                bar.bounds = bounds
                bar.backgroundColor = color
                var position = bar.position
                position.y = sizeSpecs.size.height * 0.5
                bar.position = position
            }
        }

        // 0x1ce199834
        func fn_1ce199834() async {
            try? await Task.sleep(for: .seconds(0.5))   // 0x1ce19b9d0
            while !Task.isCancelled, state == .buffering {   // 0x1ce199bdc
                guard !Task.isCancelled else { break }
                let barWidth = barLayout.dataKind == .sixBars ? sizeSpecs.size.width * 0.125 * 5 / 6 : sizeSpecs.size.width * 0.125
                let maxHeight = bounds.height * 0.7
                let minColor = colorPalette.bufferingMin
                let maxColor = colorPalette.bufferingMax
                let layer = MCUI.Unchecked(value: self)
                currentPulseTask = Task { @MainActor in   // 0x1ce19bebc, 0x1ce19b1a4
                    let strong = layer.value
                    await withCheckedContinuation(function: "pulse()") { (continuation: CheckedContinuation<Void, Never>) in   // 0x1ce19b2c0
                        CATransaction.begin()
                        CATransaction.setCompletionBlock { [weak strong] in   // 0x1ce19c0f8, 0x1ce19b808
                            guard let strong else { return }
                            strong.isRunningBufferingPulse = false
                            continuation.resume()
                            strong.setNeedsLayout()
                        }
                        for (index, bar) in strong.bars.enumerated() {
                            let delay = Double(index) * 0.1
                            bar.add(strong.fn_1ce19c350(barWidth, maxHeight, delay), forKey: "bufferingHeight")
                            bar.add(strong.fn_1ce19c5c4(minColor, maxColor, delay), forKey: "bufferingColor")
                        }
                        CATransaction.commit()
                        strong.isRunningBufferingPulse = true
                    }
                }
                let pulseMilliseconds: Double = Double(bars.count) * 0.1 * 1000 + 500 + 600
                try? await Task.sleep(for: .milliseconds(Int(pulseMilliseconds)))
            }
        }

        // 0x1ce19c168
        func fn_1ce19c168(_ from: CGFloat, _ to: CGFloat) -> CABasicAnimation {
            let animation = CABasicAnimation(keyPath: "bounds.size.height")
            animation.fromValue = from
            animation.toValue = to
            animation.duration = 0.25
            animation.timingFunction = MCUI.global_1e790b870
            return animation
        }

        // 0x1ce19c268
        func fn_1ce19c268(_ from: CGColor?, _ to: CGColor) -> CABasicAnimation {
            let animation = CABasicAnimation(keyPath: "backgroundColor")
            animation.fromValue = from
            animation.toValue = to
            animation.duration = 0.25
            animation.timingFunction = MCUI.global_1e790b870
            return animation
        }

        // 0x1ce19c350
        func fn_1ce19c350(_ minHeight: CGFloat, _ maxHeight: CGFloat, _ delay: Double) -> CAKeyframeAnimation {
            let animation = CAKeyframeAnimation(keyPath: "bounds.size.height")
            animation.values = [minHeight, maxHeight, minHeight]
            animation.keyTimes = [0, 0.5, 1]
            animation.duration = 0.5
            animation.timingFunctions = [MCUI.global_1e790b890, MCUI.global_1e790b890]
            animation.beginTime = CACurrentMediaTime() + delay
            animation.fillMode = .backwards
            return animation
        }

        // 0x1ce19c5c4
        func fn_1ce19c5c4(_ minColor: CGColor, _ maxColor: CGColor, _ delay: Double) -> CAKeyframeAnimation {
            let animation = CAKeyframeAnimation(keyPath: "backgroundColor")
            animation.values = [minColor, maxColor, minColor]
            animation.keyTimes = [0, 0.5, 1]
            animation.duration = 0.5
            animation.timingFunctions = [MCUI.global_1e790b890, MCUI.global_1e790b890]
            animation.beginTime = CACurrentMediaTime() + delay
            animation.fillMode = .backwards
            return animation
        }
    }

    // 0x1ce239f24
    final class BouncyBarsAsset {
        let micaBundle: MicaBundle

        enum Variant: CaseIterable {
            case a
            case b
            case c
        }

        // 0x1cdf6c698
        nonisolated(unsafe) static let shared: BouncyBarsAsset? = BouncyBarsAsset()

        // 0x1cdf6c4f8
        static let global_1e7926730: URL = Bundle.mediaCoreUI.url(forResource: "BouncyBars", withExtension: "caar")!

        // 0x1cdf6c6d4
        init?() {
            do {
                micaBundle = try MicaBundle(url: BouncyBarsAsset.global_1e7926730)   // 0x1ce023674
            } catch {
                MCUI.waveformLogger.log("BouncyBarsAsset: unable to decode mica asset \(error.localizedDescription, privacy: .public)")
                return nil
            }
        }

        // 0x1cdf6d28c
        func fn_1cdf6d28c(_ variant: Variant, _ index: Int) -> CAKeyframeAnimation? {
            let key: String
            switch variant {
            case .a: key = "VariantA"
            case .b: key = "VariantB"
            case .c: key = "VariantC"
            }
            guard let layer = micaBundle.publishedObjects[key] as? CALayer, let sublayers = layer.sublayers else { return nil }   // 0x1cdf6d438
            let bar = sublayers[index]
            guard let keys = bar.animationKeys(), let first = keys.first,
                  let animation = bar.animation(forKey: first) as? CAKeyframeAnimation else { return nil }
            return animation
        }

        // 0x1cdf6ca70
        func fn_1cdf6ca70(_ variant: Variant, _ index: Int, _ size: CGSize) -> (CAKeyframeAnimation, CAKeyframeAnimation, CAKeyframeAnimation)? {
            guard let source = fn_1cdf6d28c(variant, index), let values = source.values else {
                MCUI.waveformLogger.log("BouncyBarsAsset: asset does not have expected layers/animations")
                return nil
            }
            let heightAnimation = source.copy() as! CAKeyframeAnimation
            let widthAnimation = source.copy() as! CAKeyframeAnimation
            let cornerAnimation = source.copy() as! CAKeyframeAnimation
            let barWidth = size.width * 0.125
            let range = barWidth...(barWidth * 1.12)
            for (index, value) in values.enumerated() {
                guard let percent = value as? CGFloat else {
                    MCUI.waveformLogger.log("BouncyBarsAsset: animation values have unexpected type")
                    return nil
                }
                let progress = percent / 100
                heightAnimation.values![index] = size.height * progress
                widthAnimation.keyPath = "bounds.size.width"
                let width = range.lowerBound + (range.upperBound - range.lowerBound) * progress
                widthAnimation.values![index] = width
                cornerAnimation.keyPath = "cornerRadius"
                cornerAnimation.values![index] = width * 0.5
            }
            return (heightAnimation, widthAnimation, cornerAnimation)
        }
    }

    // 0x1ce23fd80
    struct MicaBundle {
        let publishedObjects: [String: Any]
        let rootLayer: CALayer

        // 0x1ce23fd9c
        enum Error: Swift.Error, Hashable {
            case unexpectedFormat
        }

        // 0x1ce023674
        init(url: URL) throws {
            let data = try Data(contentsOf: url)
            let classes: [AnyClass] = [CALayer.self, NSMutableDictionary.self, NSArray.self, NSString.self, NSNumber.self]
            guard let object = try NSKeyedUnarchiver.unarchivedObject(ofClasses: classes, from: data),
                  let dictionary = object as? [String: Any],
                  let rootLayer = dictionary["rootLayer"] as? CALayer,
                  let publishedObjects = dictionary["publishedObjects"] as? [String: Any] else {
                throw MicaBundle.Error.unexpectedFormat
            }
            self.publishedObjects = publishedObjects
            self.rootLayer = rootLayer
        }
    }

    // 0x1ee6a4f60
    nonisolated(unsafe) static let global_1ee6a4f60: [Float] = [20, 81, 170, 527, 1500, 4500, 10000]
    // 0x1ee6a4fa0
    nonisolated(unsafe) static let global_1ee6a4fa0: [Float] = [20, 170, 527, 1500, 4500, 10000]

    // 0x1ce23c9bc
    struct UnexpectedValueCountError: Error {
        let expected: Int
        let actual: Int
    }

    // 0x1ce23dfa8
    struct OSStatusCheck<A: Error>: Error {
        let error: A
        let code: OSStatus
    }

    // 0x1ce248944
    enum AudioTap {
        // 0x1ce248960
        enum Error: Swift.Error, Hashable, CustomStringConvertible {
            case createFormat
            case createInputQueue
            case setInputTap
            case allocateBuffer
            case enqueueBuffer
            case freeBuffer
            case queueStart
            case queueDispose
            case queueStop

            // 0x1ce13f328
            var description: String {
                switch self {
                case .createFormat: return "could not create AVAudioFormat"
                case .createInputQueue: return "could not create audio queue (AudioQueueNewInput). On iOS/tvOS, ensure com.apple.coreaudio.app-tap entitlement is set."
                case .setInputTap: return "could not set input tap on queue"
                case .allocateBuffer: return "could not allocate audio buffer"
                case .enqueueBuffer: return "could not enqueue audio buffer"
                case .freeBuffer: return "could not free audio buffer"
                case .queueStart: return "could not start audio queue"
                case .queueDispose: return "could not dispose audio queue"
                case .queueStop: return "could not stop audio queue"
                }
            }
        }
    }

    // 0x1ce24407c
    final class AudioTapCallbackWrapper {
        let callback: ([Float]) -> Void

        init(callback: @escaping ([Float]) -> Void) {
            self.callback = callback
        }
    }

    // 0x1ce23f890
    actor AudioTapQueueProcessor {
        var audioQueue: AudioQueueRef?
        var buffer: AudioQueueBufferRef?
        let wrapper: AudioTapCallbackWrapper
        var isStopped = false

        // 0x1ce016870
        init(pid: Int32, sampleRate: Double, channels: UInt32, frameCount: Int, callback: @escaping ([Float]) -> Void) throws {
            MCUI.audioTapLogger.log("AudioTapQueueProcessor initialized, will enqueue buffer")
            wrapper = AudioTapCallbackWrapper(callback: callback)
            guard let format = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: sampleRate, channels: AVAudioChannelCount(channels), interleaved: true) else {
                throw AudioTap.Error.createFormat
            }
            let queue = try AudioTapQueueProcessor.fn_1ce0040a0(format, wrapper)
            let description = ATAudioTapDescription(processTapWith: format, pid: pid)
            var tap: ATAudioTap? = ATAudioTap(tapDescription: description)
            let tapStatus = AudioQueueSetProperty(queue, AudioQueuePropertyID(0x71746f62), &tap, 8)
            if tapStatus != 0 {
                throw OSStatusCheck(error: AudioTap.Error.setInputTap, code: tapStatus)
            }
            let buffer = try AudioTapQueueProcessor.fn_1ce003f28(format, queue, frameCount)
            audioQueue = queue
            self.buffer = buffer
            let enqueueStatus = AudioQueueEnqueueBuffer(queue, buffer, 0, nil)
            if enqueueStatus != 0 {
                throw OSStatusCheck(error: AudioTap.Error.enqueueBuffer, code: enqueueStatus)
            }
        }

        // 0x1ce0040a0
        static func fn_1ce0040a0(_ format: AVAudioFormat, _ wrapper: AudioTapCallbackWrapper) throws -> AudioQueueRef {
            var queue: AudioQueueRef?
            let status = AudioQueueNewInput(format.streamDescription, { userData, inQueue, inBuffer, _, numberPackets, _ in   // 0x1ce0b5d08, 0x1ce0b5d70
                guard let userData else {
                    MCUI.audioTapLogger.error("AudioTapCallbackWrapper's wrappedCallback object is nil. Did not forward the call to callback wrapper")
                    return
                }
                let wrapper = Unmanaged<AudioTapCallbackWrapper>.fromOpaque(userData).takeUnretainedValue()
                var samples: [Float] = []
                if numberPackets > 0 {
                    let data = inBuffer.pointee.mAudioData.assumingMemoryBound(to: Float.self)
                    samples = Array(UnsafeBufferPointer(start: data, count: Int(numberPackets)))
                }
                wrapper.callback(samples)
                AudioQueueEnqueueBuffer(inQueue, inBuffer, 0, nil)
            }, Unmanaged.passUnretained(wrapper).toOpaque(), nil, nil, 0x800, &queue)
            guard status == 0, let queue else {
                throw OSStatusCheck(error: AudioTap.Error.createInputQueue, code: status)
            }
            return queue
        }

        // 0x1ce003f28
        static func fn_1ce003f28(_ format: AVAudioFormat, _ queue: AudioQueueRef, _ frameCount: Int) throws -> AudioQueueBufferRef {
            let description = format.streamDescription.pointee
            let bytesPerFrame = description.mFramesPerPacket * description.mBytesPerFrame
            var buffer: AudioQueueBufferRef?
            let status = AudioQueueAllocateBuffer(queue, UInt32(frameCount) * bytesPerFrame, &buffer)
            guard status == 0, let buffer else {
                throw OSStatusCheck(error: AudioTap.Error.allocateBuffer, code: status)
            }
            return buffer
        }

        // 0x1cdf3a044
        func fn_1cdf3a044() {
            if let audioQueue { AudioQueueStart(audioQueue, nil) }
        }

        // 0x1cdf39f34
        func fn_1cdf39f34() {
            isStopped = true
            if let audioQueue { AudioQueueStop(audioQueue, true) }
        }

        // 0x1ce016d90
        isolated deinit {
            if let audioQueue { AudioQueueStop(audioQueue, true) }
            MCUI.audioTapLogger.log("AudioTapQueueProcessor deinitialized, will destroy audio tap setup")
            guard let audioQueue else { return }
            if let buffer {
                let status = AudioQueueFreeBuffer(audioQueue, buffer)
                if status != 0 {
                    MCUI.audioTapLogger.error("\(OSStatusCheck(error: AudioTap.Error.freeBuffer, code: status).error.description, privacy: .public)")
                    return
                }
            }
            let status = AudioQueueDispose(audioQueue, false)
            if status != 0 {
                MCUI.audioTapLogger.error("\(OSStatusCheck(error: AudioTap.Error.queueDispose, code: status).error.description, privacy: .public)")
            }
        }
    }

    // 0x1cdf3a1ec
    struct AudioTapSetup {
        let pid: Int32
        let sampleRate: Double
        let channels: UInt32
        let frameCount: Int

        init(pid: Int32?, refreshRate: Double) {
            let resolvedPID = pid ?? getpid()
            let sampleRate: Double = 48000
            let frameCount = Int(exp2(ceil(log2(sampleRate / (refreshRate + .leastNonzeroMagnitude)))))
            MCUI.audioTapLogger.log("AudioTapSetup initialized for pid: \(Int(resolvedPID), privacy: .public), framing: \("refreshRate: \(refreshRate)Hz", privacy: .public)")
            MCUI.audioTapLogger.log("AudioTapSetup sampleRate: \(sampleRate, format: .fixed(precision: 0), privacy: .public)Hz")
            MCUI.audioTapLogger.log("AudioTapSetup actual refresh rate: \(sampleRate / Double(frameCount), format: .fixed(precision: 1), privacy: .public)Hz")
            MCUI.audioTapLogger.log("AudioTapSetup frameCount: \(frameCount, privacy: .public)")
            MCUI.audioTapLogger.log("AudioTapSetup FFT info: dt=\(Double(frameCount) / sampleRate * 1000, privacy: .public), df=\(sampleRate / Double(frameCount), privacy: .public)")
            self.pid = resolvedPID
            self.sampleRate = sampleRate
            self.channels = 1
            self.frameCount = frameCount
        }

        // 0x1cdf396c8
        func fn_1cdf396c8(_ continuation: AsyncStream<[Float]>.Continuation) {
            do {
                let processor = try AudioTapQueueProcessor(pid: pid, sampleRate: sampleRate, channels: channels, frameCount: frameCount) { samples in   // 0x1cdf39f68
                    continuation.yield(samples)   // 0x1cdf39c20
                }
                continuation.onTermination = { _ in   // 0x1cdf3a078
                    Task { await processor.fn_1cdf39f34() }
                }
                Task { await processor.fn_1cdf3a044() }   // 0x1ce1ecac0
            } catch {
                continuation.finish()
                MCUI.audioTapLogger.error("AudioTapQueueProcessor initialization failed: \(error as NSError)")
            }
        }
    }

    // 0x1ce242f44
    final class AudioTapSampleTransformer {
        var transferBuffer: [Float]
        var inputRealBuffer: [Float]
        var inputImagBuffer: [Float]
        var outputRealBuffer: [Float]
        var outputImagBuffer: [Float]
        var magnitudes: [Float]
        let normalizationFactor: Float
        let inputCount: Int
        let window: [Float]
        let fftSetup: vDSP.FFT<DSPSplitComplex>
        let frameCount: Int

        // 0x1ce088568
        init(frameCount: Int) {
            self.frameCount = frameCount
            let log2n = vDSP_Length(log2(Float(frameCount)))
            let count = (1 << log2n) / 2
            transferBuffer = [Float](repeating: 0, count: count)
            inputRealBuffer = [Float](repeating: 0, count: count)
            inputImagBuffer = [Float](repeating: 0, count: count)
            outputRealBuffer = [Float](repeating: 0, count: count)
            outputImagBuffer = [Float](repeating: 0, count: count)
            magnitudes = [Float](repeating: 0, count: count)
            normalizationFactor = 2 / Float(count)
            inputCount = count
            window = vDSP.window(ofType: Float.self, usingSequence: .hanningDenormalized, count: count, isHalfWindow: false)   // 0x1ce08894c
            guard let fftSetup = vDSP.FFT(log2n: log2n, radix: .radix2, ofType: DSPSplitComplex.self) else {
                fatalError("Can't create FFT Setup.")
            }
            self.fftSetup = fftSetup
        }
    }

    // 0x1ce243e24
    struct WaveformBinnedFFT {
        let amplitudes: [Float]
        let sampleRate: Float
        let bands: [Band]

        // 0x1ce243e6c
        struct Band {
            let min: Float
            let max: Float
        }

        // 0x1ce0b3f94
        init(amplitudes: [Float], sampleRate: Double, frequencies: [Float]) {
            var bands: [Band] = []
            if frequencies.count > 1 {
                for index in 1..<frequencies.count {
                    bands.append(contentsOf: [Band(min: frequencies[index - 1], max: frequencies[index])])
                }
            }
            self.amplitudes = amplitudes
            self.sampleRate = Float(sampleRate)
            self.bands = bands
        }

        // 0x1ce0b36e4
        func fn_1ce0b36e4(_ kind: WaveformData.Kind) -> [Float] {
            var result: [Float] = []
            var frequency = bands.first?.min ?? 0
            let amplitudeWidth = sampleRate / (Float(amplitudes.count) * 2)
            let tilt: Float = kind == .sixBars ? -0.05 : -0.15
            var amplitudeIndex = 0
            for (bandIndex, band) in bands.enumerated() {
                var sum: Float = 0
                while frequency < band.max, amplitudeIndex < amplitudes.count {
                    sum += amplitudes[amplitudeIndex]
                    frequency += amplitudeWidth
                    amplitudeIndex += 1
                }
                let value = powf(sum * 0.6, 0.4)
                result.append((tilt * Float(bandIndex) + 1) * value)
            }
            return result
        }
    }

    // 0x1ce0b390c
    static func fn_1ce0b390c(_ values: [Float], _ low: Float, _ high: Float) -> [Float] {
        vDSP.clip(values, to: low...high)
    }

    // 0x1ce23c888
    final class FFTProcessor {
        let fft = PassthroughSubject<[Float], Never>()

        // 0x1cdfc37a4
        lazy var valuePublishers: [WaveformData.Kind: AnyPublisher<WaveformData, Never>] = {
            var publishers: [WaveformData.Kind: AnyPublisher<WaveformData, Never>] = [:]
            for kind in WaveformData.Kind.allCases {
                publishers[kind] = fft
                    .map { FFTProcessor.fn_1ce0b41fc($0, kind) }   // 0x1cdfc5a54
                    .filter { !$0.isEmpty }   // 0x1cdfc3d8c
                    .map { FFTProcessor.fn_1cdfc3da0($0, kind) }   // 0x1cdfc5a84
                    .share()
                    .eraseToAnyPublisher()
            }
            return publishers
        }()

        // 0x1cdfc44e8
        func fn_1cdfc44e8(_ kind: WaveformData.Kind) -> AnyPublisher<WaveformData, Never> {
            if let publisher = valuePublishers[kind] { return publisher }
            MCUI.waveformLogger.fault("No value publisher found for \(kind), expected exactly one publisher per dataKind.")
            return Just(kind == .sixBars ? WaveformData.sixBars((0, 0, 0, 0, 0, 0)) : WaveformData.fiveBars((0, 0, 0, 0, 0))).eraseToAnyPublisher()
        }

        // 0x1ce0b41fc
        static func fn_1ce0b41fc(_ samples: [Float], _ kind: WaveformData.Kind) -> [Float] {
            guard !samples.isEmpty else { return [] }
            let frequencies = kind == .sixBars ? MCUI.global_1ee6a4f60 : MCUI.global_1ee6a4fa0
            let amplitudes = WaveformBinnedFFT(amplitudes: samples, sampleRate: 48000, frequencies: frequencies).fn_1ce0b36e4(kind)
            var weights: [Float] = []
            for value in amplitudes {
                weights.append(vDSP.sum([0, value * 3.840823, value * value * -8.182433, powf(value, 3) * 7.772333, powf(value, 4) * -2.430722]))
            }
            return MCUI.fn_1ce0b390c(vDSP.multiply(amplitudes, weights), 0, 1)
        }

        // 0x1cdfc3da0
        static func fn_1cdfc3da0(_ values: [Float], _ kind: WaveformData.Kind) -> WaveformData {
            do {
                return try fn_1cdfc42b4(values, kind)
            } catch let error as UnexpectedValueCountError {
                MCUI.waveformLogger.error("Unexpected item count while shaping waveform. Expected \(error.expected), received \(error.actual), dataKind=\(kind, privacy: .public)")
            } catch {
                MCUI.waveformLogger.error("Error piping waveform data to view. \(String(describing: error), privacy: .public)")
            }
            return kind == .sixBars ? .sixBars((0, 0, 0, 0, 0, 0)) : .fiveBars((0, 0, 0, 0, 0))
        }

        // 0x1cdfc42b4
        static func fn_1cdfc42b4(_ values: [Float], _ kind: WaveformData.Kind) throws -> WaveformData {
            let frequencies = kind == .sixBars ? MCUI.global_1ee6a4f60 : MCUI.global_1ee6a4fa0
            guard values.count == frequencies.count - 1 else {
                throw UnexpectedValueCountError(expected: frequencies.count - 1, actual: values.count)
            }
            let v = values.map { CGFloat($0) }
            switch kind {
            case .sixBars: return .sixBars((v[0], v[1], v[2], v[3], v[4], v[5]))
            case .fiveBars: return .fiveBars((v[0], v[1], v[2], v[3], v[4]))
            }
        }
    }

    // 0x1ce23c958
    actor Counter {
        var value = 0

        // 0x1cdfc578c
        func fn_1cdfc578c() {
            MCUI.audioTapLogger.log("WaveformAudioSampler subscribers count: \(self.value, privacy: .public)")
        }
    }

    // 0x1ce23c8f4
    actor ProcessIDManager {
        var id: WaveformView.ProcessID
        let resetAudioTap: @Sendable (WaveformView.ProcessID) -> Void

        // 0x1cdfc1080
        init(resetAudioTap: @escaping @Sendable (WaveformView.ProcessID) -> Void) {
            id = WaveformView.ProcessID(value: getpid())
            self.resetAudioTap = resetAudioTap
        }

        // 0x1ce161790
        func fn_1ce161790(_ processID: WaveformView.ProcessID) {
            guard id != processID else { return }
            id = processID
            resetAudioTap(processID)
        }
    }

    // 0x1ce23c724
    protocol WaveformAudioSamplerProtocol: Sendable {
        func fn_1cdfc19bc() async
        func fn_1cdfc1bdc() async
        func fn_1cdfc44e8(_ kind: WaveformData.Kind) -> AnyPublisher<WaveformData, Never>
    }

    // 0x1ce23c754
    final class WaveformAudioSampler: WaveformAudioSamplerProtocol, @unchecked Sendable {
        let valueProvider = FFTProcessor()
        let allowsBackgroundLiveSampling: Bool
        var samplingTask: Task<Void, Never>?
        let subscribersCounter = Counter()
        var mediaServicesWereLostObserver: (any NSObjectProtocol)?
        var mediaServicesWereResetObserver: (any NSObjectProtocol)?
        var didEnterBackgroundObserver: (any NSObjectProtocol)?
        var willEnterForegroundObserver: (any NSObjectProtocol)?
        var appIsInBackground: Bool

        // 0x1cdfc0ff8
        nonisolated(unsafe) static let shared = WaveformAudioSampler()

        // 0x1cdfc1034
        lazy var processIDManager: ProcessIDManager = ProcessIDManager { [weak self] processID in   // 0x1cdfc5de8
            guard let self, let samplingTask = self.samplingTask else { return }   // 0x1cdfc10e8
            samplingTask.cancel()
            self.fn_1cdfc2224(processID)
        }

        // 0x1cdfc126c
        init() {
            allowsBackgroundLiveSampling = WaveformAudioSampler.fn_1cdfc5ae0()
            samplingTask = nil
            appIsInBackground = UIApplication.shared.applicationState == .background
            MCUI.audioTapLogger.log("WaveformAudioSampler init: appIsInBackground:\(self.appIsInBackground), allowsBackgroundLiveSampling:\(self.allowsBackgroundLiveSampling)")
            fn_1cdfc1540()
            if !allowsBackgroundLiveSampling { fn_1cdfc17a0() }
        }

        // 0x1cdfc35cc
        deinit {
            fn_1cdfc30b4()
            for observer in [mediaServicesWereLostObserver, mediaServicesWereResetObserver, didEnterBackgroundObserver, willEnterForegroundObserver] {
                if let observer { NotificationCenter.default.removeObserver(observer) }
            }
        }

        // 0x1cdfc5ae0
        static func fn_1cdfc5ae0() -> Bool {
            (Bundle.main.infoDictionary?["MCUIWaveformAllowsBackgroundLiveSampling"] as? Bool) ?? false
        }

        // 0x1cdfc1540
        func fn_1cdfc1540() {
            mediaServicesWereLostObserver = NotificationCenter.default.addObserver(forName: AVAudioSession.mediaServicesWereLostNotification, object: nil, queue: .main) { [self] _ in   // 0x1cdfc5f24
                fn_1cdfc5074()
            }
            mediaServicesWereResetObserver = NotificationCenter.default.addObserver(forName: AVAudioSession.mediaServicesWereResetNotification, object: nil, queue: .main) { [weak self] _ in   // 0x1cdfc5f64
                self?.fn_1cdfc5234()
            }
        }

        // 0x1cdfc17a0
        func fn_1cdfc17a0() {
            didEnterBackgroundObserver = NotificationCenter.default.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main) { [self] _ in   // 0x1cdfc5df0
                fn_1cdfc4974()
            }
            willEnterForegroundObserver = NotificationCenter.default.addObserver(forName: UIApplication.willEnterForegroundNotification, object: nil, queue: .main) { [self] _ in   // 0x1cdfc5df8
                fn_1cdfc4cf4()
            }
        }

        // 0x1cdfc4974
        func fn_1cdfc4974() {
            MCUI.audioTapLogger.log("WaveformAudioSampler received UIApplication.didEnterBackgroundNotification")
            let wasInBackground = appIsInBackground
            appIsInBackground = true
            if !wasInBackground {
                Task { await self.fn_1cdfc1d20() }   // 0x1ce1f5ca0
            }
        }

        // 0x1cdfc4cf4
        func fn_1cdfc4cf4() {
            MCUI.audioTapLogger.log("WaveformAudioSampler received UIApplication.willEnterForegroundNotification")
            let wasInBackground = appIsInBackground
            appIsInBackground = false
            if wasInBackground {
                Task { await self.fn_1cdfc1d20() }   // 0x1ce1f5cb0
            }
        }

        // 0x1cdfc5074
        func fn_1cdfc5074() {
            MCUI.audioTapLogger.log("WaveformAudioSampler received mediaServicesWereLostNotification")
            fn_1cdfc30b4()
        }

        // 0x1cdfc5234
        func fn_1cdfc5234() {
            Task { [self] in   // 0x1cdfc53e8
                MCUI.audioTapLogger.log("WaveformAudioSampler received mediaServicesWereResetNotification")
                fn_1cdfc30b4()
                await fn_1cdfc1d20()
            }
        }

        // 0x1cdfc19bc
        func fn_1cdfc19bc() async {
            await subscribersCounter.fn_1cdfc1a60()
            await fn_1cdfc1d20()
        }

        // 0x1cdfc1bdc
        func fn_1cdfc1bdc() async {
            await subscribersCounter.fn_1cdfc1c98()
            await fn_1cdfc1d20()
        }

        func fn_1cdfc44e8(_ kind: WaveformData.Kind) -> AnyPublisher<WaveformData, Never> {
            valueProvider.fn_1cdfc44e8(kind)
        }

        // 0x1cdfc1d20
        func fn_1cdfc1d20() async {
            let subscribers = await subscribersCounter.value
            let shouldStop = subscribers < 1 || (!allowsBackgroundLiveSampling && appIsInBackground)
            MCUI.audioTapLogger.log("WaveformAudioSampler updateSamplingTask: subscribers:\(subscribers), allowsBackgroundLiveSampling:\(self.allowsBackgroundLiveSampling), isBackground:\(self.appIsInBackground), shouldStop:\(shouldStop)")
            if shouldStop {
                fn_1cdfc30b4()
            } else if samplingTask == nil {
                let processID = await processIDManager.id
                fn_1cdfc2224(processID)
            }
        }

        // 0x1cdfc2224
        func fn_1cdfc2224(_ processID: WaveformView.ProcessID) {
            MCUI.audioTapLogger.log("WaveformAudioSampler created sampling task")
            samplingTask = Task { [self] in   // 0x1cdfc5d14
                await fn_1cdfc2588(processID.value)
            }
        }

        // 0x1cdfc2588
        func fn_1cdfc2588(_ pid: Int32) async {
            let setup = AudioTapSetup(pid: pid, refreshRate: 15)   // 0x1cdf3a1ec
            let transformer = AudioTapSampleTransformer(frameCount: setup.frameCount)   // 0x1ce088568
            let stream = AsyncStream<[Float]>(bufferingPolicy: .unbounded) { continuation in   // 0x1cdfc5dd8
                setup.fn_1cdf396c8(continuation)
            }
            for await samples in stream {
                guard samples.count > 2 else { return }
                let magnitudes = transformer.inputRealBuffer.withUnsafeMutableBufferPointer { inputReal in
                    transformer.inputImagBuffer.withUnsafeMutableBufferPointer { inputImag in
                        transformer.outputRealBuffer.withUnsafeMutableBufferPointer { outputReal in
                            transformer.outputImagBuffer.withUnsafeMutableBufferPointer { outputImag in
                                let inputCount = transformer.inputCount
                                if inputCount - samples.count > 0 {
                                    var paddedSamples = samples
                                    paddedSamples.append(contentsOf: [Float](repeating: 0, count: inputCount - samples.count))   // 0x1cdf45820
                                    vDSP.multiply(paddedSamples, transformer.window, result: &transformer.transferBuffer)   // 0x1cdfc59b4
                                } else {
                                    vDSP.multiply(samples[0..<inputCount], transformer.window, result: &transformer.transferBuffer)
                                }
                                var input = DSPSplitComplex(realp: inputReal.baseAddress!, imagp: inputImag.baseAddress!)
                                var output = DSPSplitComplex(realp: outputReal.baseAddress!, imagp: outputImag.baseAddress!)
                                let interleaved = transformer.transferBuffer.withUnsafeBufferPointer { buffer in
                                    buffer.withMemoryRebound(to: DSPComplex.self) { Array($0) }
                                }
                                vDSP.convert(interleavedComplexVector: interleaved, toSplitComplexVector: &input)
                                transformer.fftSetup.forward(input: input, output: &output)
                                var magnitudes = [Float](unsafeUninitializedCapacity: inputCount) { buffer, initializedCount in
                                    vDSP.squareMagnitudes(output, result: &buffer)
                                    initializedCount = inputCount
                                }
                                vForce.sqrt(magnitudes, result: &magnitudes)
                                vDSP.multiply(transformer.normalizationFactor, magnitudes, result: &magnitudes)
                                return magnitudes
                            }
                        }
                    }
                }
                valueProvider.fft.send(magnitudes)
            }
        }

        // 0x1cdfc30b4
        func fn_1cdfc30b4() {
            guard let samplingTask else { return }
            MCUI.audioTapLogger.log("WaveformAudioSampler cancelled sampling task")
            samplingTask.cancel()
            self.samplingTask = nil
            Task { @MainActor [self] in   // 0x1cdfc34b8
                valueProvider.fft.send([])
            }
        }
    }

    // 0x1ce23b810
    final class WaveformDataController {
        var onDataChange: ((WaveformData, WaveformData) -> Void)?
        var waveformData: WaveformData = .fiveBars((0, 0, 0, 0, 0))
        let audioSampler: any WaveformAudioSamplerProtocol = WaveformAudioSampler.shared
        var subscription: AnyCancellable?
        var currentState: WaveformState = .hidden
        var currentDataKind: WaveformData.Kind = .fiveBars

        // 0x1ce161994
        init() {}

        // 0x1cdfa42ec
        func fn_1cdfa42ec(_ state: WaveformState) {
            guard state != currentState else { return }
            let oldState = currentState
            currentState = state
            MCUI.waveformLogger.log("WaveformDataController state: \(oldState) → \(state)")
            fn_1cdfa4900(oldState)
            switch state {
            case .playing(.unavailable), .hidden, .paused, .buffering:
                let zero: WaveformData = currentDataKind == .sixBars ? .sixBars((0, 0, 0, 0, 0, 0)) : .fiveBars((0, 0, 0, 0, 0))
                let oldData = waveformData
                waveformData = zero
                onDataChange?(oldData, zero)
            default:
                fn_1cdfa4d88(state)
            }
        }

        // 0x1cdfa4900
        func fn_1cdfa4900(_ state: WaveformState) {
            switch state {
            case .playing(.live):
                subscription = nil
                let audioSampler = self.audioSampler
                Task { await audioSampler.fn_1cdfc1bdc() }   // 0x1cdfa6238
                MCUI.waveformLogger.log("WaveformDataController unsubscribed from live audio tap")
            case .playing(.custom):
                subscription = nil
                MCUI.waveformLogger.log("WaveformDataController unsubscribed from custom provider")
            default:
                return
            }
        }

        // 0x1cdfa4d88
        func fn_1cdfa4d88(_ state: WaveformState) {
            switch state {
            case .playing(.live):
                let audioSampler = self.audioSampler
                Task { await audioSampler.fn_1cdfc19bc() }   // 0x1cdfa62ec
                MCUI.waveformLogger.log("WaveformDataController subscribed to live audio tap")
                fn_1cdfa5648()
            case .playing(.custom(let provider)):
                MCUI.waveformLogger.log("WaveformDataController subscribed to custom provider")
                fn_1cdfa5d30(provider)
            default:
                return
            }
        }

        // 0x1cdfa5244
        func fn_1cdfa5244(_ kind: WaveformData.Kind) {
            guard kind != currentDataKind else { return }
            MCUI.waveformLogger.log("WaveformDataController updateDataKind: \(self.currentDataKind) → \(kind)")
            currentDataKind = kind
            if currentState == .playing(.live) {
                MCUI.waveformLogger.log("WaveformDataController: re-subscribing to live values with new dataKind")
                fn_1cdfa5648()
            }
        }

        // 0x1cdfa5648
        func fn_1cdfa5648() {
            MCUI.waveformLogger.log("WaveformDataController subscribeToLiveValues: dataKind=\(self.currentDataKind)")
            subscription = audioSampler.fn_1cdfc44e8(currentDataKind)
                .receive(on: DispatchQueue.main)
                .sink { [weak self] value in self?.fn_1cdfa609c(value) }   // 0x1cdfa63c0
        }

        // 0x1cdfa5d30
        func fn_1cdfa5d30(_ provider: WaveformState.SamplingMode.ValueProvider) {
            subscription = provider.$value
                .receive(on: DispatchQueue.main)
                .sink { [weak self] value in self?.fn_1cdfa609c(value) }   // 0x1cdfa63a0
        }

        // 0x1cdfa609c
        func fn_1cdfa609c(_ value: WaveformData) {
            let oldData = waveformData
            waveformData = value
            onDataChange?(oldData, value)
        }

        // 0x1cdfa5b44
        func fn_1cdfa5b44() {
            MCUI.waveformLogger.log("WaveformDataController cleanup")
            fn_1cdfa4900(currentState)
            currentState = .hidden
        }
    }
}

extension MCUI.Counter {
    // 0x1cdfc1a60
    func fn_1cdfc1a60() {
        value += 1
        fn_1cdfc578c()
    }

    // 0x1cdfc1c98
    func fn_1cdfc1c98() {
        if value - 1 >= 0 {
            value -= 1
            fn_1cdfc578c()
        }
    }
}

extension MCUI.WaveformView {
    // 0x1ce249da8
    struct ProcessID: Equatable {
        let value: Int32

        // 0x1ce161558
        init(_ value: Int32) {
            self.value = value
        }

        init(value: Int32) {
            self.value = value
        }

        // 0x1ce16011c
        static var current: ProcessID { ProcessID(getpid()) }
    }

    // 0x1ce1615c0
    @MainActor
    static func setDefaultAudioTapTarget(processID: ProcessID) async {
        let manager = MCUI.WaveformAudioSampler.shared.processIDManager
        await manager.fn_1ce161790(processID)
    }
}

extension MCUI {
    // 0x1ce2452b4
    enum CalculationError: Error {
        case impossibleAverageLuminance(CGFloat)
        case invalidSize(CGSize)
        case cgImageUnavailable
    }

    // 0x1ce0cc47c
    static let global_1e6365c60 = OSSignposter(subsystem: "com.apple.amp.mediacoreui", category: "Waveform")

    // 0x1ce0cc1a4
    static let global_1e6365c80 = CIContext()

    // 0x1ce0cc184
    static let global_1e6365c90 = CGColorSpaceCreateDeviceRGB()
}

extension MCUI.WaveformTheme.ArtworkTreatment {
    // 0x1ce0cd110
    nonisolated static func fn_1ce0cd110(_ image: UIImage) async -> MCUI.WaveformTheme.ArtworkTreatment? {
        MCUI.waveformLogger.log("Deriving ArtworkTreatment from image \(String(describing: image), privacy: .public)")
        do {
            guard let cgImage = image.cgImage else {
                throw MCUI.CalculationError.cgImageUnavailable
            }
            let treatment = try MCUI.global_1e6365c60.withIntervalSignpost("Artwork Luminance Analysis") {   // 0x1ce0cce5c
                try fn_1ce0cc4f4(cgImage)
            }
            try Task.checkCancellation()
            MCUI.waveformLogger.log("ArtworkTreatment [\(String(describing: image), privacy: .public)] derived treatment \(String(describing: treatment), privacy: .public)")
            return treatment
        } catch let error as MCUI.CalculationError {
            switch error {
            case .impossibleAverageLuminance(let luminance):
                MCUI.waveformLogger.error("ArtworkTreatment [\(String(describing: image), privacy: .public)] failed to update treatment: calculated impossible luminance of \(luminance)")
            case .invalidSize(let size):
                MCUI.waveformLogger.error("ArtworkTreatment [\(String(describing: image), privacy: .public)] failed to update treatment: image has invalid size \("<w: \(size.width); h: \(size.height)>")")
            case .cgImageUnavailable:
                MCUI.waveformLogger.error("ArtworkTreatment [\(String(describing: image), privacy: .public)] failed to update treatment: no CGImage available")
            }
            return nil
        } catch is CancellationError {
            MCUI.waveformLogger.error("ArtworkTreatment [\(String(describing: image), privacy: .public)] cancelled")
            return nil
        } catch {
            MCUI.waveformLogger.error("ArtworkTreatment [\(String(describing: image), privacy: .public)] encountered unhandled error: \(String(describing: error), privacy: .public)")
            return nil
        }
    }

    // 0x1ce0cc4f4
    nonisolated static func fn_1ce0cc4f4(_ cgImage: CGImage) throws(MCUI.CalculationError) -> MCUI.WaveformTheme.ArtworkTreatment {
        guard cgImage.width != 0, cgImage.height != 0 else {
            throw .invalidSize(CGSize(width: CGFloat(cgImage.width), height: CGFloat(cgImage.height)))
        }
        let width = cgImage.width
        let height = cgImage.height
        let pixelCount = cgImage.height * cgImage.width
        var bitmap = [UInt8](repeating: 0, count: pixelCount * 4)
        let image = CIImage(cgImage: cgImage)
        MCUI.global_1e6365c80.render(image, toBitmap: &bitmap, rowBytes: cgImage.width * 4, bounds: CGRect(x: 0, y: 0, width: CGFloat(width), height: CGFloat(height)), format: .RGBA8, colorSpace: MCUI.global_1e6365c90)
        var total: Double = 0
        for index in 0..<pixelCount {
            let red = Double(bitmap[index * 4]) / 255
            let green = Double(bitmap[index * 4 + 1]) / 255
            let blue = Double(bitmap[index * 4 + 2]) / 255
            total += sqrt(0.299 * red * red + 0.587 * green * green + 0.114 * blue * blue)
        }
        let averageLuminance = total / Double(pixelCount)
        if (0..<0.6).contains(averageLuminance) {
            let lightening = 0.6 - averageLuminance
            return MCUI.WaveformTheme.ArtworkTreatment(lighteningScrimOpacity: lightening, darkeningScrimOpacity: 0, saturation: lightening * 4 + 1.25)   // 0x1ce0cde9c
        } else if (0.6...0.7).contains(averageLuminance) {
            return MCUI.WaveformTheme.ArtworkTreatment(lighteningScrimOpacity: 0, darkeningScrimOpacity: 0, saturation: 1.25)   // 0x1ce0cdeb4
        } else if (0.7...1).contains(averageLuminance) {
            return MCUI.WaveformTheme.ArtworkTreatment(lighteningScrimOpacity: 0, darkeningScrimOpacity: averageLuminance - 0.7, saturation: 1.25)   // 0x1ce0cdd74
        }
        throw .impossibleAverageLuminance(averageLuminance)
    }
}
#endif
