import SwiftUI
import SwiftUIPrivate

#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
extension MCUI {
    // 0x1ce2432c4, 0x1ce090338
    struct NowPlayingQueue<A: View>: View {
        let allowsReordering: Bool
        let content: A
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics
        @EnvironmentObject var lifecycle: MCUI.NPVM.Lifecycle   // 0x1ce092d5c, 0x1d0148f60
        @Environment(\.dynamicTypeSize.isAccessibilitySize) var isTextAccessibilitySize: Bool

        // 0x1ce09023c
        init(allowsReordering: Bool, @ViewBuilder content: () -> A) {
            _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce090284, 0x1d013fd80
            _lifecycle = EnvironmentObject()   // 0x1cdee9f48, 0x1ce0930d4, 0x1d0148f80
            _isTextAccessibilitySize = Environment(\.dynamicTypeSize.isAccessibilitySize)   // 0x1ce0902f8, 0x1d013fd80
            self.allowsReordering = allowsReordering   // 0x1ce09030c
            self.content = content()   // 0x1ce09031c
        }

        // 0x1ce090350
        init(@ViewBuilder content: () -> A) {
            self.init(allowsReordering: true, content: content)   // 0x1ce090360
        }

        // 0x1ce090368
        var body: some View {
            ScrollViewReader { proxy in   // 0x1ce090a08
                fn_1ce090a34(proxy)   // 0x1ce092568
            }
        }

        // 0x1ce090a34
        func fn_1ce090a34(_ proxy: ScrollViewProxy) -> some View {
            let listLeading: CGFloat   // 0x1ce091bc8
            switch deviceMetrics.layout {
            case nil:
                listLeading = 0   // 0x1ce091bd8
            case .compact?, .regular?:
                listLeading = deviceMetrics.layoutMargins.leading   // 0x1ce091bdc
            case .compactLandscape?, .regularExtended?:
                listLeading = 16   // 0x1ce091bec
            }
            let listTrailing: CGFloat   // 0x1ce091c6c
            switch deviceMetrics.layout {
            case nil:
                listTrailing = 0   // 0x1ce091b54
            case .compact?:
                listTrailing = allowsReordering ? 13.5 : deviceMetrics.layoutMargins.trailing   // 0x1ce091c9c, 0x1ce091cb4
            case .compactLandscape?, .regularExtended?:
                listTrailing = allowsReordering ? 0 : 16   // 0x1ce091ca8, 0x1ce091cb4
            case .regular?:
                listTrailing = allowsReordering ? deviceMetrics.layoutMargins.trailing - 16 : deviceMetrics.layoutMargins.trailing   // 0x1ce091d14, 0x1ce091d1c
            }
            let paddingLeading: CGFloat = deviceMetrics.layout == .regularExtended ? -16 : (deviceMetrics.layout == .compactLandscape ? -16 : 0)   // 0x1ce091f4c, 0x1ce091fa8, 0x1ce091fc8
            let paddingTrailing: CGFloat = deviceMetrics.layout == .regularExtended ? -13.5 : (deviceMetrics.layout == .compactLandscape ? -13.5 : 0)   // 0x1ce09203c, 0x1ce092084, 0x1ce0920a4
            let layout = deviceMetrics.layout!   // 0x1ce092118, 0x1ce092124
            let paddingTop: CGFloat = (layout == .compact || layout == .compactLandscape) && isTextAccessibilitySize ? 12 : 0   // 0x1cdedae08, 0x1ce092144, 0x1ce092150
            return List { content }   // 0x1ce091a0c, 0x1ce092ce4
                .contentMargins(.bottom, 64, for: .scrollContent)   // 0x1ce091a10, 0x1ce091a20, 0x1ce091a48
                .contentMargins(.bottom, 64, for: .scrollIndicators)   // 0x1ce091a84, 0x1ce091a90, 0x1ce091ab8
                .environment(\.defaultMinListRowHeight, 0)   // 0x1ce091b00, 0x1ce091b28
                .listPadding(.vertical, 0)   // 0x1ce091b50, 0x1ce091b6c
                .listPadding(.leading, listLeading)   // 0x1ce091b8c, 0x1ce091c18
                .listPadding(.trailing, listTrailing)   // 0x1ce091c38, 0x1ce091cd4
                .listReorderControlVisibility(allowsReordering ? .always : .never)   // 0x1ce091d00, 0x1ce091d9c, 0x1ce091dbc
                .contentMargins(.top, 12, for: .scrollIndicators)   // 0x1ce091df8, 0x1ce091e08, 0x1ce091e34
                .listStyle(PlainListStyle())   // 0x1ce091e70, 0x1ce091ea0
                .scrollContentBackground(.hidden)   // 0x1ce091ee4, 0x1ce091ef8
                .padding(.leading, paddingLeading)   // 0x1ce091f18, 0x1ce091fe8
                .padding(.trailing, paddingTrailing)   // 0x1ce092008, 0x1ce0920c4
                .padding(.top, paddingTop)   // 0x1ce0920e4, 0x1ce092174
                .environment(\.defaultMinListHeaderHeight, 0)   // 0x1ce09219c, 0x1ce0921c8
                .fn_1cdee9428("queue", attributes: [])   // 0x1ce0921f4, 0x1e0169448, 0x1cdee9428
                .onChange(of: lifecycle.transitionPhase, initial: false) {   // 0x1ce092240, 0x1ce092250, 0x1d0143930, 0x1ce0923e0
                    fn_1ce092604(proxy)   // 0x1ce092f98
                }
                .overlay(alignment: .bottom) {   // 0x1ce092404, 0x1ce092484
                    MCUI.GradientBottomMask()   // 0x1ce0926fc, 0x1ce0b9ff4, 0x1d0148f80
                }
                .scrollEdgeEffectHidden(true, for: .all)   // 0x1ce0924a4, 0x1ce092520
        }

        // 0x1ce092604
        func fn_1ce092604(_ proxy: ScrollViewProxy) {
            if lifecycle.transitionPhase == .expanding {   // 0x1ce092638, 0x1d0143930, 0x1ce0926b8
                proxy.scrollTo(rect: .zero, anchor: .top)   // 0x1d014c960, 0x1ce0926c8, 0x1d0177b60
            }
        }
    }
}
#endif
