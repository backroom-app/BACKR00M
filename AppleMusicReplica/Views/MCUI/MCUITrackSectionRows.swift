import SwiftUI
import Combine
import os
#if MCUI_APPLE_INTERNAL
import SwiftUIPrivate

extension MCUI {
    // 0x1ce23d560
    struct TrackSectionText<A: View>: View {
        let trackSectionIndex: Int
        let trackSectionTitle: String
        let showsWaveform: Bool
        let formattedMaxTime: String
        let trailingContent: A
        @Environment(\.dynamicTypeSize.isAccessibilitySize) var isTextAccessibilitySize: Bool

        // 0x1ce01d10c
        init(trackSectionIndex: Int, trackSectionTitle: String, showsWaveform: Bool, formattedMaxTime: String, trailingContent: A) {
            self.trackSectionIndex = trackSectionIndex
            self.trackSectionTitle = trackSectionTitle
            self.showsWaveform = showsWaveform
            self.formattedMaxTime = formattedMaxTime
            self.trailingContent = trailingContent
            _isTextAccessibilitySize = Environment(\.dynamicTypeSize.isAccessibilitySize)   // 0x1ce1fe5b0
        }

        // 0x1cdfdd6b0
        var body: some View { fn_1cdfdcaac() }

        // 0x1cdfdcaac
        func fn_1cdfdcaac() -> some View {
            Group { fn_1cdfdcfc4(trackSectionIndex + 1, showsWaveform, trackSectionTitle) }   // 0x1cdfdfc9c, 0x1d014bf50
                .padding(EdgeInsets(top: 10, leading: 0, bottom: 10, trailing: 0))   // 0x1d014b9f0
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)   // 0x1e0107498, 0x1d013d450, 0x1d014b260
        }

        // 0x1cdfdcfc4
        @ViewBuilder
        func fn_1cdfdcfc4(_ number: Int, _ showsWaveform: Bool, _ title: String) -> some View {
            if isTextAccessibilitySize {   // 0x1cdedae08
                AccessibleContentLayout(ordinal: OrdinalView(number: number, showsWaveform: showsWaveform),
                                        title: TitleView(text: title),
                                        trailingContent: trailingContent)   // 0x1cdfdd474
            } else {
                DefaultContentLayout(ordinal: OrdinalView(number: number, showsWaveform: showsWaveform),
                                     title: TitleView(text: title),
                                     trailingContent: trailingContent,
                                     formattedMaxTime: formattedMaxTime)   // 0x1cdfdd584
            }
        }

        // 0x1ce23d5d4
        struct DefaultContentLayout<B: View, C: View>: View {
            let ordinal: B
            let title: C
            let trailingContent: A
            let formattedMaxTime: String

            // 0x1cdfdec50
            var body: some View { fn_1cdfddec4() }

            // 0x1cdfddec4
            func fn_1cdfddec4() -> some View {
                HStack(alignment: .firstTextBaseline, spacing: nil) {   // 0x1d0149600, 0x1d014c1b0
                    fn_1cdfde138()   // 0x1cdfe0e54
                }
            }

            // 0x1cdfde138
            @ViewBuilder
            func fn_1cdfde138() -> some View {
                ordinal
                title
                Spacer(minLength: nil)
                ZStack(alignment: .trailing) {   // 0x1d014c750, 0x1d014c2f0
                    fn_1cdfde8f0()   // 0x1cdfe0ef8
                }
                .font(.subheadline)   // 0x1d014a830, 0x1d014b840
                .fixedSize(horizontal: true, vertical: false)   // 0x1d014baf0
            }

            // 0x1cdfde8f0
            @ViewBuilder
            func fn_1cdfde8f0() -> some View {
                Text(formattedMaxTime)   // 0x1d014ace0
                    .monospacedDigit()   // 0x1d014ab80
                    .hidden()
                trailingContent
                    .fn_1cdee9428("trackSectionButtonValue", attributes: [])   // 0x1e0169448, 0x1cdee9428
            }
        }

        // 0x1ce23d718
        struct AccessibleContentLayout<B: View, C: View>: View {
            let ordinal: B
            let title: C
            let trailingContent: A

            // 0x1cdfdf5ac
            var body: some View { fn_1cdfdec54() }

            // 0x1cdfdec54
            func fn_1cdfdec54() -> some View {
                VStack(alignment: .center, spacing: nil) {   // 0x1d0149970, 0x1d014c2d0
                    fn_1cdfdeebc()   // 0x1cdfe0e24
                }
                .padding(.leading, 8)   // 0x1d014a7a0, 0x1d014ba00
            }

            // 0x1cdfdeebc
            @ViewBuilder
            func fn_1cdfdeebc() -> some View {
                HStack(alignment: .center, spacing: nil) {   // 0x1d0149640, 0x1d014c1b0
                    fn_1cdfdf2e4()   // 0x1cdfe0e3c
                }
                title
            }

            // 0x1cdfdf2e4
            @ViewBuilder
            func fn_1cdfdf2e4() -> some View {
                ordinal
                Spacer(minLength: nil)
                trailingContent
            }
        }

        // 0x1ce23d648
        struct TitleView: View {
            let text: String

            // 0x1cdfddeb4
            var body: some View { fn_1cdfddacc() }

            // 0x1cdfddacc
            func fn_1cdfddacc() -> some View {
                Text(text)   // 0x1d014ace0
                    .font(.body)   // 0x1d014a8b0, 0x1d014ac10
                    .frame(maxWidth: .infinity, alignment: .leading)   // 0x1d014c740, 0x1d0148e60
                    .multilineTextAlignment(.leading)   // 0x1ce1f81f8
                    .lineLimit(3)   // 0x1ce1f8230
                    .modifier(MCUI.AutomationModifier(identifier: "trackSectionButtonLabel", attributes: []))   // 0x1e0169448, 0x1ce1f81c8
            }
        }

        // 0x1ce23d6a4
        struct OrdinalView: View {
            let number: Int
            let showsWaveform: Bool
            @Environment(\.dynamicTypeSize.isAccessibilitySize) var isTextAccessibilitySize: Bool

            init(number: Int, showsWaveform: Bool) {
                self.number = number
                self.showsWaveform = showsWaveform
                _isTextAccessibilitySize = Environment(\.dynamicTypeSize.isAccessibilitySize)   // 0x1ce1f7e50
            }

            // 0x1cdfddab0
            var body: some View { fn_1cdfdd6d0() }

            // 0x1cdfdd6d0
            func fn_1cdfdd6d0() -> some View {
                Text(verbatim: number.description)   // 0x1d013eb60
                    .opacity(showsWaveform ? 0 : 1)
                    .overlay(alignment: .center) { fn_1cdfdd9c0(showsWaveform) }   // 0x1d014c730, 0x1cdfdd9c0
                    .frame(width: isTextAccessibilitySize ? nil : 27, height: nil, alignment: .leading)   // 0x1cdedae08, 0x1d014c740, 0x1d01483e0
                    .fontWeight(isTextAccessibilitySize ? .bold : .regular)   // 0x1cdedae08, 0x1d014a8f0, 0x1d014a930, 0x1d014aee0
                    .animation(nil, value: showsWaveform)
                    .modifier(MCUI.AutomationModifier(identifier: "trackSectionButtonIndex", attributes: []))   // 0x1e0169448, 0x1ce1f81c8
            }

            // 0x1cdfdd9c0
            func fn_1cdfdd9c0(_ showsWaveform: Bool) -> MCUI.TrackSectionsWaveform? {
                showsWaveform ? MCUI.TrackSectionsWaveform() : nil
            }
        }
    }

    // 0x1ce23d7ec
    struct TrackSectionsWaveform: View {
        @EnvironmentObject var routeObserver: MCUI.NowPlayingRouteObserver
        @Environment(MCUI.NPVM.TimeControl.self) var timeControl

        // 0x1cdfdd9c0
        init() {
            _routeObserver = EnvironmentObject()   // 0x1cded7d00, 0x1d0148f80
            _timeControl = Environment(MCUI.NPVM.TimeControl.self)   // 0x1cdeee720, 0x1d0148150
        }

        // 0x1cdfdf81c
        var body: some View { fn_1cdfdf750() }

        // 0x1cdfdf750
        func fn_1cdfdf750() -> some View {
            MCUI.WaveformView(state: fn_1cdfdf5b0())
                .modifier(MCUI.WaveformColorPaletteModifier(colorPalette: MCUI.WaveformColorPalette(playingColor: .primary, pausedColor: .primary,
                                                                                                    bufferingColorMin: .primary, bufferingColorMax: .primary)))   // 0x1d014be80
        }

        // 0x1cdfdf5b0
        func fn_1cdfdf5b0() -> MCUI.WaveformState {
            guard let snapshot = timeControl.snapshot, snapshot.rate != 0 else { return .paused }   // 0x1cdfff134, 0x1ce1f83b0
            guard let route = routeObserver.route else { return .playing(.unavailable) }   // 0x1ce1f83d8
            return fn_1ce10f25c(route) ? .playing(.unavailable) : .playing(.live)
        }

        // 0x1ce10f25c
        func fn_1ce10f25c(_ route: MPAVRoute) -> Bool {
            guard let endpointRoute = route as? MPAVEndpointRoute else { return false }
            guard let outputDevices = endpointRoute.endpointObject!.outputDevices else { return false }
            for device in outputDevices {
                if !device.isLocalDevice || device.deviceType == 1 || device.deviceType == 3 { return true }
                if device.deviceSubtype == 14 { return true }
            }
            return false
        }
    }

    // 0x1ce23d544
    struct NowPlayingTrackSectionRowForegroundStyle: ShapeStyle {
        // 0x1ce23d76c
        enum Position: Hashable {
            case beforeCurrentTrackSection
            case currentTrackSection
            case afterCurrentTrackSection
        }

        let position: Position

        // 0x1cdfdfc34
        func resolve(in environment: EnvironmentValues) -> AnyShapeStyle { fn_1cdfdf82c(environment) }

        // 0x1cdfdf82c
        func fn_1cdfdf82c(_ environment: EnvironmentValues) -> AnyShapeStyle {
            switch position {
            case .currentTrackSection:
                return AnyShapeStyle(Color.primary)   // 0x1d014be80, 0x1d01483f0
            case .beforeCurrentTrackSection:
                if environment.colorSchemeContrast == .standard {   // 0x1d0169740, 0x1e0108590, 0x1d0177d20
                    return AnyShapeStyle(global_1e6378268.blendMode(.plusLighter))   // 0x1cdfe7f64, 0x1e010b4f8, 0x1d01483f0
                }
                return AnyShapeStyle(Color.primary.tertiary)   // 0x1d014be80, 0x1d01483f0
            case .afterCurrentTrackSection:
                if environment.colorSchemeContrast == .standard {   // 0x1d0169740, 0x1e0108590, 0x1d0177d20
                    return AnyShapeStyle(global_1e6378260.blendMode(.plusLighter))   // 0x1cdfe7f50, 0x1e010b4f8, 0x1d01483f0
                }
                return AnyShapeStyle(Color.primary.secondary)   // 0x1d014be80, 0x1d01483f0
            }
        }
    }

    // 0x1ce23c640
    struct MCUIText: View {
        let key: LocalizedStringKey
        let comment: StaticString

        // 0x1cdfbfe84
        var body: some View {
            Text(key, tableName: nil, bundle: .mediaCoreUI, comment: comment)   // 0x1cdeb16c0, 0x1d014acb0
        }
    }

    // 0x1ce23fc6c
    struct InactiveTrackSectionTimeRemainingText: View {
        let durationFormatted: String?
        let axDurationFormatted: String
        let trackSectionDuration: Double

        // 0x1ce01e068
        var body: some View { fn_1ce01dc64() }

        // 0x1ce01dc64
        @ViewBuilder
        func fn_1ce01dc64() -> some View {
            if trackSectionDuration < 60 {
                MCUI.MCUIText(key: "<1m", comment: "Duration for an audio or video chapter of less than one minute.")   // 0x1d0149780
                    .accessibilityLabel(String(localized: "Less than one minute", bundle: .mediaCoreUI, locale: .current,
                                               comment: "Duration for an audio or video chapter of less than one minute."))   // 0x1d013d470, 0x1cdeb16c0, 0x1d013c960, 0x1d015f380, 0x1d014b430
            } else if let durationFormatted {
                Text(durationFormatted)   // 0x1d014ace0
                    .accessibilityLabel(Text(axDurationFormatted))   // 0x1d014ace0, 0x1d014aba0
            }
        }
    }

    // 0x1ce23fc90
    struct ActiveTrackSectionTimeRemainingText: View {
        let timeRemaining: Double

        // 0x1ce01db4c
        var body: some View {
            Text(MCUI.global_1e7906168.string(fromSeconds: timeRemaining))   // 0x1e7906160, 0x1d00e5440, 0x1d014ace0
                .monospacedDigit()   // 0x1d014ab80
        }
    }

    // 0x1ce0214c0
    nonisolated(unsafe) static let global_1e7906168: AVTimeFormatter = { let f = AVTimeFormatter(); f.setStyle(2); return f }()
}
#endif
