import SwiftUI

#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
extension MCUI {
    // 0x1ce243020
    struct NowPlayingQueueSection<A: View, B: View>: View {
        let content: A
        let header: B
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics   // 0x1ce204dc0
        @Environment(\.dynamicTypeSize.isAccessibilitySize) var isTextAccessibilitySize: Bool   // 0x1ce204808, 0x1ce088b30, 0x1ce088c88

        // 0x1ce08aeb4
        init(@ViewBuilder content: () -> A, @ViewBuilder header: () -> B) {
            self.init(content: content(), header: header())   // 0x1ce08af7c, 0x1ce08af8c, 0x1ce08ab5c
        }

        // 0x1ce08ab5c
        init(content: A, header: B) {
            self.content = content
            self.header = header
            _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce204dc0
            _isTextAccessibilitySize = Environment(\.dynamicTypeSize.isAccessibilitySize)   // 0x1ce204808
        }

        // 0x1ce08ac50, 0x1ce088cb8
        var body: some View {
            let layout = deviceMetrics.layout!   // 0x1cdec2854
            let isText = isTextAccessibilitySize   // 0x1cdedae08
            let headerInContent = (layout == .compact || layout == .compactLandscape) && isText   // 0x1ce088e18
            return SwiftUI.Group(subviews: header) { subviews in   // 0x1ce089938, 0x1d016d0b0
                fn_1ce0892fc(subviews, headerInContent)
            }
        }

        // 0x1ce0892fc
        func fn_1ce0892fc(_ subviews: SubviewsCollection, _ headerInContent: Bool) -> some View {
            let hasHeader = !subviews.isEmpty   // 0x1d013de10, 0x1d013dec0
            return Section {   // 0x1ce08f6bc, 0x1d014c490
                fn_1ce089a64(hasHeader, headerInContent)   // 0x1ce08fbf4
            } header: {
                fn_1ce089f1c(hasHeader, headerInContent)   // 0x1ce08fc0c
            }
            .modifier(MCUI.ListRowStyleModifier())   // 0x1ce204e00, 0x1d014ba30
        }

        // 0x1ce089a64
        @ViewBuilder
        func fn_1ce089a64(_ hasHeader: Bool, _ headerInContent: Bool) -> some View {
            if hasHeader && headerInContent {   // 0x1ce089cd8, 0x1ce089cdc
                header
                    .accessibilityAddTraits(.isHeader)   // 0x1d01498a0, 0x1d014b6a0
            }
            content
                .fn_1cdee9428("queueItem", attributes: [])   // 0x1e0169448, 0x1cdee9428
            // 0x1cdec023c
        }

        // 0x1ce089f1c
        @ViewBuilder
        func fn_1ce089f1c(_ hasHeader: Bool, _ headerInContent: Bool) -> some View {
            if hasHeader {   // 0x1ce08a4ec
                if !headerInContent {   // 0x1ce08a4f8
                    let leading: CGFloat = {
                        switch deviceMetrics.layout {   // 0x1cdec2854
                        case nil: return 0   // 0x1ce08a5a8
                        case .compact?, .regular?: return deviceMetrics.layoutMargins.leading   // 0x1ce08a5ac, 0x1ce08aae4
                        case .compactLandscape?, .regularExtended?: return 16   // 0x1ce08a5bc
                        }
                    }()
                    let trailing: CGFloat = {
                        switch deviceMetrics.layout {   // 0x1cdec2854
                        case nil: return 0   // 0x1ce08a638
                        case .compact?, .regular?: return deviceMetrics.layoutMargins.leading   // 0x1ce08a640, 0x1ce08aaf0
                        case .compactLandscape?, .regularExtended?: return 16   // 0x1ce08a650
                        }
                    }()
                    header
                        .padding(.leading, leading)   // 0x1d014a7a0, 0x1d014ba00
                        .padding(.trailing, trailing)   // 0x1d014a7c0, 0x1d014ba00
                        .padding(.top, 12)   // 0x1d014a780, 0x1d014ba00
                        .padding(.bottom, 17)   // 0x1d014a790, 0x1d014ba00
                        .frame(maxWidth: .infinity, alignment: .leading)   // 0x1d014c740, 0x1d014b900
                        .background(alignment: .center) {   // 0x1d014c730, 0x1ce0bae68, 0x1d014aea0
                            MCUI.NowPlayingContrastSensitiveBackdrop()   // 0x1ce08aafc
                        }
                        .accessibilityAddTraits(.isHeader)   // 0x1d01498a0, 0x1d014b6a0
                }
            } else {
                TopFadeView()   // 0x1ce08a504
            }
            // 0x1cdecc424
        }

        // 0x1ce243214
        struct TopFadeView: View {
            // 0x1ce08aea4, 0x1ce08ac54
            var body: some View {
                MCUI.NowPlayingContrastSensitiveBackdrop()   // 0x1ce204c48
                    .frame(height: 12)   // 0x1d014c730, 0x1d01483e0
                    .mask(alignment: .top) {   // 0x1d014c710
                        LinearGradient(
                            gradient: Gradient(stops: [   // 0x1d014c580
                                Gradient.Stop(color: .black, location: 0),   // 0x1d014bdf0, 0x1d014c570
                                Gradient.Stop(color: .black, location: 0.25),   // 0x1d014bdf0, 0x1d014c570
                                Gradient.Stop(color: .clear, location: 1),   // 0x1d014be10, 0x1d014c570
                            ]),
                            startPoint: .top,   // 0x1d014c960
                            endPoint: .bottom   // 0x1d014c970
                        )   // 0x1d0148760
                    }
                    .allowsHitTesting(false)   // 0x1ce08ae50
                    .accessibilityHidden(true)   // 0x1ce08f1e4, 0x1d014b560
            }
        }
    }
}

extension MCUI.NowPlayingQueueSection where B == EmptyView {
    // 0x1ce08afd0
    init(@ViewBuilder content: () -> A) {
        self.init(content: content(), header: EmptyView())   // 0x1ce08b040, 0x1ce08ab5c
    }
}

extension MCUI.NowPlayingQueueSection {
    // 0x1ce08b080
    init<Data: RandomAccessCollection, Row: View & Equatable>(
        _ data: Data,
        @ViewBuilder rowContent: @escaping (Data.Element) -> Row,
        @ViewBuilder header: () -> B
    ) where A == ForEach<Data, Data.Element.ID, EquatableView<Row>>, Data.Element: Identifiable {
        let forEach = ForEach(data) { element in   // 0x1ce088c1c, 0x1d014c440
            rowContent(element)   // 0x1ce08b4bc, 0x1ce08b3cc
                .equatable()   // 0x1d0178210
        }
        self.init(content: forEach, header: header())   // 0x1ce08b328, 0x1ce08ab5c
    }
}

// 0x1ce22ad9f
extension MCUI.NowPlayingQueueSection: @MainActor DynamicViewContent where A: DynamicViewContent {
    // 0x1ce08b504, 0x1ce08b4fc
    var data: some Collection {
        content.data   // 0x1d0177ce0
    }
}
#endif
