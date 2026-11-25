import SwiftUI
import Observation
import os

#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
extension MCUI {
    // 0x1ce247a78
    @Observable final class NowPlayingHostedContentToggleButton<Label: View> {
        // 0x1ce123da0
        let id: NowPlayingButtonID
        // 0x1ce123dbc
        let hostedContentID: NPVM.NowPlayingHostedContentID
        var isEnabled: Bool
        let label: Label

        // 0x1ce12414c, 0x1cdec7b7c
        init(_ id: NowPlayingButtonID, presenting hostedContentID: NPVM.NowPlayingHostedContentID, label: () -> Label) {
            self.id = id
            self.hostedContentID = hostedContentID
            self.isEnabled = true
            self.label = label()
        }

        // 0x1ce124664, 0x1cdec2a44
        @MainActor var content: some View {
            ToggleButton(hostedContentID: hostedContentID, label: label, isEnabled: isEnabled)   // 0x1cdee9334, 0x1cdec263c
        }
    }

    // 0x1ce247b44
    struct _NowPlayingHostedContentToggleButtonTitleIconContent<Icon: View>: View {
        let title: String
        let icon: Icon

        // 0x1ce124688
        var body: some View {
            SwiftUI.Label {
                Text(title)   // 0x1ce1246fc
            } icon: {
                icon
            }
        }
    }

    // 0x1ce247cac
    struct ToggleButton<A: View>: View {
        @Environment(\.mcuiContentActiveTransition) var activeTransition   // 0x1ce20e5c8
        @Environment(NPVM.HostedContent.self) var hostedContent   // 0x1cdeb1300, 0x1d0148150
        @Environment(\.layout) var layout   // 0x1ce20e670
        let hostedContentID: NPVM.NowPlayingHostedContentID
        let label: A
        let isEnabled: Bool

        // 0x1cdec263c
        init(hostedContentID: NPVM.NowPlayingHostedContentID, label: A, isEnabled: Bool) {
            self.hostedContentID = hostedContentID
            self.label = label
            self.isEnabled = isEnabled
        }

        // 0x1ce125fd4, 0x1ce124768
        var body: some View {
            let isDisabled = hostedContent.selectedContent == hostedContentID ? false : !isEnabled   // 0x1ce12513c
            return Toggle(isOn: Binding(get: { fn_1ce125938() }, set: { fn_1ce125a54($0) })) {   // 0x1ce129b9c, 0x1ce129d40
                label   // 0x1ce129dd0
            }
            .toggleStyle(NowPlayingHostedContentToggleButtonStyle(hostedContentID: hostedContentID))
            .contentShape(Rectangle().inset(by: -10), eoFill: false)
            .hoverEffect(.automatic, isEnabled: true)
            .allowsHitTesting(activeTransition == nil)   // 0x1cded8b28
            .fn_1cdee9428("footerButton." + hostedContentID.id, attributes: [])
            .disabled(isDisabled)
            .opacity(isDisabled ? 0.4 : 1)   // 0x1ce1ed400
            .onChange(of: isEnabled, initial: true) { fn_1ce125e44() }   // 0x1ce129fa8
        }

        // 0x1ce125938
        func fn_1ce125938() -> Bool {
            hostedContent.selectedContent == hostedContentID
        }

        // 0x1ce125a54
        func fn_1ce125a54(_ newValue: Bool) {
            MCUI.nowPlayingLogger.log(level: .default, "\(newValue ? "Presenting" : "Dismissing") selected content (id=\(hostedContentID.id, privacy: .public)) because its toggle button was tapped")   // 0x1e79267a0
            hostedContent.select(content: newValue ? hostedContentID : nil, reason: .explicit, flag: true)   // 0x1cdff8f38
        }

        // 0x1ce125e44
        func fn_1ce125e44() {
            hostedContent.contentAvailability[hostedContentID] = isEnabled   // 0x1ce20e620, 0x1ce128828, 0x1cdff7b34
        }
    }

    // 0x1ce247b80
    struct NowPlayingHostedContentToggleButtonStyle: ToggleStyle {
        let hostedContentID: NPVM.NowPlayingHostedContentID
        @Environment(\.mcuiContentActiveTransition) var activeTransition   // 0x1ce20e5c8
        @Environment(\.colorSchemeContrast) var contrast   // 0x1ce20e5f0
        @Environment(NPVM.Metrics.self) var metrics   // 0x1cdeeea00, 0x1d0148150

        init(hostedContentID: NPVM.NowPlayingHostedContentID) {
            self.hostedContentID = hostedContentID
        }

        // 0x1ce126e7c, 0x1ce125fd8
        func makeBody(configuration: Configuration) -> some View {
            Button {
                fn_1ce1264f4(configuration)   // 0x1ce128e78
            } label: {
                DefaultLabel(configuration: configuration)   // 0x1ce128f44, 0x1ce126748
            }
            .buttonStyle(BorderlessButtonStyle())
            .accessibilityShowsLargeContentViewer()
        }

        // 0x1ce1264f4
        func fn_1ce1264f4(_ configuration: Configuration) {
            guard activeTransition == nil else { return }   // 0x1cded8b28
            configuration.$isOn.wrappedValue.toggle()
            fn_1ce12665c(metrics, !configuration.isOn)   // 0x1ce001bd0
        }

        // 0x1ce12665c
        func fn_1ce12665c(_ metrics: NPVM.Metrics, _ value: Bool) {
            metrics.hostedContentToggleButton.handlers[hostedContentID]?[.toggle]?(value)   // 0x1cded3bf0, 0x1cded42cc
        }

        // 0x1ce247d14
        struct DefaultLabel: View {
            let configuration: ToggleStyleConfiguration
            @Environment(\.styleHostedContentToggleButtonAsToggle) var styleAsToggle   // 0x1ce20e648

            // 0x1ce126d40
            var body: some View {
                let isOn = styleAsToggle ? configuration.isOn : false   // 0x1cdedae08
                return ZStack(alignment: .center) {
                    fn_1ce1267c4(isOn)
                }
                .compositingGroup()
                .aspectRatio(1, contentMode: .fit)
                .animation(nil, value: isOn)
            }

            // 0x1ce1267c4
            @ViewBuilder
            func fn_1ce1267c4(_ isOn: Bool) -> some View {
                Circle()
                    .opacity(isOn ? 1 : 0)
                configuration.label
                    .foregroundStyle(isOn ? AnyShapeStyle(Color.black) : AnyShapeStyle(HierarchicalShapeStyle.primary))
                    .blendMode(isOn ? .destinationOut : .normal)   // 0x1e010b508, 0x1e010b530
                    .environment(\.hostedContentToggleConfiguration, styleAsToggle ? configuration : nil)   // 0x1ce20e558
            }
        }
    }

    // 0x1ce247cf0
    struct HostedContentToggleConfigurationKey: EnvironmentKey {
        // 0x1ce126f18, 0x1ce126e80
        static var defaultValue: ToggleStyleConfiguration? { nil }
    }
}

extension MCUI.NowPlayingHostedContentToggleButton {
    // 0x1ce1241b4, 0x1ce124234
    convenience init<Icon: View>(_ id: MCUI.NowPlayingButtonID, presenting hostedContentID: MCUI.NPVM.NowPlayingHostedContentID, title: String, icon: () -> Icon) where Label == MCUI._NowPlayingHostedContentToggleButtonTitleIconContent<Icon> {
        let label = MCUI._NowPlayingHostedContentToggleButtonTitleIconContent(title: title, icon: icon())   // 0x1ce129578
        self.init(id, presenting: hostedContentID) { label }
    }
}

extension EnvironmentValues {
    // 0x1ce127130, 0x1ce12747c
    var hostedContentToggleConfiguration: ToggleStyleConfiguration? {
        get { self[MCUI.HostedContentToggleConfigurationKey.self] }
        set { self[MCUI.HostedContentToggleConfigurationKey.self] = newValue }
    }
}
#endif
