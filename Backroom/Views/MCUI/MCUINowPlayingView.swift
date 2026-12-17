// 0x1ce24a558, 0x1ce24a538, 0x1ce24a648, 0x1ce24a628
// 0x1ce24a454, 0x1ce24a648
// 0x1ce24a498, 0x1ce24a4b4, 0x1ce24a4f8, 0x1ce24a51c
// 0x1ce24a558, 0x1ce24a594, 0x1ce24a60c, 0x1ce24a648
// 0x1ce176650, 0x1ce176f2c
// 0x1ce176650, 0x1ce176aec, 0x1ce176ca8
// 0x1ce176cbc, 0x1ce176d4c, 0x1ce176ec8, 0x1ce176f2c
// 0x1ce2488c4
// 0x1ce249a20, 0x1ce23e388
// 0x1ce23e0cc
// 0x1ce2499d0, 0x1ce2385f0
// 0x1ce23e3a4, 0x1ce2384c0, 0x1ce249a20
import SwiftUI
import Combine
import os
import _AppIntents_SwiftUI
#if MCUI_APPLE_INTERNAL
import SwiftUIPrivate
#endif

// 0x1ce18fac8

// 0x1ce24a454

// 0x1ce24a454
// 0x1ce24a4f8
// 0x1cdec7cd0, 0x1cdec7cd4
// 0x1cdec7cd0, 0x1cdeb753c, 0x1cdeb8440, 0x1cdedf9d4
// 0x1cdeb753c
// 0x1cdeb0b54
// 0x1cdeb08f4
// 0x1d0143930
// 0x1cded7934
// 0x1ce177ee8
// 0x1cdebcc50

extension MCUI {
    // 0x1ce23ecd4
    struct TouchDownDetectionView: UIViewRepresentable {
        let action: (CGPoint) -> Void

        // 0x1ce00be2c
        func makeUIView(context: Context) -> PassthroughView {
            let view = PassthroughView(action: action)
            view.backgroundColor = UIColor.clear
            return view
        }

        // 0x1ce00bee8
        func updateUIView(_ uiView: PassthroughView, context: Context) {
            uiView.action = action
        }

        // 0x1ce23ec78
        final class PassthroughView: UIView {
            var action: (CGPoint) -> Void

            init(action: @escaping (CGPoint) -> Void) {
                self.action = action
                super.init(frame: CGRect.zero)
            }

            // 0x1ce00bbec
            required init?(coder: NSCoder) {
                fatalError("init(coder:) has not been implemented")
            }

            // 0x1ce00bc48, 0x1ce00bd10
            override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
                guard let event else { return nil }
                guard event.type == .touches, !UIViewIgnoresTouchEvents(self) else { return nil }
                let view = super.hitTest(point, with: event)
                guard let view, view === self else { return view }
                action(point)
                return nil
            }
        }
    }
}

#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
extension MCUI.NowPlayingView {
    // 0x1ce24bc68
    struct VideoView: View {
        let treatment: MCUI.NPVM.NowPlayingMPCVideoOutputArtworkTreatment

        // 0x1ce19d48c
        var body: some View { fn_1ce19cf9c() }

        // 0x1ce19cf9c
        @ViewBuilder func fn_1ce19cf9c() -> some View {
            switch treatment.videoSource {   // 0x1d013fcf0
            case .videoOutput(let videoOutput):
                MPCVideoOutputView(videoOutput: videoOutput)   // 0x1ce19d268
            case .media(let item):
                MediaItemView(item: item)   // 0x1cdfcef04, 0x1ce19d30c
            }
        }
    }
}

extension MCUI {
    // 0x1ce243c30
    struct VideoPlayerStyleModifier: ViewModifier {
        @Environment(\.mcuiActiveArtworkPlacement) var activeArtworkPlacement
        @Environment(\.pixelLength) var pixelLength

        // 0x1ce0ac984
        func body(content: Content) -> some View { fn_1ce0ac664(content) }

        // 0x1ce0ac664
        func fn_1ce0ac664(_ content: Content) -> some View {
            content
                .modifier(ArtworkMacHoverEffect())   // 0x1cdebcbf0, 0x1d0148150
                .modifier(ArtworkClipShape())   // 0x1ce1fb0d0
                .modifier(ArtworkInnerStrokeModifier(shapeStyle: Color.black.opacity(activeArtworkPlacement == .default ? 0 : 0.08),   // 0x1d014bdf0, 0x1cdece438, 0x1ce1f9190, 0x1d014be70
                                                     lineWidth: innerStrokeWidth))   // 0x1cdee8fe4
        }

        var innerStrokeWidth: CGFloat {
            switch activeArtworkPlacement {   // 0x1cdece438
            case .default: return pixelLength   // 0x1cdee2a98
            case .background, .metadata: return 0
            case .header, .miniPlayer: return 0.5
            }
        }
    }
}
#endif
// 0x1cdeb8458, 0x1cdeb8494
// 0x1cdeb84d0, 0x1cdecd224
// 0x1cdeb8514, 0x1cdeb8530
// 0x1cdeb8580, 0x1cdeb85a8, 0x1cded78c8, 0x1cdee1c54
// 0x1ce213960
// 0x1cdeb85d8, 0x1ce213960, 0x1cdeb85e4, 0x1cdeb860c
// 0x1ce24a498
// 0x1cdeb7478
// 0x1ee6b7278, 0x1cdeb86f8
// 0x1cdee2480
// 0x1ce213990, 0x1cdeb873c, 0x1cdeb8794
// 0x1e7910f28, 0x1cdf257ac, 0x1cdeb8824
// 0x1ce213990
// 0x1ce177688, 0x1ce172340, 0x1ce173340
// 0x1ce172340
    // 0x1cdeb08f4
    // 0x1d0148ba0
    // 0x1d013e280
    // 0x1cdec1348
    // 0x1ce1723c8
    // 0x1d0148ba0
    // 0x1ce1723f4
    // 0x1d0148ba0
    // 0x1d013e280
    // 0x1cdedf9d4, 0x1ce17242c
    // 0x1d0148ba0
    // 0x1cded0214
    // 0x1ce17244c
    // 0x1d0148ba0
    // 0x1d014a620
    // 0x1d0148ba0
    // 0x1cdedff8c, 0x1ce172494
    // 0x1d013fe10
    // 0x1d0148e70
    // 0x1d0148ba0
    // 0x1cdeeed1c
    // 0x1d0148ba0
    // 0x1ce172510
    // 0x1d0148ba0
    // 0x1cdee33ec, 0x1ce172534
    // 0x1d0148ba0
    // 0x1d0148ba0
    // 0x1d0148ba0
    // 0x1d0148320
    // 0x1d0149bb0
    // 0x1cdedd2d4 // 0x1ce1725ac
    // 0x1ce1725c4
    // 0x1d0148ba0
    // 0x1d0148ba0
    // 0x1d0148ba0
    // 0x1d013e280
    // 0x1ce015d08
    // 0x1d0148ba0
    // 0x1d0148ba0
    // 0x1d0148ba0
    // 0x1cdedd648 // 0x1ce17265c
    // 0x1d0148ba0
    // 0x1d013e280
    // 0x1d013fde0
    // 0x1d0148ba0
    // 0x1ce17277c
    // 0x1d0148ba0
    // 0x1d0148ba0
    // 0x1cdeb0b54
    // 0x1d01480f0
    // 0x1cdeb0ba8, 0x1ce1729b0
    // 0x1d0148ba0
    // 0x1d0148ba0
    // 0x1d0148ba0
    // 0x1d013e280
    // 0x1d0148ba0
    // 0x1d0148ba0
    // 0x1d0148ba0
    // 0x1d013fe10
    // 0x1d0148e70
    // 0x1d0148ba0
    // 0x1d0148ba0
    // 0x1cdeb0ba8, 0x1ce172c0c
    // 0x1d0148ba0
    // 0x1d0148ba0
    // 0x1d0148320
    // 0x1d0149ba0
    // 0x1d013fdf0
    // 0x1d013faf0
    // 0x1d01498b0
    // 0x1d0149bb0
    // 0x1cdee94e4, 0x1ce173364
    // 0x1ce1734a0
    // 0x1ce1736b0
    // 0x1cdec023c
    // 0x1ce173f3c, 0x1ce173f64, 0x1d0140140, 0x1cdecc424
    // 0x1ce173fa0, 0x1d014be10, 0x1d0140140, 0x1cdecc424
    // 0x1ce173fdc, 0x1cdee1948
    // 0x1ce173fec, 0x1cded7934, 0x1ce174000, 0x1cded7ea4, 0x1ce17402c, 0x1cdec2854, 0x1ce174050
    // 0x1ce174064, 0x1cdeefc48, 0x1d013fab0, 0x1ce174078, 0x1cdebcad8
    // 0x1ce17409c, 0x1ce01039c
    // 0x1ce1740b0, 0x1cdeb7478, 0x1ce1740e8, 0x1e0106860, 0x1ce174104, 0x1cdeccfe0
    // 0x1d013fe10, 0x1ce174148, 0x1d016cde0, 0x1ce174160, 0x1ce174188
    // 0x1ce1741b8, 0x1cdebcc50, 0x1d013fe10, 0x1ce17420c, 0x1d014b960, 0x1ce174228
    // 0x1ce174240, 0x1cdedd46c, 0x1d013fd80, 0x1ce174294, 0x1ce177ee8, 0x1ce1742a4, 0x1d0143930
    // 0x1d013ffa0, 0x1d013faa0, 0x1ce1742f0, 0x1cdf257ac, 0x1d013ff90, 0x1ce1742fc, 0x1cdee33cc, 0x1ce174328
    // 0x1ce174340, 0x1cdebd834, 0x1ce174370, 0x1cdebcc50, 0x1d013fe10, 0x1ce1743a4, 0x1d014b560, 0x1ce1743c0
    // 0x1ce1743fc
    // 0x1ce17440c, 0x1ce0117ec, 0x1d013fe10, 0x1ce174448, 0x1ce138b08, 0x1ce174470
    // 0x1ce1744a4, 0x1ce177ee8, 0x1d013fe10, 0x1ce1744f8, 0x1d014b960, 0x1ce174514
    // 0x1ce174530, 0x1cdedd46c, 0x1d013fd80, 0x1ce174588, 0x1ce177ee8, 0x1ce174598, 0x1d0143930
    // 0x1d013ffa0, 0x1d013faa0, 0x1ce1745e0, 0x1cdf257ac, 0x1d013ff90, 0x1ce1745ec, 0x1cdee33cc, 0x1ce174618
    // 0x1ce174630, 0x1cdebd834, 0x1ce174660, 0x1cdebcc50, 0x1ce17467c, 0x1ce174694, 0x1d014b560, 0x1ce1746b0
    // 0x1ce1746c0, 0x1cdeb7478
    // 0x1ce1746e0, 0x1ce00bb60, 0x1ce1746f0, 0x1ce1746f8, 0x1cdedd648, 0x1ce17472c, 0x1ce174748, 0x1d014b2b0, 0x1ce17474c
    // 0x1ce174770, 0x1ce174798, 0x1ce1747a4
    // 0x1ce1747f8, 0x1ce174824, 0x1ce1748b4, 0x1ce1748d8, 0x1ce1748e4, 0x1ce174930, 0x1ce17495c
    // 0x1ce174970, 0x1cdedd2d4, 0x1ce174a24, 0x1ce174a50, 0x1ce174a60
    // 0x1ce174ac0, 0x1cdec023c
    // 0x1ce174b0c, 0x1ce174b2c, 0x1cdeefc2c, 0x1ce174b48, 0x1ce174b74, 0x1cdeee82c, 0x1ce174b88, 0x1cdeeef30
    // 0x1ce174bac, 0x1ce174bd0, 0x1ce174bf0, 0x1ce174c10, 0x1ce174c30
    // 0x1ce174c54, 0x1cdeee64c, 0x1ce174c6c, 0x1cdeee64c, 0x1ce174c80, 0x1cdeeef30
    // 0x1ce174c9c, 0x1ce174cb8, 0x1ce174cd0, 0x1ce174ce4, 0x1ce174d00
    // 0x1ce174d24, 0x1ce174d28, 0x1ce174d30, 0x1d0177d10
    // 0x1ce174d3c, 0x1ce174d40, 0x1ce174d48, 0x1d0177d10
// 0x1cded84cc, 0x1cdeb08f4, 0x1cdeb48f4, 0x1cded7934, 0x1cded7ea4, 0x1cdec2854, 0x1ce17351c, 0x1cdeefc48
// 0x1ce01039c, 0x1cdeb0588, 0x1d0143930, 0x1ce134cc8, 0x1cdedd1bc, 0x1ce177ee8, 0x1d013e4d0
// 0x1cdeb7a14
// 0x1ce015d08
// 0x1cdece438, 0x1cdee94e4, 0x1cdeb7478, 0x1d014a770, 0x1d014b960, 0x1cdedd1bc, 0x1cdec8c80, 0x1d013e4d0
// 0x1d0177b30, 0x1d014c730, 0x1d014aea0, 0x1d0177b20, 0x1ce1778cc
// 0x1cdeb7478, 0x1ce173374, 0x1ce173380, 0x1cdece438, 0x1ce173394, 0x1ce17339c
// 0x1cdeefc48
// 0x1ce173544
// 0x1cded84cc
// 0x1ce1733c8, 0x1ce1733d0, 0x1ce173428
// 0x1cded7934
// 0x1cdece54c
// 0x1ce173560, 0x1ce173568, 0x1ce1735ac
// 0x1ce17362c, 0x1ce173630, 0x4048800000000000, 0x1ce173640
// 0x1ce173640, 0x1ce173790
// 0x1ce173da4, 0x1ce173dbc, 0x1ce173e00, 0x1ce173e18, 0x1ce17420c, 0x1ce174148
// 0x1ce1744f8, 0x1ce1743a4, 0x1ce174694
// 0x1ce173a0c
// 0x1ce173544, 0x1cdeefc48, 0x1ce173670
// 0x1cdee94e4
// 0x1ce1736b0, 0x1ce173740, 0x1cdeb0588
// 0x1ce2139e8, 0x1ce173744, 0x1ce173fa0
// 0x1ce17377c, 0x1ce173790
// 0x1cdedd1bc
// 0x1ce1739b8, 0x1ce173930, 0x1ce173a1c
// 0x1ce173a4c, 0x1ce173ae4
// 0x1ce173b54, 0x1ce173b74, 0x1ce173c2c
// 0x1ce173ca0, 0x1ce173d1c, 0x1ce173d70, 0x1ce173dbc, 0x1ce173e18
// 0x1ce173660, 0x1ce173790, 0x1ce173e18, 0x1ce1739b8, 0x1ce173d70, 0x1ce173d1c
// 0x1ce173a1c, 0x1ce173ae4, 0x1ce173c2c, 0x1ce173dbc
// 0x1ce173fa0, 0x1ce174148, 0x1ce17420c, 0x1ce1743a4, 0x1ce174694, 0x1ce174748
// 0x1cdee1948, 0x1ce173fd8, 0x1ce173fa0
// 0x1ce174148
// 0x1cded7ea4
// 0x1cdec2854, 0x1ce174080
// 0x1cdeefc48
// 0x1cdeb7478, 0x1cdeccfe0, 0x1ce1740c0
// 0x1cdeb7478, 0x1cdece438, 0x1cdee33cc
// 0x1cdeefc48


// 0x1ce176d4c
// 0x1ce177fc0
// 0x1d01486a0

// 0x1ce177da8
func fn_1ce176f2c(_ lhs: AnyHashable?, _ rhs: AnyHashable?) -> Bool {
    MCUI.CurrentItemIDKey._valuesEqual(lhs, rhs)   // 0x1d01486a0
}

// 0x1ce176cbc
func fn_1ce176cbc(_ lhs: CGFloat?, _ rhs: CGFloat?) -> Bool {
    // 0x1ce177fc0
    MCUI.WindowAspectRatio._valuesEqual(lhs, rhs)   // 0x1d01486a0
}
extension MCUI {
    struct OptionalNamespaceKey: EnvironmentKey {   // 0x1ce24a498, 0x1ce233e83
        static var defaultValue: Namespace.ID? { nil }   // 0x1cdee2784, 0x1cdee2788
    }
    struct ActiveArtworkPlacementKey: EnvironmentKey {   // 0x1ce24a4f8, 0x1ce222b01
        static var defaultValue: ArtworkPlacement { .default }   // 0x1cdeef2a8
    }
    struct CurrentItemIDKey: EnvironmentKey {   // 0x1ce24a51c, 0x1ce222ae3
        nonisolated(unsafe) static let defaultValue: AnyHashable? = nil   // 0x1cdee7930, 0x1e790c010
    }
    struct WindowAspectRatio: EnvironmentKey {   // 0x1ce24a60c, 0x1ce21d021
        static var defaultValue: CGFloat? { nil }   // 0x1cdee2784
    }
}

extension EnvironmentValues {
    // 0x1ce213960, 0x1ce1fc470
    var mcuiOptionalNamespace: Namespace.ID? {
        get { self[MCUI.OptionalNamespaceKey.self] } set { self[MCUI.OptionalNamespaceKey.self] = newValue }
    }
    // 0x1ce1fc578
    var mcuiActiveArtworkPlacement: MCUI.ArtworkPlacement {
        get { self[MCUI.ActiveArtworkPlacementKey.self] } set { self[MCUI.ActiveArtworkPlacementKey.self] = newValue }
    }
    // 0x1ce1fc500
    var mcuiCurrentItemID: AnyHashable? {
        get { self[MCUI.CurrentItemIDKey.self] } set { self[MCUI.CurrentItemIDKey.self] = newValue }
    }
    var mcuiWindowAspectRatio: CGFloat? {
        get { self[MCUI.WindowAspectRatio.self] } set { self[MCUI.WindowAspectRatio.self] = newValue }
    }
}

extension MCUI {
    // 0x1ce24a594
    // 0x1ce234099, 0x1ce223139
    // 0x1ce176ca8

    // 0x1ce24a4b4
#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
    struct MiniPlayerSnapshotView<A: NowPlayingController>: View {
        @Namespace var namespace
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics
        var controller: A
        var routeObserver: NowPlayingRouteObserver
        var __presentation: LazyState<MCUI.NPVM.Presentation>

        // 0x1ce176650
        // 0x1ce17545c
        var body: some View {
            // 0x1ce1759d4, 0x1ce175a18
            VStack(alignment: .center, spacing: nil) {
                // 0x1ce177e24, 0x1ce175e78
                // 0x1ce175f24, 0x1ce175f40, 0x1ce175f98, 0x1ce175fd0, 0x1ce176010
                if let noticeSession = controller.viewModel.miniPlayerNotice.noticeSession {
                    // 0x1ce176048, 0x1ce176098
                    MiniPlayerNoticeView<A>(lookupID: noticeSession.lookupID)
                } else {
                    // 0x1ce17603c
                    MiniPlayerContentView<A>()
                }
                // 0x1ce176104, 0x1ce17619c, 0x1ce1761c0
                Spacer(minLength: nil)
            }
            // 0x1ce175a24, 0x1ce175a84
            .overlay(alignment: .center) {
                // 0x1ce177e30, 0x1ce176270
                // 0x1ce176318, 0x1ce176334, 0x1ce17638c, 0x1ce1763b4
                let displayedTreatment = controller.viewModel.artwork.displayedTreatment
                // 0x1ce1763d0, 0x1ce1763ec, 0x1ce176444, 0x1ce17648c, 0x1ce1764c4, 0x1ce1764dc
                if controller.viewModel.miniPlayerNotice.noticeSession == nil {
                    // 0x1ce1764f4, 0x1ce176524, 0x1ce176548, 0x1ce176558, 0x1ce17657c
                    ArtworkView<A>(isBackgroundArtworkSupported: false,
                                   geometryID: displayedTreatment.placements(for: deviceMetrics).contains(.background) ? .background : .primary)
                }
                // 0x1ce176584
                // 0x1ce1765ac
            }
            // 0x1ce175aa4
            // 0x1ce175ab0, 0x1ce175af8, 0x1ce175b3c
            .modifier(MiniPlayerDeviceMetricsModifier<A>(windowProperties: Environment(MCUI.NPVM.WindowProperties.self)))
            // 0x1ce175b90, 0x1ce175bdc
            .environment(__presentation.wrappedValue)
            // 0x1ce175c14, 0x1ce175c60
            .environment(\.mcuiActiveArtworkPlacement, .miniPlayer)
            // 0x1ce175c98, 0x1ce175ca0, 0x1ce175d2c
            .fn_1cdfbfa54(controller, routeObserver, NowPlayingViewControllerProxy<A>(), nil, nil, nil)
            // 0x1ce175d58, 0x1ce175d68, 0x1ce175dc8
            .environment(\.mcuiOptionalNamespace, namespace)
            // 0x1ce175e38
            .allowsHitTesting(false)
        }
    }
#endif

    // 0x1ce24a558
    // 0x1ce24a558
    // 0x1ce23854c
    // 0x1cdeb48ec
    // 0x1ce18fac8
    // 0x1cdec7cd4, 0x1cdedd84c, 0x1cdedd86c
#if MCUI_NEEDS_MCUI
    fileprivate struct MiniPlayerView<A: NowPlayingController>: View {
        @Environment(MCUI.NPVM.Presentation.self) var presentation
#if MCUI_NEEDS_MCUI
        @EnvironmentObject var lifecycle: MCUI.NPVM.Lifecycle
#endif
        @Environment(MCUI.NPVM.MiniPlayerNotice.self) var miniPlayerNotice
        @Environment(MCUI.NPVM.WindowProperties.self) var windowProperties
#if MCUI_NEEDS_MCUI
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics  // 0x1ce213a50
#endif

        var body: some View {
            // 0x1cdedd86c
            Color.clear   // 0x1cdeddd2c
                .overlay(alignment: .top) {   // 0x1cdeddd38, 0x1cdeddd80, 0x1cdee71b8, 0x1cdeb39e0
#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
                    // 0x1cdeb9554
                    MiniPlayerContentView<A>()
                        // 0x1cdeb3ff8, 0x1cdeb3efc, 0x1cdeb3fb8, 0x1cdeb3fac
                        .accessibilityAddTraits(presentation.playerStyle == .mini ? .isModal : AccessibilityTraits([]))
                        // 0x1cdeb4058, 0x1cdeb40a0
                        .accessibilityAutomationType(3)
                        .accessibilityCustomAttribute("AXHitTestShouldFallbackToNearestChild", value: true)
                        // 0x1cdeb41b0
                        .disabled(lifecycle.transitionPhase == .expanded)
                        // 0x1cdeb4368, 0x1cdeb434c
                        .offset(x: 0, y: miniPlayerNotice.miniPlayerContentPosition == .above ? -windowProperties.miniPlayerContainerSize.height : (miniPlayerNotice.miniPlayerContentPosition == .default ? 0 : windowProperties.miniPlayerContainerSize.height))
                        // 0x1cdeb4514, 0x1cdeb43d8
                        .accessibilityHidden(presentation.playerStyle != .mini || miniPlayerNotice.noticeSession != nil)
#endif
#if MCUI_NEEDS_MCUI
                    // 0x1cdeb456c, 0x1cdeb4608
                    if let noticeSession = miniPlayerNotice.noticeSession {     // 0x1cdeb45e8
                        MiniPlayerNoticeView<A>(lookupID: noticeSession.lookupID)   // 0x1cdeb461c, 0x1cdeb4668
                            // 0x1cdfb48d0
                            // 0x18939fad4
                            .transition(.asymmetric(insertion: .move(edge: .top), removal: .move(edge: .bottom)))
                    }
#endif
                }
#if MCUI_NEEDS_MCUI
                // 0x1cdeddd88, 0x1cdedde38, 0x1cdedddd4
                .modifier(MiniPlayerDeviceMetricsModifier<A>(windowProperties: Environment(MCUI.NPVM.WindowProperties.self)))
                // 0x1cdedde5c, 0x1cdedd1bc
                .modifier(OpacityModifier(opaqueForPlayerStyle: .mini))
#endif
                // 0x1cdeddecc, 0x1cdedded4, 0x1cdeddf40
                .ignoresSafeArea(.all, edges: .all)
        }
        // 0x1cdeb39e0
        // 0x1cdeb4140, 0x1cdeb416c
        // 0x1cdeb40b8, 0x1cdeb40bc
        // 0x1cdeb48ec
        // 0x1ce213f80
        // 0x1cdeb4254, 0x1ce213fa8
        // 0x1ce213fd0, 0x1cdeb42d0, 0x1cdeb42e0, 0x1cdeb42ec
        // 0x1cdeb43d8
        // 0x1cdeb9554
        // 0x1cdfb48d0, 0x1e63781f0, 0x1e6360ea8
    }
#endif
}

extension MCUI {
    // 0x1ce24a648
    // 0x1ce24a648
    // 0x1ce176aec, 0x1ce176654
    // 0x1cdebcc98, 0x1ce176818, 0x1ce1768a0
    // 0x1ce1768c4, 0x1ce1769f0, 0x1ce176ac0
#if MCUI_NEEDS_MCUI
    fileprivate struct MiniPlayerDeviceMetricsModifier<A>: ViewModifier {
        @Environment(MCUI.NPVM.WindowProperties.self) var windowProperties

        func body(content: Content) -> some View {
            let wp = windowProperties
            var newValue = wp.deviceMetrics!   // 0x1ce2141b8
            // 0x1ce2141e0
            // 0x1e0108fc0
            let sizeClass = wp.miniPlayerHorizontalSizeClass ?? .regular
            // 0x1e0108fb0, 0x1ce176a2c
            let layout: MCUI.DeviceMetricsLayout = sizeClass == .compact ? .compact : .regular
            newValue.layout = layout
            // 0x1ce213a50, 0x1cdee1ad4
            return content.environment(\.mcuiDeviceMetrics, newValue)
        }
    }
#endif
}

#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
extension View {
    // 0x1cdfbfa54
    func fn_1cdfbfa54<A: MCUI.NowPlayingController>(_ controller: A, _ routeObserver: MCUI.NowPlayingRouteObserver, _ viewControllerProxy: MCUI.NowPlayingViewControllerProxy<A>, _ presentation: MCUI.NPVM.Presentation?, _ lifecycle: MCUI.NPVM.Lifecycle?, _ windowProperties: MCUI.NPVM.WindowProperties?) -> ModifiedContent<Self, MCUI.NowPlayingEnvironmentModifier<A>> {
        modifier(MCUI.NowPlayingEnvironmentModifier(controller: controller, routeObserver: routeObserver, viewControllerProxy: viewControllerProxy, presentation: presentation, lifecycle: lifecycle, windowProperties: windowProperties)) // 0x1cdfbfadc, 0x1cdfbfb0c, 0x1cdfbfb28
    }
}

extension MCUI {
    // 0x1ce23c5b0
    struct NowPlayingEnvironmentModifier<A: NowPlayingController>: ViewModifier {
        var controller: NowPlayingControllerContainer<A>
        var routeObserver: NowPlayingRouteObserver
        var viewModel: NPVM.NowPlayingViewModel
        var viewControllerProxy: NowPlayingViewControllerProxy<A>
        var hostedContent: NPVM.HostedContent
        var trackSections: NPVM.TrackSections
        var presentation: NPVM.Presentation
        var lifecycle: NPVM.Lifecycle
        var windowProperties: NPVM.WindowProperties
        @ObservedObject var artwork: NPVM.Artwork
        @ObservedObject var currentItem: NPVM.CurrentItem

        // 0x1cdfbf194
        init(controller: A, routeObserver: NowPlayingRouteObserver, viewControllerProxy: NowPlayingViewControllerProxy<A>, presentation: NPVM.Presentation?, lifecycle: NPVM.Lifecycle?, windowProperties: NPVM.WindowProperties?) {
            self.controller = NowPlayingControllerContainer(wrapped: controller) // 0x1cdfbf20c, 0x1cdfbf218
            self.routeObserver = routeObserver
            self.viewModel = controller.viewModel // 0x1cdfbf24c
            self.viewControllerProxy = viewControllerProxy
            self._artwork = ObservedObject(wrappedValue: controller.viewModel.artwork) // 0x1cdfbf264, 0x1cdfbf27c, 0x1cdfbf2b4, 0x1cdfbf2c4
            self._currentItem = ObservedObject(wrappedValue: controller.viewModel.currentItem) // 0x1cdfbf2dc, 0x1cdfbf2f4, 0x1cdfbf32c, 0x1cdfbf33c
            self.hostedContent = controller.viewModel.hostedContent // 0x1cdfbf354
            self.trackSections = controller.viewModel.trackSections // 0x1cdfbf37c
            self.presentation = presentation ?? controller.viewModel.presentation // 0x1cdfbf3a8
            self.lifecycle = lifecycle ?? controller.viewModel.lifecycle // 0x1cdfbf400
            self.windowProperties = windowProperties ?? controller.viewModel.windowProperties // 0x1cdfbf428
        }

        // 0x1cdfbfa08
        func body(content: Content) -> some View {
            fn_1cdeb9704(content)
        }

        // 0x1cdeb9704
        func fn_1cdeb9704(_ content: Content) -> some View {
            content
                .environment(controller) // 0x1cdebb72c
                .environment(\.mcuiCurrentItemID, currentItem.id) // 0x1cdebb738, 0x1cdebb774, 0x1cdebb7a0
                .environmentObject(routeObserver) // 0x1cdebb834
                .environmentObject(viewModel) // 0x1cdebb8bc
                .environmentObject(viewModel.debug) // 0x1cdebb8dc, 0x1cdebb944
                .environmentObject(lifecycle) // 0x1cdebb9cc
                .environmentObject(viewModel.geometry) // 0x1cdebb9ec, 0x1cdebba54
                .environment(viewModel.timeControl) // 0x1cdebba74, 0x1cdebbaa8
                .environment(viewModel.transportControls) // 0x1cdebbac8, 0x1cdebbafc
                .environmentObject(viewModel.backdrop) // 0x1cdebbb1c, 0x1cdebbb84
                .environmentObject(viewModel.primaryMetadata) // 0x1cdebbba4, 0x1cdebbc0c
                .environmentObject(viewControllerProxy) // 0x1cdebbc74
                .environment(trackSections) // 0x1cdebbcc8
                .environment(viewModel.contextMenu) // 0x1cdebbce8, 0x1cdebbd1c
                .environment(viewModel.volumeControl) // 0x1cdebbd3c, 0x1cdebbd70
                .environment(presentation) // 0x1cdebbdc4
                .environment(viewModel.appIntents) // 0x1cdebbde4, 0x1cdebbe18
                .environment(viewModel.miniPlayerNotice) // 0x1cdebbe38, 0x1cdebbe6c
                .environment(hostedContent) // 0x1cdebbec0
                .environment(\.mcuiContentActiveTransition, hostedContent.activeTransition) // 0x1cdebbee8, 0x1cdebbf20, 0x1cdebbf64
                .environment(\.displayedHostedContent, hostedContent.displayedContent) // 0x1cdebbfa4, 0x1cdebbfd0, 0x1cdebc008
                .environment(artwork.`default`) // 0x1cdebc03c, 0x1cdebc068
                .environment(viewModel.backgroundArtwork) // 0x1cdebc08c, 0x1cdebc0b8
                .environment(artwork.miniPlayerAppearance) // 0x1cdebc0d8, 0x1cdebc104
                .environment(artwork.transition) // 0x1cdebc124, 0x1cdebc154
                .environment(\.mcuiDisplayedArtworkTreatment, artwork.displayedTreatment) // 0x1cdebc17c, 0x1cdebc1ec, 0x1cdebc210, 0x1cdebc234
                .environment(\.baseArtworkTreatment, artwork.baseTreatment) // 0x1cdebc268, 0x1cdebc294, 0x1cdebc2bc, 0x1cdebc2e0
                .environment(\.mcuiActiveArtworkPlacement, fn_1cdfbf4d8()) // 0x1cdebc314, 0x1cdebc328, 0x1cdebc34c
                .environment(windowProperties) // 0x1cdebc39c
                .environment(\.mcuiDeviceMetrics, windowProperties.deviceMetrics!) // 0x1cdebc3c4, 0x1cdebc3fc, 0x1cdebc41c, 0x1cdebc468
                .environment(\.mcuiMiniPlayerPosition, windowProperties.miniPlayerPosition) // 0x1cdebc494, 0x1cdebc4c0, 0x1cdebc4f0
                .environment(\.mcuiWindowAspectRatio, fn_1cdeacd2c(windowProperties.deviceMetrics!.size!)) // 0x1cdebc51c, 0x1cdebc548, 0x1cdebc55c, 0x1cdebc568, 0x1cdebc570, 0x1cdebc59c
                .environment(viewModel.metrics) // 0x1cdebc5c4, 0x1cdebc600
                .fn_1ce09da08() // 0x1cdebc670
                .environment(\.isInNowPlaying, true) // 0x1cdebc698, 0x1cdebc71c
        }

        // 0x1cdfbf4d8
        func fn_1cdfbf4d8() -> ArtworkPlacement {
            let placements = artwork.displayedTreatment.placements(for: windowProperties.deviceMetrics!) // 0x1cdfbf568, 0x1cdfbf58c, 0x1cdfbf59c, 0x1cdfbf610, 0x1cdfbf630, 0x1cdfbf678
            let isFullSizeArtworkAlwaysDisplayed = windowProperties.deviceMetrics!.isFullSizeArtworkAlwaysDisplayed // 0x1cdfbf6ac, 0x1cdfbf6c0, 0x1cdfbf6ec
            let enhancedFullBleedResult: Bool
            if Features.fn_1cded5938.isEnabled { // 0x1cdfbf708, 0x1cdfbf750
                switch windowProperties.deviceMetrics!.layout { // 0x1cdfbf788, 0x1cdfbf79c, 0x1cdfbf7a0
                case .regularExtended?:
                    enhancedFullBleedResult = false // 0x1cdfbf998
                case .compactLandscape?:
                    enhancedFullBleedResult = windowProperties.deviceMetrics!.fn_1cdf3ffdc() // 0x1cdfbf7d8, 0x1cdfbf7ec, 0x1cdfbf818
                default:
                    enhancedFullBleedResult = true // 0x1cdfbf824
                }
            } else {
                enhancedFullBleedResult = true // 0x1cdfbf824
            }
            if presentation.playerStyle == .fullScreen { // 0x1cdfbf88c, 0x1cdfbf894
                if hostedContent.displayedContent != nil { // 0x1cdfbf904, 0x1cdfbf90c
                    if placements.contains(.header) && !isFullSizeArtworkAlwaysDisplayed { return .header } // 0x1cdfbf91c, 0x1cdfbf920, 0x1cdfbf9a8
                    if placements.contains(.background) && !enhancedFullBleedResult { return .background } // 0x1cdfbf934, 0x1cdfbf944
                    return .default // 0x1cdfbf9d0
                }
                if placements.contains(.background) { return .background } // 0x1cdfbf980, 0x1cdfbf990
                if placements.contains(.default) { return .default } // 0x1cdfbf9b8
                return .default // 0x1cdfbf9d0
            }
            return placements.contains(.miniPlayer) ? .miniPlayer : .default // 0x1cdfbf950, 0x1cdfbf95c, 0x1cdfbf970
        }
    }

    // 0x1ce243890
    struct TransportInteractionObserver: ViewModifier {
        var __observer: LazyState<NPVM.TransportInteractionMonitor>

        // 0x1ce09f704
        func body(content: Content) -> some View {
            content.environment(__observer.wrappedValue) // 0x1ce09f744, 0x1ce09f7f4
        }
    }
}

extension MCUI.NPVM {
    // 0x1ce2437e8
    @Observable final class TransportInteractionMonitor {
        let actionSubject = PassthroughSubject<TransportButtonAction, Never>() // 0x1ce09f548
    }
}

extension View {
    // 0x1ce09da08
    func fn_1ce09da08() -> ModifiedContent<Self, MCUI.TransportInteractionObserver> {
        modifier(MCUI.TransportInteractionObserver(__observer: LazyState(wrappedValue: MCUI.NPVM.TransportInteractionMonitor()))) // 0x1ce09dadc, 0x1ce09f4f4, 0x1ce09db08
    }
}

extension MCUI.NPVM.DeviceMetrics {
    // 0x1cdf3ff1c
    var isFullSizeArtworkAlwaysDisplayed: Bool {
        switch layout {
        case .regular?, .regularExtended?:
            return true // 0x1cdf3ff34
        case .compactLandscape?:
            let size = size! // 0x1cdf3ff48
            return size.width >= 852 && fn_1cdeacd2c(size) >= 2 && size.height <= 600 // 0x1cdf3ff68, 0x1cdf3ffa0, 0x1cdf3ffb0, 0x1cdf3ffbc, 0x1cdf3ffd0
        case .compact?, nil:
            return false // 0x1cdf3ff40
        }
    }

    // 0x1cdf3ffdc
    func fn_1cdf3ffdc() -> Bool {
        let size = size! // 0x1cdf3ffe4
        return size.width < 852 || fn_1cdeacd2c(size) < 2 || size.height > 600 // 0x1cdf3fffc, 0x1cdf40034, 0x1cdf40044, 0x1cdf40050, 0x1cdf40064
    }

    // 0x1cdf40070
    func fn_1cdf40070() -> Bool {
        let size = size!   // 0x1cdf40070
        return size.width >= 852 && fn_1cdeacd2c(size) >= 2 && size.height <= 600   // 0x1cdf40090, 0x1cdf400a0, 0x1cdf400d8, 0x1cdf400e4
    }
}

extension MCUI {
    struct ContentActiveTransitionKey: EnvironmentKey {   // 0x1ce23eaec
        static var defaultValue: NPVM.HostedContent.Transition? { nil }   // 0x1cdeef328
    }
    struct __Key_displayedHostedContent: EnvironmentKey {   // 0x1ce23eac8
        static var defaultValue: NPVM.NowPlayingHostedContentID? { nil }   // 0x1cdead554
    }
    struct __Key_baseArtworkTreatment: EnvironmentKey {   // 0x1ce23f544
        static var defaultValue: any NPVM.NowPlayingArtworkTreatment { DisplayedArtworkTreatmentKey.defaultValue }   // 0x1cdee2894
    }
    struct MiniPlayerPositionKey: EnvironmentKey {   // 0x1ce23e388
        static var defaultValue: NowPlayingMiniPlayerPosition { .regular }   // 0x1cdeef2a8
    }
    struct __Key_isInNowPlaying: EnvironmentKey {   // 0x1ce2385cc
        static var defaultValue: Bool { false }   // 0x1cdeef2a8
    }
}

extension EnvironmentValues {
    // 0x1cdee878c, 0x1ce1f53e8
    var mcuiContentActiveTransition: MCUI.NPVM.HostedContent.Transition? {
        get { self[MCUI.ContentActiveTransitionKey.self] } set { self[MCUI.ContentActiveTransitionKey.self] = newValue }
    }
    // 0x1cdee1c0c, 0x1ce1f5438
    var displayedHostedContent: MCUI.NPVM.NowPlayingHostedContentID? {
        get { self[MCUI.__Key_displayedHostedContent.self] } set { self[MCUI.__Key_displayedHostedContent.self] = newValue }
    }
    // 0x1cdee0c8c, 0x1ce1f54d8
    var baseArtworkTreatment: any MCUI.NPVM.NowPlayingArtworkTreatment {
        get { self[MCUI.__Key_baseArtworkTreatment.self] } set { self[MCUI.__Key_baseArtworkTreatment.self] = newValue }
    }
    // 0x1cdec08a8, 0x1ce1f55b8
    var mcuiMiniPlayerPosition: MCUI.NowPlayingMiniPlayerPosition {
        get { self[MCUI.MiniPlayerPositionKey.self] } set { self[MCUI.MiniPlayerPositionKey.self] = newValue }
    }
    // 0x1cdfe19e4, 0x1ce1f5648
    var isInNowPlaying: Bool {
        get { self[MCUI.__Key_isInNowPlaying.self] } set { self[MCUI.__Key_isInNowPlaying.self] = newValue }
    }
}
#endif

#if MCUI_NEEDS_MCUI
extension MCUI {
    // 0x1ce2483d0
    struct HeaderDismissButton<A: NowPlayingController>: View {
        @RootController<A> var controller
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics
        @Environment(\.colorScheme) var colorScheme
        @Environment(\.colorSchemeContrast) var contrast
        @Environment(MCUI.NPVM.WindowProperties.self) var windowProperties

        // 0x1ce136f28
        init() {
            _controller = RootController<A>() // 0x1cdebdf88
            _deviceMetrics = Environment(\.mcuiDeviceMetrics) // 0x1ce20f220
            // 0x1cdee33ec
            _colorScheme = Environment(\.colorScheme) // 0x1ce20f260
            _contrast = Environment(\.colorSchemeContrast) // 0x1ce20f298
            _windowProperties = Environment(MCUI.NPVM.WindowProperties.self) // 0x1d0148150, 0x1cdeb0e54, 0x1cdeee79c
        }

        // 0x1ce137064
        var body: some View { fn_1ce136024() }

        // 0x1ce136024
        func fn_1ce136024() -> some View {
            Button(action: { fn_1ce1367c0() }, label: { fn_1ce136840() })   // 0x1ce139400, 0x1ce139484, 0x1d014c150
                .hoverEffect(.lift, isEnabled: true)   // 0x1d0148f20, 0x1d014afa0
                .accessibilityLabel(String(localized: String.LocalizationValue("Dismiss Now Playing Screen"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Accessibility label for sheet grabber to dismiss now playing screen"))   // 0x1d013d470, 0x1d015f380, 0x1d014b430
                .modifier(MCUI.AutomationModifier(identifier: "dismissalGrabber", attributes: []))   // 0x1ce1366a8, 0x1e0169448, 0x1ce20f628
                .buttonStyle(BorderlessButtonStyle())   // 0x1d0149e10, 0x1d014af40
        }

        // 0x1ce1367c0
        func fn_1ce1367c0() {
            controller.fn_1ce12a50c(to: .mini, animated: true)   // 0x1cded78c8, 0x1ce12a50c
        }

        // 0x1ce136840
        func fn_1ce136840() -> some View {
            Color.clear   // 0x1d014be10
                .frame(width: 60, height: 4, alignment: .center)   // 0x1d01483e0
                .overlay(alignment: .top) { fn_1ce136b38() }   // 0x1ce136b38
                .padding(.top, windowProperties.grabberTopPadding)   // 0x1cdebcc98, 0x1ce20f658
                .padding(.bottom, 13)   // 0x1d0147f80
                .padding(.horizontal, 13)   // 0x1d0147f80
        }

        // 0x1ce136b38
        func fn_1ce136b38() -> some View {
            Capsule(style: .continuous)   // 0x1e01083b0
                .foregroundStyle(MCUI.ContrastSensitiveShapeStyle(regularContrast: AnyShapeStyle(MCUI.global_1e6378658), highContrast: AnyShapeStyle(MCUI.global_1e6378298)))   // 0x1d01483f0
                .environment(\.colorScheme, contrast == .standard ? .light : colorScheme)   // 0x1cded828c, 0x1cdeccfe0, 0x1ce20f260
        }
    }

    // 0x1ce138c58
    static let global_1e6378658 = AnyShapeStyle(Material.thin)

    // 0x1cdfe8000
    static let global_1e6378298 = Color(uiColor: UIColor.systemGray)

    // 0x1ce12003c
    static let global_1e6378610: (Font, CGFloat) = (Font.title3.weight(.semibold), 38)

    // 0x1ce248414
    struct NowPlayingColorSchemeModifier: ViewModifier {
        @Environment(\.colorScheme) var defaultColorScheme
        @Environment(\.colorSchemeContrast) var contrast
        @Environment(\.mcuiDisplayedArtworkTreatment) var artworkTreatment: any MCUI.NPVM.NowPlayingArtworkTreatment

        // 0x1ce138b04
        func body(content: Content) -> some View { fn_1ce138880(content) }

        // 0x1ce138880
        func fn_1ce138880(_ content: Content) -> some View {
            content.environment(\.colorScheme, contrast == .standard || artworkTreatment is MCUI.NPVM.NowPlayingMPCVideoOutputArtworkTreatment ? .dark : defaultColorScheme)   // 0x1cded828c, 0x1cded7934, 0x1cdfcca24, 0x1cdeccfe0, 0x1ce20f5a8
        }
    }
}

extension View {
    // 0x1ce138b08
    func fn_1ce138b08() -> some View {
        // 0x1cdeeed1c
        modifier(MCUI.NowPlayingColorSchemeModifier()) // 0x1d014ba30, 0x1ce20f260, 0x1ce20f298, 0x1ce20f318, 0x1ce139890
    }
}
#endif

extension MCUI {
    // 0x1ce23d498
    struct ContrastSensitiveShapeStyle: ShapeStyle {
        let regularContrast: AnyShapeStyle
        let highContrast: AnyShapeStyle

        // 0x1cdfdbc58
        func resolve(in environment: EnvironmentValues) -> AnyShapeStyle {
            environment.colorSchemeContrast == .increased ? highContrast : regularContrast   // 0x1d0169740
        }
    }
}

#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM
extension MCUI {
    // 0x1ce24a454
    struct NowPlayingView<A: NowPlayingController>: View {
        @Namespace var namespace
        @RootController<A> var controller
        @Environment(\.mcuiActiveArtworkPlacement) var activeArtworkPlacement
        @Environment(\.mcuiDisplayedArtworkTreatment) var artworkTreatment
        @Environment(\.colorScheme) var colorScheme
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics
        @Environment(NPVM.Presentation.self) var presentation
        @Environment(NPVM.AppIntents.self) var appIntents
        @Environment(\.displayedHostedContent) var hostedContent
        @Environment(NPVM.MiniPlayerNotice.self) var miniPlayerNotice
        @Environment(NPVM.WindowProperties.self) var windowProperties

        // 0x1cdee14c8
        init() {
            _namespace = Namespace()   // 0x1cdee14e8
            _controller = RootController<A>()   // 0x1cdebdf88
            _activeArtworkPlacement = Environment(\.mcuiActiveArtworkPlacement)   // 0x1ce213ab0, 0x1cdedafb8
            _artworkTreatment = Environment(\.mcuiDisplayedArtworkTreatment)   // 0x1ce213ad8, 0x1cdee2838
            _colorScheme = Environment(\.colorScheme)   // 0x1ce213b00
            _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce213a50, 0x1cdee1ad4
            _presentation = Environment(NPVM.Presentation.self)   // 0x1d0148150, 0x1cdecf7c8
            _appIntents = Environment(NPVM.AppIntents.self)   // 0x1d0148150, 0x1cdeebf50
            _hostedContent = Environment(\.displayedHostedContent)   // 0x1ce213b30, 0x1cdee1c0c
            _miniPlayerNotice = Environment(NPVM.MiniPlayerNotice.self)   // 0x1d0148150, 0x1cdee9300
            _windowProperties = Environment(NPVM.WindowProperties.self)   // 0x1d0148150, 0x1cdeb0e54
        }

        // 0x1cdec7cd0
        var body: some View { fn_1cdeb753c() }

        // 0x1cdeb753c
        func fn_1cdeb753c() -> some View {
            ZStack(alignment: .top) {   // 0x1cdeb8458, 0x1cdeb8494
                fn_1ce172340()   // 0x1ce177688
            }
            .modifier(BackdropConditionObserver())   // 0x1cdecd224, 0x1cdeb84d0
            .accessibilityElement(children: .contain)   // 0x1cdeb8514, 0x1cdeb8530
            .fn_1cdee1c54(controller)   // 0x1cded78c8, 0x1cdeb85a8
            .environment(\.mcuiOptionalNamespace, namespace)   // 0x1ce213960, 0x1cdeb85e4, 0x1cdeb860c
            .onChange(of: fn_1cdeb7478(), initial: false) { fn_1ce174e4c() }   // 0x1cdeb8640, 0x1ce177694, 0x1cdef0c20, 0x1cdeb86f8
            .appEntityIdentifier(appIntents.appEntityIdentifier)   // 0x1cdee2480, 0x1ce213990, 0x1cdeb8824
        }

        // 0x1ce172340
        @ViewBuilder func fn_1ce172340() -> some View {
#if MCUI_APPLE_INTERNAL
            fn_1ce173364()   // 0x1ce173364
            fn_1ce1734a0()   // 0x1ce1734a0
            fn_1ce1736b0()   // 0x1ce1736b0, 0x1ce173fa0, 0x1ce173fb4, 0x1ce173fcc
#endif
            MiniPlayerView<A>()   // 0x1cdee1948, 0x1ce173fdc
#if MCUI_APPLE_INTERNAL
            if !artworkTreatment.placements(for: deviceMetrics).contains(.background) {   // 0x1ce173fec, 0x1ce174000, 0x1ce17402c, 0x1ce174050, 0x1ce174064, 0x1ce174080
                ArtworkView<A>(isBackgroundArtworkSupported: false, geometryID: .primary)   // 0x1ce17409c
                    .colorScheme(fn_1cdeb7478() == .mini ? colorScheme : .dark)   // 0x1ce1740b0, 0x1ce1740b8, 0x1ce174104, 0x1e0106860, 0x1ce174148
                    .zIndex(200)   // 0x1ce17420c
                    .accessibilityHidden(miniPlayerNotice.noticeSession != nil)   // 0x1ce174240, 0x1ce213a10, 0x1ce1742f0, 0x1ce174328, 0x1ce1743a4
            }
#endif
            VideoArtworkView()   // 0x1ce17440c
                .fn_1ce138b08()   // 0x1ce174448
                .zIndex(200)   // 0x1ce1744f8
                .accessibilityHidden(miniPlayerNotice.noticeSession != nil)   // 0x1ce174530, 0x1ce213a10, 0x1ce1745e0, 0x1ce174618, 0x1ce174694
            if fn_1cdeb7478() == .fullScreen {   // 0x1ce1746c0, 0x1ce1746cc
                TrackSectionsTouchDetectionView()   // 0x1ce1746e0
                    .ignoresSafeArea(.all, edges: .all)   // 0x1ce1746f0, 0x1ce1746f8, 0x1ce174748
            }
        }   // 0x1cdec023c, 0x1ce174ac0


        // 0x1ce23f584
        struct VideoArtworkView: View {
            @Environment(\.mcuiDisplayedArtworkTreatment) var artworkTreatment   // 0x1ce1fc4b0
            @Environment(\.baseArtworkTreatment) var baseArtworkTreatment   // 0x1ce1fc4d8, 0x1cdf03b80
            @Environment(\.mcuiCurrentItemID) var currentItemID   // 0x1ce1fc500
            @Environment(\.mcuiDeviceMetrics.layout) var layout   // 0x1ce1fc528
            @Environment(\.mcuiArtworkNamespace) var namespace   // 0x1ce1fc470
            @Environment(MCUI.NPVM.Presentation.self) var presentation   // 0x1cdecf7c8

            // 0x1ce0118c8
            var body: some View { fn_1ce0106ec() }

            // 0x1ce0106ec
            func fn_1ce0106ec() -> some View {
                Color.clear   // 0x1d014be10
                    .overlay(alignment: .center) {   // 0x1d014c730, 0x1ce015fa0, 0x1d014b9d0
                        fn_1ce01125c()
                    }
                    .opacity(presentation.playerStyle == .mini ? 0 : 1)   // 0x1ce0104e8, 0x1d014b9c0
                    .modifier(MiniPlayerArtworkOpacityAnimation(playerStyle: presentation.playerStyle,   // 0x1ce0104e8
                                                                presentationStyle: (layout == nil || layout == .compact || layout == .compactLandscape)
                                                                    && presentation.isMiniPlayerInstalled   // 0x1cdeb0588, 0x1cdeb2e54, 0x1ce1fce30
                                                                    ? NPVM.PresentationStyle.morphWithArtworkTranslation : NPVM.PresentationStyle.sheet))   // 0x1ce011770
                    .matchedGeometryEffect(id: ArtworkGeometryID.video, in: namespace,   // 0x1cdeea29c
                                           properties: .frame, anchor: .center,   // 0x1d0177e50, 0x1d014c980
                                           isSource: false)   // 0x1d0178160
                    .ignoresSafeArea(.all, edges: .all)   // 0x1d0148c20, 0x1d014a770, 0x1d014b2b0
                    .compositingGroup()   // 0x1d014b310
                    .allowsHitTesting(presentation.playerStyle == .fullScreen)   // 0x1ce0104e8, 0x1d014b300
                    .id(fn_1ce01059c())   // 0x1d014b800
            }

            // 0x1ce01125c
            @ViewBuilder func fn_1ce01125c() -> some View {
#if MCUI_APPLE_INTERNAL
                if let video = artworkTreatment as? NPVM.NowPlayingMPCVideoOutputArtworkTreatment,   // 0x1cded7934, 0x1ce0114c8
                   video.fn_1cdfcc72c() {   // 0x1cdfcc72c
                    if presentation.playerStyle != .mini || layout == nil || layout == .compact || layout == .compactLandscape {   // 0x1ce0104e8, 0x1cdeb2e54
                        VideoView(treatment: video)   // 0x1ce016030, 0x1ce19cf6c
                            .modifier(VideoPlayerStyleModifier())   // 0x1ce0a8684
                            .fn_1cdee9428("artwork", attributes: ["kind=video"])   // 0x1cdee9428, 0x1ee6a6888
                            .modifier(ArtworkCornerModifier(isVideo: true))   // 0x1cdee9044
                    }
                }
#endif
            }

            // 0x1ce01059c
            func fn_1ce01059c() -> AnyHashable? {
                if let video = artworkTreatment as? NPVM.NowPlayingMPCVideoOutputArtworkTreatment,   // 0x1cded7934, 0x1ce010660
                   case .videoOutput(let videoOutput) = video.videoSource {   // 0x1d013fcf0
                    return AnyHashable(ObjectIdentifier(videoOutput))   // 0x1d013e590
                }
                return currentItemID   // 0x1cdee9500
            }
        }

        // 0x1ce23ecf0
        struct TrackSectionsTouchDetectionView: View {
            @Environment(MCUI.NPVM.TrackSections.self) var trackSections   // 0x1ce00bb60, 0x1cded3764

            // 0x1ce00bbd8
            var body: some View { fn_1ce00b7c0() }

            // 0x1ce00b7c0
            func fn_1ce00b7c0() -> MCUI.TouchDownDetectionView? {
                if trackSections.isExpanded {   // 0x1cdfff528, 0x1ce1fb258, 0x1d0143930
                    return MCUI.TouchDownDetectionView { fn_1ce00b8d8($0) }   // 0x1ce00c0b8
                }
                return nil
            }

            // 0x1ce00b8d8
            func fn_1ce00b8d8(_ point: CGPoint) {
                guard trackSections.isExpanded,   // 0x1ce1fb258, 0x1d0143930
                      !trackSections.platterFrame.contains(point) else { return }   // 0x1d014e590
                withAnimation(MCUI.global_1e6378340) {   // 0x1ce00b0c0, 0x1d0148680
                    fn_1ce00ba6c()   // 0x1ce00c0c8
                }
            }

            // 0x1ce00ba6c
            func fn_1ce00ba6c() {
                trackSections.isExpanded = false   // 0x1d0143920
            }
        }

        // 0x1cdeb7478
        func fn_1cdeb7478() -> NPVM.PlayerStyle {
            presentation.playerStyle   // 0x1cdeb0588, 0x1ce2139b8
        }

        // 0x1ce174e4c
        func fn_1ce174e4c() {
            MCUI.nowPlayingLogger.log("[NowPlayingView] changed player style: \(String(describing: fn_1cdeb7478()), privacy: .public)")   // 0x1e79267a0, 0x1cdeb7478, 0x1d013d560, 0x1ce1750e4
        }
    }
}

#if MCUI_APPLE_INTERNAL
extension MCUI.NowPlayingView {
    // 0x1ce173364
    @ViewBuilder
    func fn_1ce173364() -> some View {
        // 0x1cdee94e4
        if fn_1cdeb7478() == .fullScreen, activeArtworkPlacement == .background {   // 0x1ce173374, 0x1ce17337c, 0x1cdece438, 0x1ce173394, 0x1ce17339c
            ArtworkPlaceholder(geometryID: .background)   // 0x1cded84cc, 0x1ce1733b0
                .ignoresSafeArea(.all, edges: .all)   // 0x1ce1733c8, 0x1ce1733d0, 0x1cdeb08f4, 0x1ce173428
        }
        // 0x1cdeb48f4, 0x1cdeeeab4
    }

    // 0x1ce1734a0
    @ViewBuilder
    func fn_1ce1734a0() -> some View {
        if artworkTreatment.placements(for: deviceMetrics).contains(.background) {   // 0x1cded7934, 0x1cded7ea4, 0x1cdec2854, 0x1ce17351c, 0x1cdeefc48, 0x1cdebcad8, 0x1ce173544
            MCUI.ArtworkView<A>(isBackgroundArtworkSupported: true, geometryID: .background)   // 0x1ce01039c, 0x1ce17355c
                .ignoresSafeArea(.all, edges: .all)   // 0x1ce173560, 0x1ce173568, 0x1ce1735ac
                .zIndex(49)   // 0x1ce17362c, 0x1ce173640
        }
        // 0x1ce173670
    }

    // 0x1ce1736b0
    @ViewBuilder
    func fn_1ce1736b0() -> some View {
        if presentation.hasBeenPresented {   // 0x1cdeb0588, 0x1ce2139e8, 0x1ce17372c, 0x1ce173734, 0x1ce173740
            FullScreenContentView()   // 0x1ce134cc8, 0x1ce173750
                .zIndex(50)   // 0x1ce173778, 0x1ce173790
                .modifier(MCUI.OpacityModifier(opaqueForPlayerStyle: .fullScreen))   // 0x1ce1737a4, 0x1cdebcc50, 0x1cdedd1bc, 0x1ce17381c
                .accessibilityAddTraits(fn_1cdeb7478() == .fullScreen && hostedContent == nil ? .isModal : AccessibilityTraits([]))   // 0x1ce173838, 0x1cdec8c80, 0x1ce173878, 0x1ce174d30, 0x1d013e4d0, 0x1ce1739b8
                .accessibilityAutomationType(3)   // 0x1ce173a0c, 0x1ce173a1c
                .overlay(alignment: .center) {   // 0x1ce173a4c, 0x1ce173ae4
                    OverlayView()   // 0x1ce17789c, 0x1cdebdf88
                }
                .fn_1ce138b08()   // 0x1ce173b54
                .background(alignment: .center) {   // 0x1ce173b74, 0x1cdeb0b54, 0x1ce1778cc, 0x1ce173c2c
                    MCUI.BackdropLayerView(groupName: "com.apple.MediaCoreUI.backdrop", captureOnly: true)   // 0x1ce174d50, 0x1ce174d70, 0x1ce174d8c
                        .allowsHitTesting(false)   // 0x1ce174d8c
                        .accessibilityHidden(true)   // 0x1ce177988, 0x1ce174dc0
                }
            MCUI.HeaderDismissButton<A>()   // 0x1ce136f28, 0x1ce173c5c
                .modifier(MCUI.OpacityModifier(opaqueForPlayerStyle: .fullScreen))   // 0x1ce173c64, 0x1cdedd1bc, 0x1ce173ca0
                .accessibilityAddTraits(fn_1cdeb7478() == .fullScreen && hostedContent == nil ? .isModal : .isButton)   // 0x1ce173cd0, 0x1cdec8c80, 0x1ce173d0c, 0x1ce174d48, 0x1ce173d1c, 0x1ce173d70
                .accessibilitySortPriority(1)   // 0x1ce173da4, 0x1ce173dbc
                .zIndex(1000)   // 0x1ce173e04, 0x1ce173e18
            // 0x1cdec023c, 0x1ce173ee4
        } else {
            Color.clear   // 0x1ce173fa0
        }
    }

    // 0x1ce24843c
    struct FullScreenContentView: View {
        @Environment(\.layout) var layout: MCUI.DeviceMetricsLayout?   // 0x1ce20f2d0, 0x1cdf16f84

        // 0x1ce134cc8
        init() {
            _layout = Environment(\.layout)   // 0x1ce134ce4
        }

        // 0x1ce134cfc
        var body: some View { fn_1ce13447c() }

        // 0x1ce13447c
        func fn_1ce13447c() -> some View {
            Color.clear   // 0x1ce1344b0
                .overlay(alignment: .center) {   // 0x1ce1344cc, 0x1ce1346c0, 0x1ce1392ec, 0x1ce1346e8
                    MCUI.HostedContentView<A>()   // 0x1ce134bb8, 0x1ce1348b0
                    switch layout {   // 0x1cdeb2e54, 0x1ce1348c0
                    case .compact, .regular:
                        FullScreenContentView_CompactRegular()   // 0x1cdecfed8, 0x1ce134948
                    case .compactLandscape:
                        FullScreenContentView_CompactLandscape()   // 0x1cdf8312c, 0x1ce1349a4
                    case .regularExtended:
                        FullScreenContentView_RegularExtended()   // 0x1ce0f6d88, 0x1ce1348f4
                    case nil:
                        EmptyView()   // 0x1ce134954
                    }
                    // 0x1cdec023c, 0x1ce134abc
                }
        }
    }

    // 0x1ce246cd8
    struct FullScreenContentView_CompactRegular: View {
        // 0x1cdecfed8
        init() {}

        // 0x1ce1101a8
        var body: some View { fn_1ce1100a0() }

        // 0x1ce1100a0
        func fn_1ce1100a0() -> some View {
            ContentView()   // 0x1ce1100f0
        }

        // 0x1ce246eb0
        struct DefaultContentView: View {
            var viewModel: MCUI.NPVM.NowPlayingViewModel
            @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics
            @Environment(\.displayedHostedContent) var hostedContent
            var metadataTransition: AnyTransition

            // 0x1ce112a84
            init(viewModel: MCUI.NPVM.NowPlayingViewModel) {
                self.viewModel = viewModel
                _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce20c388
                _hostedContent = Environment(\.displayedHostedContent)   // 0x1ce20c3c8
                metadataTransition = AnyTransition.asymmetric(   // 0x1d0148400
                    insertion: AnyTransition.opacity.animation(.timingCurve(0.42, 0, 0.58, 1, duration: 0.18).delay(0.1))   // 0x1d0148440, 0x1d014c760, 0x1d014c7a0, 0x1d0148470
                        .combined(with: AnyTransition.offset(x: 0, y: -130).animation(MCUI.global_1e7926640)),   // 0x1d0177a40, 0x1cdfb4968, 0x1d0148450
                    removal: AnyTransition.opacity.animation(.timingCurve(0.42, 0, 0.58, 1, duration: 0.18).delay(0))   // 0x1d0148440, 0x1d014c760, 0x1d014c7a0, 0x1d0148470
                        .combined(with: AnyTransition.offset(x: 0, y: -300).animation(MCUI.global_1e7926780))   // 0x1d0177a40, 0x1cdfb492c, 0x1d0148450
                )
            }

            // 0x1ce113c20
            var body: some View { fn_1ce112ef4() }

            // 0x1ce112ef4
            func fn_1ce112ef4() -> some View {
                VStack(alignment: .center, spacing: nil) {   // 0x1d0149970, 0x1ce11529c, 0x1d014c2d0
                    fn_1ce113320()
                }
                .padding(.bottom, 8)   // 0x1d014a790, 0x1d014ba00
            }

            // 0x1ce113320
            @ViewBuilder
            func fn_1ce113320() -> some View {
                ArtworkContainerView(geometryIDs: [.primary, .video])   // 0x1ee6b3a70, 0x1ce023afc
                    .accessibilityHidden(hostedContent != nil)   // 0x1cdec8c80, 0x1d014b560
                    .modifier(ArtworkPaddingModifier())   // 0x1ce20c890, 0x1ce20c8b8, 0x1d014ba30
                if hostedContent == nil {   // 0x1cdec8c80
                    DefaultMetadataAndContextMenuView()   // 0x1ce1343a8
                        .transition(metadataTransition)   // 0x1d014af20
                }
                if hostedContent == nil {   // 0x1cdec8c80
                    BannerView(bannerViewModel: viewModel.banner)   // 0x1ce119fdc
                        .padding(.top, 8)   // 0x1d014a780, 0x1d014ba00
                }
                // 0x1cdec023c
            }
        }

        // 0x1ce246f5c
        struct ArtworkPaddingModifier: ViewModifier {
            @Environment(\.mcuiDisplayedArtworkTreatment) var artworkTreatment: any MCUI.NPVM.NowPlayingArtworkTreatment   // 0x1ce20c890, 0x1cdee2838
            @Environment(\.dynamicTypeSize.isAccessibilitySize) var isTextAccessibilitySize: Bool   // 0x1ce20c8b8, 0x1ce088b30, 0x1ce088c88

            // 0x1ce114330
            func body(content: Content) -> some View {
                let bottom: CGFloat = isTextAccessibilitySize   // 0x1cdedae08
                    ? (artworkTreatment is MCUI.NPVM.NowPlayingMPCVideoOutputArtworkTreatment ? 0 : 16)   // 0x1cded7934, 0x1cdfcca24
                    : 28
                return content.padding(.bottom, bottom)   // 0x1d014a790, 0x1d0147f80
            }
        }

        // 0x1ce246d34
        struct ContentView: View {
            @Environment(MCUI.NPVM.TransportControls.self) var transportControls
            @Environment(\.mcuiArtworkNamespace) var namespace
            @Environment(\.mcuiDeviceMetrics.layoutMargins) var layoutMargins

            // 0x1ce1100f0
            init() {
                _transportControls = Environment(MCUI.NPVM.TransportControls.self)   // 0x1cded0234, 0x1ce114c18, 0x1d0148150
                _namespace = Environment(\.mcuiArtworkNamespace)   // 0x1ce20c0c8
                _layoutMargins = Environment(\.mcuiDeviceMetrics.layoutMargins)   // 0x1ce20c108
            }

            // 0x1ce11188c
            var body: some View { fn_1ce1101b4() }

            // 0x1ce1101b4
            @ViewBuilder
            func fn_1ce1101b4() -> some View {
                if !transportControls.isHidden {   // 0x1cdfff154, 0x1ce20c308, 0x1ce1107d4
                    MCUI.NowPlayingContrastSensitiveBackdrop()   // 0x1ce20c330
                        .matchedGeometryEffect(id: MCUI.NPVM.NowPlayingGeometryIdentifier(matchedGeometryEffectID: "controls"), in: namespace, properties: .frame, anchor: .center, isSource: false)   // 0x1cdeea29c, 0x1ce11087c
                        .accessibilityHidden(true)   // 0x1d014b560
                        .transaction(Self.fn_1ce114460)   // 0x1ce1108f4
                }
                VStack(alignment: .center, spacing: nil) {   // 0x1d0149970, 0x1ce1149a0, 0x1d014c2d0
                    fn_1ce110cbc()
                }
                .padding(.top, layoutMargins.top)   // 0x1d014a780, 0x1ce0017e0, 0x1d014ba00
                .fn_1cdfdc360(layoutMargins)   // 0x1ce0017e0, 0x1cdfdc360
                .animation(.interpolatingSpring(mass: 1, stiffness: 300, damping: 40, initialVelocity: 0), value: transportControls.isHidden)   // 0x1d014c790, 0x1cdfff154, 0x1d014bad0
                // 0x1cdec023c
            }

            // 0x1ce110cbc
            @ViewBuilder
            func fn_1ce110cbc() -> some View {
                ContentAndHeaderView()   // 0x1ce1114ec
                ControlsAndFooterButtonsView()   // 0x1ce1115b0
                    .padding(.top, 8)   // 0x1d014a780, 0x1d014ba00
                    .padding(.bottom, layoutMargins.bottom)   // 0x1d014a790, 0x1ce0017e0, 0x1d014ba00
                    .background(alignment: .center) { fn_1ce1116a4() }   // 0x1d014c730, 0x1ce1149ac, 0x1d014aea0
                    .frame(width: nil, height: transportControls.isHidden ? 0 : nil, alignment: .center)   // 0x1cdfff154, 0x1ce20c308, 0x1d014c730, 0x1d014b8f0
                // 0x1cdec023c
            }

            // 0x1ce1116a4
            func fn_1ce1116a4() -> some View {
                Color.clear   // 0x1d014be10
                    .matchedGeometryEffect(id: MCUI.NPVM.NowPlayingGeometryIdentifier(matchedGeometryEffectID: "controls"), in: namespace, properties: .frame, anchor: .center, isSource: true)   // 0x1cdeea29c, 0x1ce111758
                    .ignoresSafeArea(.all, edges: .all)   // 0x1d0148c20, 0x1d014a770
                    .accessibilityHidden(true)   // 0x1d014b560
                    .transaction(Self.fn_1ce114460)   // 0x1ce111858
            }

            // 0x1ce114460
            nonisolated static func fn_1ce114460(_ transaction: inout Transaction) {
                transaction.animation = nil   // 0x1d0148240
            }
        }
    }

    // 0x1ce246e20
    struct ContentAndHeaderView: View {
        @MCUI.RootController<A> var controller
        @Environment(\.mcuiArtworkNamespace) var namespace
        @Environment(\.displayedHostedContent) var hostedContent
        @Environment(MCUI.NPVM.TrackSections.self) var trackSections
        @Environment(\.mcuiDeviceMetrics.layoutMargins) var layoutMargins

        // 0x1ce1114ec
        init() {
            _controller = MCUI.RootController<A>()   // 0x1cdebdf88
            _namespace = Environment(\.mcuiArtworkNamespace)   // 0x1ce20c0c8
            _hostedContent = Environment(\.displayedHostedContent)   // 0x1ce20c3c8, 0x1cdee1c0c
            _trackSections = Environment(MCUI.NPVM.TrackSections.self)   // 0x1cded3764, 0x1ce114c18, 0x1d0148150
            _layoutMargins = Environment(\.mcuiDeviceMetrics.layoutMargins)   // 0x1ce20c108
        }

        // 0x1ce112ef0
        var body: some View { fn_1ce1118d0() }

        // 0x1ce1118d0
        func fn_1ce1118d0() -> some View {
            VStack(alignment: .center, spacing: nil) {   // 0x1d0149970, 0x1ce115004, 0x1d014c2d0
                fn_1ce111cb8()
            }
        }

        // 0x1ce111cb8
        @ViewBuilder
        func fn_1ce111cb8() -> some View {
            let isCompact = !trackSections.sections.isEmpty   // 0x1cdfff528, 0x1ce20c6e8
            if hostedContent != nil {   // 0x1cdec8c80
                HoveringHeaderView(isCompact: isCompact) {   // 0x1ce004380, 0x1ce115028
                    fn_1ce112524()
                }
                .padding(.bottom)   // 0x1d014a790, 0x1d014ba00
                .transition(MCUI.fn_1ce00aed0())   // 0x1ce00aed0, 0x1d014af20
            }
            VStack(alignment: .center, spacing: nil) {   // 0x1d0149970, 0x1ce115034, 0x1d014c2d0
                fn_1ce1125d0()
            }
            .fn_1ce004374()   // 0x1ce004374
            // 0x1cdec023c
        }

        // 0x1ce112524
        func fn_1ce112524() -> some View {
            controller.sharedViews.artwork   // 0x1cded78c8, 0x1ce1343e8, 0x1ce1343f4
        }

        // 0x1ce1125d0
        @ViewBuilder
        func fn_1ce1125d0() -> some View {
            if hostedContent != nil {   // 0x1cdec8c80
                HoveringTrackSectionsButton()   // 0x1ce017244
            }
            FullScreenContentView_CompactRegular.DefaultContentView(viewModel: controller.viewModel)   // 0x1cded78c8, 0x1ce247e18, 0x1ce112a84
                .background(alignment: .center) { fn_1ce112cb0() }   // 0x1d014c730, 0x1ce115040, 0x1d014aea0
            // 0x1cdec023c
        }

        // 0x1ce112cb0
        func fn_1ce112cb0() -> some View {
            let margins = layoutMargins   // 0x1ce0017e0
            return Color.clear   // 0x1d014be10
                .matchedGeometryEffect(id: MCUI.NPVM.NowPlayingGeometryIdentifier(matchedGeometryEffectID: "hostedContent"), in: namespace, properties: .frame, anchor: .center, isSource: true)   // 0x1cdeea29c, 0x1d0177e50, 0x1d014c980
                .padding(.leading, -margins.leading)   // 0x1d014a7a0, 0x1d0147f80
                .padding(.trailing, -margins.trailing)   // 0x1d014a7c0, 0x1d0147f80
                .accessibilityHidden(true)   // 0x1d014b560
        }
    }

    // 0x1ce246dc4
    struct ControlsAndFooterButtonsView: View {
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics
        @Environment(\.colorSchemeContrast) var contrast
        @Environment(MCUI.NPVM.TransportControls.self) var transportControls

        // 0x1ce1115b0
        init() {
            _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce20c388
            _contrast = Environment(\.colorSchemeContrast)   // 0x1ce20c330
            _transportControls = Environment(MCUI.NPVM.TransportControls.self)   // 0x1cded0234, 0x1ce114c18, 0x1d0148150
        }

        // 0x1ce11432c
        var body: some View { fn_1ce113c24() }

        // 0x1ce113c24
        func fn_1ce113c24() -> some View {
            let showControls = !transportControls.isHidden   // 0x1cdfff154, 0x1ce20c308, 0x1ce114c18, 0x1d0143930
            return VStack(alignment: .center, spacing: nil) {   // 0x1d0149970, 0x1ce115164, 0x1d014c2d0
                fn_1ce113f20(showControls)
            }
            .fn_1cdf5a3c8()   // 0x1cdf5a3c8
        }

        // 0x1ce113f20
        @ViewBuilder
        func fn_1ce113f20(_ showControls: Bool) -> some View {
            TimeControlView()   // 0x1cdecfed8
                .padding(.bottom, deviceMetrics.fn_1ce12b58c())   // 0x1d014a790, 0x1cdec2854, 0x1ce12b58c, 0x1d014ba00
                .offset(x: 0, y: showControls ? 0 : 25)   // 0x1d014b940
            ControlsView(showControls: showControls)   // 0x1ce0babd0
            FooterButtons()   // 0x1ce11a4d0
            // 0x1cdec023c
        }
    }

    // 0x1ce23a9d4
    struct FullScreenContentView_CompactLandscape: View {
        @MCUI.RootController<A> var controller
        @Environment(MCUI.NPVM.WindowProperties.self) var windowProperties
        @Environment(\.displayedHostedContent) var hostedContentID
        @Environment(\.mcuiArtworkNamespace) var namespace
        @Environment(MCUI.NPVM.TransportControls.self) var transportControls

        // 0x1cdf8312c
        init() {
            _controller = MCUI.RootController<A>()   // 0x1cdebdf88
            _windowProperties = Environment(MCUI.NPVM.WindowProperties.self)   // 0x1cdeb0e54, 0x1d0148150
            _hostedContentID = Environment(\.displayedHostedContent)   // 0x1ce1f1530, 0x1cdee1c0c
            _namespace = Environment(\.mcuiArtworkNamespace)   // 0x1ce1f1558
            _transportControls = Environment(MCUI.NPVM.TransportControls.self)   // 0x1cded0234, 0x1d0148150
        }

        // 0x1cdf83230
        var body: some View { fn_1cdf80a8c() }

        // 0x1cdf80a8c
        func fn_1cdf80a8c() -> some View {
            let flag = windowProperties.deviceMetrics!.fn_1cdf3ffdc()   // 0x1cdebcc98, 0x1ce1f1810, 0x1cdf80b8c, 0x1cdf80bb4
            return ZStack(alignment: .center) {   // 0x1d014c730, 0x1cdf87e44, 0x1d014c2f0
                fn_1cdf810c4(flag)
            }
        }

        // 0x1cdf810c4
        @ViewBuilder
        func fn_1cdf810c4(_ flag: Bool) -> some View {
            if flag {   // 0x1cdf81478
                MCUI.FullWindowHostedContentView<A>()   // 0x1cdf81b04
            }
            if !flag || hostedContentID == nil {   // 0x1cdec8c80, 0x1cdf8151c
                MCUI.CompactLandscapeLayout<A>(
                    deviceMetrics: windowProperties.deviceMetrics!,   // 0x1cdebcc98, 0x1ce1f1810, 0x1cdf81630
                    safeAreaInsets: windowProperties.safeAreaInsets,   // 0x1cdebcc98, 0x1ce1f1848
                    showFooter: !transportControls.isHidden   // 0x1cdfff154, 0x1ce1f1870, 0x1cdf81734
                ) {   // 0x1cdf87ec0, 0x1cdfa63c8
                    fn_1cdf81c7c(flag)
                }
            }
            // 0x1cdf87e9c, 0x1cdec023c
        }

        // 0x1cdf81c7c
        @ViewBuilder
        func fn_1cdf81c7c(_ flag: Bool) -> some View {
            VStack(alignment: .center, spacing: 20) {   // 0x1d0149970, 0x1cdf87ed0, 0x1d014c2d0
                fn_1cdf826e8()
            }
            .frame(maxHeight: .infinity)   // 0x1d014c730, 0x1d014b900
            MCUI.MetadataAndControlsView<A>()   // 0x1cdf82b94
            FooterButtons()   // 0x1ce11a4d0
                .environment(\.styleHostedContentToggleButtonAsToggle, !flag)   // 0x1ce1f18c0, 0x1d014af80
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)   // 0x1d014c710, 0x1d014b900
                .background(alignment: .center) {   // 0x1d014c730, 0x1ce0bae68, 0x1d014aea0
                    MCUI.NowPlayingContrastSensitiveBackdrop()   // 0x1cdf82bfc
                }
            // 0x1cdec023c
        }

        // 0x1cdf826e8
        @ViewBuilder
        func fn_1cdf826e8() -> some View {
            ArtworkContainerView(geometryIDs: [.primary, .video])   // 0x1ee6a0ae8, 0x1ce023afc
                .aspectRatio(1, contentMode: .fit)   // 0x1d016cdc0
            BannerView(bannerViewModel: controller.viewModel.banner)   // 0x1cded78c8, 0x1ce119fdc
            // 0x1cdec023c
        }
    }

    // 0x1ce246280
    struct FullScreenContentView_RegularExtended: View {
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics

        // 0x1ce0f6d88
        init() {
            _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce20a8d0
        }

        // 0x1ce0f6dbc
        var body: some View { fn_1ce0f6690() }

        // 0x1ce0f6690
        func fn_1ce0f6690() -> some View {
            VStack(alignment: .center, spacing: nil) {   // 0x1d0149970, 0x1d014c2d0, 0x1ce0f80bc, 0x1ce0f69b4
                ContentView()   // 0x1ce0f6c5c
                if deviceMetrics.layout == .regularExtended {   // 0x1cdec2854
                    FooterButtons()   // 0x1ce11a4d0
                }
                // 0x1cdec023c
            }
            .fn_1cdfdc360(deviceMetrics.layoutMargins)   // 0x1cdec2854, 0x1cdfdc360
            .padding(.bottom, deviceMetrics.layoutMargins.bottom)   // 0x1d014a790, 0x1cdec2854, 0x1d014ba00
        }
    }

    // 0x1ce2462dc
    fileprivate struct ContentView: View {
        @MCUI.RootController<A> var controller
        @Environment(\.mcuiDisplayedArtworkTreatment) var artworkTreatment
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics
        @Environment(\.displayedHostedContent) var hostedContent
        @Environment(MCUI.NPVM.WindowProperties.self) var windowProperties
        @Environment(\.mcuiArtworkNamespace) var namespace
        @Environment(MCUI.NPVM.TrackSections.self) var trackSections

        // 0x1ce0f6c5c
        init() {
            _controller = MCUI.RootController<A>()   // 0x1cdebdf88
            _artworkTreatment = Environment(\.mcuiDisplayedArtworkTreatment)   // 0x1ce20aa10
            _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce20a8d0
            _hostedContent = Environment(\.displayedHostedContent)   // 0x1ce20aa38
            _windowProperties = Environment(MCUI.NPVM.WindowProperties.self)   // 0x1cdeb0e54, 0x1d0148150
            _namespace = Environment(\.mcuiArtworkNamespace)   // 0x1ce20aa60
            _trackSections = Environment(MCUI.NPVM.TrackSections.self)   // 0x1cded3764, 0x1d0148150
        }

        // 0x1ce0f8ab8
        var body: some View { fn_1ce0f6f34() }

        // 0x1ce0f6f34
        func fn_1ce0f6f34() -> some View {
            let layout = AnyLayout(MCUI.NowPlayingGrabberAligningLayout())   // 0x1ce0f9f08, 0x1d014c840
            return layout {   // 0x1ce0f9e80, 0x1cdfa63c8
                fn_1ce0f743c()
            }
        }

        // 0x1ce0f743c
        @ViewBuilder
        func fn_1ce0f743c() -> some View {
            let isSingleColumn = hostedContent == nil   // 0x1cdec8c80, 0x1ce0f6dc0
            DefaultContentView(isSingleColumn: isSingleColumn)   // 0x1ce0f7a84
                .padding(.trailing, isSingleColumn ? 0 : 51)   // 0x1d014a7c0, 0x1d014ba00
            if let hostedContent {   // 0x1cdec8c80
                VStack(alignment: .center, spacing: nil) {   // 0x1d0149970, 0x1ce0f9ef8, 0x1d014c2d0
                    fn_1ce0f80e0(hostedContent)
                }
                .fn_1ce004374()   // 0x1ce004374
                .padding(.top, deviceMetrics.layoutMargins.top)   // 0x1d014a780, 0x1cdec2854, 0x1d014ba00
                .transition(MCUI.fn_1cdffc808())   // 0x1cdffc808, 0x1d014af20
            }
            // 0x1cdec023c
        }

        // 0x1ce0f80e0
        @ViewBuilder
        func fn_1ce0f80e0(_ id: MCUI.NPVM.NowPlayingHostedContentID) -> some View {
            if fn_1ce0f6e48() {   // 0x1ce0f8418
                TrackSectionsButton()   // 0x1ce01735c
                    .modifier(TrackSectionsPlatterModifier())   // 0x1ce00442c, 0x1d014ba30
                    .padding(.leading, -16)   // 0x1d014a7a0, 0x1d014ba00
                    .padding(.trailing, -16)   // 0x1d014a7c0, 0x1d014ba00
                    .zIndex(100)   // 0x1ce171fdc, 0x1d014b960
                    .transition(OpacityTransition())   // 0x1d0149580, 0x1ce0fd03c
            }
            controller.hostedContent.fn_1cdfd5bb4(id)   // 0x1cded78c8, 0x1cdfd5bb4
                .transition(MCUI.fn_1cdffc808())   // 0x1cdffc808, 0x1d014af20
            // 0x1cdec023c
        }

        // 0x1ce0f6e48
        func fn_1ce0f6e48() -> Bool {
            !trackSections.sections.isEmpty   // 0x1cdfff528, 0x1ce20ada8
        }
    }

    // 0x1ce24636c
    fileprivate struct DefaultContentView: View {
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics
        @MCUI.RootController<A> var controller
        var isSingleColumn: Bool

        // 0x1ce0f7a84
        init(isSingleColumn: Bool) {
            _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce20a8d0
            _controller = MCUI.RootController<A>()   // 0x1cdebdf88
            self.isSingleColumn = isSingleColumn
        }

        // 0x1ce0f9cfc
        var body: some View { fn_1ce0f8abc() }

        // 0x1ce0f8abc
        func fn_1ce0f8abc() -> some View {
            VStack(alignment: .center, spacing: nil) {   // 0x1d0149970, 0x1ce0fa07c, 0x1d014c2d0
                fn_1ce0f8eec()
            }
            .padding(.top, deviceMetrics.layoutMargins.top)   // 0x1d014a780, 0x1cdec2854, 0x1d014ba00
        }

        // 0x1ce0f8eec
        @ViewBuilder
        func fn_1ce0f8eec() -> some View {
            ArtworkContainerView(geometryIDs: [.primary, .video])   // 0x1ee6b2ea0, 0x1ce023afc
                .padding(.bottom, 12)   // 0x1d014a790, 0x1d014ba00
            Group {   // 0x1ce0fa088, 0x1cdee2d84
                fn_1ce0f9698()
            }
            .frame(width: fn_1ce0f9b90(), height: nil, alignment: .center)   // 0x1ce0f9b90, 0x1d014c730, 0x1d014b8f0
            // 0x1cdec023c
        }

        // 0x1ce0f9698
        @ViewBuilder
        func fn_1ce0f9698() -> some View {
            DefaultMetadataAndContextMenuView()   // 0x1ce1343a8
            BannerView(bannerViewModel: controller.viewModel.banner)   // 0x1cded78c8, 0x1ce119fdc
            TimeControlView()   // 0x1cdecfed8
                .padding(.bottom, deviceMetrics.fn_1ce12b58c())   // 0x1d014a790, 0x1cdec2854, 0x1ce12b58c, 0x1d014ba00
            ControlsView()   // 0x1ce0bab98
            // 0x1cdec023c
        }

        // 0x1ce0f9b90
        func fn_1ce0f9b90() -> CGFloat? {
            guard isSingleColumn else { return nil }
            let width = deviceMetrics.size!.width - deviceMetrics.layoutMargins.leading - deviceMetrics.layoutMargins.trailing   // 0x1cdec2854
            let height = deviceMetrics.size!.height   // 0x1cdec2854
            let rect = CGRect(x: 0, y: 0, width: width, height: height)
            let slice = rect.divided(atDistance: rect.width * 0.5 + -30, from: .minXEdge).slice   // 0x1d014e630, 0x1d014e5a0
            return slice.width + -51   // 0x1d014e630
        }
    }

    // 0x1ce23fa64
    struct TrackSectionsButton: View {
        @Environment(MCUI.NPVM.TrackSections.self) var trackSections
        @Environment(\.layout) var layout: MCUI.DeviceMetricsLayout?

        // 0x1ce01735c
        init() {
            _trackSections = Environment(MCUI.NPVM.TrackSections.self)   // 0x1cded3764, 0x1d0148150
            _layout = Environment(\.layout)   // 0x1ce1fdb38
        }

        // 0x1ce01a34c
        var body: some View { fn_1ce0183bc() }

        // 0x1ce0183bc
        func fn_1ce0183bc() -> some View {
            Button {   // 0x1ce021a7c
                fn_1ce0191b0()
            } label: {   // 0x1ce021a94
                fn_1ce0193a4()
            }   // 0x1d014c150
            .buttonStyle(PlainButtonStyle())   // 0x1d0148d80, 0x1d014af40
            .padding(.trailing, 0)   // 0x1d014a7c0, 0x1d014ba00
            .fn_1cdee9428("trackSectionsPlatterButton", attributes: ["isPlatterExpanded=\(trackSections.isExpanded)"])   // 0x1cdfff528, 0x1ce1fdae0, 0x1cdee9428
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)   // 0x1e0107498, 0x1d013d450, 0x1d014b260
            .accessibilityHint(trackSections.isExpanded ? MCUI.global_1e63782b8 : MCUI.global_1e63782c8)   // 0x1cdfff528, 0x1ce1fdae0, 0x1cdfe8b5c, 0x1cdfe8ca4, 0x1d0178100
        }

        // 0x1ce0191b0
        func fn_1ce0191b0() {
            withAnimation(MCUI.global_1e6378340) {   // 0x1ce00b0c0, 0x1d0148680
                fn_1ce019294()   // 0x1ce021ae4
            }
        }

        // 0x1ce019294
        func fn_1ce019294() {
            trackSections.isExpanded.toggle()   // 0x1cdfff528, 0x1ce1fdae0
        }

        // 0x1ce0193a4
        func fn_1ce0193a4() -> some View {
            HStack(alignment: .center, spacing: nil) {   // 0x1d0149640, 0x1d014c1b0
                fn_1ce019824()   // 0x1ce021aac
            }
            .padding(fn_1ce0182c4())   // 0x1ce021744, 0x1d014b9f0
            .contentShape(Rectangle(), eoFill: false)   // 0x1cdeeea4c, 0x1d014b090
        }

        // 0x1ce019824
        @ViewBuilder
        func fn_1ce019824() -> some View {
            MCUI.TitleView<A>()   // 0x1ce01a244
            Spacer()
            Image(icon: "chevron.down")   // 0x1d014bf80
                .padding(.leading, 2)   // 0x1d014a7a0, 0x1d0147f80
                .font(Font.body.bold())   // 0x1d014a8b0, 0x1d014a8c0, 0x1ce1fde08
                .imageScale(.small)   // 0x1e010ac18, 0x1ce1fde38
                .rotationEffect(.radians(trackSections.isExpanded ? .pi : 0), anchor: .center)   // 0x1cdfff528, 0x1ce1fdae0, 0x1ce1f66f8, 0x1d014c980
                .accessibilityLabel(String(localized: String.LocalizationValue("Show all"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: nil))   // 0x1d013d470, 0x1d015f380, 0x1d014b430
                .accessibilityAddTraits(.isButton)   // 0x1d0149890, 0x1d0148b60
                .accessibilityRemoveTraits(.isImage)   // 0x1d0149880, 0x1d0148b80
                .hoverEffect(.lift, isEnabled: true)   // 0x1d0148f20, 0x1d014afa0
            // 0x1cdec023c
        }

        // 0x1ce0182c4
        func fn_1ce0182c4() -> EdgeInsets {
            var inset: CGFloat = 16
            if trackSections.isExpanded {   // 0x1cdfff528, 0x1ce1fdae0
                inset = layout == .regularExtended ? 16 : 8   // 0x1cdeb2e54
            }
            return EdgeInsets(top: 12, leading: inset, bottom: 12, trailing: inset)
        }
    }

    // 0x1ce23edcc
    struct TrackSectionsPlatterModifier: ViewModifier {
        @Environment(MCUI.NPVM.TrackSections.self) var trackSections
        @Environment(\.mcuiArtworkNamespace) var namespace

        // 0x1ce00442c
        init() {
            _trackSections = Environment(MCUI.NPVM.TrackSections.self)   // 0x1cded3764, 0x1d0148150
            _namespace = Environment(\.mcuiArtworkNamespace)   // 0x1ce1fb368
        }

        // 0x1ce006a50
        func body(content: Content) -> some View { fn_1ce004cc4(content) }

        // 0x1ce004cc4
        func fn_1ce004cc4(_ content: Content) -> some View {
            content
                .fn_1ce004374()   // 0x1ce00524c
                .background(alignment: .center) {   // 0x1d014c730, 0x1ce00c77c, 0x1d014aea0
                    fn_1ce005398(content)
                }
        }

        // 0x1ce005398
        @ViewBuilder
        func fn_1ce005398(_ content: Content) -> some View {
            if !trackSections.sections.isEmpty {   // 0x1cdfff528, 0x1ce1fb7b0
                VStack(alignment: .center, spacing: nil) {   // 0x1d0149970, 0x1ce00c8d4, 0x1d014c2d0
                    fn_1ce005c24(content)
                }
                .matchedGeometryEffect(id: trackSections.isExpanded ? "trackSectionsPlatter.expanded" : "trackSectionsPlatter.collapsed",
                                       in: namespace, properties: .frame, anchor: .center, isSource: false)   // 0x1ce1fb258, 0x1cdeea29c, 0x1d0177e50, 0x1d014c980, 0x1d0178160
                .animation(MCUI.global_1e6378340, value: trackSections.isExpanded)   // 0x1ce00b0c0, 0x1ce1fb258, 0x1d014bad0
            }
        }

        // 0x1ce005c24
        @ViewBuilder
        func fn_1ce005c24(_ content: Content) -> some View {
            MCUI.BackgroundPlatter(foreground: content) {   // 0x1ce0065f0, 0x1ce00c8ec
                Self.fn_1ce006540()
            }
            .layoutPriority(1)   // 0x1d016ce70
            .accessibilitySortPriority(1)   // 0x1d0178180
            .accessibilityHidden(!trackSections.isExpanded)   // 0x1ce1fb258, 0x1d0148b50
            ZStack(alignment: .top) {   // 0x1d014c710
                fn_1ce00679c()
            }
            .frame(height: trackSections.isExpanded ? nil : 0)   // 0x1ce1fb258, 0x1d014c730, 0x1d01483e0
        }

        // 0x1ce006540
        static func fn_1ce006540() -> some View {
            MCUI.ExpandedTrackSectionsContent<A>()   // 0x1ce00c798
                .padding(.top, -12)   // 0x1d014a780, 0x1d014ba00
        }

        // 0x1ce00679c
        @ViewBuilder
        func fn_1ce00679c() -> some View {
            MCUI.PlatterShadow()
            if trackSections.isExpanded {   // 0x1cdfff528, 0x1ce1fb258
                MCUI.PlatterSpacer()
            }
        }
    }

    // 0x1ce247548
    struct FooterButtons: View {
        @MCUI.RootController<A> var controller
        @EnvironmentObject var debug: MCUI.NPVM.Debug
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics

        // 0x1ce11a4d0
        init() {
            _controller = MCUI.RootController<A>()   // 0x1cdebdf88
            _debug = EnvironmentObject()   // 0x1ce0b9ff4, 0x1ce120674, 0x1d0148f80
            _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce20d708
        }

        // 0x1ce11b6e8
        var body: some View { fn_1ce11aaf0() }

        // 0x1ce11aaf0
        func fn_1ce11aaf0() -> some View {
            fn_1ce11b3bc()   // 0x1ce11b3bc
                .labelStyle(IconOnlyLabelStyle())   // 0x1d0149690, 0x1d014af00
                .dynamicTypeSize(.large)   // 0x1e01074b8, 0x1d014b250
                .font(MCUI.global_1e6378610.0)   // 0x1e6366e30, 0x1ce12003c, 0x1d014b840
                .frame(height: MCUI.global_1e6378610.1)   // 0x1d014c730, 0x1d014b8f0
                .overlay(alignment: Alignment(horizontal: .leading, vertical: .firstTextBaseline)) {   // 0x1d0149980, 0x1d0149600, 0x1d014b9d0
                    fn_1ce11b460()   // 0x1ce12150c
                }
        }

        // 0x1ce11b3bc
        private func fn_1ce11b3bc() -> ButtonsView {
            ButtonsView(footerLayoutConfiguration: controller.footerButtonLayout.layout)   // 0x1cded78c8, 0x1ce247e30, 0x1ce11b660
        }

        // 0x1ce11b460
        @ViewBuilder
        func fn_1ce11b460() -> some View {
            if debug.showFooterBaseline {   // 0x1ce11b49c
                Color.white   // 0x1d014be30
                    .frame(height: 1)   // 0x1d014c730, 0x1d01483e0
                    .alignmentGuide(.firstTextBaseline) { $0[.firstTextBaseline] }   // 0x1ce11b638
            }
        }

        // 0x1ce2475a4
        private struct ButtonsView: View {
            let footerLayoutConfiguration: MCUI.NowPlayingFooterLayout.Layout
            @Environment(\.self) var environment

            // 0x1ce11b660
            init(footerLayoutConfiguration: MCUI.NowPlayingFooterLayout.Layout) {
                self.footerLayoutConfiguration = footerLayoutConfiguration
                _environment = Environment(\.self)   // 0x1ce20d8c8
            }

            // 0x1ce11d94c
            var body: some View { fn_1ce11c580() }

            // 0x1ce11c580
            @ViewBuilder
            func fn_1ce11c580() -> some View {
                let result = Self.fn_1ce11b6ec(footerLayoutConfiguration, MCUI.fn_1cdee07b4(_environment))   // 0x1ce121920, 0x1cdee07b4, 0x1ce11b6ec
                switch result {
                case .case0(let ids):
                    HStack(alignment: .firstTextBaseline, spacing: nil) {   // 0x1d0149600, 0x1d014c1b0, 0x1ce121998
                        Self.fn_1ce11ce78(ids)
                    }
                case .case1(let ids):
                    HStack(alignment: .firstTextBaseline, spacing: nil) {   // 0x1d014c1b0, 0x1ce12198c
                        Self.fn_1ce11d508(ids)
                    }
                case .case2(let ids, let spacing):
                    HStack(alignment: .firstTextBaseline, spacing: spacing) {   // 0x1d014c1b0, 0x1ce12196c
                        Self.fn_1ce11d7a8(ids)
                    }
                }
                // 0x1ce121978, 0x1cdecc424
            }

            // 0x1ce11b6ec
            enum fn_1ce11b6ec_Result {
                case case0([MCUI.NowPlayingButtonID])
                case case1([MCUI.NowPlayingButtonID])
                case case2([MCUI.NowPlayingButtonID], spacing: CGFloat)
            }

            // 0x1ce11b6ec
            static func fn_1ce11b6ec(_ layout: MCUI.NowPlayingFooterLayout.Layout, _ environment: EnvironmentValues) -> fn_1ce11b6ec_Result {
                switch environment.mcuiDeviceMetrics.layout {   // 0x1ee69e170, 0x1cdee37b8, 0x1d0149500
                case .regularExtended:
                    switch layout {
                    case .split(_, let large):   // 0x1ce11beec
                        var ids: [MCUI.NowPlayingButtonID] = MCUI.fn_1ce11a908(large.leading(environment).values).filter { $0 != .spacer }   // 0x1ce11a908, 0x1ce0bbef0
                        ids.append(contentsOf: [.spacer])   // 0x1cdf45914, 0x1ee6b4090
                        ids.append(contentsOf: MCUI.fn_1ce11a908(large.trailing(environment).values).filter { $0 != .spacer })   // 0x1ce11a908, 0x1cdf45914
                        return .case2(ids, spacing: 40)   // 0x1ce1219c0
                    case .single(let single):   // 0x1ce11b828
                        var ids: [MCUI.NowPlayingButtonID] = []
                        for id in MCUI.fn_1ce11a908(single(environment).values) {   // 0x1ce11a908
                            ids.append(id)   // 0x1ce073a38
                        }
                        return .case2(ids, spacing: 40)   // 0x1ce1219c0
                    }
                case .compactLandscape:   // 0x1ce11bc2c
                    let standard: (EnvironmentValues) -> MCUI.NowPlayingLayoutBuilder.Component<MCUI.NowPlayingButtonID> = switch layout {
                    case .split(let standard, _): standard.layout   // 0x1ce1219c0
                    case .single(let single): single
                    }
                    return .case0(MCUI.fn_1ce11a908(standard(environment).values).filter { $0 != .spacer })   // 0x1ce11a908, 0x1ce0bbef0
                default:   // 0x1ce11b948
                    let standard: (EnvironmentValues) -> MCUI.NowPlayingLayoutBuilder.Component<MCUI.NowPlayingButtonID> = switch layout {
                    case .split(let standard, _): standard.layout   // 0x1ce1219c0
                    case .single(let single): single
                    }
                    return .case1(MCUI.fn_1ce11a908(standard(environment).values).filter { $0 != .spacer })   // 0x1ce11a908, 0x1ce0bbef0
                }
            }

            // 0x1ce11ce78
            static func fn_1ce11ce78(_ ids: [MCUI.NowPlayingButtonID]) -> some View {
                ForEach(ids, id: \.value) { id in   // 0x1ce20d968, 0x1cdee8944, 0x1ce1219a4
                    fn_1ce11cfcc(id, ids)
                }
            }

            // 0x1ce11cfcc
            @ViewBuilder
            static func fn_1ce11cfcc(_ id: MCUI.NowPlayingButtonID, _ ids: [MCUI.NowPlayingButtonID]) -> some View {
                FooterButtonView(id: id, isAlignedToLeadingEdge: id == ids.first)   // 0x1ce0bc224, 0x1ce20d708
                if id != ids.last {   // 0x1ce0bc224
                    Spacer()
                }
                // 0x1cdec023c
            }

            // 0x1ce11d508
            static func fn_1ce11d508(_ ids: [MCUI.NowPlayingButtonID]) -> some View {
                ForEach(ids, id: \.value) { id in   // 0x1ce20d968, 0x1cdee8944, 0x1ce1219b0
                    fn_1ce11d63c(id)
                }
            }

            // 0x1ce11d63c
            static func fn_1ce11d63c(_ id: MCUI.NowPlayingButtonID) -> some View {
                FooterButtonView(id: id, isAlignedToLeadingEdge: false)   // 0x1ce20d708
                    .frame(minWidth: nil, idealWidth: nil, maxWidth: .infinity, minHeight: nil, idealHeight: nil, maxHeight: nil, alignment: .center)   // 0x1d014c730, 0x1d014b900
            }

            // 0x1ce11d7a8
            static func fn_1ce11d7a8(_ ids: [MCUI.NowPlayingButtonID]) -> some View {
                ForEach(ids, id: \.value) { id in   // 0x1ce20d968, 0x1cdee8944, 0x1ce1219b8
                    fn_1ce11d8c8(id)
                }
            }

            // 0x1ce11d8c8
            static func fn_1ce11d8c8(_ id: MCUI.NowPlayingButtonID) -> FooterButtonView {
                FooterButtonView(id: id, isAlignedToLeadingEdge: false)   // 0x1ce20d708
            }
        }

        // 0x1ce247634
        private struct FooterButtonView: View {
            let id: MCUI.NowPlayingButtonID
            var isAlignedToLeadingEdge: Bool
            @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics

            // 0x1ce11d8c8
            init(id: MCUI.NowPlayingButtonID, isAlignedToLeadingEdge: Bool) {
                self.id = id
                self.isAlignedToLeadingEdge = isAlignedToLeadingEdge
                _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce20d708
            }

            // 0x1ce11e30c
            var body: some View { fn_1ce11d950() }

            // 0x1ce11d950
            @ViewBuilder
            func fn_1ce11d950() -> some View {
                switch id {
                case .spacer:   // 0x1ce0bbef0, 0x1ce0bc224
                    Spacer()
                case .route:   // 0x1ce1b0214, 0x1ce0bc224
                    MCUI.NowPlayingRouteButton(useHorizontalRouteButton: isAlignedToLeadingEdge || deviceMetrics.layout == .regularExtended)   // 0x1cdec2854, 0x1ce1b16f0
                        .fn_1ce11e21c()
                default:
                    if case .lookup(let lookupID) = id.value {
                        MCUI.LookupView<A>(id: lookupID)   // 0x1ce1c7998
                            .fn_1ce11e21c()
                            .fn_1ce0fb15c(id: MCUI.NPVM.NowPlayingGeometryIdentifier(matchedGeometryEffectID: id.geometryID), isActive: true)   // 0x1ce0bbd58
                    } else {
                        EmptyView()
                    }
                }
            }
        }
    }

    // 0x1ce24a594
    struct OverlayView: View {
        @MCUI.RootController<A> var controller

        // 0x1ce17789c
        init() {
            _controller = MCUI.RootController<A>()   // 0x1cdebdf88
        }

        // 0x1ce176ca8
        var body: some View { fn_1ce176b00() }

        // 0x1ce176b00
        func fn_1ce176b00() -> A.Lookup.Lookup? {
            let provider = controller.viewProvider   // 0x1cded78c8, 0x1ce176c38
            return provider.view(for: MCUI.NowPlayingLookupID(id: .internal("Overlay")))   // 0x1ce213860, 0x1cdeebf70, 0x1cdeea158
        }
    }
}

extension MCUI {
    // 0x1ce24c0c4
    struct NowPlayingRouteButton: View {
        @EnvironmentObject var routeObserver: MCUI.NowPlayingRouteObserver
        @Environment(\.colorSchemeContrast) var contrast
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics
        @Environment(\.pixelLength) var pixelLength
        var useHorizontalRouteButton: Bool

        init(useHorizontalRouteButton: Bool) {
            _routeObserver = EnvironmentObject()   // 0x1cded7d00, 0x1ce120674, 0x1d0148f80
            _contrast = Environment(\.colorSchemeContrast)   // 0x1ce20d618
            _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce20d708
            _pixelLength = Environment(\.pixelLength)   // 0x1ce20dbb0
            self.useHorizontalRouteButton = useHorizontalRouteButton
        }

        // 0x1ce1b0210
        var body: some View { fn_1ce1afdb4() }

        // 0x1ce1afdb4
        func fn_1ce1afdb4() -> some View {
            Color.clear   // 0x1d014be10
                .frame(width: 28, height: nil, alignment: .center)   // 0x1d014c730, 0x1d01483e0
                .overlay(alignment: useHorizontalRouteButton ? .leading : .top) {   // 0x1d014c740, 0x1d014c710
                    MCUI.RouteButton(useHorizontalRouteButton: useHorizontalRouteButton)   // 0x1cded7d00, 0x1d0148f80, 0x1ce217438
                        .offset(x: useHorizontalRouteButton ? -28 : 0, y: 0)
                }
                .alignmentGuide(.firstTextBaseline) { dimensions in fn_1ce1b01b0(dimensions) }   // 0x1d0149600, 0x1ce1b19ac
        }

        // 0x1ce1b01b0
        nonisolated func fn_1ce1b01b0(_ dimensions: ViewDimensions) -> CGFloat {
            dimensions[.firstTextBaseline] - (useHorizontalRouteButton ? 12 : 9)   // 0x1d0149600, 0x1d01489b0
        }
    }

    // 0x1ce24c0a8
    struct RouteButton: UIViewRepresentable {
        @EnvironmentObject var routeObserver: MCUI.NowPlayingRouteObserver
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics
        var useHorizontalRouteButton: Bool

        init(useHorizontalRouteButton: Bool) {
            _routeObserver = EnvironmentObject()   // 0x1cded7d00, 0x1ce1b1818, 0x1d0148f80
            _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce217438
            self.useHorizontalRouteButton = useHorizontalRouteButton
        }

        // 0x1ce1b07f4
        func makeUIView(context: Context) -> UIView { fn_1ce1b024c(context) }

        // 0x1ce1b024c
        func fn_1ce1b024c(_ context: Context) -> UIView {
            let routeButton = MPRouteButton()   // 0x1ce1b0280
            routeButton.isExclusiveTouch = true   // 0x1ce1b0294
            let font = UIFont.preferredFont(forTextStyle: .caption1, compatibleWith: UITraitCollection(preferredContentSizeCategory: .large))   // 0x1ce1b02d0, 0x1ce1b02ec
            routeButton.font = font.fn_1cdfc09f4(.semibold)   // 0x1e015d9b0, 0x1cdfc09f4, 0x1ce1b0320
            routeButton.hitRectInsets = UIEdgeInsets(top: -10, left: -28, bottom: -20, right: -28)   // 0x1ce1b033c
            routeButton.setContentHuggingPriority(UILayoutPriority(1000), for: .horizontal)   // 0x1ce1b0354
            routeButton.setContentHuggingPriority(UILayoutPriority(1000), for: .vertical)   // 0x1ce1b0364
            routeButton.addTarget(context.coordinator, action: #selector(Coordinator.onTouchDown(_:)), for: .touchDown)   // 0x1d014a460, 0x1ce1b03a4
            routeButton.addTarget(context.coordinator, action: #selector(Coordinator.onTouchUpOutside(_:)), for: .touchUpOutside)   // 0x1d014a460, 0x1ce1b03d4
            routeButton.addTarget(context.coordinator, action: #selector(Coordinator.onTouchUpInside(_:)), for: .touchUpInside)   // 0x1d014a460, 0x1ce1b0404
            routeButton.accessoryImage = UIImage.icon(systemName: "airplayaudio")!   // 0x1ce1b0440, 0x1ce1b0460
            routeButton.accessibilityIdentifier = Bundle.main.fn_1ce0ae860() + "." + "nowPlaying.route"   // 0x1ce1b0480, 0x1ce0ae860, 0x1ce1b04b0, 0x1ce1b04c4, 0x1ce1b04e8
            let textStyleConfiguration = UIImage.SymbolConfiguration(textStyle: .title3)   // 0x1e015d978, 0x1ce1b0510
            routeButton.preferredSymbolConfiguration = textStyleConfiguration.applying(UIImage.SymbolConfiguration(weight: .semibold))   // 0x1ce1b0528, 0x1ce1b0540, 0x1ce1b0560
            routeButton.minimumContentSizeCategory = .large   // 0x1ce1b0570
            routeButton.maximumContentSizeCategory = .large   // 0x1ce1b057c
            routeButton.addInteraction(UIPointerInteraction(delegate: context.coordinator))   // 0x1d014a460, 0x1ce1b05a8, 0x1ce1b05bc
            context.coordinator.routeButton = routeButton   // 0x1d014a460, 0x1e63689b0
            return MCUI.ContainerView(routeButton: routeButton)   // 0x1ce1b0c04, 0x1e63689a0, 0x1ce1b0634, 0x1ce1b0648
        }

        // 0x1ce1b07f8
        func updateUIView(_ uiView: UIView, context: Context) { fn_1ce1b0684(uiView, context) }

        // 0x1ce1b0684
        func fn_1ce1b0684(_ uiView: UIView, _ context: Context) {
            guard let routeButton = context.coordinator.routeButton else { return }   // 0x1d014a460, 0x1e63689b0
            if let route = routeObserver.route {   // 0x1d01475c0
                routeButton.isRouteLabelHidden = !route.isRoutingToWirelessDevice()   // 0x1ce1b073c, 0x1ce1b0748
                routeButton.route = route   // 0x1ce1b0754
                uiView.setNeedsLayout()   // 0x1ce1b075c
            }
            routeButton.routeLabelAxis = useHorizontalRouteButton ? 0 : 1   // 0x1ce1b076c
            routeButton.tintColor = UIColor.tintColor   // 0x1ce1b078c, 0x1ce1b07a4
        }

        // 0x1ce1b07fc
        func makeCoordinator() -> Coordinator {
            Coordinator()   // 0x1ce1b0e9c, 0x1ce1b081c
        }

        // 0x1ce1b0830
        func sizeThatFits(_ proposal: ProposedViewSize, uiView: UIView, context: Context) -> CGSize? { fn_1ce1b11a4(context) }

        // 0x1ce1b11a4
        func fn_1ce1b11a4(_ context: Context) -> CGSize? {
            guard let routeButton = context.coordinator.routeButton else { return nil }   // 0x1d014a460, 0x1e63689b0
            if routeButton.routeLabelAxis == 1 {   // 0x1ce1b1208
                let width = min(routeButton.intrinsicContentSize.width, 168)   // 0x1ce1b121c
                let height = routeButton.intrinsicContentSize.height   // 0x1ce1b1230
                let insets = routeButton.isRouteLabelHidden ? routeButton.hitRectInsets : UIEdgeInsets.zero   // 0x1ce1b1240, 0x1ce1b124c, 0x1e015ff60
                return CGSize(width: width - insets.left - insets.right, height: height - insets.top - insets.bottom)
            }
            let size = routeButton.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude))   // 0x1ce1b1284
            return CGSize(width: size.width + 28 + 28, height: size.height + 10 + 20)
        }

        // 0x1ce24c014
        final class Coordinator: NSObject, UIPointerInteractionDelegate {
            weak var routeButton: MPRouteButton?
            lazy var mediaControls: MPMediaControls = MPMediaControls()   // 0x1ce1b0c28

            // 0x1ce1b0dec
            override init() {
                routeButton = nil   // 0x1ce1b0e1c
                super.init()   // 0x1ce1b0e3c
            }

            // 0x1ce1b0c94
            @objc func onTouchDown(_ sender: UIView) {
                mediaControls.sourceView = sender   // 0x1ce1b0c28, 0x1ce1b0cc8
                mediaControls.startPrewarming()   // 0x1ce1b0ce4
            }

            // 0x1ce1b0d14
            @objc func onTouchUpOutside(_ sender: UIView) {
                mediaControls.stopPrewarming()   // 0x1ce1b0c28, 0x1ce1b0d4c
            }

            // 0x1ce1b0d80
            @objc func onTouchUpInside(_ sender: UIView) {
                mediaControls.present()   // 0x1ce1b0c28, 0x1ce1b0db8
            }

            // 0x1ce1b0ec0
            func pointerInteraction(_ interaction: UIPointerInteraction, styleFor region: UIPointerRegion) -> UIPointerStyle? { fn_1ce1b1304(interaction) }

            // 0x1ce1b1304
            func fn_1ce1b1304(_ interaction: UIPointerInteraction) -> UIPointerStyle? {
                guard let view = interaction.view else { return nil }   // 0x1ce1b1468
                let preview = UITargetedPreview(view: view)   // 0x1ce1b148c
                let shape = UIPointerShape.roundedRect(view.frame.insetBy(dx: -6, dy: -6), radius: 8)   // 0x1ce1b1498, 0x1d014e640, 0x1e015df50
                return UIPointerStyle(effect: .highlight(preview), shape: shape)   // 0x1e015e010, 0x1d01783f0
            }
        }
    }

    // 0x1ce24bfd8
    fileprivate final class ContainerView: UIView {
        var routeButton: MPRouteButton

        init(routeButton: MPRouteButton) {
            self.routeButton = routeButton   // 0x1e63689a0
            super.init(frame: .zero)   // 0x1ce1b0634
            addSubview(routeButton)   // 0x1ce1b0648
        }

        // 0x1ce1b0b30
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        // 0x1ce1b0ae8
        override func layoutSubviews() { fn_1ce1b0928() }

        // 0x1ce1b0928
        func fn_1ce1b0928() {
            super.layoutSubviews()   // 0x1ce1b0964
            if routeButton.routeLabelAxis == 1 {   // 0x1ce1b0978
                let size = routeButton.sizeThatFits(CGSize(width: 168, height: CGFloat.greatestFiniteMagnitude))   // 0x1ce1b0998
                routeButton.frame = CGRect(origin: routeButton.frame.origin, size: size)   // 0x1ce1b09a8, 0x1ce1b09b8
                routeButton.center = CGPoint(x: center.x, y: routeButton.center.y)   // 0x1ce1b09c0, 0x1ce1b09cc, 0x1ce1b09d8
                let frame = routeButton.frame   // 0x1ce1b09e0
                routeButton.frame = CGRect(x: frame.origin.x, y: 10, width: frame.width, height: frame.height)   // 0x1ce1b0ac4
            } else {
                let size = routeButton.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude))   // 0x1ce1b09fc
                routeButton.frame = CGRect(origin: routeButton.frame.origin, size: size)   // 0x1ce1b0a0c, 0x1ce1b0a1c
                let sizedFrame = routeButton.frame   // 0x1ce1b0a24
                routeButton.frame = CGRect(x: 28, y: sizedFrame.origin.y, width: sizedFrame.width, height: sizedFrame.height)   // 0x1ce1b0a30
                let centerY = center.y   // 0x1ce1b0a38
                let frame = routeButton.frame   // 0x1ce1b0a44
                routeButton.frame = CGRect(x: frame.midX - frame.width * 0.5, y: centerY - frame.height * 0.5, width: frame.width, height: frame.height)   // 0x1d014e5f0, 0x1d014e630, 0x1d014e5c0, 0x1ce1b0ac4
            }
        }
    }

    // 0x1ce2476ac
    struct VibrancyModifier: ViewModifier {
        @Environment(\.colorSchemeContrast) var contrast

        init() {
            _contrast = Environment(\.colorSchemeContrast)   // 0x1ce20d618
        }

        // 0x1ce11e658
        func body(content: Content) -> some View { fn_1ce11e34c(content) }

        // 0x1ce11e34c
        func fn_1ce11e34c(_ content: Content) -> some View {
            let isStandard = contrast == .standard   // 0x1cded828c, 0x1e0108590, 0x1d0177d20
            return content
                .blendMode(isStandard ? .plusLighter : .normal)   // 0x1e010b4f8, 0x1e010b530
                .environment(\.tintColor, isStandard ? global_1e6378260 : Color.accentColor)   // 0x1ce20dc70, 0x1cdfe7f50, 0x1d014bbf0
                .foregroundStyle(isStandard ? global_1e6378260 : Color.accentColor)   // 0x1cdfe7f50, 0x1d014bbf0
        }
    }

    // 0x1ce2467a4
    struct PublishGeometryModifier: ViewModifier {
        @Environment(\.mcuiArtworkNamespace) var namespace
        @EnvironmentObject var geometry: MCUI.NPVM.Geometry
        var id: MCUI.NPVM.NowPlayingGeometryIdentifier
        var isActive: Bool

        init(id: MCUI.NPVM.NowPlayingGeometryIdentifier, isActive: Bool) {
            _namespace = Environment(\.mcuiArtworkNamespace)   // 0x1ce20b0f0
            _geometry = EnvironmentObject()   // 0x1cdeeebbc, 0x1ce0fcd04, 0x1d0148f80
            self.id = id
            self.isActive = isActive
        }

        // 0x1ce0fb7d8
        func body(content: Content) -> some View { fn_1ce0fb370(content) }

        // 0x1ce0fb370
        func fn_1ce0fb370(_ content: Content) -> some View {
            var matchedID = id.matchedGeometryEffectID   // 0x1ce0fc1c8
            if !isActive {
                matchedID.append("_inactive")   // 0x1ce0fb408
            }
            return content
                .matchedGeometryEffect(id: matchedID, in: namespace, properties: .frame, anchor: .center, isSource: isActive)   // 0x1cdeea29c, 0x1d0177e50, 0x1d014c980
                .onAppear { fn_1ce0fb5a8() }   // 0x1ce0fc200
                .onDisappear { fn_1ce0fb6c4() }   // 0x1ce0fc208
        }

        // 0x1ce0fb5a8
        func fn_1ce0fb5a8() {
            geometry.visibleViews.insert(id)   // 0x1d01475b0, 0x1ce075598
        }

        // 0x1ce0fb6c4
        func fn_1ce0fb6c4() {
            geometry.visibleViews.remove(id)   // 0x1d01475b0, 0x1ce0fc478
        }
    }
}

extension View {
    // 0x1ce11e21c
    func fn_1ce11e21c() -> ModifiedContent<Self, MCUI.VibrancyModifier> {
        modifier(MCUI.VibrancyModifier())   // 0x1ce121b70, 0x1d014ba30
    }

    // 0x1ce0fb15c
    func fn_1ce0fb15c(id: MCUI.NPVM.NowPlayingGeometryIdentifier, isActive: Bool) -> ModifiedContent<Self, MCUI.PublishGeometryModifier> {
        modifier(MCUI.PublishGeometryModifier(id: id, isActive: isActive))   // 0x1d014ba30
    }
}

extension MCUI {
    // 0x1ce23fac0
    fileprivate struct TitleView<A: NowPlayingController>: View {
        @Environment(MCUI.NPVM.TrackSections.self) var trackSections
        @MCUI.RootController<A> var controller
        @Environment(MCUI.NPVM.TimeControl.self) var timeControl
        @Environment(\.layout) var layout: MCUI.DeviceMetricsLayout?

        // 0x1ce01a244
        init() {
            _trackSections = Environment(MCUI.NPVM.TrackSections.self)   // 0x1cded3764, 0x1d0148150
            _controller = MCUI.RootController<A>()   // 0x1cdebdf88
            _timeControl = Environment(MCUI.NPVM.TimeControl.self)   // 0x1cdeee720, 0x1d0148150
            _layout = Environment(\.layout)   // 0x1ce1fdb38
        }

        // 0x1ce01b490
        var body: some View { fn_1ce01a350() }

        // 0x1ce01a350
        func fn_1ce01a350() -> some View {
            let section = trackSections.fn_1ce0178b4()   // 0x1cdfff528, 0x1ce0178b4
            let fonts: (Font, Font) = layout == .regularExtended   // 0x1cdeb2e54
                ? (Font.title3.weight(.semibold), Font.subheadline)   // 0x1d014a980, 0x1d014a940, 0x1d014a990, 0x1d014a830
                : (Font.body.bold(), Font.caption2)   // 0x1d014a8b0, 0x1d014a8c0, 0x1d014a9e0
            let title: String
            if let section, !trackSections.isExpanded {   // 0x1cdfff528, 0x1ce1fdae0
                title = section.title
            } else {
                title = MCUI.global_1e63782d8   // 0x1cdfe8dec
            }
            return Text(title)   // 0x1cdeef1c8, 0x1d014ace0
                .geometryGroup()   // 0x1ce1fe078
                .font(fonts.0)   // 0x1ce1fde08
                .modifier(MCUI.AutomationModifier(identifier: "trackSectionsPlatterButtonTitle", attributes: []))   // 0x1e0169448, 0x1ce1fe098
                .accessibilityLabel(MCUI.global_1e63782d8)   // 0x1cdfe8dec, 0x1ce021d24, 0x1d014b430
                .accessibilityValue(trackSections.isExpanded ? "" : title)   // 0x1cdfff528, 0x1ce1fdae0, 0x1d0148b30
                .lineLimit(1)   // 0x1ce1fe0c0
                .contextMenu { fn_1ce01ae3c(section) }   // 0x1ce021eec, 0x1d014af60
                .onChange(of: timeControl.snapshot, initial: true) { fn_1ce01b2c0() }   // 0x1cdfff134, 0x1ce1fe0f0, 0x1ce021f54, 0x1ce021f60, 0x1d014ba60
        }

        // 0x1ce01ae3c
        func fn_1ce01ae3c(_ section: MCUI.NowPlayingTrackSection?) -> some View {
            controller.viewProvider.view(for: MCUI.NowPlayingLookupID(id: .internal("TrackSectionMenuItems")))   // 0x1cded78c8, 0x1cdeebf70, 0x1cded7c40
                .environment(\.mcuiNowPlayingTrackSection, section)   // 0x1ce1fe120, 0x1d014af80
        }

        // 0x1ce01b2c0
        func fn_1ce01b2c0() {
            let trackSections = self.trackSections   // 0x1cdfff528
            var time: Double = 0
            if let snapshot = timeControl.snapshot {   // 0x1cdfff134, 0x1ce1fe0f0
                let now = Date.now.timeIntervalSinceReferenceDate   // 0x1d013c870, 0x1d0153df0
                time = max(0, min(snapshot.elapsedDuration + snapshot.rate * (now - snapshot.snapshotTime), snapshot.duration))
            }
            trackSections.fn_1ce0173e8(time, false)   // 0x1ce0173e8
        }
    }

    // 0x1ce23fa0c
    struct NowPlayingTrackSectionKey: EnvironmentKey {
        static var defaultValue: NowPlayingTrackSection? { nil }   // 0x1ce02138c
    }
}

extension EnvironmentValues {
    // 0x1ce01b140, 0x1ce01b1dc, 0x1ce01b21c
    var mcuiNowPlayingTrackSection: MCUI.NowPlayingTrackSection? {
        get { self[MCUI.NowPlayingTrackSectionKey.self] } set { self[MCUI.NowPlayingTrackSectionKey.self] = newValue }
    }
}

extension MCUI.NPVM.TrackSections {
    // 0x1ce0178b4
    func fn_1ce0178b4() -> MCUI.NowPlayingTrackSection? {
        guard case .inSection(let index)? = playheadPosition, sections.indices.contains(index) else { return nil }   // 0x1ce1fdb08, 0x1ce1fda90
        return sections[index].section   // 0x1ce1fda90
    }

    // 0x1ce0173e8
    func fn_1ce0173e8(_ time: Double, _ force: Bool) {
        if !force, case .inSection(let index)? = playheadPosition, sections.indices.contains(index) {   // 0x1ce1fdb08, 0x1ce1fda90
            let section = sections[index].section   // 0x1ce1fda90
            if section.startTime <= time && time <= section.endTime { return }
        }
        let position = fn_1ce01f4ac(time)   // 0x1ce01f4ac
        if playheadPosition != position {   // 0x1ce1fdb08
            playheadPosition = position   // 0x1ce01f28c
        }
    }

    // 0x1ce01f4ac
    func fn_1ce01f4ac(_ time: Double) -> MCUI.NPVM.RelativePlayheadPosition? {
        if sections.isEmpty { return nil }   // 0x1ce1fda90, 0x1ce01f55c
        let cells = sections   // 0x1ce1fda90
        var index = cells.count
        while index > 0 {
            index -= 1   // 0x1ce01f5c0
            let section = cells[index].section
            if section.startTime > time { continue }   // 0x1ce01f5fc
            if time > section.endTime { continue }   // 0x1ce01f60c
            return .inSection(index: index)   // 0x1ce01f614
        }
        var playedSectionCount = 0
        for cell in sections where cell.section.endTime < time {   // 0x1ce1fda90, 0x1ce01f6a4
            playedSectionCount += 1   // 0x1ce01f6ac
        }
        return .betweenSections(playedSectionCount: playedSectionCount)   // 0x1ce01f6e8
    }
}

extension View {
    // 0x1cdfdc360
    func fn_1cdfdc360(_ insets: EdgeInsets) -> some View {
        padding(.leading, insets.leading)   // 0x1d014a7a0, 0x1d014ba00
            .padding(.trailing, insets.trailing)   // 0x1d014a7c0, 0x1d014ba00
    }

    // 0x1ce004374
    @MainActor func fn_1ce004374() -> ModifiedContent<Self, MCUI.ExpandedPlatterPositionModifier> {
        modifier(MCUI.ExpandedPlatterPositionModifier())   // 0x1ce00524c, 0x1d014ba30
    }

    // 0x1cdf5a3c8
    @MainActor func fn_1cdf5a3c8() -> ModifiedContent<Self, MCUI.NowPlayingControlsVisibilityModifier> {
        modifier(MCUI.NowPlayingControlsVisibilityModifier())   // 0x1cded0234, 0x1cdf5a454, 0x1d0148150, 0x1d014ba30
    }
}

extension MCUI {
    // 0x1ce2397f0
    struct NowPlayingControlsVisibilityModifier: ViewModifier {
        @Environment(NPVM.TransportControls.self) var transportControls

        // 0x1cdf5a3bc
        func body(content: Content) -> some View { fn_1cdf5a0e0(content) }

        // 0x1cdf5a0e0
        func fn_1cdf5a0e0(_ content: Content) -> some View {
            let isHidden = transportControls.isHidden   // 0x1cdfff154, 0x1cdf5a454, 0x1d0143930
            return content
                .offset(isHidden ? CGSize(width: 0, height: 40) : .zero)   // 0x1ce1ee560
                .animation(.interpolatingSpring(mass: 1, stiffness: isHidden ? 986 : 300, damping: isHidden ? 62 : 40, initialVelocity: 0)) {   // 0x1d014c790, 0x1d016d040
                    Self.fn_1cdf5a314($0, !isHidden)   // 0x1cdf5a528
                }
        }

        // 0x1cdf5a314
        static func fn_1cdf5a314<V: View>(_ content: V, _ isVisible: Bool) -> some View {
            content.opacity(isVisible ? 1 : 0)
        }
    }
}

extension MCUI {
    // 0x1ce23eed8
    struct BackgroundPlatter<A: View, B: View>: View {
        let foreground: A
        let content: B
        @Environment(NPVM.TrackSections.self) var trackSections
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        var __collapsedHeight: LazyState<CGFloat> = LazyState(wrappedValue: 0)   // 0x1ce006a6c, 0x1cdee21d4
        var _collapsedHeight: CGFloat { get { __collapsedHeight.wrappedValue } nonmutating set { __collapsedHeight.wrappedValue = newValue } }

        // 0x1ce0065f0
        init(foreground: A, content: () -> B) {
            _trackSections = Environment(NPVM.TrackSections.self)   // 0x1cded3764, 0x1d0148150
            _layout = Environment(\.layout)   // 0x1ce1fb7e0
            self.foreground = foreground
            self.content = content()
        }

        // 0x1ce00800c
        var body: some View { fn_1ce006ce0() }

        // 0x1ce006ce0
        func fn_1ce006ce0() -> some View {
            VStack(alignment: .center, spacing: nil) {   // 0x1d014c2d0, 0x1ce00d7e8
                fn_1ce0071dc()
            }
            .background(alignment: .center) {   // 0x1d014aea0, 0x1ce00d800
                fn_1ce0079ac()
            }
            .clipped(antialiased: false)   // 0x1d01781f0
        }

        // 0x1ce0071dc
        @ViewBuilder
        func fn_1ce0071dc() -> some View {
            foreground
                .hidden()   // 0x1d0169850
                .onGeometryChange(for: CGFloat.self, of: { proxy in   // 0x1ce0ede38
                    // 0x1ce00790c
                    proxy.size.height
                }, action: { value in
                    // 0x1ce00dcc8, 0x1ce007938
                    __collapsedHeight.wrappedValue = value
                })
            if trackSections.isExpanded {   // 0x1cdfff528, 0x1ce1fb258
                content
                    .transition(AnyTransition.scale(scale: layout == .regularExtended ? 1 : 0.95, anchor: .top).combined(with: .opacity))   // 0x1cdeb2e54, 0x1d016e560, 0x1d0148450, 0x1d014af20
            }
            // 0x1cdec023c
        }

        // 0x1ce0079ac
        func fn_1ce0079ac() -> some View {
            Rectangle()
                .fill(MCUI.ContrastSensitiveShapeStyle(regularContrast: AnyShapeStyle(Color.white.opacity(0.08).blendMode(.plusLighter)), highContrast: AnyShapeStyle(MCUI.global_1e63782a0)))   // 0x1d014be70, 0x1d01483f0
                .clipShape(RoundedRectangle(cornerRadius: __collapsedHeight.wrappedValue * 0.5, style: .continuous))   // 0x1d014c880
                .background(alignment: .center) {
                    MCUI.NowPlayingContrastSensitiveBackdrop()   // 0x1ce1fbcb8
                }
                .onGeometryChange(for: CGRect.self, of: { proxy in
                    // 0x1ce007e9c
                    proxy.frame(in: .global)
                }, action: { value in
                    // 0x1ce00da70, 0x1ce007fa8
                    trackSections.platterFrame = value
                })
        }
    }

    // 0x1cdfe8038
    static let global_1e63782a0 = Color(uiColor: UIColor.quaternarySystemFill)

    // 0x1ce23ee70
    struct ExpandedTrackSectionsContent<A: NowPlayingController>: View {
        @Environment(\.layout) var layout: DeviceMetricsLayout?

        // 0x1ce006540
        init() {
            _layout = Environment(\.layout)   // 0x1ce1fb7e0
        }

        // 0x1ce009454
        var body: some View { fn_1ce0086e4() }

        // 0x1ce0086e4
        func fn_1ce0086e4() -> some View {
            VStack(alignment: .leading, spacing: nil) { Self.fn_1ce0089b8() }   // 0x1d0149980, 0x1d014c2d0, 0x1ce00d584
        }

        // 0x1ce0089b8
        @ViewBuilder static func fn_1ce0089b8() -> some View {
            NowPlayingTrackSectionsAnnotationView()   // 0x1cded3764, 0x1d0148150, 0x1ce1fb7e0
                .padding(.leading, 16)   // 0x1d014a7a0, 0x1d0147f80
                .padding(.trailing, 16)   // 0x1d014a7c0, 0x1d0147f80
                .padding(.top, 4)   // 0x1d014a780, 0x1d0147f80
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)   // 0x1e01074a0, 0x1d013d450, 0x1d014b260
            TrackSectionsContainer<A, _>(content: fn_1ce0091fc())   // 0x1ce0091fc
                .padding(.top, 6)   // 0x1d014a780, 0x1d014ba00
        }

        // 0x1ce0091fc
        static func fn_1ce0091fc() -> some View {
            VStack(alignment: .leading, spacing: nil) { MCUI.NowPlayingView<A>.TrackSectionsPicker() }   // 0x1d0149980, 0x1d014c2d0, 0x1ce00d79c
                .padding(.leading, 16)   // 0x1d014a7a0, 0x1d014ba00
                .padding(.trailing, 16)   // 0x1d014a7c0, 0x1d014ba00
                .padding(.bottom, 10)   // 0x1d014a790, 0x1d014ba00
        }
    }

    // 0x1ce23f02c
    struct TrackSectionsContainer<A: NowPlayingController, Content: View>: View {
        let content: Content

        // 0x1ce00aae4
        var body: some View { fn_1ce009458() }

        // 0x1ce009458
        func fn_1ce009458() -> some View {
            ViewThatFits(in: .vertical) { Self.fn_1ce0095a0(content) }   // 0x1d014a750, 0x1ce00e718, 0x1d01483a0
        }

        // 0x1ce0095a0
        @ViewBuilder static func fn_1ce0095a0(_ content: Content) -> some View {
            content
            MCUI.ShownWhenAppeared(content: { ScrollableContent(content: content) }, placeholder: { Color.clear })   // 0x1ce00e748, 0x1ce0098fc, 0x1ce009ac4, 0x1d014be10, 0x1ce1ddda4
        }

        // 0x1ce23f17c
        struct ScrollableContent: View {
            let content: Content
            @Environment(MCUI.NPVM.TrackSections.self) var trackSections

            // 0x1ce0099e0
            init(content: Content) {
                self.content = content
                _trackSections = Environment(MCUI.NPVM.TrackSections.self)   // 0x1cded3764, 0x1d0148150
            }

            // 0x1ce00aae0
            var body: some View { fn_1ce009aec() }

            // 0x1ce009aec
            func fn_1ce009aec() -> some View {
                ZStack(alignment: .bottom) {   // 0x1d014c720, 0x1ce00ecec, 0x1d014c2f0
                    FadeBackdrop(isSource: true)   // 0x1ce00a3e4
                    ScrollViewReader { proxy in fn_1ce00a540(proxy) }   // 0x1ce00ee24, 0x1d016c670
                        .contentMargins(.trailing, 2, for: .scrollIndicators)   // 0x1d014a7c0, 0x1d0149f20, 0x1d014b1d0
                        .contentMargins(.bottom, 16, for: .scrollIndicators)   // 0x1d014a790, 0x1d0149f20, 0x1d014b1d0
                    FadeBackdrop(isSource: false)   // 0x1ce00a32c
                        .mask(alignment: .center) { Self.fn_1ce00a950() }   // 0x1d014c730, 0x1d01781d0
                }
            }

            // 0x1ce00a540
            func fn_1ce00a540(_ proxy: ScrollViewProxy) -> some View {
                ScrollView(.vertical, showsIndicators: true) { content }   // 0x1d014a750, 0x1ce00eee0, 0x1cdf267ec
                    .onAppear { fn_1ce00a894(proxy) }   // 0x1ce00ef0c, 0x1d014ba40
            }

            // 0x1ce00a894
            func fn_1ce00a894(_ proxy: ScrollViewProxy) {
                proxy.scrollTo(trackSections.fn_1ce0178b4(), anchor: .center)   // 0x1cdfff528, 0x1ce0178b4, 0x1d014c980, 0x1d0148c70
            }

            // 0x1ce00a950
            static func fn_1ce00a950() -> LinearGradient {
                LinearGradient(gradient: Gradient(colors: [Color.clear, Color.black]), startPoint: .top, endPoint: .bottom)   // 0x1d014be10, 0x1d014bdf0, 0x1d014c960, 0x1d014c970, 0x1d014c590, 0x1d0148760
            }

            // 0x1ce23f22c
            struct FadeBackdrop: View {
                var isSource: Bool

                // 0x1ce00aacc
                var body: some View { fn_1ce00aa14() }

                // 0x1ce00aa14
                func fn_1ce00aa14() -> some View {
                    MCUI.BackdropLayerView(groupName: "MediaCoreUI.NowPlayingView.TrackSectionsScrollableContentFade", captureOnly: isSource)
                        .frame(width: nil, height: 24, alignment: .center)   // 0x1d014c730, 0x1d01483e0
                }
            }
        }
    }

    // 0x1ce23f074
    struct NowPlayingTrackSectionsAnnotationView: View {
        @Environment(NPVM.TrackSections.self) var trackSections
        @Environment(\.layout) var layout: DeviceMetricsLayout?

        // 0x1ce008c84
        init() {
            _trackSections = Environment(NPVM.TrackSections.self)   // 0x1cded3764, 0x1d0148150
            _layout = Environment(\.layout)   // 0x1ce1fb7e0
        }

        // 0x1ce00aecc
        var body: some View { fn_1ce00aae8() }

        // 0x1ce00aae8
        @ViewBuilder func fn_1ce00aae8() -> some View {
            if let annotation = trackSections.annotation {   // 0x1cdfff528, 0x1ce1fbf38
                let fonts: (Font, Font) = layout == .regularExtended   // 0x1cdeb2e54
                    ? (Font.title3.weight(.semibold), Font.subheadline)   // 0x1d014a980, 0x1d014a940, 0x1d014a990, 0x1d014a830
                    : (Font.body.bold(), Font.caption2)   // 0x1d014a8b0, 0x1d014a8c0, 0x1d014a9e0
                annotation
                    .font(fonts.1)   // 0x1d014ac10
                    .modifier(_ForegroundStyleModifier(style: MCUI.ContrastSensitiveShapeStyle(regularContrast: AnyShapeStyle(global_1e6378260.blendMode(.plusLighter)), highContrast: AnyShapeStyle(HierarchicalShapeStyle.secondary))))   // 0x1e6361f18, 0x1e010b4f8, 0x1d0149fa0, 0x1d01483f0
                    .modifier(MCUI.AutomationModifier(identifier: "trackSectionsCustomAnnotation", attributes: []))   // 0x1e0169448, 0x1ce1fbf60
            }
        }
    }

    // 0x1ce23ee34
    struct PlatterShadow: View {
        @Environment(NPVM.TrackSections.self) var trackSections
        @EnvironmentObject var debug: NPVM.Debug

        // 0x1ce00679c
        init() {
            _trackSections = Environment(NPVM.TrackSections.self)   // 0x1cded3764, 0x1d0148150
            _debug = EnvironmentObject()   // 0x1ce0b9ff4, 0x1d0148f80
        }

        // 0x1ce0083e4
        var body: some View { fn_1ce008010() }

        // 0x1ce008010
        func fn_1ce008010() -> some View {
            MCUI.NowPlayingContrastSensitiveBackdrop()   // 0x1ce1fbcb8
                .frame(maxHeight: 64)   // 0x1d0148e60
                .overlay(alignment: .center) {
                    debug.showGradientMasks ? Color.red : nil   // 0x1ce0081a0
                }
                .mask(alignment: .center) {
                    LinearGradient(gradient: Gradient(colors: [Color.black, Color.clear]), startPoint: .top, endPoint: .bottom)   // 0x1d014c590, 0x1d0148760
                }
                .opacity(trackSections.isExpanded ? 1 : 0)   // 0x1cdfff528, 0x1ce1fb258
                .allowsHitTesting(false)   // 0x1ce008344
        }
    }

    // 0x1ce23ee10
    struct PlatterSpacer: View {
        @Environment(NPVM.TransportControls.self) var transportControls
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: NPVM.DeviceMetrics

        // 0x1ce00679c
        init() {
            _transportControls = Environment(NPVM.TransportControls.self)   // 0x1cded0234, 0x1d0148150
            _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce1fb3a8
        }

        // 0x1ce0086e0
        var body: some View { fn_1ce0083f4() }

        // 0x1ce0083f4
        func fn_1ce0083f4() -> some View {
            Color.clear   // 0x1d014be10
                .contentShape(Rectangle())
                .frame(minWidth: nil, idealWidth: nil, maxWidth: nil, minHeight: fn_1ce008538(), idealHeight: nil, maxHeight: nil, alignment: .center)   // 0x1d014c730, 0x1d0148e60
        }

        // 0x1ce008538
        func fn_1ce008538() -> CGFloat? {
            if transportControls.isHidden {   // 0x1cdfff154, 0x1ce1fbd08
                return deviceMetrics.size!.height * 0.3   // 0x1cdec2854
            }
            switch deviceMetrics.layout {   // 0x1cdec2854
            case .compactLandscape:
                return deviceMetrics.size!.height * 0.05   // 0x1cdec2854, 0x1ce1fb108
            case .regularExtended:
                return deviceMetrics.size!.height * 0.3   // 0x1cdec2854
            default:
                return nil
            }
        }
    }

    // 0x1ce23edb0
    struct ExpandedPlatterPositionModifier: ViewModifier {
        @Environment(NPVM.TrackSections.self) var trackSections
        @Environment(\.mcuiArtworkNamespace) var namespace
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: NPVM.DeviceMetrics

        // 0x1ce00524c
        init() {
            _trackSections = Environment(NPVM.TrackSections.self)   // 0x1cded3764, 0x1d0148150
            _namespace = Environment(\.mcuiArtworkNamespace)   // 0x1ce1fb368
            _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce1fb3a8
        }

        // 0x1ce00b62c
        func body(content: Content) -> some View { fn_1ce00b124(content) }

        // 0x1ce00b124
        func fn_1ce00b124(_ content: Content) -> some View {
            let offset: CGFloat = deviceMetrics.layout! == .regularExtended ? 0 : 8   // 0x1cdec2854
            return content.overlay(alignment: .center) { fn_1ce00b328(offset) }   // 0x1d014c730, 0x1ce00b328
        }

        // 0x1ce00b328
        func fn_1ce00b328(_ offset: CGFloat) -> some View {
            Color.clear   // 0x1d014be10
                .matchedGeometryEffect(id: "trackSectionsPlatter.expanded", in: namespace, properties: .frame, anchor: .center, isSource: true)   // 0x1cdeea29c, 0x1d0177e50, 0x1d014c980
                .padding(.leading, (deviceMetrics.layout == .regularExtended ? -16 : 0) - offset)   // 0x1d014a7a0, 0x1cdec2854, 0x1d0147f80
                .padding(.trailing, (deviceMetrics.layout == .regularExtended ? -16 : 0) - offset)   // 0x1d014a7c0, 0x1cdec2854, 0x1d0147f80
                .padding(.bottom, -offset)   // 0x1d014a790, 0x1d0147f80
        }
    }

    // 0x1ce23b6c4
    struct NowPlayingGrabberAligningLayout: Layout {
        typealias Cache = Void   // 0x1cdef0478

        // 0x1cdf4985c
        func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
            proposal.replacingUnspecifiedDimensions()
        }

        // 0x1cdfa2634
        func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
            fn_1cdfa2704(bounds, proposal, subviews)
        }

        // 0x1cdfa2704
        func fn_1cdfa2704(_ bounds: CGRect, _ proposal: ProposedViewSize, _ subviews: Subviews) {
            switch subviews.count {   // 0x1cdfa2a20
            case 1:
                subviews[0].place(at: CGPoint(x: bounds.midX, y: bounds.midY), anchor: .center, proposal: proposal)   // 0x1d0148750, 0x1d0148570
            case 2:
                let first = subviews[0]   // 0x1d0148750
                let second = subviews[1]   // 0x1d0148750
                let (slice, remainder) = bounds.divided(atDistance: bounds.width * 0.5 + -30, from: .minXEdge)   // 0x1d014e5a0
                second.place(at: remainder.origin, anchor: .topLeading, proposal: ProposedViewSize(width: remainder.size.width, height: remainder.size.height))   // 0x1d0148570
                first.place(at: slice.origin, anchor: .topLeading, proposal: ProposedViewSize(width: slice.size.width, height: slice.size.height))   // 0x1d0148570
            default:
                break
            }
        }
    }
}

extension MCUI {
    // 0x1ce2484cc
    struct HostedContentView<A: NowPlayingController>: View {
        @RootController<A> var controller
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics
        @Environment(\.mcuiArtworkNamespace) var namespace
        @Environment(\.displayedHostedContent) var hostedContent
        @Environment(\.colorScheme) var colorScheme
        @Environment(\.colorSchemeContrast) var contrast

        // 0x1ce134bb8
        init() {
            _controller = RootController<A>()   // 0x1cdebdf88
            _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce20f220
            _namespace = Environment(\.mcuiArtworkNamespace)   // 0x1ce20f530
            _hostedContent = Environment(\.displayedHostedContent)   // 0x1ce20f570, 0x1cdee1c0c
            _colorScheme = Environment(\.colorScheme)   // 0x1ce20f260
            _contrast = Environment(\.colorSchemeContrast)   // 0x1ce20f298
        }

        // 0x1ce136020
        var body: some View { fn_1ce134d00() }

        // 0x1ce134d00
        @ViewBuilder
        func fn_1ce134d00() -> some View {
            if deviceMetrics.layout != .regularExtended, deviceMetrics.layout != nil {   // 0x1ce135390
                Color.clear   // 0x1d014be10
                    .background(alignment: .center) { fn_1ce1356bc() }   // 0x1d014c730, 0x1ce139b90, 0x1d014aea0
                    .matchedGeometryEffect(id: MCUI.global_1e6378660, in: namespace, properties: .frame, anchor: .center, isSource: false)   // 0x1cdeea29c, 0x1ce138f6c, 0x1ce139b9c, 0x1d0178160
                    .accessibilityHidden(hostedContent == nil)   // 0x1cdec8c80, 0x1d014b560
            } else {
                EmptyView()   // 0x1ce1353a0
            }
        }

        // 0x1ce1356bc
        @ViewBuilder
        func fn_1ce1356bc() -> some View {
            if let hostedContent {   // 0x1cdec8c80
                controller.hostedContent.fn_1cdfd5bb4(hostedContent)   // 0x1cded78c8, 0x1cdfd5bb4
                    .environment(\.mcui.nowPlayingHorizontalPadding, deviceMetrics.layoutMargins.leading)   // 0x1ce20f718, 0x1cdec2854, 0x1d014af80
                    .colorScheme(contrast == .standard ? .dark : colorScheme)   // 0x1cded828c, 0x1e0108590, 0x1e0106860, 0x1cdeccfe0, 0x1d016cde0
                    .transition(MCUI.fn_1cdffc808())   // 0x1cdffc808, 0x1d014af20
                    .ignoresSafeArea(.all, edges: .bottom)   // 0x1d014a790, 0x1d0148c20, 0x1d014b2b0
            }
        }
    }

    // 0x1ce138f6c
    static let global_1e6378660 = NPVM.NowPlayingGeometryIdentifier(matchedGeometryEffectID: "hostedContent")

    // 0x1ce00aed0
    @MainActor static func fn_1ce00aed0() -> AnyTransition {
        AnyTransition.asymmetric(   // 0x1d0148400
            insertion: AnyTransition.offset(x: 0, y: 170).animation(MCUI.global_1e7926780)   // 0x1d0177a40, 0x1cdfb492c, 0x1d0148470
                .combined(with: AnyTransition.opacity.animation(.timingCurve(0.42, 0, 0.58, 1, duration: 0.18).delay(0))),   // 0x1d0148440, 0x1d014c760, 0x1d014c7a0, 0x1d0148450
            removal: AnyTransition.offset(x: 0, y: 130).animation(MCUI.global_1e7926640)   // 0x1d0177a40, 0x1cdfb4968, 0x1d0148470
                .combined(with: AnyTransition.opacity.animation(.timingCurve(0.42, 0, 0.58, 1, duration: 0.1).delay(0)))   // 0x1d0148440, 0x1d014c760, 0x1d014c7a0, 0x1d0148450
        )
    }

    // 0x1cdffc808
    @MainActor static func fn_1cdffc808() -> AnyTransition {
        AnyTransition.asymmetric(
            insertion: .modifier(active: HostedContentTransition(isActive: true, isInserting: true), identity: HostedContentTransition(isActive: false, isInserting: true)),   // 0x1cdffc900
            removal: .modifier(active: HostedContentTransition(isActive: true, isInserting: false), identity: HostedContentTransition(isActive: false, isInserting: false))   // 0x1cdffc9ac
        )   // 0x1cdffc9ec
    }

    // 0x1ce23eb5c
    struct HostedContentTransition: ViewModifier {
        @Environment(\.mcuiContentActiveTransition) var activeContentTransition
        @Environment(NPVM.WindowProperties.self) var windowProperties
        var isActive: Bool
        var isInserting: Bool

        // 0x1cdffc8b0
        init(isActive: Bool, isInserting: Bool) {
            _activeContentTransition = Environment(\.mcuiContentActiveTransition)   // 0x1ce1facb0
            _windowProperties = Environment(NPVM.WindowProperties.self)   // 0x1cdeb0e54, 0x1d0148150
            self.isActive = isActive
            self.isInserting = isInserting
        }

        // 0x1cdffc4d8
        func body(content: Content) -> some View { fn_1cdffbc6c(content) }

        // 0x1cdffbc6c
        @MainActor func fn_1cdffbc6c(_ content: Content) -> some View {
            let kind = fn_1cdffbffc()   // 0x1cdffbd5c
            let scaleAnimation: Animation?
            switch kind {
            case 0:
                scaleAnimation = isInserting ? MCUI.global_1e7926780 : .timingCurve(0.33, 0, 0.2, 1, duration: 0.3)   // 0x1cdffbda4
            case 2:
                scaleAnimation = MCUI.global_1e7926780   // 0x1cdffbdc8
            default:
                scaleAnimation = nil
            }
            let opacityAnimation: Animation?
            if kind < 2 {
                opacityAnimation = .timingCurve(0.42, 0, 0.58, 1, duration: isInserting ? 0.3 : 0.18).delay(isInserting ? 0.07 : 0)   // 0x1cdffbee8, 0x1cdffbef4
            } else if kind == 2 {
                opacityAnimation = .timingCurve(0.42, 0, 0.58, 1, duration: 0.18).delay(0)   // 0x1cdffbee8, 0x1cdffbef4
            } else {
                opacityAnimation = nil
            }
            return content
                .animation(scaleAnimation) { fn_1cdffc288($0) }   // 0x1cdffe28c, 0x1d016d040
                .animation(opacityAnimation) { fn_1cdffc42c($0) }   // 0x1cdffe404, 0x1d016d040
        }

        // 0x1cdffbffc
        @MainActor func fn_1cdffbffc() -> Int {
            guard let transition = activeContentTransition else { return 3 }   // 0x1cded8b28
            let layout = windowProperties.deviceMetrics!.layout   // 0x1cdebcc98, 0x1ce1fa9a8
            if layout == .regularExtended {
                return windowProperties.isViewTransitioning ? 3 : 0   // 0x1cdebcc98, 0x1ce1fae78
            }
            guard transition.fn_1cdff8b88() else { return 0 }   // 0x1cdff8b88
            guard layout == .compactLandscape else { return 2 }
            return windowProperties.deviceMetrics!.fn_1cdf3ffdc() ? 1 : 2   // 0x1cdebcc98, 0x1ce1fa9a8, 0x1cdf3ffdc
        }

        // 0x1cdffc288
        @MainActor func fn_1cdffc288(_ content: PlaceholderContentView<Content>) -> some View {
            let scale: CGFloat = isActive ? (fn_1cdffbffc() == 0 ? 0.9 : 1) : 1   // 0x1cdffc2f0
            let offsetHeight: CGFloat = isActive && fn_1cdffbffc() == 2 ? (isInserting ? 0.95 : 0.99) : 0   // 0x1cdffc368
            return content
                .modifier(PopScaleEffect(scale: scale).ignoredByLayout())
                .modifier(OffsetEffect(offset: CGSize(width: 0, height: offsetHeight)))
        }

        // 0x1cdffc42c
        @MainActor func fn_1cdffc42c<V: View>(_ content: PlaceholderContentView<V>) -> some View {
            content.opacity(isActive ? 0 : 1)
        }
    }

    // 0x1cdfb492c
    static let global_1e7926780: Animation = .interpolatingSpring(mass: 1, stiffness: 350, damping: 40)

    // 0x1ce23eb10
    struct PopScaleEffect: GeometryEffect {
        var scale: CGFloat

        // 0x1cdffcb3c, 0x1cdffc5f8, 0x1cdffcb68
        var animatableData: CGFloat {
            get { scale }
            set { scale = newValue }
        }

        // 0x1cdffc658, 0x1cdffc4dc
        func effectValue(size: CGSize) -> ProjectionTransform {
            ProjectionTransform(
                CGAffineTransform(translationX: -(size.width * 0.5), y: -(size.height * 0.5))
                    .concatenating(CGAffineTransform(scaleX: scale, y: scale))
                    .concatenating(CGAffineTransform(translationX: size.width * 0.5, y: size.height * 0.5))
            )
        }
    }

    // 0x1ce23d4d8
    struct OffsetEffect: GeometryEffect {
        var offset: CGSize

        // 0x1cdfdbaa4, 0x1cdfdbab0
        var animatableData: CGSize.AnimatableData {
            get { offset.animatableData }
            set { offset.animatableData = newValue }
        }

        // 0x1cdfdba40
        func effectValue(size: CGSize) -> ProjectionTransform {
            ProjectionTransform(CGAffineTransform(translationX: size.width * offset.width, y: size.height * offset.height))
        }
    }
}

extension MCUI.NPVM.HostedContent.Transition {
    // 0x1cdff8b88
    func fn_1cdff8b88() -> Bool {
        if from != nil { return to == nil }
        return to != nil
    }
}

extension MCUI.NowPlayingView {
    // 0x1ce23fb64
    struct TrackSectionsPicker: View {
        @Environment(MCUI.NPVM.TrackSections.self) var trackSections
        @Environment(MCUI.NPVM.HostedContent.self) var hostedContent
        @Environment(MCUI.NPVM.TimeControl.self) var timeControl
        @MCUI.RootController<A> var controller

        // 0x1ce017738
        init() {
            _trackSections = Environment(MCUI.NPVM.TrackSections.self)   // 0x1cded3764, 0x1d0148150
            _hostedContent = Environment(MCUI.NPVM.HostedContent.self)   // 0x1cdeb1300, 0x1d0148150
            _timeControl = Environment(MCUI.NPVM.TimeControl.self)   // 0x1cdeee720, 0x1d0148150
            _controller = MCUI.RootController<A>()   // 0x1cdebdf88
        }

        // 0x1ce01cf24
        var body: some View { fn_1ce01b494() }

        // 0x1ce01b494
        func fn_1ce01b494() -> some View {
            ForEach(trackSections.sections.enumerated(), id: \.element.section) { element in   // 0x1cdfff528, 0x1ce1fda90, 0x1ce1fe380, 0x1ce0221e0, 0x1ce022224, 0x1cdee8944
                fn_1ce01bc2c(element.offset, element.element)
            }
            .buttonStyle(PlainButtonStyle())   // 0x1d0148d80, 0x1d014af40
        }

        // 0x1ce01bc2c
        func fn_1ce01bc2c(_ offset: Int, _ cell: MCUI.NPVM.TrackSections.Cell) -> some View {
            Button(action: { fn_1ce01c638(cell) }, label: { fn_1ce01c978(cell) })   // 0x1ce0222ac, 0x1ce0222bc, 0x1d014c150
                .frame(maxWidth: .infinity)   // 0x1d014c730, 0x1d014b900
                .contextMenu { fn_1ce01cc18(cell) }   // 0x1ce0222c8, 0x1d014af60
                .fn_1cdee9428("trackSectionButton", attributes: ["isCurrentSection=\(trackSections.playheadPosition == .inSection(index: offset))"])   // 0x1cdfff528, 0x1ce1fdb08, 0x1cdee9428
                .id(cell.section)   // 0x1d014b800
        }

        // 0x1ce01c638
        func fn_1ce01c638(_ cell: MCUI.NPVM.TrackSections.Cell) {
            controller.performTimeControlAction(.seekTo(cell.section.startTime))   // 0x1cded78c8
            controller.performPlayheadControlAction(.seekTo(cell.section.startTime))   // 0x1cded78c8
            controller.play()   // 0x1cded78c8
            guard hostedContent.displayedContent != .queue else { return }   // 0x1cdfff504, 0x1ce1fe3c8
            if trackSections.isExpanded {   // 0x1cdfff528, 0x1ce1fdae0
                trackSections.isExpanded = false
            }
        }

        // 0x1ce01c978
        func fn_1ce01c978(_ cell: MCUI.NPVM.TrackSections.Cell) -> some View {
            RowLabel(model: cell)   // 0x1ce01cac4
                .contentShape(Rectangle(), eoFill: false)   // 0x1cdeeea4c, 0x1d014b090
        }

        // 0x1ce01cc18
        func fn_1ce01cc18(_ cell: MCUI.NPVM.TrackSections.Cell) -> some View {
            controller.viewProvider.view(for: MCUI.NowPlayingLookupID(id: .internal("TrackSectionMenuItems")))   // 0x1cded78c8, 0x1cdeebf70, 0x1cded7c40
                .environment(\.mcuiNowPlayingTrackSection, cell.section)   // 0x1ce1fe120, 0x1d014af80
        }

        // 0x1ce23fbf4
        struct RowLabel: View {
            let model: MCUI.NPVM.TrackSections.Cell
            @Environment(MCUI.NPVM.TimeControl.self) var timeControl
            @Environment(MCUI.NPVM.Presentation.self) var presentation
            @Environment(MCUI.NPVM.TrackSections.self) var trackSections

            // 0x1ce01cac4
            init(model: MCUI.NPVM.TrackSections.Cell) {
                self.model = model
                _timeControl = Environment(MCUI.NPVM.TimeControl.self)   // 0x1cdeee720, 0x1d0148150
                _presentation = Environment(MCUI.NPVM.Presentation.self)   // 0x1cdecf7c8, 0x1d0148150
                _trackSections = Environment(MCUI.NPVM.TrackSections.self)   // 0x1cded3764, 0x1d0148150
            }

            // 0x1ce01db08
            var body: some View { fn_1ce01d10c() }

            // 0x1ce01d10c
            @ViewBuilder
            func fn_1ce01d10c() -> some View {
                if let index = fn_1ce01d35c(),   // 0x1ce01d35c
                   let playheadPosition = trackSections.playheadPosition {   // 0x1cdfff528, 0x1ce1fdb08
                    let isCurrent = playheadPosition == .inSection(index: index)
                    MCUI.TrackSectionText(trackSectionIndex: index,
                                          trackSectionTitle: model.section.title,
                                          showsWaveform: isCurrent,
                                          formattedMaxTime: model.widestFormattedTimeRemaining,
                                          trailingContent: fn_1ce01d5c4(isCurrent))   // 0x1ce01d5c4, 0x1ce1fe5b0
                        .foregroundStyle(MCUI.NowPlayingTrackSectionRowForegroundStyle(position: fn_1ce01d10cPosition(index, playheadPosition, isCurrent)))
                }
            }

            // 0x1ce01d2dc
            func fn_1ce01d10cPosition(_ index: Int, _ playheadPosition: MCUI.NPVM.RelativePlayheadPosition, _ isCurrent: Bool) -> MCUI.NowPlayingTrackSectionRowForegroundStyle.Position {
                let payload: Int
                switch playheadPosition {
                case .inSection(let sectionIndex): payload = sectionIndex
                case .betweenSections(let playedSectionCount): payload = playedSectionCount
                }
                if index < payload { return .beforeCurrentTrackSection }
                return isCurrent ? .currentTrackSection : .afterCurrentTrackSection
            }

            // 0x1ce01d35c
            func fn_1ce01d35c() -> Int? {
                trackSections.sections.firstIndex { $0.section == model.section }   // 0x1cdfff528, 0x1ce1fda90
            }

            // 0x1ce01d5c4
            @ViewBuilder
            func fn_1ce01d5c4(_ isCurrent: Bool) -> some View {
                if isCurrent {
                    TimelineView(AnimationTimelineSchedule(minimumInterval: nil, paused: !fn_1ce01cf28())) { context in   // 0x1ce01cf28, 0x1d016caa0, 0x1d016c390
                        fn_1ce01d91c(context)   // 0x1ce0223e8
                    }
                } else {
                    MCUI.InactiveTrackSectionTimeRemainingText(durationFormatted: model.formattedDuration,
                                                               axDurationFormatted: model.axDurationFormatted,
                                                               trackSectionDuration: model.section.endTime - model.section.startTime)
                }
            }

            // 0x1ce01cf28
            func fn_1ce01cf28() -> Bool {
                guard presentation.playerStyle == .fullScreen else { return false }   // 0x1cdeb0588, 0x1ce1fe610
                guard let snapshot = timeControl.snapshot, snapshot.rate != 0 else { return false }   // 0x1cdfff134, 0x1ce1fe0f0
                return trackSections.isExpanded   // 0x1cdfff528, 0x1ce1fdae0
            }

            // 0x1ce01d91c
            func fn_1ce01d91c(_ context: TimelineViewDefaultContext) -> MCUI.ActiveTrackSectionTimeRemainingText {
                var elapsed: Double = 0
                if let snapshot = timeControl.snapshot {   // 0x1cdfff134, 0x1ce1fe0f0
                    elapsed = snapshot.elapsedDuration + snapshot.rate * (context.date.timeIntervalSinceReferenceDate - snapshot.snapshotTime)   // 0x1d016c370, 0x1d0153df0
                    if snapshot.duration < elapsed { elapsed = snapshot.duration }
                    if !(elapsed >= 0) { elapsed = 0 }
                }
                return MCUI.ActiveTrackSectionTimeRemainingText(timeRemaining: (model.section.endTime - elapsed).rounded(.up))
            }
        }
    }

    // 0x1ce23fe60
    struct ArtworkContainerView: View {
        let geometryIDs: [MCUI.ArtworkGeometryID]
        @Environment(MCUI.NPVM.Artwork.DefaultArtwork.self) var defaultArtwork
        @Environment(\.mcuiActiveArtworkPlacement) var activeArtworkPlacement
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics
        var __artworkScale: LazyState<CGFloat>

        // 0x1ce023afc
        init(geometryIDs: [MCUI.ArtworkGeometryID]) {
            self.geometryIDs = geometryIDs
            _defaultArtwork = Environment(MCUI.NPVM.Artwork.DefaultArtwork.self)   // 0x1cdec27d4, 0x1ce026248, 0x1d0148150
            _activeArtworkPlacement = Environment(\.mcuiActiveArtworkPlacement)   // 0x1ce1fea48
            _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce1fea70
            __artworkScale = Self.fn_1ce023bd4(nil)   // 0x1ce0258a4, 0x1ce023bd4
        }

        // 0x1ce023bd4
        static func fn_1ce023bd4(_ state: State<CGFloat>?) -> LazyState<CGFloat> {
            guard let state else {   // 0x1ce023cdc
                return LazyState(wrappedValue: 1)   // 0x1ce023e38, 0x1d014c870
            }
            return fn_1ce023d38(state)
        }

        // 0x1ce023d38
        static func fn_1ce023d38(_ state: State<CGFloat>) -> LazyState<CGFloat> {
            let value = state.wrappedValue   // 0x1ce023d58
            return fn_lazyState(value)   // 0x1ce023d88, 0x1ce023dac, 0x1ce023db0, 0x1ce023e34
        }

        // 0x1ce025460
        var body: some View { fn_1ce023e44() }

        // 0x1ce023e44
        func fn_1ce023e44() -> some View {
            Color.clear   // 0x1d014be10
                .overlay(alignment: .top) { fn_1ce024574() }   // 0x1d014c710, 0x1ce025c00, 0x1d014b9d0
                .accessibilityAddTraits(.isImage)   // 0x1d0149880, 0x1d014b6a0
                .accessibilityLabel(String(localized: "Media Artwork", bundle: .mediaCoreUI, locale: .current,
                                           comment: "Accessibility Label for artwork"))   // 0x1d013d470, 0x1cdeb16c0, 0x1d015f380, 0x1cdeef1c8, 0x1d0148b20
        }

        // 0x1ce024574
        @ViewBuilder
        func fn_1ce024574() -> some View {
            Layout(scale: __artworkScale.wrappedValue) {   // 0x1d014c880, 0x1ce025c0c, 0x1cdfa63c8
                fn_1ce024e58()
            }
            .modifier(MCUI.ArtworkPaddingModifier())   // 0x1d014ba30, 0x1ce025c18
            .onChange(of: deviceMetrics.layout, initial: true) { fn_1ce02509c() }   // 0x1cdec2854, 0x1ce025c48, 0x1ce025c78, 0x1d014ba60
            .onChange(of: defaultArtwork.isExpanded, initial: false) { fn_1ce025200() }   // 0x1cdecc4dc, 0x1ce1fea20, 0x1ce025c60, 0x1ce025c78, 0x1d014ba60
        }

        // 0x1ce024e58
        @ViewBuilder
        func fn_1ce024e58() -> some View {
            if activeArtworkPlacement == .default || activeArtworkPlacement == .background {   // 0x1cdece438
                ForEach(geometryIDs, id: \.self) { ArtworkPlaceholder(geometryID: $0) }   // 0x1ce1feb88, 0x1ce025d40, 0x1cded84cc, 0x1cdee8944
            }
        }

        // 0x1ce02509c
        func fn_1ce02509c() {
            let isExpanded = defaultArtwork.isExpanded   // 0x1cdecc4dc, 0x1ce1fea20
            guard let layout = deviceMetrics.layout else { return }   // 0x1cdec2854
            __artworkScale.wrappedValue = isExpanded ? 1 : (layout == .compactLandscape ? 0.95 : 0.73)   // 0x1ce1fe9c8, 0x1d014c890
        }

        // 0x1ce025200
        func fn_1ce025200() {
            MCUI.fn_1ce1b35e4(.default, 1) { fn_1ce025264() }   // 0x1d014c800, 0x1ce025d10, 0x1ce1b35e4
        }

        // 0x1ce025264
        func fn_1ce025264() {
            let isExpanded = defaultArtwork.isExpanded   // 0x1cdecc4dc, 0x1ce1fea20
            guard let layout = deviceMetrics.layout else { return }   // 0x1cdec2854
            __artworkScale.wrappedValue = isExpanded ? 1 : (layout == .compactLandscape ? 0.95 : 0.73)   // 0x1ce1fe9c8, 0x1d014c890
        }

        // 0x1ce23fee0
        private struct Layout: SwiftUI.Layout {
            typealias Cache = Void   // 0x1cdef0478
            var scale: CGFloat

            // 0x1cdf4985c
            func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
                proposal.replacingUnspecifiedDimensions()
            }

            // 0x1ce0253d8
            func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
                fn_1ce025ed0(bounds, subviews)
            }

            // 0x1ce025ed0
            func fn_1ce025ed0(_ bounds: CGRect, _ subviews: Subviews) {
                for subview in subviews {
                    let size = subview.sizeThatFits(ProposedViewSize(width: bounds.width * scale, height: bounds.height * scale))   // 0x1d0148560
#if DEBUG && MCUI_LIVE
                    TouchLog.log("mcui artwork frame bounds=\(bounds) scale=\(scale) placed=\(size)")
#endif
                    subview.place(at: CGPoint(x: bounds.midX, y: bounds.midY), anchor: .center, proposal: ProposedViewSize(size))   // 0x1d014e5f0, 0x1d014e600, 0x1d014c980, 0x1d0148570
                }
            }
        }
    }

    // 0x1ce247284
    struct BannerView: View {
        @ObservedObject var bannerViewModel: MCUI.NPVM.Banner
        @Environment(MCUI.NPVM.Presentation.self) var presentation
        @MCUI.RootController<A> var controller

        // 0x1ce119fdc
        init(bannerViewModel: MCUI.NPVM.Banner) {
            _bannerViewModel = ObservedObject(wrappedValue: bannerViewModel)   // 0x1ce11a3d8, 0x1d0148850
            _presentation = Environment(MCUI.NPVM.Presentation.self)   // 0x1cdecf7c8, 0x1d0148150
            _controller = MCUI.RootController<A>()   // 0x1cdebdf88
        }

        // 0x1ce11a3c4
        var body: some View { fn_1ce11a0f0() }

        // 0x1ce11a0f0
        func fn_1ce11a0f0() -> A.Lookup.Lookup? {
            guard presentation.playerStyle == .fullScreen, bannerViewModel.isVisible else { return nil }   // 0x1cdeb0588, 0x1ce11a274, 0x1ce11a29c
            return controller.viewProvider.view(for: MCUI.NowPlayingLookupID(id: .internal("Banner")))   // 0x1cded78c8, 0x1ce11a2dc, 0x1cdeebf70, 0x1cdeea158
        }
    }
}

extension MCUI.NowPlayingView {
    // 0x1ce2485cc
    struct DefaultMetadataAndContextMenuView: View {
        @MCUI.RootController<A> var controller
        @Environment(\.mcuiDeviceMetrics.layout) var layout

        // 0x1ce1343a8
        init() {
            _controller = MCUI.RootController<A>()   // 0x1cdebdf88
            _layout = Environment(\.mcuiDeviceMetrics.layout)   // 0x1ce20f2d0, 0x1cded860c
        }

        // 0x1ce137ab4
        var body: some View { fn_1ce137068() }

        // 0x1ce137068
        func fn_1ce137068() -> some View {
            HStack(alignment: .center, spacing: 16) { fn_1ce13741c() }   // 0x1d0149640, 0x1ce139c88, 0x1d014c1b0
                .accessibilityElement(children: .contain)   // 0x1d014a440, 0x1d014b5b0
        }

        // 0x1ce13741c
        @ViewBuilder
        func fn_1ce13741c() -> some View {
            DefaultMetadataView(metadataViewModel: controller.viewModel.primaryMetadata, bannerViewModel: controller.viewModel.banner)   // 0x1cded78c8, 0x1cdf722b8
                .accessibilitySortPriority(2)   // 0x1d0178180
            MetadataAccessoryView()   // 0x1cdfc9994
                .accessibilitySortPriority(1)   // 0x1d0178180
                .fixedSize(horizontal: true, vertical: true)   // 0x1d014baf0
            // 0x1cdec023c
        }
    }

    // 0x1ce23a5a8
    struct DefaultMetadataView: View {
        @ObservedObject var metadataViewModel: MCUI.NPVM.PrimaryMetadata
        @ObservedObject var bannerViewModel: MCUI.NPVM.Banner
        @MCUI.RootController<A> var controller
        @Environment(\.mcuiDisplayedArtworkTreatment) var artworkTreatment: any MCUI.NPVM.NowPlayingArtworkTreatment
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics
        @Environment(\.dynamicTypeSize.isAccessibilitySize) var isTextAccessibilitySize: Bool
        @Environment(MCUI.NPVM.Artwork.Transition.self) var artworkTransition

        // 0x1cdf722b8
        init(metadataViewModel: MCUI.NPVM.PrimaryMetadata, bannerViewModel: MCUI.NPVM.Banner) {
            _metadataViewModel = ObservedObject(wrappedValue: metadataViewModel)   // 0x1cdeb12b4, 0x1d0148850
            _bannerViewModel = ObservedObject(wrappedValue: bannerViewModel)   // 0x1ce11a3d8, 0x1d0148850
            _controller = MCUI.RootController<A>()   // 0x1cdebdf88
            _artworkTreatment = Environment(\.mcuiDisplayedArtworkTreatment)   // 0x1ce1f09c0, 0x1cdee2838
            _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce1f09e8, 0x1cded860c
            _isTextAccessibilitySize = Environment(\.dynamicTypeSize.isAccessibilitySize)   // 0x1ce1efe28, 0x1ce088b30, 0x1ce088c88
            _artworkTransition = Environment(MCUI.NPVM.Artwork.Transition.self)   // 0x1cdee3cc4, 0x1d0148150
        }

        // 0x1cdf7244c
        var body: some View { fn_1cdf701bc() }

        // 0x1cdf701bc
        func fn_1cdf701bc() -> some View {
            let hasMetadataArtwork = MCUI.fn_1cdfcc04c(artworkTreatment) != nil   // 0x1cded7934, 0x1cded7ea4, 0x1cdfcc04c, 0x1cdec27c0, 0x1cdebcad8
            let allowsEyebrow: Bool
            if case .none = metadataViewModel.eyebrowConfiguration {   // 0x1cdf7089c, 0x1cdf70948, 0x1cdee53fc, 0x1cdee5250
                allowsEyebrow = false
            } else if deviceMetrics.layout == .compactLandscape {   // 0x1cdec2854, 0x1cdf7090c
                allowsEyebrow = true
            } else {
                allowsEyebrow = !bannerViewModel.isVisible   // 0x1cdf7093c
            }
            return HStack(alignment: .center, spacing: 10) {   // 0x1d0149640, 0x1d014c1b0
                fn_1cdf70ae8(allowsEyebrow, hasMetadataArtwork)   // 0x1cdf7eac0
            }
            .animation(fn_1cdf6fe54(), value: hasMetadataArtwork)   // 0x1cdf6fe54, 0x1d014bad0
            .geometryGroup()   // 0x1d014ba30
        }

        // 0x1cdf70ae8
        @ViewBuilder
        func fn_1cdf70ae8(_ allowsEyebrow: Bool, _ hasMetadataArtwork: Bool) -> some View {
            if let metadataArtwork = MCUI.fn_1cdfcc04c(artworkTreatment), !isTextAccessibilitySize {   // 0x1cded7934, 0x1cdfcc04c, 0x1cdedae08
                controller.viewProvider.view(for: metadataArtwork)   // 0x1cded78c8, 0x1cdeebf70
                    .aspectRatio(contentMode: .fit)   // 0x1d016cdc0
                    .fn_1ce0a848c(MCUI.ArtworkCornerStyle(radius: 5, style: .circular), shadow: .none, innerStrokeWidth: 0.5)   // 0x1cdece110, 0x1e01083c0, 0x1e79268a8, 0x1ce0a848c, 0x1cdf7ead4
                    .frame(height: 60)   // 0x1d014c730, 0x1d014b8f0
                    .fn_1cdee9428("metadataArtwork", attributes: [])   // 0x1cdee9428
                    .transition(OffsetTransition(CGSize(width: -20, height: 0)).combined(with: OpacityTransition()))   // 0x1d0177bd0, 0x1d0149580, 0x1d01480b0, 0x1ce0fd03c
                    .geometryGroup()   // 0x1d014ba30
                    .frame(height: 1)   // 0x1d014c730, 0x1d014b8f0
            }
            MCUI.MetadataLabels<A>(metadataViewModel: metadataViewModel,   // 0x1cdf7e804, 0x1cdf72120
                                   fonts: .global_1e635fef0,   // 0x1cdf7a3cc
                                   allowsEyebrow: allowsEyebrow,
                                   allowsSubtitle: isTextAccessibilitySize ? deviceMetrics.layout != .compactLandscape : true,   // 0x1cdedae08, 0x1cdec2854
                                   allowsMarquee: !isTextAccessibilitySize)   // 0x1cdedae08
                .mcui.marqueeFeathering(.leading, hasMetadataArtwork ? 10 : 24)   // 0x1cdead5d8, 0x1cdee71c4
                .modifier(MCUI.MetadataInteractionModifier<A>(transform: metadataViewModel.interaction.value == MCUI.NPVM.MetadataInteractionValue.none ? .none : .button(source: nil)))   // 0x1cdf55590, 0x1d014ba30
                .animation(fn_1cdf70080(), value: hasMetadataArtwork)   // 0x1cdf70080, 0x1d014bad0
            // 0x1cdec023c
        }

        // 0x1cdf6fe54
        func fn_1cdf6fe54() -> Animation? {
            guard artworkTransition.context == .videoVisibilityChange,   // 0x1cdfff4e8, 0x1ce1f11f0
                  artworkTransition.context == .videoVisibilityChange else { return nil }   // 0x1cdfff4e8, 0x1ce1f11f0
            let delay: Double = MCUI.fn_1cdfcc04c(artworkTreatment) != nil ? 0.1 : 0   // 0x1cded7934, 0x1cdfcc04c, 0x1ce1eb600
            return Animation.spring(response: 0.15, dampingFraction: 1, blendDuration: 0).delay(delay)   // 0x1d014c7f0, 0x1d014c7a0
        }

        // 0x1cdf70080
        func fn_1cdf70080() -> Animation? {
            guard artworkTransition.context == .videoVisibilityChange,   // 0x1cdfff4e8, 0x1ce1f11f0
                  artworkTransition.context == .videoVisibilityChange else { return nil }   // 0x1cdfff4e8, 0x1ce1f11f0
            return Animation.spring(response: 0.25, dampingFraction: 1, blendDuration: 0)   // 0x1d014c7f0
        }
    }
}

extension MCUI {
    // 0x1ce23a4cc
    struct NowPlayingMetadataViewSpecs {
        // 0x1ce23a4b0
        struct FullScreen {
            // 0x1ce23a48c
            struct Fonts {
                let eyebrow: Font
                let title: Font
                let subtitle: Font

                // 0x1cdf7a3cc, 0x1e635fee8
                static let global_1e635fef0 = Fonts(eyebrow: .footnote, title: .title3.weight(.semibold), subtitle: .title3)   // 0x1d014a9f0, 0x1d014a980, 0x1d014a940, 0x1d014a990
            }
        }
    }

    // 0x1ce23a450
    struct MetadataLabels<A: NowPlayingController>: View {
        @ObservedObject var metadataViewModel: NPVM.PrimaryMetadata
        let fonts: NowPlayingMetadataViewSpecs.FullScreen.Fonts
        let allowsEyebrow: Bool
        let allowsSubtitle: Bool
        let allowsMarquee: Bool
        @Environment(\.accessibilityShowButtonShapes) var accessibilityShowButtonShapes
        @Environment(\.colorSchemeContrast) var contrast
        @Environment(NPVM.Presentation.self) var presentation

        // 0x1cdf72120
        init(metadataViewModel: NPVM.PrimaryMetadata, fonts: NowPlayingMetadataViewSpecs.FullScreen.Fonts, allowsEyebrow: Bool, allowsSubtitle: Bool, allowsMarquee: Bool) {
            _metadataViewModel = ObservedObject(wrappedValue: metadataViewModel)   // 0x1cdeb12b4, 0x1cdf7eb28, 0x1d0148850
            self.fonts = fonts
            self.allowsEyebrow = allowsEyebrow
            self.allowsSubtitle = allowsSubtitle
            self.allowsMarquee = allowsMarquee
            _accessibilityShowButtonShapes = Environment(\.accessibilityShowButtonShapes)   // 0x1ce1f0300
            _contrast = Environment(\.colorSchemeContrast)   // 0x1ce1f0330, 0x1cdeb0b54, 0x1d0140140
            _presentation = Environment(NPVM.Presentation.self)   // 0x1cdecf7c8, 0x1cdf7eb28, 0x1d0148150
        }

        // 0x1cdf76e60
        var body: some View { fn_1cdf729c8() }

        // 0x1cdf729c8
        func fn_1cdf729c8() -> some View {
            let eyebrowConfiguration = metadataViewModel.eyebrowConfiguration   // 0x1cdee53fc
#if DEBUG && MCUI_LIVE
            TouchLog.log("mcui metadata labels vstackSpacing=0 titleToSubtitlePadding=2 eyebrowPadding=2 allowsSubtitle=\(allowsSubtitle) allowsEyebrow=\(allowsEyebrow)")
#endif
            return VStack(alignment: .leading, spacing: 0) {   // 0x1cdf72fa8, 0x1cdf72fb0
                fn_1cdf73184(eyebrowConfiguration)
            }
            .frame(maxWidth: .infinity, alignment: .leading)   // 0x1d0148e60
            .hidden()   // 0x1ce1f0450
            .overlay(alignment: .center) {   // 0x1d014b9d0
                fn_1cdf73dc0(eyebrowConfiguration)   // 0x1cdf7dff8, 0x1cdf7e16c
            }
            .lineLimit(1)   // 0x1d014bb40
        }

        // 0x1cdf73184
        @ViewBuilder
        func fn_1cdf73184(_ eyebrowConfiguration: NPVM.EyebrowConfigurationValue) -> some View {
            if allowsEyebrow, eyebrowConfiguration != NPVM.EyebrowConfigurationValue.none {
                let eyebrowText: String = if case .text(let text) = metadataViewModel.eyebrowConfiguration { text } else { " " }
                Text(eyebrowText)
                    .font(NowPlayingMetadataViewSpecs.FullScreen.Fonts.global_1e635fef0.eyebrow)   // 0x1cdf7a3cc
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)   // 0x1e01074a0, 0x1d014b260
                    .padding(.bottom, 2)
            }
            Text(metadataViewModel.title)
                .font(fonts.title)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)   // 0x1d014b260
            if allowsSubtitle {
                Text(metadataViewModel.subtitle ?? " ")
                    .font(fonts.subtitle)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)   // 0x1d014b260
                    .padding(.top, 2)
            }
        }

        // 0x1cdf73dc0
        func fn_1cdf73dc0(_ eyebrowConfiguration: NPVM.EyebrowConfigurationValue) -> some View {
            VStack(alignment: .leading, spacing: 0) {   // 0x1cdf74440, 0x1d014c2d0
                fn_1cdf746f0(eyebrowConfiguration)   // 0x1cdf7e154, 0x1cdf7e16c
            }
            .mcui.coordinatedMarquees()   // 0x1cdead5d8, 0x1ce1412d4
            .mcui.marqueeFeathering(.trailing, 32)   // 0x1cdee71c4
            .environment(\.marqueeBoundsRestrictedEdges, [.trailing])   // 0x1ce1f0550, 0x1cdfcfbe4, 0x1ee6a0670
            .id(fn_1cdf76c78())   // 0x1d014b800
        }

        // 0x1cdf746f0
        @ViewBuilder
        func fn_1cdf746f0(_ eyebrowConfiguration: NPVM.EyebrowConfigurationValue) -> some View {
            let eyebrowText: String? = switch eyebrowConfiguration {
            case .text(let text): text
            case .lookup: " "
            case .none, .empty: nil
            }
            if allowsEyebrow, let eyebrowText {
                let isLookup: Bool = if case .lookup = eyebrowConfiguration { true } else { false }
                Text(eyebrowText)
                    .font(NowPlayingMetadataViewSpecs.FullScreen.Fonts.global_1e635fef0.eyebrow)   // 0x1cdf7a3cc
                    .frame(maxWidth: isLookup ? .infinity : nil, alignment: .leading)   // 0x1d0148e60
                    .foregroundStyle(global_1e635ff10)   // 0x1cdf7a468
                    .modifier(MCUI.PublishGeometryModifier(id: NPVM.NowPlayingGeometryIdentifier(matchedGeometryEffectID: "eyebrow"), isActive: true))   // 0x1ce1f06e0, 0x1cdeeebbc, 0x1d0148f80
                    .modifier(MCUI.AutomationModifier(identifier: "eyebrow", attributes: []))   // 0x1ce1f06b8
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)   // 0x1d014b260
                    .overlay(alignment: .bottomLeading) {   // 0x1d014b9d0
                        fn_1cdf76894(eyebrowConfiguration)   // 0x1cdf7e188
                    }
                    .padding(.bottom, 2)   // 0x1d014ba00
                    .transition(.asymmetric(insertion: .push(from: .top).combined(with: .opacity), removal: .push(from: .bottom).combined(with: .opacity)))   // 0x1d0177a30, 0x1d0148450, 0x1d0148400, 0x1d014af20
            }
            let titleIsAnimating = presentation.playerStyle == .fullScreen   // 0x1cdeb0588, 0x1ce1f0598
            let titleBadges = metadataViewModel.titleBadges
            let badgeColor: Color = contrast == .standard ? global_1e6378260 : Color.secondary   // 0x1cded828c, 0x1e0108590
            let badge: BadgeConfiguration? = titleBadges.isEmpty ? nil : BadgeConfiguration(placement: .appended, display: BadgeConfiguration.Display(badges: titleBadges, foregroundColor: badgeColor, font: nil))   // 0x1ce14e43c
            MCUI.Marquee(content: fn_1cdf7692c(),
                         isActive: allowsMarquee,
                         configuration: MarqueeConfiguration(spacing: 24, rate: 30, delay: 3,   // 0x1ce1ef5b0
                                                             isAnimating: titleIsAnimating,
                                                             preferredFrameRateRange: nil,
                                                             loggingContext: "Fullscreen-Title"),
                         legacyFeathering: nil)
                .environment(\.badge, badge)   // 0x1ce1f05c0
                .environment(\.marqueeMaskStyle, MCUI.DefaultMarqueeMaskStyle())   // 0x1ce1f0638, 0x1ee6b5e30
                .environment(\.marqueeAnimationDirection, metadataViewModel.title.isNaturallyRTL ? .right : .left)   // 0x1ce1f0660
                .font(fonts.title)   // 0x1ce1f0688
                .modifier(MCUI.AutomationModifier(identifier: "title", attributes: []))   // 0x1ce1f06b8
                .frame(maxWidth: .infinity, alignment: .leading)   // 0x1d0148e60
                .accessibilityLabel(metadataViewModel.title)   // 0x1d014b430
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)   // 0x1d014b260
                .geometryGroup()
            if let subtitle = metadataViewModel.subtitle, allowsSubtitle {
                let subtitleIsAnimating = presentation.playerStyle == .fullScreen   // 0x1cdeb0588, 0x1ce1f0598
                MCUI.Marquee(content: fn_1cdf76b20(subtitle),
                             isActive: allowsMarquee,
                             configuration: MarqueeConfiguration(spacing: 24, rate: 30, delay: 3,   // 0x1ce1ef5b0
                                                                 isAnimating: subtitleIsAnimating,
                                                                 preferredFrameRateRange: nil,
                                                                 loggingContext: "Fullscreen-Subtitle"),
                             legacyFeathering: nil)
                    .environment(\.marqueeMaskStyle, UIAccessibility.isInvertColorsEnabled ? MCUI.DefaultMarqueeMaskStyle() as any MCUI.MarqueeMaskStyle : MCUI.BackdropMarqueeMaskStyle())   // 0x1d0178610, 0x1ee6b5e30, 0x1ee6b5e50
                    .environment(\.marqueeAnimationDirection, (metadataViewModel.subtitle?.isNaturallyRTL ?? false) ? .right : .left)   // 0x1ce1f0660
                    .modifier(MCUI.AutomationModifier(identifier: "subtitle", attributes: []))   // 0x1ce1f06b8
                    .frame(maxWidth: .infinity, alignment: .leading)   // 0x1d0148e60
                    .accessibilityLabel(subtitle)   // 0x1d014b430
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)   // 0x1d014b260
                    .geometryGroup()
                    .padding(.top, 2)
            }
        }

        // 0x1cdf76894
        func fn_1cdf76894(_ eyebrowConfiguration: NPVM.EyebrowConfigurationValue) -> MCUI.LookupView<A>? {
            if case .lookup(let id) = eyebrowConfiguration {
                return MCUI.LookupView<A>(id: id)   // 0x1ce1c7998
            }
            return nil
        }

        // 0x1cdf7692c
        func fn_1cdf7692c() -> Text {
            Text(metadataViewModel.title)
                .font(fonts.title)
                .foregroundStyle(global_1e635ff40)   // 0x1cdf7a478, 0x1cdf7e198
                .underline(accessibilityShowButtonShapes ? metadataViewModel.interaction.value != NPVM.MetadataInteractionValue.none : false, color: nil)   // 0x1cdedae08, 0x1d0178010
        }

        // 0x1cdf76b20
        func fn_1cdf76b20(_ subtitle: String) -> Text {
            Text(subtitle)
                .font(fonts.subtitle)
                .foregroundStyle(global_1e635ff28)   // 0x1cdf7a654, 0x1cdf7e198
        }

        // 0x1cdf76c78
        func fn_1cdf76c78() -> String {
            [metadataViewModel.title, metadataViewModel.subtitle].compactMap { $0 }.joined(separator: "")   // 0x1d013d370
        }
    }
}

extension MCUI.NowPlayingView {

    // 0x1ce23a3f4
    struct HeaderMetadataView: View {
        @ObservedObject var metadataViewModel: MCUI.NPVM.PrimaryMetadata
        @MCUI.RootController<A> var controller
        @Environment(\.dynamicTypeSize.isAccessibilitySize) var isTextAccessibilitySize: Bool

        // 0x1cdf72900
        init(metadataViewModel: MCUI.NPVM.PrimaryMetadata) {
            _metadataViewModel = ObservedObject(wrappedValue: metadataViewModel)   // 0x1cdeb12b4, 0x1cdf7eb28, 0x1d0148850
            _controller = MCUI.RootController<A>()   // 0x1cdebdf88
            _isTextAccessibilitySize = Environment(\.dynamicTypeSize.isAccessibilitySize)   // 0x1ce1efe28
        }

        // 0x1cdf729c4
        var body: some View { fn_1cdf72450() }

        // 0x1cdf72450
        func fn_1cdf72450() -> some View {
            MCUI.MetadataLabels<A>(metadataViewModel: metadataViewModel,   // 0x1cdf72120
                                   fonts: .global_1e635fc90,   // 0x1cdf7a428
                                   allowsEyebrow: false,
                                   allowsSubtitle: !isTextAccessibilitySize,   // 0x1cdedae08
                                   allowsMarquee: true)
                .modifier(MCUI.MetadataInteractionModifier<A>(transform: metadataViewModel.interaction.value == MCUI.NPVM.MetadataInteractionValue.none ? .none : .button(source: nil)))   // 0x1cdf72728, 0x1cdf55590, 0x1d014ba30
                .mcui.marqueeFeathering(.leading, 10)   // 0x1cdead5d8, 0x1cdee71c4
                .geometryGroup()   // 0x1e0108b30, 0x1d014ba30
        }
    }

    // 0x1ce23cbb4
    struct MetadataAccessoryView: View {
        @MCUI.RootController<A> var controller
        @EnvironmentObject var primaryMetadata: MCUI.NPVM.PrimaryMetadata

        // 0x1cdfc9994
        init() {
            _controller = MCUI.RootController<A>()   // 0x1cdebdf88
            _primaryMetadata = EnvironmentObject()   // 0x1cdeb12b4, 0x1d0148f80
        }

        // 0x1cdfc9a20
        var body: some View { fn_1cdfc93ac() }

        // 0x1cdfc93ac
        @ViewBuilder
        func fn_1cdfc93ac() -> some View {
            if primaryMetadata.showsAccessories {   // 0x1d0148f60
                MCUI.MetadataAccessoryLayoutView<A>(layout: controller.metadataAccessoryLayout.layout)   // 0x1cded78c8, 0x1ce247e88, 0x1cdfc9904
                    .labelStyle(IconOnlyLabelStyle())   // 0x1d0149690, 0x1d014af00
                    .dynamicTypeSize(.large)   // 0x1e01074b8, 0x1d014b250
            }
        }
    }

    // 0x1ce248094
    struct TimeControlView: View {
        // 0x1ce12ba8c
        var body: some View { fn_1ce12b7ac() }

        // 0x1ce12b7ac
        func fn_1ce12b7ac() -> FluidTimeControlView {
            FluidTimeControlView()   // 0x1ce1333f8
        }
    }

    // 0x1ce2480d0
    struct FluidTimeControlView: View {
        @MCUI.RootController<A> var controller
        @Environment(MCUI.NPVM.TimeControl.self) var timeControl
        @Environment(MCUI.NPVM.TrackSections.self) var trackSections
        @Environment(MCUI.NPVM.Presentation.self) var presentation
        @EnvironmentObject var lifecycle: MCUI.NPVM.Lifecycle
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics
        @Environment(\.scenePhase) var scenePhase
        var __instanceID: LazyState<UUID>

        // 0x1ce12b7ac
        init() {
            _controller = MCUI.RootController<A>()   // 0x1cdebdf88
            _timeControl = Environment(MCUI.NPVM.TimeControl.self)   // 0x1cdeee720, 0x1d0148150
            _trackSections = Environment(MCUI.NPVM.TrackSections.self)   // 0x1cded3764, 0x1d0148150
            _presentation = Environment(MCUI.NPVM.Presentation.self)   // 0x1cdecf7c8, 0x1d0148150
            _lifecycle = EnvironmentObject()   // 0x1cdee9f48, 0x1d0148f80
            _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce20ec88
            _scenePhase = Environment(\.scenePhase)   // 0x1ce20ecc8
            __instanceID = Self.fn_1ce12ba98(nil)   // 0x1ce12ba68
        }

        // 0x1ce12ba98
        static func fn_1ce12ba98(_ state: State<UUID>?) -> LazyState<UUID> {
            if state == nil {   // 0x1ce12bca8
                return LazyState(wrappedValue: UUID())   // 0x1ce12be74, 0x1d014c870
            }
            let value = state!.wrappedValue   // 0x1ce12bd10, 0x1ce12bd1c
            return fn_lazyState(value)   // 0x1ce12bd58, 0x1ce12bd84, 0x1ce12bdb0, 0x1ce12be00
        }

        // 0x1ce130500
        var body: some View { fn_1ce12be78() }

        // 0x1ce12be78
        func fn_1ce12be78() -> some View {
            let snapshot = timeControl.snapshot   // 0x1cdfff134, 0x1ce20e848
            let sections = trackSections.sections.map { MCUI.ScrubberSection(title: $0.section.title, startTime: $0.section.startTime) }   // 0x1cdfff528, 0x1ce20edc8, 0x1ce073978
            return MCUI.ScrubberReader { proxy in   // 0x1ce133784, 0x1ce06f29c
                fn_1ce12d918(proxy, snapshot, sections)
            }
            .onChange(of: scenePhase, initial: true) { fn_1ce1300ec() }   // 0x1cdec825c, 0x1ce133850, 0x1d014ba60
            .onChange(of: presentation.playerStyle, initial: false) { fn_1ce1300ec() }   // 0x1cdeb0588, 0x1ce20edf0, 0x1ce134380, 0x1d014ba60
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)   // 0x1e0107498, 0x1d013d450, 0x1d014b260
            .disabled(timeControl.isLive)   // 0x1cdfff134, 0x1ce20e820, 0x1d016d030
            .allowsHitTesting(!timeControl.isLive)   // 0x1cdfff134, 0x1ce20e820, 0x1d014b300
            .mcui.scrubberTimeLabelsVisible(!timeControl.isLive)   // 0x1cdfff134, 0x1ce20e820, 0x1cdead5d8, 0x1ce070514
            .mcui.scrubberOverlayText { fn_1ce1303c8() }   // 0x1cdead5d8, 0x1ce1338b8, 0x1ce1c8500
            .mcui.scrubberForceSensitivityTextToSingleLine(deviceMetrics.sizeClass == .class1)   // 0x1cdead5d8, 0x1cdec2854, 0x1ce0706a0
            .mcui.scrubberTooltipEnabled(lifecycle.transitionPhase == .expanded)   // 0x1cdead5d8, 0x1ce20ee18, 0x1ce070430
            .environment(\.scrubberTooltipPinsToWindow, deviceMetrics.layout != .compactLandscape)   // 0x1ce20ee40, 0x1cdec2854, 0x1d014af80
        }

        // 0x1ce12d918
        func fn_1ce12d918(_ proxy: MCUI.ScrubberProxy, _ snapshot: MCUI.NPVM.DurationSnapshot?, _ sections: [MCUI.ScrubberSection]) -> some View {
            let loadingConfiguration: MCUI.ScrubberLoadingConfiguration
            if let snapshot {   // 0x1ce12e268
                loadingConfiguration = MCUI.ScrubberLoadingConfiguration(disableInteraction: snapshot.isLoading, showPlaceholderLabels: snapshot.isLoading, showSpinner: snapshot.isLoading, availableDuration: snapshot.bufferedDuration)   // 0x1ce12e290
            } else {
                loadingConfiguration = MCUI.ScrubberLoadingConfiguration(disableInteraction: true, showPlaceholderLabels: false, showSpinner: false, availableDuration: nil)   // 0x1ce12e270
            }
            let playbackRate = snapshot?.rate ?? 0   // 0x1ce12e2d8
            let scrubberSections: [MCUI.ScrubberSection] = lifecycle.transitionPhase == .collapsing ? [] : sections   // 0x1ce12e330, 0x1ce12e3a8
            let markers = timeControl.markers.fn_1ce1de7ac { kind, time in   // 0x1cdfff134, 0x1ce133a98, 0x1ce1de7ac
                fn_1ce12ed9c(kind, time, proxy)
            }
            return MCUI.Scrubber(   // 0x1ce05d8f8
                duration: snapshot?.duration,
                loadingConfiguration: loadingConfiguration,
                playbackRate: playbackRate,
                sections: scrubberSections,
                markers: markers,
                customLeadingAccessory: { fn_1ce12ef90(.leading) },   // 0x1ce133b60, 0x1ce133b78
                customCenterAccessory: { fn_1ce12ef90(.center) },   // 0x1ce133b68, 0x1ce133b78
                customTrailingAccessory: { fn_1ce12ef90(.trailing) },   // 0x1ce133b70, 0x1ce133b78
                onScrub: { fn_1ce12f008($0) }   // 0x1ce133bb4
            )
            .mcui.scrubberLeadingAccessoryTapped { fn_1ce12f42c() }   // 0x1cdead5d8, 0x1ce133c40, 0x1ce133c70, 0x1ce070600
            .mcui.scrubberTrailingAccessoryTapped { fn_1ce12f644() }   // 0x1cdead5d8, 0x1ce133c58, 0x1ce133c70, 0x1ce07060c
            .onChange(of: snapshot, initial: true) { Self.fn_1ce12f864(snapshot, proxy) }   // 0x1ce133d08, 0x1d014ba60
            .onReceive(timeControl.jumpSubject) { proxy.fn_1ce06f508($0) }   // 0x1cdfff134, 0x1ce133d14, 0x1d014bb60
            .onReceive(timeControl.pptScrubberInteractionState) { Self.fn_1ce12fc18($0, proxy) }   // 0x1cdfff134, 0x1ce133d1c, 0x1d014bb60
            .modifier(SegmentPresentationMonitor(proxy: proxy))   // 0x1ce09f258, 0x1d014ba30
            .onAppear { fn_1ce12fe68(proxy) }   // 0x1ce133eec, 0x1d014ba40
        }

        // 0x1ce12ed9c
        func fn_1ce12ed9c(_ kind: MCUI.NowPlayingTimeControlMarkerKind, _ time: Double, _ proxy: MCUI.ScrubberProxy) {
            controller.performPlayheadControlAction(.markerTapped(kind: kind, position: time))   // 0x1cded78c8, 0x1ce247e60
            proxy.fn_1ce06fd4c(time, true)   // 0x1ce06fd4c
            controller.performTimeControlAction(.seekTo(time))   // 0x1cded78c8, 0x1ce247e58
            controller.performPlayheadControlAction(.seekTo(time))   // 0x1cded78c8, 0x1ce247e60
            if kind == .significantPlaybackPosition {   // 0x1ce12eec8
                withAnimation(.default) { fn_1ce12ef34() }   // 0x1d014c800, 0x1ce1341c0, 0x1d0148680
            }
        }

        // 0x1ce12ef34
        func fn_1ce12ef34() {
            timeControl.markers.significantPosition = nil   // 0x1cdfff134, 0x1ce1df65c
        }

        // 0x1ce12ef90
        func fn_1ce12ef90(_ position: MCUI.NowPlayingTimeControlAccessory.Position.Value) -> CustomAccessoryView {
            CustomAccessoryView(position: position)   // 0x1cdeee720, 0x1d0148150
        }

        // 0x1ce12f008
        func fn_1ce12f008(_ context: MCUI.ScrubContext) {
            timeControl.activeScrubPositionSubject.send(context.event == .ended ? nil : context.time)   // 0x1cdfff134, 0x1d0147530
            timeControl.markers.fn_1ce1dec10(context)   // 0x1ce1dec10
            switch context.event {
            case .began:
                MCUI.nowPlayingLogger.log("TimeControlView began scrubbing with time: \(context.time)")   // 0x1e79267a0
            case .changed:
                break
            case .ended:
                MCUI.nowPlayingLogger.log("TimeControlView finished scrubbing with time: \(context.time)")   // 0x1e79267a0
                controller.performTimeControlAction(.seekTo(context.time))   // 0x1cded78c8, 0x1ce247e58
                controller.performPlayheadControlAction(.seekTo(context.time))   // 0x1cded78c8, 0x1ce247e60
            }
        }

        // 0x1ce12f42c
        func fn_1ce12f42c() {
            MCUI.nowPlayingLogger.log("Scrubber leading accessory tapped")   // 0x1e79267a0
            controller.performPlayheadControlAction(.leadingAccessoryTapped)   // 0x1cded78c8, 0x1ce247e60
        }

        // 0x1ce12f644
        func fn_1ce12f644() {
            MCUI.nowPlayingLogger.log("Scrubber trailing accessory tapped")   // 0x1e79267a0
            controller.performPlayheadControlAction(.trailingAccessoryTapped)   // 0x1cded78c8, 0x1ce247e60
        }

        // 0x1ce12f864
        static func fn_1ce12f864(_ snapshot: MCUI.NPVM.DurationSnapshot?, _ proxy: MCUI.ScrubberProxy) {
            var time: Double = 0
            if let snapshot {   // 0x1ce12f994
                let now = Date().timeIntervalSinceReferenceDate   // 0x1d013c8a0, 0x1d0153df0
                time = max(0, min(snapshot.elapsedDuration + snapshot.rate * (now - snapshot.snapshotTime), snapshot.duration))
            }
            MCUI.nowPlayingLogger.log("TimeControlView received snapshot \(String(describing: snapshot), privacy: .public), setting playhead to \(time) via ScrubberProxy \(String(describing: proxy), privacy: .public)")   // 0x1e79267a0, 0x1d013d560
            proxy.fn_1ce06fd4c(time, false)   // 0x1ce06fd4c
        }

        // 0x1ce12fc18
        static func fn_1ce12fc18(_ state: MCUI.ScrubState, _ proxy: MCUI.ScrubberProxy) {
            MCUI.nowPlayingLogger.log("TimeControlView received changed interaction state, updating scrubber via proxy \(String(describing: proxy), privacy: .public)")   // 0x1e79267a0, 0x1d013d560
            proxy.fn_1ce06fa40(state)   // 0x1ce06fa40
        }

        // 0x1ce12fe68
        func fn_1ce12fe68(_ proxy: MCUI.ScrubberProxy) {
            proxy.onTickHandler = { date in fn_1ce12ffb8(date) }   // 0x1ce134134
        }

        // 0x1ce12ffb8
        func fn_1ce12ffb8(_ date: Date) {
            var time: Double = 0
            if let snapshot = timeControl.snapshot {   // 0x1cdfff134, 0x1ce20e848
                let value = min(snapshot.elapsedDuration + snapshot.rate * (date.timeIntervalSinceReferenceDate - snapshot.snapshotTime), snapshot.duration)   // 0x1d0153df0
                if !(value < 0) {   // 0x1ce1300a0
                    time = value
                }
            }
            trackSections.fn_1ce0173e8(time, false)   // 0x1cdfff528, 0x1ce0173e8
        }

        // 0x1ce1300ec
        func fn_1ce1300ec() {
            let markers = timeControl.markers   // 0x1cdfff134
            let isVisible = scenePhase == .active && presentation.playerStyle == .fullScreen   // 0x1cdec825c, 0x1e0104a18, 0x1d0177910, 0x1cdeb0588, 0x1ce20edf0
            markers.fn_1ce1dea38(isVisible, __instanceID.wrappedValue)   // 0x1d014c880, 0x1ce1dea38
        }

        // 0x1ce1303c8
        func fn_1ce1303c8() -> Text? {
            if timeControl.isLive {   // 0x1cdfff134, 0x1ce20e820
                return Text(MCUI.global_1e63782f0)   // 0x1cdfe825c, 0x1d014ace0
            }
            return nil
        }

        // 0x1ce2438e0
        struct SegmentPresentationMonitor: ViewModifier {
            var proxy: MCUI.ScrubberProxy
            @Environment(MCUI.NPVM.TimeControl.self) var viewModel
            @EnvironmentObject var lifecycle: MCUI.NPVM.Lifecycle
            @Environment(MCUI.NPVM.TrackSections.self) var trackSections
            @Environment(MCUI.NPVM.TransportInteractionMonitor.self) var transportControls
            var __isIntervalVisible: LazyState<Bool>

            // 0x1ce09f258
            init(proxy: MCUI.ScrubberProxy) {
                self.proxy = proxy
                _viewModel = Environment(MCUI.NPVM.TimeControl.self)   // 0x1cdeee720, 0x1d0148150
                _lifecycle = EnvironmentObject()   // 0x1cdee9f48, 0x1d0148f80
                _trackSections = Environment(MCUI.NPVM.TrackSections.self)   // 0x1cded3764, 0x1d0148150
                _transportControls = Environment(MCUI.NPVM.TransportInteractionMonitor.self)   // 0x1ce09f4b4, 0x1d0148150
                __isIntervalVisible = Self.fn_1ce09db30(nil)   // 0x1ce09f860, 0x1ce09db30
            }

            // 0x1ce09db30
            static func fn_1ce09db30(_ state: State<Bool>?) -> LazyState<Bool> {
                guard let state else {   // 0x1ce09dc38
                    return LazyState(wrappedValue: false)   // 0x1cdeef2a8, 0x1d014c870
                }
                return fn_1ce09dc94(state)
            }

            // 0x1ce09dc94
            static func fn_1ce09dc94(_ state: State<Bool>) -> LazyState<Bool> {
                let value = state.wrappedValue   // 0x1d014c0f0
                return fn_lazyState(value)   // 0x1ce09dcec, 0x1ce09dd10, 0x1ce09dd14, 0x1ce09dd50
            }

            // 0x1ce09f408
            func body(content: Content) -> some View { fn_1ce09dd8c(content) }

            // 0x1ce09dd8c
            func fn_1ce09dd8c(_ content: Content) -> some View {
                content
                    .onChange(of: lifecycle.transitionPhase, initial: false) { oldValue, newValue in   // 0x1ce205ae8, 0x1ce09fc08, 0x1d014ba50
                        fn_1ce09e848(oldValue, newValue)
                    }
                    .onChange(of: trackSections.sections.map { $0.section }, initial: false) {   // 0x1cdfff528, 0x1ce205b10, 0x1ce073938, 0x1ce09fca4, 0x1d014ba60
                        fn_1ce09ea34()
                    }
                    .onReceive(transportControls.actionSubject) { action in   // 0x1ce000a88, 0x1ce09fd28, 0x1d014bb60
                        fn_1ce09eda8(action)
                    }
                    .mcui.scrubberTooltipMeasuresInterval(__isIntervalVisible.wrappedValue)   // 0x1cdead5d8, 0x1d014c880, 0x1ce070520
            }

            // 0x1ce09e848
            func fn_1ce09e848(_ oldValue: MCUI.NPVM.LifecycleTransitionPhase, _ newValue: MCUI.NPVM.LifecycleTransitionPhase) {
                guard oldValue == .expanding, newValue == .expanded else { return }   // 0x1ce09e8f4
                MCUI.nowPlayingLogger.log("TimeControlView displaying time control segments because player expanded")   // 0x1e79267a0, 0x1ce09e990
                proxy.showSectionDelimiters(forDuration: 3.5, delay: 0.1)   // 0x1ce1eb600, 0x1ce06f764
            }

            // 0x1ce09ea34
            func fn_1ce09ea34() {
                guard !trackSections.sections.isEmpty else { return }   // 0x1cdfff528, 0x1ce205b10, 0x1ce09eb70
                guard lifecycle.transitionPhase == .expanded else { return }   // 0x1ce205ae8, 0x1ce09ebf4
                MCUI.nowPlayingLogger.log("TimeControlView displaying track sections because sections changed")   // 0x1e79267a0, 0x1ce09ec94
                proxy.showSectionDelimiters(forDuration: 3.5, delay: 0)   // 0x1ce06f764
            }

            // 0x1ce09eda8
            func fn_1ce09eda8(_ action: MCUI.NPVM.TransportButtonAction) {
                switch action {
                case .tap:
                    MCUI.nowPlayingLogger.log("TimeControlView displaying track sections because transport button tapped")   // 0x1e79267a0, 0x1ce09f000
                    proxy.showSectionDelimiters(forDuration: 3.5, delay: 0)   // 0x1ce06f764
                case .holdBegin:
                    MCUI.nowPlayingLogger.log("TimeControlView enabling interval measurement mode because transport button held")   // 0x1e79267a0, 0x1ce09ef3c
                    __isIntervalVisible.wrappedValue = true   // 0x1d014c890
                case .holdEnd:
                    MCUI.nowPlayingLogger.log("TimeControlView disabling interval measurement mode because transport button released")   // 0x1e79267a0, 0x1ce09f0c0
                    __isIntervalVisible.wrappedValue = false   // 0x1d014c890
                }
            }
        }
    }

    // 0x1ce248160
    struct CustomAccessoryView: View {
        @Environment(MCUI.NPVM.TimeControl.self) var timeControl
        var position: MCUI.NowPlayingTimeControlAccessory.Position.Value

        // 0x1ce13071c
        var body: some View { fn_1ce130504() }

        // 0x1ce130504
        @ViewBuilder func fn_1ce130504() -> some View {
            if let value = timeControl.customAccessories[position]?.value {   // 0x1cdfff134, 0x1ce20eb50, 0x1cded3154, 0x1ce130610
                TimeControlAccessoryView(accessory: value)   // 0x1ce1d707c
                    .modifier(CustomAccessoriesStyleModifier())   // 0x1ce1d9614, 0x1ce134300, 0x1d014ba30
            }
        }
    }

    // 0x1ce24d1e0
    struct TimeControlAccessoryView: View {
        var accessory: MCUI.NowPlayingTimeControlAccessory.Value

        // 0x1ce1d8d2c
        var body: some View { fn_1ce1d7384() }

        // 0x1ce1d7384
        @ViewBuilder func fn_1ce1d7384() -> some View {
            switch accessory {
            case .trackDuration: TrackDurationView()   // 0x1ce24d350
            case .currentTimeOfDay: CurrentTimeOfDayView()   // 0x1ce24d2f4
            case .timeAtEnd: TimeAtEndView()   // 0x1ce24d298
            case .lookup(let lookupID): LookupItem(lookupID: lookupID)   // 0x1ce24d23c
            }
        }
    }

    // 0x1ce24d350
    struct TrackDurationView: View {
        @Environment(MCUI.NPVM.TimeControl.self) var timeControl

        // 0x1ce1d88dc
        var body: some View { fn_1ce1d881c() }

        // 0x1ce1d881c
        func fn_1ce1d881c() -> TimedView {
            TimedView(text: timeControl.strings.totalDuration)   // 0x1cdfff134, 0x1ce219f48
        }
    }

    // 0x1ce24d41c
    struct TimedView: View {
        var text: String

        // 0x1ce1d8eac
        var body: some View { fn_1ce1d8d30() }

        // 0x1ce1d8d30
        func fn_1ce1d8d30() -> some View {
            Text(text)   // 0x1cdeef1c8, 0x1d014ace0
                .contentTransition(.numericText(countsDown: false))   // 0x1d0148ee0, 0x1ce21a090
        }
    }

    // 0x1ce24d3e0
    struct ClockTimeText: View {
        var date: Date

        // 0x1ce1d8818
        var body: some View { fn_1ce1d813c() }

        // 0x1ce1d813c
        func fn_1ce1d813c() -> some View {
            let style = Date.FormatStyle.dateTime.hour(.defaultDigits(amPM: .abbreviated)).minute(.defaultDigits)   // 0x1d0142780, 0x1d01430d0, 0x1d01430c0, 0x1d0143060, 0x1d01431a0, 0x1d0143250
            return Text(date, format: style)   // 0x1d016cd40
                .monospacedDigit()   // 0x1d014ab80
                .contentTransition(.numericText(countsDown: false))   // 0x1d0148ee0, 0x1ce21a090
                .accessibilityValue(date.formatted(style))   // 0x1d01433d0, 0x1d014b440
        }
    }

    // 0x1ce24d2f4
    struct CurrentTimeOfDayView: View {
        // 0x1ce1d7a4c
        var body: some View { fn_1ce1d7678() }

        // 0x1ce1d7678
        func fn_1ce1d7678() -> some View {
            TimelineView(EveryMinuteTimelineSchedule()) { context in   // 0x1d0177ea0, 0x1d016c390, 0x1ce1d7090
                fn_1ce1d7844(context)   // 0x1ce1d98fc
            }
        }

        // 0x1ce1d7844
        func fn_1ce1d7844(_ context: TimelineViewDefaultContext) -> some View {
            ClockTimeText(date: context.date)   // 0x1d016c370, 0x1ce1d988c
                .accessibilityLabel(MCUI.global_1e6378310)   // 0x1d014b430, 0x1ce1d7a2c
        }
    }

    // 0x1ce24d298
    struct TimeAtEndView: View {
        @Environment(MCUI.NPVM.TimeControl.self) var timeControl

        // 0x1ce1d8128
        var body: some View { fn_1ce1d7a58() }

        // 0x1ce1d7a58
        func fn_1ce1d7a58() -> some View {
            let snapshot = timeControl.snapshot   // 0x1cdfff134, 0x1ce219ef0
            let paused = snapshot.map { $0.rate != 0 } ?? false
            return TimelineView(AnimationTimelineSchedule(minimumInterval: 30.0, paused: paused)) { context in   // 0x1d016caa0, 0x1d016c390, 0x1ce1d7090
                fn_1ce1d7ce0(context)   // 0x1ce1d987c
            }
        }

        // 0x1ce1d7ce0
        func fn_1ce1d7ce0(_ context: TimelineViewDefaultContext) -> some View {
            ClockTimeText(date: fn_1ce1d7f54(context.date))   // 0x1d016c370, 0x1ce1d988c
                .accessibilityLabel(MCUI.global_1e6378300)   // 0x1d014b430, 0x1ce1d7f34
        }

        // 0x1ce1d7f54
        func fn_1ce1d7f54(_ date: Date) -> Date {
            guard let snapshot = timeControl.snapshot else { return date }   // 0x1cdfff134, 0x1ce219ef0
            var playbackRate = snapshot.rate
            if !(snapshot.rate > 0) {
                playbackRate = timeControl.lastKnownUnpausedRate ?? 1.0   // 0x1ce219f20
            }
            var elapsed = snapshot.elapsedDuration + snapshot.rate * (date.timeIntervalSinceReferenceDate - snapshot.snapshotTime)   // 0x1d0153df0
            if snapshot.duration < elapsed { elapsed = snapshot.duration }
            if !(elapsed >= 0) { elapsed = 0 }
            return date.addingTimeInterval((snapshot.duration - elapsed) / playbackRate)   // 0x1d013c7f0
        }
    }

    // 0x1ce24d23c
    struct LookupItem: View {
        var lookupID: MCUI.NowPlayingLookupID
        @MCUI.RootController<A> var controller
        @Environment(\.nowPlayingPlacement) var placement: MCUI.NPVM.PlayerStyle   // 0x1ce219b38, 0x1cdedb378

        // 0x1ce1d8d28
        var body: some View { fn_1ce1d88f0() }

        // 0x1ce1d88f0
        func fn_1ce1d88f0() -> some View {
            HStack(alignment: .firstTextBaseline, spacing: nil) {   // 0x1d014c1b0
                fn_1ce1d8b64()   // 0x1ce1d981c
            }
            .fn_1ce0fb15c(id: MCUI.NPVM.NowPlayingGeometryIdentifier(matchedGeometryEffectID: fn_1ce1c7a5c()), isActive: placement == .fullScreen)   // 0x1cdec5d9c, 0x1ce0fb15c
        }

        // 0x1ce1d8b64
        func fn_1ce1d8b64() -> some View {
            controller.viewProvider.view(for: lookupID)   // 0x1cded78c8, 0x1cdeebf70, 0x1cded7c40
        }

        // 0x1ce1c7a5c
        func fn_1ce1c7a5c() -> String {
            var geometryID = ""
            switch lookupID.id {
            case .internal(let name):
                geometryID.append("_internal_")
                geometryID.append(name)
            case .external(let name):
                geometryID.append("_external_")
                geometryID.append(name)
            }
            geometryID.append(".geometry")
            return geometryID
        }
    }

    // 0x1ce2481f0
    struct CustomAccessoriesStyleModifier: ViewModifier {
        // 0x1ce130938
        func body(content: Content) -> some View { fn_1ce130730(content) }

        // 0x1ce130730
        func fn_1ce130730(_ content: Content) -> some View {
            content.foregroundStyle(MCUI.ContrastSensitiveShapeStyle(regularContrast: AnyShapeStyle(global_1e6378260.blendMode(.plusLighter)), highContrast: AnyShapeStyle(HierarchicalShapeStyle.secondary)))   // 0x1cdfdb9b4, 0x1cdfdc4c4, 0x1d014b280
        }
    }
}

extension MCUI {
    // 0x1cdfe83b0
    static let global_1e6378310 = String(localized: String.LocalizationValue("Current time"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Accessibility label for the control beside the playback scrubber that shows the current time of day.")

    // 0x1cdfe84fc
    static let global_1e6378300 = String(localized: String.LocalizationValue("End time"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Accessibility label for the control beside the playback scrubber that shows the wall-clock time at which the current item will finish playing.")

    // 0x1cdfe825c
    static let global_1e63782f0 = String(localized: String.LocalizationValue("LIVE"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Indicates that the currently playing item is being live-streamed.").uppercased()
}

extension MCUI.NPVM.Markers {
    // 0x1ce1de7ac
    func fn_1ce1de7ac(_ onTap: @escaping (MCUI.NowPlayingTimeControlMarkerKind, Double) -> Void) -> [MCUI.ScrubberMarker.Value] {
        var significant: Double? = nil
        if behavior.showSignificantPlaybackPositionMarker {   // 0x1ce21a220
            significant = significantPosition   // 0x1ce21a408
        }
        var markers = behavior.fixedMarkerPositions.map { position in   // 0x1ce21a220, 0x1ce073a58
            MCUI.ScrubberMarker.Value(time: position, onTap: { onTap(.fixed, position) })   // 0x1ce1e0df8, 0x1ce1e0e08
        }
        var extra: [MCUI.ScrubberMarker.Value] = []
        if let significant {   // 0x1ce1de984
            extra = [MCUI.ScrubberMarker.Value(time: significant, onTap: { onTap(.significantPlaybackPosition, significant) })]   // 0x1ce1e0e00, 0x1ce1e0e08
        }
        markers.append(contentsOf: extra)   // 0x1cdf45a14
        return markers
    }

    // 0x1ce1dea38
    func fn_1ce1dea38(_ isVisible: Bool, _ id: UUID) {
        var scrubbers = visibleScrubbers
        if isVisible {
            _ = scrubbers.insert(id)   // 0x1ce0750dc
        } else {
            _ = scrubbers.remove(id)   // 0x1ce0fc5ac
        }
        visibleScrubbers = scrubbers   // 0x1ce1df880
    }

    // 0x1ce1dec10
    func fn_1ce1dec10(_ context: MCUI.ScrubContext) {
        guard behavior.showSignificantPlaybackPositionMarker else { return }   // 0x1ce21a220
        switch context.event {
        case .began:
            guard let location = context.location else { return }   // 0x1ce1dee2c
            potentialSignificantPositionScrub = MCUI.ActiveScrub(startPlaybackPosition: context.time, startLocation: location)   // 0x1ce1dee34
        case .changed:
            guard let location = context.location, let scrub = potentialSignificantPositionScrub, abs(location - scrub.startLocation) > 20 else { return }   // 0x1ce1ded34
            potentialSignificantPositionScrub = nil   // 0x1ce1ded48
            MCUI.nowPlayingLogger.log("Scrubber.Markers: Marking new significant playback position for scrub. playback position: \(scrub.startPlaybackPosition)")   // 0x1e79267a0
            withAnimation(.default) { fn_1ce1df8dc(scrub.startPlaybackPosition) }   // 0x1d014c800, 0x1ce1e0d8c, 0x1d0148680
        case .ended:
            potentialSignificantPositionScrub = nil   // 0x1ce1dee40
        }
    }

    // 0x1ce1df8dc
    func fn_1ce1df8dc(_ position: Double) {
        guard behavior.showSignificantPlaybackPositionMarker else { return }   // 0x1ce21a220, 0x1ce1df9c4
        guard let existing = significantPosition else {   // 0x1ce21a408, 0x1ce1df9f8
            significantPosition = position   // 0x1ce1df65c
            return
        }
        MCUI.nowPlayingLogger.log("Scrubber.Markers: Ignoring new significant playback position as a significant position is already indicated. existing: \(existing). proposed: \(position).")   // 0x1e79267a0, 0x1ce1dfac4
    }

    // 0x1ce1df100
    func fn_1ce1df100() {
        if significantPosition == nil {   // 0x1ce21a408, 0x1ce1df254
            let task = clearSignificantPositionTask   // 0x1ce1df258
            clearSignificantPositionTask = nil
            task?.cancel()   // 0x1ce1df284
            return
        }
        if !visibleScrubbers.isEmpty {   // 0x1ce1df294
            guard clearSignificantPositionTask != nil else { return }   // 0x1ce1df29c
            MCUI.nowPlayingLogger.log("Scrubber.Markers: Scrubber visible, cancelling significant position timeout.")   // 0x1e79267a0, 0x1ce1df338
            let task = clearSignificantPositionTask   // 0x1ce1df258
            clearSignificantPositionTask = nil
            task?.cancel()   // 0x1ce1df284
            return
        }
        let task = Task<Void, Never>(priority: nil) { @MainActor [weak self] in   // 0x1ce1df36c, 0x1ce1df3f4, 0x1ce1df408, 0x1ce1df54c
            // 0x1ce1dfb54
            MCUI.nowPlayingLogger.log("Scrubber.Markers: Scrubber not visible, starting significant position timeout")   // 0x1e79267a0, 0x1ce1dfd94
            try? await Task.sleep(for: .seconds(120))   // 0x1ce1dfdec, 0x1ce19b9d0
            // 0x1ce1dffd8, 0x1ce1e0254
            guard !Task.isCancelled else { return }   // 0x1ce1e0014
            guard let significant = self?.significantPosition else { return }   // 0x1ce1e0038, 0x1ce1e008c
            MCUI.nowPlayingLogger.log("Scrubber.Markers: Clearing significant position after timeout: \(significant)")   // 0x1ce1e0114
            self?.significantPosition = nil   // 0x1ce1e0194
            if let self {   // 0x1ce1e01bc
                let task = self.clearSignificantPositionTask   // 0x1ce1e01c4
                self.clearSignificantPositionTask = nil
                task?.cancel()   // 0x1ce1e01f0
            }
        }
        let old = clearSignificantPositionTask   // 0x1ce1df56c
        clearSignificantPositionTask = task
        old?.cancel()   // 0x1ce1df594
    }
}

extension MCUI.MCUINamespace where A: View {
    // 0x1ce070514, 0x1ce07052c
    @MainActor func scrubberTimeLabelsVisible(_ visible: Bool) -> some View {
        namespaced.environment(\.scrubberTimeLabelsVisible, visible)   // 0x1ce201210, 0x1d014af80
    }

    // 0x1ce070430, 0x1ce07052c
    @MainActor func scrubberTooltipEnabled(_ enabled: Bool) -> some View {
        namespaced.environment(\.scrubberTooltipEnabled, enabled)   // 0x1ce2011e8, 0x1d014af80
    }

    // 0x1ce070520, 0x1ce07052c
    @MainActor func scrubberTooltipMeasuresInterval(_ measuresInterval: Bool) -> some View {
        namespaced.environment(\.scrubberTooltipMeasuresInterval, measuresInterval)   // 0x1ce201238, 0x1d014af80
    }

    // 0x1ce0706a0
    @MainActor func scrubberForceSensitivityTextToSingleLine(_ force: Bool) -> some View {
        namespaced.environment(\.scrubberCanDisplaySensitivityOnMultipleLines, !force)   // 0x1ce201400, 0x1d014af80
    }

    // 0x1ce070600, 0x1ce070618
    @MainActor func scrubberLeadingAccessoryTapped(_ action: @escaping () -> Void) -> some View {
        namespaced.environment(\.scrubberLeadingAccessoryAction, MCUI.ScrubberTapAction(handler: action))   // 0x1ce2013b0, 0x1d014af80
    }

    // 0x1ce07060c, 0x1ce070618
    @MainActor func scrubberTrailingAccessoryTapped(_ action: @escaping () -> Void) -> some View {
        namespaced.environment(\.scrubberTrailingAccessoryAction, MCUI.ScrubberTapAction(handler: action))   // 0x1ce2013d8, 0x1d014af80
    }

    // 0x1ce1c8500, 0x1ce1c9340
    @MainActor func scrubberOverlayText(text: () -> Text?) -> some View {
        namespaced.environment(\.scrubberOverlayText, text())   // 0x1ce218c90, 0x1d014af80
    }
}

extension MCUI.NowPlayingView {
    // 0x1ce244510
    struct ControlsView: View {
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics
        var showControls: Bool

        // 0x1ce0bab98
        init() {
            _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce207970
            showControls = true
        }

        // 0x1ce0babd0
        init(showControls: Bool) {
            _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce207970
            self.showControls = showControls
        }

        // 0x1ce0bad5c
        var body: some View { fn_1ce0ba284() }

        // 0x1ce0ba284
        func fn_1ce0ba284() -> some View {
            VStack(alignment: .center, spacing: nil) {   // 0x1d0149970, 0x1ce0bad60, 0x1d014c2d0
                fn_1ce0ba4e4()
            }
        }

        // 0x1ce0ba4e4
        @ViewBuilder func fn_1ce0ba4e4() -> some View {
            PlayerControlsView()   // 0x1cdecfed8
                .frame(maxHeight: 100, alignment: .center)   // 0x1d014c730, 0x1d014b900
                .padding(.bottom, deviceMetrics.fn_1ce0ba210())   // 0x1d014a790, 0x1cdec2854, 0x1ce0ba210, 0x1d014ba00
                .offset(x: 0, y: showControls ? 0 : 15)   // 0x1d014b940
            VolumeControlView()   // 0x1cdfc6078
                .padding(.bottom, fn_1ce0ba908(deviceMetrics))   // 0x1d014a790, 0x1cdec2854, 0x1d014ba00
                .offset(x: 0, y: showControls ? 0 : 5)   // 0x1d014b940
            // 0x1cdec023c
        }

        // 0x1ce0ba908
        func fn_1ce0ba908(_ metrics: MCUI.NPVM.DeviceMetrics) -> Double {
            switch metrics.layout {
            case .compact:
                switch metrics.sizeClass {
                case nil: return 2
                case .class1: return 10
                case .class4: return 4
                default: return 2
                }
            case .compactLandscape:
                return 0
            case .regular:
                switch metrics.sizeClass {
                case nil: return 28
                case .class7: return 26
                default: return 28
                }
            case .regularExtended:
                switch metrics.sizeClass {
                case .class3: return 16   // 0x1ce207af8
                case .class4: return 9
                case .class5: return 20
                case .class6: return 9
                case .class7: return 4
                default: return 9
                }
            case nil:
                return 0
            }
        }
    }

    // 0x1ce23bf94
    struct PlayerControlsView: View {
        // 0x1cdfb7d2c
        var body: some View { fn_1cdfb65e4() }

        // 0x1cdfb65e4
        func fn_1cdfb65e4() -> some View {
            HStack(alignment: .firstTextBaseline, spacing: nil) {   // 0x1d0149600, 0x1d014c1b0
                fn_1cdfb68b4()   // 0x1cdfb7d38
            }
            .accentColor(.secondary)   // 0x1d014beb0, 0x1d0178080
        }

        // 0x1cdfb68b4
        @ViewBuilder func fn_1cdfb68b4() -> some View {
            MCUI.AccessoryButton<A, MCUI.LeadingAccessory<A>>.fn_1cdfb6fa0(MCUI.LeadingAccessory<A>(), "leadingAccessoryButton")   // 0x1cdebdf88
            MCUI.FlexibleSpacer()   // 0x1ce1f4a18
            TransportControlsView().fixedSize(horizontal: true, vertical: true)   // 0x1ce032978, 0x1ce134394
            MCUI.FlexibleSpacer()   // 0x1ce1f4a18
            MCUI.AccessoryButton<A, MCUI.TrailingAccessory<A>>.fn_1cdfb70d0(MCUI.TrailingAccessory<A>(), "trailingAccessoryButton")   // 0x1cdebdf88
        }
    }

    // 0x1ce240598
    struct TransportControlsView: View {
        @Environment(MCUI.NPVM.TransportControls.self) var viewModel
        @MCUI.RootController<A> var controller
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics

        // 0x1ce032978
        init() {
            _viewModel = Environment(MCUI.NPVM.TransportControls.self)   // 0x1cded0234, 0x1ce039fb8, 0x1d0148150
            _controller = MCUI.RootController<A>()   // 0x1cdebdf88
            _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce1ffa90
        }

        // 0x1ce03576c
        var body: some View { fn_1ce032b28() }

        // 0x1ce032b28
        func fn_1ce032b28() -> some View {
            let sizes = deviceMetrics.fn_1ce03a104()   // 0x1cdec2854, 0x1ce03a104
            let span = sizes.0 + sizes.1   // 0x1ce0335f0
#if DEBUG && MCUI_LIVE
            TouchLog.log("mcui transport layout=\(String(describing: deviceMetrics.layout)) sizeClass=\(String(describing: deviceMetrics.sizeClass)) width=\(deviceMetrics.size?.width ?? -1) button=\(sizes.1) gap=\(sizes.0) total=\(sizes.1 + (span + span))")
#endif
            return MCUI.CenterTransportButton<A>()   // 0x1ce033980
                .aspectRatio(1, contentMode: .fit)   // 0x1d016cdc0
                .frame(width: sizes.1, height: nil, alignment: .center)   // 0x1ce0333a4, 0x1d014c730, 0x1d014b8f0
                .fn_1cdee9428("playbackTransportControl", attributes: [])   // 0x1e0169448, 0x1cdee9428
                .overlay(alignment: .trailing) { fn_1ce033a60(sizes.0, sizes.1) }   // 0x1d014c750, 0x1ce03a390, 0x1d014b9d0
                .overlay(alignment: .leading) { fn_1ce03426c(sizes.0, sizes.1) }   // 0x1d014c740, 0x1ce03a3a8, 0x1d014b9d0
                .frame(width: sizes.1 + (span + span), height: nil, alignment: .center)   // 0x1ce0335f4, 0x1ce0335f8, 0x1d014c730, 0x1d014b8f0
                .environment(\.layoutDirection, .leftToRight)   // 0x1ce1ffee0, 0x1e01075c8, 0x1d014af80
                .dynamicTypeSize(DynamicTypeSize.large ... DynamicTypeSize.accessibility1)   // 0x1e01074b8, 0x1e0107490, 0x1d013d3a0, 0x1d014b260
        }

        // 0x1ce033a60
        @ViewBuilder
        func fn_1ce033a60(_ spacing: CGFloat, _ buttonSize: CGFloat) -> some View {
            if let leading = viewModel.leading {   // 0x1cdfff154, 0x1ce1ffa18, 0x1cdec77fc
                MCUI.EdgeButton<A>(configuration: leading, action: { [controller] action in controller.performLeadingTransportAction(action) })   // 0x1cded78c8, 0x1ce03a49c, 0x1ce034038
                    .disabled(!viewModel.fn_1ce034130().leading)   // 0x1cdfff154, 0x1ce034130, 0x1d016d030
                    .offset(x: -(spacing + buttonSize), y: 0)   // 0x1ce033df8, 0x1d014b940
                    .fn_1cdee9428("leadingTransportControl", attributes: [])   // 0x1e0169448, 0x1cdee9428
            }
        }

        // 0x1ce03426c
        @ViewBuilder
        func fn_1ce03426c(_ spacing: CGFloat, _ buttonSize: CGFloat) -> some View {
            if let trailing = viewModel.trailing {   // 0x1cdfff154, 0x1ce1ff9e8, 0x1cdec77fc
                MCUI.EdgeButton<A>(configuration: trailing, action: { [controller] action in controller.performTrailingTransportAction(action) })   // 0x1cded78c8, 0x1ce03a410, 0x1ce034038
                    .disabled(!viewModel.fn_1ce034130().trailing)   // 0x1cdfff154, 0x1ce034130, 0x1d016d030
                    .offset(x: spacing + buttonSize, y: 0)   // 0x1ce034608, 0x1d014b940
                    .fn_1cdee9428("trailingTransportControl", attributes: [])   // 0x1e0169448, 0x1cdee9428
            }
        }
    }

    // 0x1ce23caac
    struct VolumeControlView: View {
        var __isTracking: LazyState<Bool>
        var __sliderGeneration: LazyState<Int>
        @EnvironmentObject var routeObserver: MCUI.NowPlayingRouteObserver
        @MCUI.RootController<A> var controller
        @Environment(\.colorSchemeContrast) var contrast

        // 0x1cdfc6078
        init() {
            __isTracking = Self.fn_1cdfc61e8(nil)
            __sliderGeneration = Self.fn_1cdfc64a4(nil)
            _routeObserver = EnvironmentObject()   // 0x1cded7d00, 0x1cdfc9354, 0x1d0148f80
            _controller = MCUI.RootController<A>()   // 0x1cdebdf88
            _contrast = Environment(\.colorSchemeContrast)   // 0x1ce1f5db0
        }

        // 0x1cdfc61e8
        static func fn_1cdfc61e8(_ state: State<Bool>?) -> LazyState<Bool> {
            if state == nil {   // 0x1cdfc62f0
                return LazyState(wrappedValue: false)   // 0x1cdeef2a8, 0x1d014c870
            }
            let value = state!.wrappedValue   // 0x1cdfc6374
            return fn_lazyState(value)   // 0x1cdfc63a4, 0x1cdfc63c8, 0x1cdfc63cc, 0x1cdfc6418
        }

        // 0x1cdfc64a4
        static func fn_1cdfc64a4(_ state: State<Int>?) -> LazyState<Int> {
            if state == nil {   // 0x1cdfc65ac
                return LazyState(wrappedValue: 0)   // 0x1cdee21d4, 0x1d014c870
            }
            let value = state!.wrappedValue   // 0x1cdfc6628
            return fn_lazyState(value)   // 0x1cdfc6658, 0x1cdfc667c, 0x1cdfc6680, 0x1cdfc66cc
        }

        // 0x1cdfc6464
        func fn_1cdfc6464() -> Binding<Bool> {
            __isTracking.projectedValue   // 0x1d014c8a0
        }

        // 0x1cdfc6fec
        var body: some View { fn_1cdfc6718() }

        // 0x1cdfc6718
        func fn_1cdfc6718() -> some View {
            let isTracking = fn_1cdfc6464()   // 0x1cdfc68b8
            let groupRoute = routeObserver.route as? MPAVEndpointRoute   // 0x1cdfc68dc, 0x1cdfc68ec, 0x1d01475c0, 0x1cdfc6934
            return MCUI.VolumeSliderWrapper(isTracking: isTracking, groupRoute: groupRoute, onInitialVolumeLoaded: { fn_1cdfc6e94() })   // 0x1cdfc8ac8, 0x1cdfc8ae0
                .id(__sliderGeneration.wrappedValue)   // 0x1d014c880, 0x1ce1f5f20
                .blendMode(contrast == .standard ? .plusLighter : .normal)   // 0x1cded828c, 0x1d0177d20, 0x1ce1f5f28
                .scaleEffect(__isTracking.wrappedValue ? 1.05 : 1, anchor: .center)   // 0x1d014c880, 0x1ce1f5d50, 0x1d014c980, 0x1ce1f5f30
                .animation(.default, value: __isTracking.wrappedValue)   // 0x1d014c800, 0x1d014c880, 0x1ce1f5f38
                .padding(.vertical, -10)   // 0x1d014a7d0, 0x1d0147f80
                .onChange(of: __isTracking.wrappedValue, initial: false) { fn_1cdfc6f30() }   // 0x1d014c880, 0x1cdfc8d1c, 0x1d014ba60
        }

        // 0x1cdfc6e94
        func fn_1cdfc6e94() {
            __sliderGeneration.wrappedValue += 1   // 0x1d014c880, 0x1d014c890
        }

        // 0x1cdfc6f30
        func fn_1cdfc6f30() {
            controller.performVolumeControlAction(__isTracking.wrappedValue ? .editingBegan : .editingEnded)   // 0x1cded78c8, 0x1d014c880, 0x1ce247e68
        }
    }

    // 0x1ce23fa28
    struct HoveringTrackSectionsButton: View {
        @Environment(MCUI.NPVM.TrackSections.self) var trackSections

        // 0x1ce017244
        init() {
            _trackSections = Environment(MCUI.NPVM.TrackSections.self)   // 0x1cded3764, 0x1d0148150
        }

        // 0x1ce0182b0
        var body: some View { fn_1ce017c28() }

        // 0x1ce017c28
        func fn_1ce017c28() -> some View {
            VStack(alignment: .center, spacing: nil) {   // 0x1d0149970, 0x1ce021b10, 0x1d014c2d0
                fn_1ce017f14()
            }
            .zIndex(100)   // 0x1ce171fdc
            .transition(MCUI.fn_1ce00aed0())   // 0x1ce00aed0, 0x1d014af20
        }

        // 0x1ce017f14
        @ViewBuilder
        func fn_1ce017f14() -> some View {
            if !trackSections.sections.isEmpty {   // 0x1cdfff528, 0x1ce1fda90
                TrackSectionsButton()   // 0x1ce01735c
                    .modifier(TrackSectionsPlatterModifier())   // 0x1ce00442c, 0x1d014ba30
                    .transition(OpacityTransition())   // 0x1d0149580, 0x1ce0fd03c
            }
        }
    }
}

extension MCUI {
    // 0x1ce2406bc
    struct CenterTransportButton<A: NowPlayingController>: View {
        @MCUI.RootController<A> var controller
        @Environment(MCUI.NPVM.TransportControls.self) var viewModel
        @ScaledMetric var scale: CGFloat

        // 0x1ce033980
        init() {
            _controller = MCUI.RootController<A>()   // 0x1cdebdf88
            _viewModel = Environment(MCUI.NPVM.TransportControls.self)   // 0x1cded0234, 0x1ce039fb8, 0x1d0148150
            _scale = ScaledMetric(wrappedValue: 0.92)   // 0x1ce003b34, 0x1d01482f0
        }

        // 0x1ce036340
        var body: some View { fn_1ce035980() }

        // 0x1ce035980
        func fn_1ce035980() -> some View {
            let isCenterEnabled = viewModel.fn_1ce034130().center   // 0x1cdfff154, 0x1ce034130
            return Button(action: { fn_1ce036180() }, label: { fn_1ce0361ec() })   // 0x1ce03b490, 0x1ce03b4bc, 0x1d014c150
                .buttonStyle(MCUI.NowPlayingTransportButtonStyle(scale: scale, isPressed: .constant(false)))   // 0x1d0148300, 0x1d014c3d0, 0x1d014af50
                .accessibilityLabel(viewModel.fn_1cdec7818())   // 0x1cdfff154, 0x1cdec7818, 0x1d014b420
                .transformEnvironment(\.isEnabled) { isEnabled in isEnabled = isEnabled && isCenterEnabled }   // 0x1ce200088, 0x1ce03cc78, 0x1cdee48f8
                .contentShape(.hoverEffect, Circle().inset(by: -10), eoFill: false)   // 0x1d016c6f0
                .hoverEffect(.automatic, isEnabled: true)   // 0x1d0148f30, 0x1d014afa0
                .alignmentGuide(.firstTextBaseline) { dimensions in dimensions[.firstTextBaseline] - 12 }   // 0x1d0149600, 0x1ce036310
        }

        // 0x1ce036180
        func fn_1ce036180() {
            controller.togglePlayback()   // 0x1cded78c8, 0x1ce12a8ec
        }

        // 0x1ce0361ec
        func fn_1ce0361ec() -> MCUI.CAPackageView {
            let selectedState: String
            switch viewModel.center {   // 0x1cdfff154, 0x1ce1ffa68
            case .play: selectedState = "play"   // 0x1ce200770
            case .pause: selectedState = "pause"
            case .stop: selectedState = "stop"
            }
            return MCUI.CAPackageView(packageName: "NowPlaying.PlayPauseStop", selectedState: selectedState, loggingContext: "FullPlayer")   // 0x1ce1ff6a0, 0x1ce03cc58
        }
    }

    // 0x1ce240660
    struct EdgeButton<A: NowPlayingController>: View {
        let configuration: any MCUI.TransportButtonConfiguration
        let action: (MCUI.NPVM.TransportButtonAction) -> Void
        var __isPressed: LazyState<Bool>
        @Environment(MCUI.NPVM.TransportInteractionMonitor.self) var interactionMonitor
        @MCUI.RootController<A> var controller

        // 0x1ce034038
        init(configuration: any MCUI.TransportButtonConfiguration, action: @escaping (MCUI.NPVM.TransportButtonAction) -> Void) {
            self.configuration = configuration   // 0x1cdece5d8
            self.action = action
            __isPressed = Self.fn_1ce034848(nil)   // 0x1ce034848
            _interactionMonitor = Environment(MCUI.NPVM.TransportInteractionMonitor.self)   // 0x1ce09f4b4, 0x1ce039fb8, 0x1d0148150
            _controller = MCUI.RootController<A>()   // 0x1cdebdf88
        }

        // 0x1ce034848
        static func fn_1ce034848(_ state: State<Bool>?) -> LazyState<Bool> {
            if state == nil {
                return LazyState(wrappedValue: false)   // 0x1ce03cc74, 0x1cdeef2a8
            }
            let value = state!.wrappedValue   // 0x1d014c0f0
            return fn_lazyState(value)   // 0x1cdf257ac, 0x1cdf212d0
        }

        // 0x1ce035768
        var body: some View { fn_1ce034ac4() }

        // 0x1ce034ac4
        func fn_1ce034ac4() -> some View {
            MCUI.TransportButton<A>(configuration: configuration, isPressed: __isPressed.wrappedValue, action: { buttonAction in fn_1ce0356e0(buttonAction) })   // 0x1cdece54c, 0x1d014c880, 0x1ce03b280, 0x1cdedd3dc
                .buttonStyle(MCUI.NowPlayingTransportButtonStyle(scale: 1, isPressed: __isPressed.projectedValue))   // 0x1cdec63c4, 0x1d014af50
                .aspectRatio(1, contentMode: .fit)   // 0x1d016cdc0
                .font(.title)   // 0x1d014a8d0, 0x1d014b840
                .fontWeight(MCUI.global_1e6363350)   // 0x1ce036344, 0x1d014aee0
                .contentShape(.hoverEffect, Circle().inset(by: -5), eoFill: false)   // 0x1d016c6f0, 0x1d014b0a0
                .hoverEffect(.automatic, isEnabled: true)   // 0x1cdeefac4, 0x1d014afa0
        }

        // 0x1ce0356e0
        func fn_1ce0356e0(_ buttonAction: MCUI.NPVM.TransportButtonAction) {
            interactionMonitor.actionSubject.send(buttonAction)   // 0x1ce000a88, 0x1d0147530
            action(buttonAction)   // 0x1ce035744
        }
    }

    // 0x1ce036344, 0x1e6363348
    static let global_1e6363350: Font.Weight? = .medium   // 0x1d014a920
}

extension MCUI.NPVM.TransportControls {
    // 0x1ce034130
    func fn_1ce034130() -> Availability {
        if let availabilityOverride {   // 0x1ce1ff6c0
            return availabilityOverride
        }
        return Availability(leading: hasCurrentItem, center: true, trailing: hasCurrentItem)   // 0x1ce1ffa40
    }

    // 0x1cdec7818
    func fn_1cdec7818() -> Text {
        let label: String
        switch center {   // 0x1ce1ffa68
        case .pause:
            label = String(localized: "Pause", bundle: .mediaCoreUI, locale: .current, comment: "Accessibility label for pause button")
        case .play:
            label = String(localized: "Play", bundle: .mediaCoreUI, locale: .current, comment: "Accessibility label for play button")
        case .stop:
            label = String(localized: "Stop", bundle: .mediaCoreUI, locale: .current, comment: "Accessibility label for stop button")
        }
        return Text(label)   // 0x1d015f380, 0x1cdeef1c8, 0x1d014ace0
    }
}

extension MCUI.NPVM.DeviceMetrics {
    // 0x1ce03a104
    func fn_1ce03a104() -> (CGFloat, CGFloat) {
        let spacing: CGFloat
        switch layout! {
        case .compact:
            spacing = size!.width < 375 ? 30 : 48
        case .compactLandscape:
            spacing = size!.width < 730 ? 30 : 48
        case .regular, .regularExtended:
            spacing = 68
        }
        let buttonSize: CGFloat = layout == .compact && sizeClass == .class1 ? 32 : 40
        return (spacing, buttonSize)
    }
}

extension MCUI {
    // 0x1ce23cae8
    struct VolumeSliderWrapper: UIViewRepresentable {
        var isTracking: Binding<Bool>
        var groupRoute: MPAVEndpointRoute?
        var onInitialVolumeLoaded: () -> ()
        @Environment(\.colorSchemeContrast) var contrast
        @Environment(\.layout) var layout
        @Environment(MCUI.NPVM.TransportControls.self) var transportControls
        @Environment(MCUI.NPVM.Presentation.self) var presentation

        // 0x1cdfc69d0
        init(isTracking: Binding<Bool>, groupRoute: MPAVEndpointRoute?, onInitialVolumeLoaded: @escaping () -> ()) {
            self.isTracking = isTracking   // 0x1cdfc69d4
            self.groupRoute = groupRoute   // 0x1cdfc69f4
            self.onInitialVolumeLoaded = onInitialVolumeLoaded   // 0x1cdfc69f4
            _contrast = Environment(\.colorSchemeContrast)   // 0x1ce1f5db0
            _layout = Environment(\.layout)   // 0x1ce1f5ed8
            _transportControls = Environment(MCUI.NPVM.TransportControls.self)   // 0x1cded0234, 0x1cdfc9354, 0x1d0148150
            _presentation = Environment(MCUI.NPVM.Presentation.self)   // 0x1cdecf7c8, 0x1cdfc9354, 0x1d0148150
        }

        // 0x1cdfc8328
        func makeUIView(context: Context) -> MPVolumeSlider { fn_1cdfc6ff0(context) }

        // 0x1cdfc6ff0
        func fn_1cdfc6ff0(_ context: Context) -> MPVolumeSlider {
            let slider = MPVolumeSlider(frame: .zero, style: 1)   // 0x1cdfc70b8, 0x1cdfc70d4
            let volumeController = global_1e63613a0   // 0x1cdfc70dc, 0x1cdfc61bc
            slider.volumeController = volumeController   // 0x1cdfc70fc
            slider.updateVolume()   // 0x1cdfc7104
            slider.addTarget(context.coordinator, action: Selector(("onTouchDown:")), for: .touchDown)   // 0x1cdfc7124, 0x1cdfc7140
            slider.addTarget(context.coordinator, action: Selector(("onTouchUpInside:")), for: .touchUpInside)   // 0x1cdfc7150, 0x1cdfc716c
            context.coordinator.wasColdAtCreation = !volumeController.isVolumeControlAvailable()   // 0x1cdfc717c, 0x1cdfc7188, 0x1cdfc7190
            context.coordinator.onInitialVolumeLoaded = onInitialVolumeLoaded   // 0x1cdfc71a0, 0x1cdfc71b4
            slider.addTarget(context.coordinator, action: Selector(("onVolumeValueChanged:")), for: .valueChanged)   // 0x1cdfc71d4, 0x1cdfc71f0
            slider.expansionFactor = 2.2857142857142856   // 0x1cdfc71f8, 0x1cdfc7204
            slider.hitRectInsets = UIEdgeInsets(top: -10, left: 0, bottom: -10, right: 0)   // 0x1cdfc721c
            let colors = contrast == .standard ? global_1e79266a8 : global_1e6378218   // 0x1cdfc7234, 0x1cdfc726c, 0x1cdfc85c0, 0x1cdfc8778
            slider.tintColor = colors.0   // 0x1cdfc7300
            slider.minimumTrackTintColor = colors.1   // 0x1cdfc7314
            slider.maximumTrackTintColor = colors.2   // 0x1cdfc7320
            slider.accessibilityIdentifier = Bundle.main.fn_1ce0ae860() + "." + "nowPlaying.volumeSlider"   // 0x1cdfc7348, 0x1cdfc7358, 0x1cdfc7378, 0x1cdfc7388, 0x1cdfc73ac
            let configuration = UIImage.SymbolConfiguration(pointSize: 14)   // 0x1cdfc73c4
            slider.minimumValueImage = UIImage.icon(systemName: "speaker.fill", withConfiguration: configuration)   // 0x1cdfc7418, 0x1cdfc7434
            slider.maximumValueImage = UIImage.icon(systemName: "speaker.3.fill", withConfiguration: configuration)   // 0x1cdfc7468, 0x1cdfc7488
            return slider
        }

        // 0x1cdfc832c
        func updateUIView(_ uiView: MPVolumeSlider, context: Context) { fn_1cdfc751c(uiView, context) }

        // 0x1cdfc751c
        func fn_1cdfc751c(_ uiView: MPVolumeSlider, _ context: Context) {
            uiView.groupRoute = groupRoute   // 0x1cdfc7618
            if let groupRoute, groupRoute.fn_1cdfc7ad0() {   // 0x1cdfc761c, 0x1cdfc7620
                if (uiView.volumeController?.dataSource as? MPVolumeControllerRouteDataSource) == nil, let volumeController = uiView.volumeController {   // 0x1cdfc762c, 0x1cdfc7640, 0x1cdfc766c, 0x1cdfc7684
                    volumeController.dataSource = MPVolumeControllerRouteDataSource(groupRoute: groupRoute, outputDeviceRoute: nil)   // 0x1cdfc76ac, 0x1cdfc76bc
                }
            }
            let contrast = self.contrast   // 0x1cdfc76e0
            let tracking = isTracking.wrappedValue   // 0x1cdfc7710
            let colors: (UIColor, UIColor, UIColor)
            if tracking {   // 0x1cdfc7764
                colors = contrast == .standard ? global_1e6378248 : global_1e6378230   // 0x1cdfc7768, 0x1cdfc86b0, 0x1cdfc87f0
            } else {
                colors = contrast == .standard ? global_1e79266a8 : global_1e6378218   // 0x1cdfc77b0, 0x1cdfc85c0, 0x1cdfc8778
            }
            uiView.tintColor = colors.0   // 0x1cdfc78b0
            uiView.minimumTrackTintColor = colors.1   // 0x1cdfc78bc
            uiView.maximumTrackTintColor = colors.2   // 0x1cdfc78c8
            let isOffScreen: Bool
            if presentation.playerStyle == .mini {   // 0x1cdfc78dc, 0x1cdfc7944, 0x1cdfc794c, 0x1cdfc7954
                isOffScreen = true   // 0x1cdfc7a10
            } else if transportControls.isHidden {   // 0x1cdfc7968, 0x1cdfc79d0, 0x1cdfc79d8, 0x1cdfc79e0
                isOffScreen = layout != .regularExtended   // 0x1cdfc79fc, 0x1cdfc7a04, 0x1cdfc7a08
            } else {
                isOffScreen = false   // 0x1cdfc7a18
            }
            uiView._setIsOffScreen(isOffScreen)   // 0x1cdfc7a20
        }

        // 0x1cdfc833c
        func makeCoordinator() -> Coordinator {
            Coordinator(isTracking: isTracking)   // 0x1cdfc8304, 0x1cdfc8374
        }

        // 0x1ce23c9e0
        @MainActor final class Coordinator {
            @Binding var isTracking: Bool
            var wasColdAtCreation: Bool
            var onInitialVolumeLoaded: (() -> ())?
            var didSignalInitialVolumeLoaded: Bool

            // 0x1cdfc8378
            init(isTracking: Binding<Bool>) {
                _isTracking = isTracking   // 0x1cdfc8388, 0x1cdfc838c
                wasColdAtCreation = false   // 0x1cdfc8378
                onInitialVolumeLoaded = nil   // 0x1cdfc837c
                didSignalInitialVolumeLoaded = false   // 0x1cdfc8380
            }

            // 0x1cdfc7d34, 0x1cdfc8004, 0x1cdfc7bd8
            @objc func onTouchDown(_ sender: MPVolumeSlider) {
                fn_1cdfc7d78(sender, true) { MCUI.VolumeSliderWrapper.Coordinator.fn_1cdfc7c04($0) }   // 0x1cdfc8870
            }

            // 0x1cdfc7fec, 0x1cdfc8004, 0x1cdfc7d4c
            @objc func onTouchUpInside(_ sender: MPVolumeSlider) {
                fn_1cdfc7d78(sender, false) { MCUI.VolumeSliderWrapper.Coordinator.fn_1cdfc7ebc($0) }   // 0x1cdfc8868
            }

            // 0x1cdfc82a0, 0x1cdfc8004, 0x1cdfc8070
            @objc func onVolumeValueChanged(_ sender: MPVolumeSlider) {
                guard wasColdAtCreation, !didSignalInitialVolumeLoaded else { return }   // 0x1cdfc8108, 0x1cdfc8114
                guard let volumeController = sender.volumeController, volumeController.isVolumeControlAvailable() else { return }   // 0x1cdfc8120, 0x1cdfc8134
                didSignalInitialVolumeLoaded = true   // 0x1cdfc814c
                MCUI.nowPlayingLogger.log("Volume controller became available after a cold slider creation")   // 0x1e79267a0, 0x1cdfc81e8
                onInitialVolumeLoaded?()   // 0x1cdfc8238, 0x1cdfc8254
            }

            // 0x1cdfc7d78
            func fn_1cdfc7d78(_ sender: MPVolumeSlider, _ tracking: Bool, _ apply: @escaping (MPVolumeSlider) -> ()) {
                isTracking = tracking   // 0x1e79063d0, 0x1cdfc7ddc
                UIView._animateUsingSpring(withDuration: 1, delay: 0, options: .allowUserInteraction, mass: 1, stiffness: 288, damping: 26.5, initialVelocity: 0, animations: { apply(sender) }, completion: nil)   // 0x1cdfc7e94
            }

            // 0x1cdfc7c04
            static func fn_1cdfc7c04(_ slider: MPVolumeSlider) {
                let colors = UITraitCollection.current.accessibilityContrast == .normal ? global_1e6378248 : global_1e6378230   // 0x1cdfc7c2c, 0x1cdfc7c3c, 0x1cdfc7c48
                slider.tintColor = colors.0   // 0x1cdfc7ca8
                slider.minimumTrackTintColor = colors.1   // 0x1cdfc7cb4
                slider.maximumTrackTintColor = colors.2   // 0x1cdfc7cc0
            }

            // 0x1cdfc7ebc
            static func fn_1cdfc7ebc(_ slider: MPVolumeSlider) {
                let colors = UITraitCollection.current.accessibilityContrast == .normal ? global_1e79266a8 : global_1e6378218   // 0x1cdfc7ee4, 0x1cdfc7ef4, 0x1cdfc7f00
                slider.tintColor = colors.0   // 0x1cdfc7f60
                slider.minimumTrackTintColor = colors.1   // 0x1cdfc7f6c
                slider.maximumTrackTintColor = colors.2   // 0x1cdfc7f78
            }
        }
    }
}

// 0x1cdfc61bc
@MainActor let global_1e63613a0 = MPVolumeController()

// 0x1cdfe7f50, 0x1cdfe7f78
let global_1e6378260 = Color.white.opacity(0.45)

// 0x1ce023d88
func fn_lazyState<T>(_ value: T) -> LazyState<T> {
    unsafeBitCast((LazyState<T>.Storage.value(value), nil as AnyObject?), to: LazyState<T>.self)
}

// 0x1cdf7a664
func fn_1cdf7a664() -> MCUI.ContrastSensitiveShapeStyle {
    MCUI.ContrastSensitiveShapeStyle(regularContrast: AnyShapeStyle(global_1e6378260.blendMode(.plusLighter)), highContrast: AnyShapeStyle(Color.accentColor))   // 0x1e010b4f8, 0x1d014bbf0, 0x1d01483f0
}

// 0x1cdf7a468, 0x1e635ff08
let global_1e635ff10 = fn_1cdf7a664()

// 0x1cdf7a654, 0x1e635ff20
let global_1e635ff28 = fn_1cdf7a664()

// 0x1cdf7a478, 0x1e635ff38
let global_1e635ff40 = MCUI.ContrastSensitiveShapeStyle(regularContrast: AnyShapeStyle(global_1e6378290.blendMode(.plusLighter)), highContrast: AnyShapeStyle(Color.primary))   // 0x1e010b4f8, 0x1d014be80, 0x1d01483f0

// 0x1cdfc85c0
let global_1e79266a8 = (UIColor(global_1e6378260), UIColor(global_1e6378260), UIColor(global_1e6378268))

// 0x1cdfc8778
let global_1e6378218 = (UIColor.systemGray, UIColor.systemGray, UIColor.systemFill)

// 0x1cdfc86b0
let global_1e6378248 = (UIColor.label, UIColor.white, UIColor(global_1e6378268))

// 0x1cdfc87f0
let global_1e6378230 = (UIColor.label, UIColor.label, UIColor.systemFill)

extension MPAVEndpointRoute {
    // 0x1cdfc7ad0
    func fn_1cdfc7ad0() -> Bool {
        guard let outputDevices = endpointObject!.outputDevices else { return false }   // 0x1cdfc7ae4, 0x1cdfc7af8, 0x1cdfc7b30
        guard let first = outputDevices.first else { return false }   // 0x1cdfc7b48, 0x1cdfc7b64
        return first.deviceType == 1   // 0x1cdfc7b7c, 0x1cdfc7b88
    }
}

extension Bundle {
    // 0x1ce0ae860
    func fn_1ce0ae860() -> String {
        var result = ""   // 0x1ce0ae8f8
        if let bundleIdentifier, let last = bundleIdentifier.split(separator: ".").last {   // 0x1ce0ae900, 0x1ce0ae964, 0x1ce0ae96c
            result.append(String(last))   // 0x1ce0ae980, 0x1ce0aeaf4, 0x1ce0aeb14
            return result
        }
        let executableURL = self.executableURL   // 0x1ce0ae9b8, 0x1ce0ae9d0
        var name = ""   // 0x1ce0ae9b0
        if let executableURL {   // 0x1ce0aea78
            name.append(executableURL.lastPathComponent)   // 0x1ce0aeaa8, 0x1ce0aead8
        } else {
            name.append("MediaCoreUI")   // 0x1ce0aea88, 0x1ce0aead8
        }
        result.append(String(Substring(name)))   // 0x1ce0aeae8, 0x1ce0aeaf4, 0x1ce0aeb14
        return result
    }
}

extension MCUI {
    // 0x1ce23c110
    fileprivate struct AccessoryButton<A: NowPlayingController, B: View>: View {
        var button: B
        var automationIdentifier: String
        var alignment: Alignment
        var lookupID: MCUI.NowPlayingLookupID
        @Environment(\.mcuiDeviceMetrics.fn_1cdefcab0) var margin: CGFloat

        // 0x1cdfb6fa0
        static func fn_1cdfb6fa0(_ button: B, _ automationIdentifier: String) -> Self {
            Self(
                button: button,
                automationIdentifier: automationIdentifier,
                alignment: Alignment(horizontal: .leading, vertical: .firstTextBaseline),   // 0x1d0149980, 0x1d0149600
                lookupID: MCUI.NowPlayingLookupID(id: .internal("LeadingAccessoryButton"))
            )   // 0x1ce1f49c8
        }

        // 0x1cdfb70d0
        static func fn_1cdfb70d0(_ button: B, _ automationIdentifier: String) -> Self {
            Self(
                button: button,
                automationIdentifier: automationIdentifier,
                alignment: Alignment(horizontal: .trailing, vertical: .firstTextBaseline),   // 0x1d0149990, 0x1d0149600
                lookupID: MCUI.NowPlayingLookupID(id: .internal("TrailingAccessoryButton"))
            )   // 0x1ce1f49c8
        }

        // 0x1cdfb7c6c
        var body: some View { fn_1cdfb7268() }

        // 0x1cdfb7268
        func fn_1cdfb7268() -> some View {
            Color.clear   // 0x1d014be10
                .aspectRatio(1, contentMode: .fit)   // 0x1cdfb7604
                .overlay(alignment: alignment) { fn_1cdfb78a0() }   // 0x1cdfb8970, 0x1d014b9d0
                .frame(width: 20, height: nil, alignment: .center)   // 0x1d014c730, 0x1d014b8f0
                .fn_1cdee9428(automationIdentifier, attributes: [])   // 0x1e0169448, 0x1cdee9428
                .dynamicTypeSize(...DynamicTypeSize.large)   // 0x1e01074b8, 0x1cdecf898, 0x1d014b250
        }

        // 0x1cdfb78a0
        func fn_1cdfb78a0() -> some View {
            button
                .fn_1ce0fb15c(id: MCUI.NPVM.NowPlayingGeometryIdentifier(matchedGeometryEffectID: lookupID.fn_1ce1c7a5c()), isActive: true)   // 0x1ce1c7a5c, 0x1ce0fb15c
                .padding(-margin)   // 0x1cdee2a98, 0x1d014b9e0
                .offset(x: alignment == Alignment(horizontal: .leading, vertical: .firstTextBaseline) ? margin : -margin, y: 0)   // 0x1d0149980, 0x1d0149600, 0x1d01782f0, 0x1cdee2a98, 0x1d014b940
                .accessibilityShowsLargeContentViewer()   // 0x1d01781c0
        }
    }

    // 0x1ce23c0a8
    fileprivate struct LeadingAccessory<A: NowPlayingController>: View {
        @MCUI.RootController<A> var controller

        init() {
            _controller = MCUI.RootController<A>()   // 0x1cdebdf88
        }

        // 0x1cdfb8078
        var body: some View { fn_1cdfb7da0() }

        // 0x1cdfb7da0
        func fn_1cdfb7da0() -> some View {
            controller.viewProvider.view(for: MCUI.NowPlayingLookupID(id: .internal("LeadingAccessoryButton")))   // 0x1cded78c8, 0x1cdeebf70, 0x1cded7c40
                .modifier(MCUI.AccessoryStyle())   // 0x1d014ba30
        }
    }

    // 0x1ce23c194
    fileprivate struct AccessoryStyle: ViewModifier {
        // 0x1cdfb8378
        func body(content: Content) -> Content { content }
    }

    // 0x1ce23c04c
    fileprivate struct FlexibleSpacer: View {
        @Environment(\.layout) var layout: MCUI.DeviceMetricsLayout?

        // 0x1cdfb7d28
        var body: some View { fn_1cdfb7c70() }

        // 0x1cdfb7c70
        func fn_1cdfb7c70() -> some View {
            Spacer(minLength: nil)
                .frame(width: layout == .regular ? 56 : nil, height: nil, alignment: .center)   // 0x1cdeb2e54, 0x1d014c730, 0x1d01483e0
        }
    }

    // 0x1ce23bff0
    fileprivate struct TrailingAccessory<A: NowPlayingController>: View {
        @MCUI.RootController<A> var controller

        init() {
            _controller = MCUI.RootController<A>()   // 0x1cdebdf88
        }

        // 0x1cdfb8364
        var body: some View { fn_1cdfb808c() }

        // 0x1cdfb808c
        func fn_1cdfb808c() -> some View {
            controller.viewProvider.view(for: MCUI.NowPlayingLookupID(id: .internal("TrailingAccessoryButton")))   // 0x1cded78c8, 0x1cdeebf70, 0x1cded7c40
                .modifier(MCUI.AccessoryStyle())   // 0x1d014ba30
        }
    }
}

extension MCUI.NowPlayingMetadataViewSpecs.FullScreen.Fonts {
    // 0x1cdf7a428, 0x1e635fc88
    static let global_1e635fc90 = Self(eyebrow: .footnote, title: .headline, subtitle: .body)   // 0x1d014a9f0, 0x1d014aa00, 0x1d014a8b0
}

extension UIFont {
    // 0x1cdfc09f4
    func fn_1cdfc09f4(_ weight: UIFont.Weight) -> UIFont {
        let traits = [UIFontDescriptor.TraitKey.weight: weight]   // 0x1e015d9c0, 0x1ce14db20
        let descriptor = fontDescriptor.addingAttributes([UIFontDescriptor.AttributeName.traits: traits])   // 0x1e015d8a0, 0x1ce14dc1c, 0x1cdfc0b6c
        return UIFont(descriptor: descriptor, size: pointSize)   // 0x1cdfc0b88, 0x1cdfc0ba4
    }
}

extension MCUI.NowPlayingLookupID {
    // 0x1ce1c7a5c
    func fn_1ce1c7a5c() -> String {
        var geometryID = ""
        switch id {
        case .internal(let name):
            geometryID.append("_internal_")
            geometryID.append(name)
        case .external(let name):
            geometryID.append("_external_")
            geometryID.append(name)
        }
        geometryID.append(".geometry")
        return geometryID
    }
}

extension MCUI.NPVM.DeviceMetrics {
    // 0x1cdefcab0
    var fn_1cdefcab0: CGFloat {
        switch layout {
        case .compact?:
            return size!.width < 375 ? 5 : 10
        case .compactLandscape?:
            return size!.width < 730 ? 5 : 10
        default:
            return 10
        }
    }
}

extension MCUI {
    // 0x1ce23fea4
    fileprivate struct ArtworkPaddingModifier: ViewModifier {
        @Environment(\.mcuiDisplayedArtworkTreatment) var artworkTreatment   // 0x1ce1feb58
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: NPVM.DeviceMetrics   // 0x1ce1fea70

        // 0x1ce025684
        func body(content: Content) -> some View { fn_1ce02551c(content) }

        // 0x1ce02551c
        func fn_1ce02551c(_ content: Content) -> some View {
            var leading: CGFloat = 0
            var trailing: CGFloat = 0
            if !fn_1ce025464() {
                leading = -deviceMetrics.layoutMargins.leading   // 0x1cdec2854
                trailing = -deviceMetrics.layoutMargins.trailing
            }
            return content
                .padding(.leading, leading)   // 0x1d014a7a0, 0x1d0147f80
                .padding(.trailing, trailing)   // 0x1d014a7c0, 0x1d0147f80
        }

        // 0x1ce025464
        func fn_1ce025464() -> Bool {
            let treatment = artworkTreatment   // 0x1cded7934, 0x1cded7ea4
            if treatment is NPVM.NowPlayingMPCVideoOutputArtworkTreatment {   // 0x1cdfcca24
                switch deviceMetrics.layout! {   // 0x1cdec2854
                case .compact, .regular: return false
                default: return true
                }
            }
            return true   // 0x1cdebcad8
        }
    }

    // 0x1ce23aae8
    struct FullWindowHostedContentView<A: NowPlayingController>: View {
        @RootController<A> var controller
        @Environment(\.mcuiContentActiveTransition) var activeContentTransition
        @Environment(NPVM.WindowProperties.self) var windowProperties
        @Environment(NPVM.HostedContent.self) var hostedContent
        @Environment(\.displayedHostedContent) var hostedContentID
        @Environment(\.mcuiArtworkNamespace) var namespace
        @Environment(NPVM.TrackSections.self) var trackSections

        // 0x1cdf81b04
        init() {
            _controller = RootController<A>()   // 0x1cdebdf88
            _activeContentTransition = Environment(\.mcuiContentActiveTransition)   // 0x1ce1f1898
            _windowProperties = Environment(NPVM.WindowProperties.self)   // 0x1cdeb0e54, 0x1d0148150
            _hostedContent = Environment(NPVM.HostedContent.self)   // 0x1cdeb1300, 0x1d0148150
            _hostedContentID = Environment(\.displayedHostedContent)   // 0x1ce1f1530
            _namespace = Environment(\.mcuiArtworkNamespace)   // 0x1ce1f1558
            _trackSections = Environment(NPVM.TrackSections.self)   // 0x1cded3764, 0x1d0148150
        }

        // 0x1cdf87d44
        var body: some View { fn_1cdf85884() }

        // 0x1cdf85884
        func fn_1cdf85884() -> some View {
            let hasHostedContent = hostedContentID != nil   // 0x1cdec8c80
            return FullWindowHostedContentLayout<A>(
                deviceMetrics: windowProperties.deviceMetrics!,   // 0x1cdebcc98, 0x1ce1f1810
                safeAreaInsets: windowProperties.safeAreaInsets   // 0x1cdebcc98, 0x1ce1f1848
            ) {   // 0x1cdf88854, 0x1cdfa63c8
                fn_1cdf86264(hasHostedContent)
            }
            .animation(fn_1cdf876fc()) { content in   // 0x1cdf876fc, 0x1cdf88864, 0x1d016d040
                fn_1cdf878a4(content, hasHostedContent)
            }
            .accessibilityHidden(!hasHostedContent)   // 0x1d014b560
        }

        // 0x1cdf86264
        @ViewBuilder
        func fn_1cdf86264(_ hasHostedContent: Bool) -> some View {
            Button {   // 0x1cdf88870, 0x1d014c150
                fn_1cdf86ee8()
            } label: {
                fn_1cdf86f50()
            }
            .glassEffect(.clear, in: DefaultGlassEffectShape())   // 0x1d016e740, 0x1d014a150, 0x1d014af90
            .buttonStyle(CloseButtonStyle())   // 0x1cdf88674, 0x1d014af50
            NowPlayingView<A>.HoveringHeaderView(isCompact: true) {   // 0x1ce004380, 0x1cdf8887c
                fn_1cdf8707c(hasHostedContent)
            }
            VStack(alignment: .center, spacing: nil) {   // 0x1d0149970, 0x1cdf8888c, 0x1d014c2d0
                fn_1cdf87130()
            }
            .fn_1ce004374()   // 0x1ce004374
            // 0x1cdec023c
        }

        // 0x1cdf86ee8
        func fn_1cdf86ee8() {
            hostedContent.select(content: nil, reason: .explicit, flag: true)   // 0x1cdfff504, 0x1cdff8f38
        }

        // 0x1cdf86f50
        func fn_1cdf86f50() -> Label<Text, Image> {
            Label {   // 0x1d014c060
                Text(MCUI.global_1e63782a8)   // 0x1cdf86fa4, 0x1cdfe8788, 0x1d014ace0
            } icon: {
                Image(icon: "xmark")   // 0x1cdf87044, 0x1d014bf80
            }
        }

        // 0x1cdf8707c
        @ViewBuilder
        func fn_1cdf8707c(_ flag: Bool) -> some View {
            if flag {
                controller.sharedViews.artwork   // 0x1cded78c8, 0x1ce1343e8, 0x1ce1343f4
            }
        }

        // 0x1cdf87130
        @ViewBuilder
        func fn_1cdf87130() -> some View {
            if !trackSections.sections.isEmpty {   // 0x1cdfff528, 0x1ce1f2018
                NowPlayingView<A>.TrackSectionsButton()   // 0x1ce01735c
                    .modifier(NowPlayingView<A>.TrackSectionsPlatterModifier())   // 0x1ce00442c, 0x1d014ba30
                    .zIndex(100)   // 0x1ce171fdc
            }
            Color.clear   // 0x1d014be10
                .matchedGeometryEffect(id: NPVM.NowPlayingGeometryIdentifier(matchedGeometryEffectID: "hostedContent"), in: namespace, properties: .frame, anchor: .center, isSource: true)   // 0x1cdeea29c, 0x1d0177e50, 0x1d014c980
                .accessibilityHidden(true)   // 0x1d014b560
            // 0x1cdec023c
        }

        // 0x1cdf876fc
        func fn_1cdf876fc() -> Animation? {
            guard activeContentTransition != nil else { return nil }   // 0x1cded8b28
            if hostedContentID != nil {   // 0x1cdec8c80
                return .timingCurve(0.42, 0, 0.58, 1, duration: 0.3).delay(0.07)   // 0x1d014c760, 0x1d014c7a0
            }
            return .timingCurve(0.42, 0, 0.58, 1, duration: 0.18).delay(0)   // 0x1d014c760, 0x1d014c7a0
        }

        // 0x1cdf878a4
        func fn_1cdf878a4<V: View>(_ content: PlaceholderContentView<V>, _ flag: Bool) -> some View {
            content.opacity(flag ? 1 : 0)   // 0x1d014b9c0
        }

        // 0x1ce23ab58
        struct CloseButtonStyle: ButtonStyle {
            // 0x1cdf85878
            func makeBody(configuration: Configuration) -> some View { fn_1cdf8529c(configuration) }

            // 0x1cdf8529c
            func fn_1cdf8529c(_ configuration: Configuration) -> some View {
                configuration.label   // 0x1d014a260
                    .labelStyle(.iconOnly)   // 0x1d0149690, 0x1d014af00
                    .imageScale(.large)   // 0x1ce1f2208
                    .fontWeight(.semibold)   // 0x1d014a940, 0x1d014aee0
                    .foregroundStyle(Color.white)   // 0x1d014be30
                    .frame(width: 42, height: 42, alignment: .center)   // 0x1d01483e0
                    .contentShape(Rectangle())   // 0x1e6360410
                    .environment(\.colorScheme, .dark)   // 0x1ce1f2258
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)   // 0x1d013d450, 0x1d014b260
            }
        }
    }

    // 0x1cdfe8788
    static let global_1e63782a8 = String(localized: String.LocalizationValue("Dismiss"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Indicates a button that closes a modal.")

    // 0x1cdfe8b5c
    static let global_1e63782b8 = String(localized: String.LocalizationValue("Double-tap to hide all chapters"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Hides all chapters when clicked.")

    // 0x1cdfe8ca4
    static let global_1e63782c8 = String(localized: String.LocalizationValue("Double-tap to show all chapters"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Shows all chapters when clicked.")

    // 0x1cdfe8dec
    static let global_1e63782d8 = String(localized: String.LocalizationValue("Chapters"), table: nil, bundle: Bundle.mediaCoreUI, locale: Locale.current, comment: "Chapters button label")

    // 0x1ce00b0c0
    static let global_1e6378340 = MCUI.global_1e7926640

    // 0x1ce23abb4
    struct FullWindowHostedContentLayout<A: NowPlayingController>: Layout {
        typealias Cache = Void   // 0x1cdef0478
        var deviceMetrics: NPVM.DeviceMetrics
        var safeAreaInsets: EdgeInsets

        // 0x1cdf4985c
        func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
            proposal.replacingUnspecifiedDimensions()
        }

        // 0x1cdf85218
        func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
            fn_1cdf88b7c(bounds, subviews)
        }

        // 0x1cdf88b7c
        func fn_1cdf88b7c(_ bounds: CGRect, _ subviews: Subviews) {
            let marginTop = deviceMetrics.layoutMargins.top
            let marginLeading = deviceMetrics.layoutMargins.leading
            let marginTrailing = deviceMetrics.layoutMargins.trailing
            let safeLeading = safeAreaInsets.leading
            let safeTrailing = safeAreaInsets.trailing
            guard !subviews.isEmpty else { return }
            precondition(subviews.count == 3)
            let first = subviews[0]
            let second = subviews[1]
            let third = subviews[2]
            let firstSize = first.sizeThatFits(ProposedViewSize(width: nil, height: nil))   // 0x1d0148560
            if marginLeading < safeLeading && marginTrailing < safeTrailing {
                let leading = max(safeLeading, 134)
                let trailing = max(safeTrailing, 72)
                let width = safeTrailing + (safeLeading + bounds.width) - leading - trailing
                let x = leading + (bounds.minX - safeLeading)
                let secondSize = second.sizeThatFits(ProposedViewSize(width: width, height: nil))   // 0x1d0148560
                let thirdY = secondSize.height + (marginTop + bounds.minY) + 16
                first.place(at: CGPoint(x: marginLeading + (bounds.minX - safeLeading), y: marginTop + bounds.minY), anchor: .topLeading, proposal: ProposedViewSize(width: firstSize.width, height: firstSize.height))   // 0x1d0148570
                second.place(at: CGPoint(x: x, y: marginTop + bounds.minY), anchor: .topLeading, proposal: ProposedViewSize(width: secondSize.width, height: secondSize.height))   // 0x1d0148570
                third.place(at: CGPoint(x: x, y: thirdY), anchor: .topLeading, proposal: ProposedViewSize(width: width, height: bounds.maxY - thirdY))   // 0x1cdf890f8, 0x1d0148570
            } else {
                let width = bounds.width - marginLeading - marginTrailing
                let secondSize = second.sizeThatFits(ProposedViewSize(width: width - firstSize.width + -16, height: nil))   // 0x1d0148560
                let firstHalf = firstSize.height * 0.5
                let secondHalf = secondSize.height * 0.5
                let centerY = marginTop + (firstHalf <= secondHalf ? secondHalf : firstHalf)
                let thirdY = secondHalf + centerY + 16
                first.place(at: CGPoint(x: marginLeading + bounds.minX, y: bounds.minY + centerY), anchor: .leading, proposal: ProposedViewSize(width: firstSize.width, height: firstSize.height))   // 0x1d0148570
                second.place(at: CGPoint(x: firstSize.width + (marginLeading + bounds.minX) + 16, y: centerY + bounds.minY), anchor: .leading, proposal: ProposedViewSize(width: secondSize.width, height: secondSize.height))   // 0x1d0148570
                third.place(at: CGPoint(x: marginLeading + bounds.minX, y: thirdY + bounds.minY), anchor: .topLeading, proposal: ProposedViewSize(width: width, height: bounds.maxY - thirdY))   // 0x1d0148570
            }
        }
    }

    // 0x1ce2482b4
    struct NowPlayingViews<A: NowPlayingController> {
        var controller: A

        // 0x1ce1343f4
        @MainActor var artwork: some View {
            NowPlayingView<A>.HeaderArtworkPlaceholder()   // 0x1ce015198
        }

        // 0x1ce134428
        @MainActor var metadata: some View {
            HeaderMetadataAndContextMenuView<A>(viewModel: controller.viewModel)   // 0x1ce138e0c
        }
    }

    // 0x1ce248394
    struct HeaderMetadataAndContextMenuView<A: NowPlayingController>: View {
        var viewModel: NPVM.NowPlayingViewModel
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics   // 0x1ce20f220, 0x1cdf15c74, 0x1cded860c

        init(viewModel: NPVM.NowPlayingViewModel) {
            self.viewModel = viewModel
            _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce20f220
        }

        // 0x1ce13887c
        var body: some View { fn_1ce137ab8() }

        // 0x1ce137ab8
        func fn_1ce137ab8() -> some View {
            HStack(alignment: .center, spacing: 12) {   // 0x1d0149640, 0x1d014c1b0, 0x1ce138f60
                fn_1ce137dfc()
            }
        }

        // 0x1ce137dfc
        @ViewBuilder
        func fn_1ce137dfc() -> some View {
            MCUI.NowPlayingView<A>.HeaderMetadataView(metadataViewModel: viewModel.primaryMetadata)   // 0x1cdf72900
            MCUI.ContextMenuView<A>()   // 0x1cdfecea8
                .padding(.trailing, fn_1ce20f8b8(deviceMetrics.layout))   // 0x1d014a7c0, 0x1cdec2854, 0x1ce20f8b8, 0x1d014ba00
                .buttonStyle(PlainButtonStyle())   // 0x1d0148d80, 0x1d014af40
                .dynamicTypeSize(.large)   // 0x1e01074b8, 0x1d014b250
                .hoverEffect(.lift, isEnabled: true)   // 0x1d0148f20, 0x1d014afa0
                .fixedSize(horizontal: true, vertical: true)   // 0x1d014baf0
            // 0x1cdec023c
        }

        // 0x1ce20f8b8
        func fn_1ce20f8b8(_ layout: MCUI.DeviceMetricsLayout?) -> CGFloat {
            switch layout {
            case .compact: return 1.5
            case .compactLandscape: return 0
            case .regular: return -2.5
            case .regularExtended: return -2.5
            case nil: return 0
            }
        }
    }

    // 0x1ce23aa8c
    struct CompactLandscapeLayout<A: NowPlayingController>: Layout {
        typealias Cache = Void   // 0x1cdef0478
        var deviceMetrics: NPVM.DeviceMetrics
        var safeAreaInsets: EdgeInsets
        var showFooter: Bool

        // 0x1cdf4985c
        func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
            proposal.replacingUnspecifiedDimensions()
        }

        // 0x1cdf83234
        func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
            fn_1cdf882f8(bounds, subviews)
        }

        // 0x1cdf882f8
        func fn_1cdf882f8(_ bounds: CGRect, _ subviews: Subviews) {
            guard !subviews.isEmpty else { return }
            precondition(subviews.count == 3)
            let first = subviews[0]
            let second = subviews[1]
            let third = subviews[2]
            let frames = fn_1cdf82c5c(
                showFooter,
                bounds,
                (deviceMetrics.layoutMargins.top, deviceMetrics.layoutMargins.leading, deviceMetrics.layoutMargins.bottom, deviceMetrics.layoutMargins.trailing),
                (safeAreaInsets.top, safeAreaInsets.leading, safeAreaInsets.bottom, safeAreaInsets.trailing)
            )   // 0x1cdf82c5c
            first.place(at: frames.0.origin, anchor: .topLeading, proposal: ProposedViewSize(width: frames.0.size.width, height: frames.0.size.height))   // 0x1d0148570
            second.place(at: frames.1.origin, anchor: .topLeading, proposal: ProposedViewSize(width: frames.1.size.width, height: frames.1.size.height))   // 0x1d0148570
            third.place(at: frames.2.origin, anchor: .topLeading, proposal: ProposedViewSize(width: frames.2.size.width, height: frames.2.size.height))   // 0x1d0148570
        }
    }

    // 0x1ce23aa30
    struct MetadataAndControlsView<A: NowPlayingController>: View {
        @RootController<A> var controller
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: NPVM.DeviceMetrics
        @Environment(\.mcuiArtworkNamespace) var namespace
        @Environment(\.displayedHostedContent) var hostedContentID

        // 0x1cdf82b94
        init() {
            _controller = RootController<A>()   // 0x1cdebdf88
            _deviceMetrics = Environment(\.mcuiDeviceMetrics)   // 0x1ce1f1920
            _namespace = Environment(\.mcuiArtworkNamespace)   // 0x1ce1f1558
            _hostedContentID = Environment(\.displayedHostedContent)   // 0x1ce1f1530
        }

        // 0x1cdf85214
        var body: some View { fn_1cdf832c8() }

        // 0x1cdf832c8
        func fn_1cdf832c8() -> some View {
            let x = deviceMetrics.fn_1cdf40070()   // 0x1cdec2854, 0x1cdf40070
            let y = deviceMetrics.fn_1cdf3ffdc()   // 0x1cdec2854, 0x1cdf3ffdc
            let z = !y && hostedContentID != nil   // 0x1cdec8c80
            return VStack(alignment: .center, spacing: nil) {   // 0x1d0149970, 0x1cdf88998, 0x1d014c2d0
                fn_1cdf839d0(!x, z, !y)
            }
            .frame(maxHeight: .infinity)   // 0x1d014c730, 0x1d014b900
        }

        // 0x1cdf839d0
        @ViewBuilder
        func fn_1cdf839d0(_ a: Bool, _ b: Bool, _ c: Bool) -> some View {
            NowPlayingView<A>.DefaultMetadataAndContextMenuView()   // 0x1ce1343a8
            VStack(alignment: .center, spacing: nil) {   // 0x1d0149970, 0x1cdf889b0, 0x1d014c2d0
                fn_1cdf842e0(a)
            }
            .animation(.timingCurve(0.42, 0, 0.58, 1, duration: b ? 0.18 : 0.3).delay(b ? 0 : 0.07)) {   // 0x1ce1f1510, 0x1ce1f1518, 0x1ce1eb608, 0x1ce1f1508, 0x1d014c760, 0x1d014c7a0
                fn_1cdf84970($0, b)   // 0x1cdf889bc, 0x1d016d040
            }
            .overlay(alignment: .center) { fn_1cdf84b84(b, c) }   // 0x1d014c730, 0x1cdf889c8, 0x1cdf889f8, 0x1d014b9d0
            // 0x1cdec023c
        }

        // 0x1cdf842e0
        @ViewBuilder
        func fn_1cdf842e0(_ a: Bool) -> some View {
            Spacer()
                .frame(maxHeight: a ? 24 : nil)   // 0x1d014c730, 0x1d0148e60
            NowPlayingView<A>.TimeControlView()
            Spacer(minLength: 24)
                .frame(maxHeight: a ? 36 : nil)   // 0x1d014c730, 0x1d0148e60
            NowPlayingView<A>.PlayerControlsView()
            Spacer()
                .frame(maxHeight: a ? 38 : nil)   // 0x1d014c730, 0x1d0148e60
            NowPlayingView<A>.VolumeControlView()   // 0x1cdfc6078
            if !a {
                Spacer()
                    .frame(maxHeight: nil)   // 0x1d014c730, 0x1d0148e60, 0x1cdf3045c, 0x1cdf303e4
            }
            // 0x1cdec023c
        }

        // 0x1cdf84970
        func fn_1cdf84970<V: View>(_ content: PlaceholderContentView<V>, _ b: Bool) -> some View {
            content.opacity(b ? 0 : 1)   // 0x1d014b9c0
        }

        // 0x1cdf84b84
        func fn_1cdf84b84(_ b: Bool, _ c: Bool) -> some View {
            VStack(alignment: .center, spacing: nil) {   // 0x1d0149970, 0x1cdf889e0, 0x1d014c2d0
                fn_1cdf84ec8(b, c)
            }
            .fn_1ce004374()   // 0x1ce004374
            .padding(.top)   // 0x1d014a780, 0x1d014ba00
        }

        // 0x1cdf84ec8
        @ViewBuilder
        func fn_1cdf84ec8(_ b: Bool, _ c: Bool) -> some View {
            if b {
                NowPlayingView<A>.HoveringTrackSectionsButton()   // 0x1ce017244
            }
            if c {
                Color.clear   // 0x1d014be10
                    .matchedGeometryEffect(id: NPVM.NowPlayingGeometryIdentifier(matchedGeometryEffectID: "hostedContent"),
                                           in: namespace, properties: .frame, anchor: .center, isSource: true)   // 0x1cdeea29c, 0x1d0177e50, 0x1d014c980
                    .accessibilityHidden(true)   // 0x1d014b560
            }
            // 0x1cdec023c
        }
    }

    // 0x1ce24459c
    struct NowPlayingContrastSensitiveBackdrop: View {
        @Environment(\.colorSchemeContrast) var contrast

        // 0x1cdf82bfc
        init() {
            _contrast = Environment(\.colorSchemeContrast)   // 0x1ce1f18e8
        }

        // 0x1ce0bb5b0
        var body: some View { fn_1ce0bb32c() }

        // 0x1ce0bb32c
        func fn_1ce0bb32c() -> some View {
            HighContrastBackground()
                .opacity(contrast == .increased ? 1 : 0)   // 0x1cded828c, 0x1d0177d20
                .overlay(alignment: .center) {   // 0x1d014c730
                    contrast == .increased ? nil : MCUI.BackdropLayerView(groupName: "com.apple.MediaCoreUI.backdrop", captureOnly: false)   // 0x1cded828c, 0x1ce0bbb94, 0x1d013d450
                }
        }

        // 0x1ce2445cc
        private struct HighContrastBackground: View {
            // 0x1ce0bb570
            var body: some View {
                Color(uiColor: UIColor.systemBackground)   // 0x1d014bbe0
            }
        }
    }

    // 0x1ce247d44
    struct __Key_styleHostedContentToggleButtonAsToggle: EnvironmentKey {
        static var defaultValue: Bool { true }   // 0x1cdeef33c
    }
}

extension MCUI.NowPlayingView {
    // 0x1ce23ed60
    struct HoveringHeaderView<Artwork: View>: View {
        var isCompact: Bool
        var artwork: Artwork
        @MCUI.RootController<A> var controller
        @Environment var isAccessibilityTextSize: Bool

        // 0x1ce004380
        init(isCompact: Bool, @ViewBuilder artwork: () -> Artwork) {
            self.isCompact = isCompact
            self.artwork = artwork()
            _controller = MCUI.RootController<A>()   // 0x1cdebdf88
            _isAccessibilityTextSize = Environment(\.dynamicTypeSize.isAccessibilitySize)   // 0x1ce1fb3e8, 0x1ce088b30, 0x1ce088c88
        }

        // 0x1ce004cc0
        var body: some View { fn_1ce0044bc() }

        // 0x1ce0044bc
        func fn_1ce0044bc() -> some View {
            let size: CGFloat = isAccessibilityTextSize ? 54 : (isCompact ? 56 : 72)   // 0x1cdedae08
            return HStack(alignment: .center, spacing: 12) { fn_1ce004714(size) }   // 0x1ce00c8f4, 0x1d014c1b0
        }

        // 0x1ce004714
        @ViewBuilder
        func fn_1ce004714(_ size: CGFloat) -> some View {
            Color.clear   // 0x1d014be10
                .frame(width: size, height: size, alignment: .center)   // 0x1d01483e0
                .overlay(alignment: .center) { artwork }   // 0x1ce00c908, 0x1d014b9d0
                .accessibilityHidden(true)   // 0x1d014b560
            controller.sharedViews.metadata   // 0x1cded78c8, 0x1ce1343e8, 0x1ce134428
            // 0x1cdec023c
        }
    }

    // 0x1ce23f4dc
    struct HeaderArtworkPlaceholder: View {
        @Environment(MCUI.NPVM.Presentation.self) var presentation

        // 0x1ce015198
        init() {
            _presentation = Environment(MCUI.NPVM.Presentation.self)   // 0x1cdecf7c8, 0x1d0148150
        }

        // 0x1ce015210
        var body: some View { fn_1ce014e00() }

        // 0x1ce014e00
        func fn_1ce014e00() -> some View {
            Color.clear   // 0x1d014be10
                .background(alignment: .center) { fn_1ce014f6c() }   // 0x1d014c730, 0x1ce015838, 0x1d014aea0
        }

        // 0x1ce014f6c
        @ViewBuilder
        func fn_1ce014f6c() -> some View {
            if presentation.playerStyle == .fullScreen {   // 0x1cdeb0588, 0x1ce1fc448
                ArtworkPlaceholder(geometryID: .primary)   // 0x1cded84cc
                ArtworkPlaceholder(geometryID: .background)   // 0x1cded84cc
                ArtworkPlaceholder(geometryID: .video)   // 0x1cded84cc, 0x1cdeb08f4, 0x1cdec023c
            }
        }
    }
}

extension MCUI.NowPlayingController {
    // 0x1ce1343e8
    var sharedViews: MCUI.NowPlayingViews<Self> { MCUI.NowPlayingViews(controller: self) }
}

extension EnvironmentValues {
    // 0x1ce1f18c0, 0x1ce123c40, 0x1ce123c80
    var styleHostedContentToggleButtonAsToggle: Bool {
        get { self[MCUI.__Key_styleHostedContentToggleButtonAsToggle.self] } set { self[MCUI.__Key_styleHostedContentToggleButtonAsToggle.self] = newValue }
    }
}

extension MCUI {
    // 0x1ce23ddc0
    struct BackdropLayerView: View {
        var groupName: String
        var captureOnly: Bool

        // 0x1cdfec988
        var body: some View { fn_1cdfec988() }

        // 0x1cdfec988
        // 0x1cdee98a8
        func fn_1cdfec988() -> some View {
            _CALayerView(type: CABackdropLayer.self) { [groupName, captureOnly] layer in
                MCUI.BackdropLayerView.fn_1cdfece10(layer, groupName, captureOnly)
            }   // 0x1cdfeca24, 0x1cdfece74, 0x1cdfec984
        }

        // 0x1cdfece10
        static func fn_1cdfece10(_ layer: CABackdropLayer, _ groupName: String, _ captureOnly: Bool) {
            layer.groupName = groupName   // 0x1cdfece40
            layer.captureOnly = captureOnly   // 0x1cdfece6c
        }
    }
}
#endif

extension MCUI.NowPlayingView {
    // 0x1ce24b3b0, 0x1cdebcc38
    struct BackdropConditionObserver: ViewModifier {
        @StateObject var environmentMonitor = MCUI.EnvironmentMonitor.shared   // 0x1ce18b87c
        @EnvironmentObject var backdrop: MCUI.NPVM.Backdrop   // 0x1cdee6518
        @MCUI.RootController<A> var controller   // 0x1cdebdf88
        @EnvironmentObject var lifecycle: MCUI.NPVM.Lifecycle   // 0x1cdee9f48
        @EnvironmentObject var viewControllerProxy: MCUI.NowPlayingViewControllerProxy<A>   // 0x1cded8670
        @Environment(MCUI.NPVM.WindowProperties.self) var windowProperties   // 0x1cdeb0e54
        @Environment(\.mcuiContentActiveTransition) var activeTransition   // 0x1ce215738, 0x1cdee878c
        @Environment(\.mcuiDisplayedArtworkTreatment) var artworkTreatment   // 0x1ce215760, 0x1cdee4e00
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics   // 0x1ce215788
        @Environment(\.scenePhase) var scenePhase   // 0x1ce2157c8
        @Environment(\.displayedHostedContent) var hostedContent   // 0x1ce215800
        @Environment(\.colorSchemeContrast) var contrast   // 0x1ce215828
        var _isVideoObscuringContent: LazyState<Bool> = LazyState(wrappedValue: false)   // 0x1ce18b8d8, 0x1cdeef2a8
        var isVideoObscuringContent: Bool { get { _isVideoObscuringContent.wrappedValue } nonmutating set { _isVideoObscuringContent.wrappedValue = newValue } }
        var _unpauseBackdropTask: LazyState<Task<Void, Never>?> = LazyState(wrappedValue: nil)   // 0x1ce18be1c, 0x1ce18bba0
        var unpauseBackdropTask: Task<Void, Never>? { get { _unpauseBackdropTask.wrappedValue } nonmutating set { _unpauseBackdropTask.wrappedValue = newValue } }

        // 0x1cded8710
        func body(content: Content) -> some View { fn_1cdeb4924(content) }

        // 0x1cdeb4924
        func fn_1cdeb4924(_ content: Content) -> some View {
            content
                .onAppear { fn_1ce18bfec() }   // 0x1ce18dd6c, 0x1ce18e080, 0x1d014ba40
                .onChange(of: lifecycle.transitionPhase, initial: false) { fn_1cded9040() }   // 0x1cdee477c, 0x1ce215aa8, 0x1cded9118, 0x1d014ba60
                .onChange(of: activeTransition, initial: false) { fn_1cded9040() }   // 0x1cded8b28, 0x1cded911c, 0x1d014ba60
                .onChange(of: hostedContent, initial: false) { fn_1ce18c0bc() }   // 0x1cdec8c80, 0x1ce18e068, 0x1d014ba60
                .onChange(of: contrast, initial: false) { fn_1cded9040() }   // 0x1cded828c, 0x1cded911c, 0x1d014ba60
                .onChange(of: environmentMonitor.thermalLevel, initial: false) { fn_1cded9040() }   // 0x1ce215ad0, 0x1ce215af8, 0x1cded911c, 0x1d014ba60
                .onChange(of: scenePhase, initial: false) { fn_1cded9040() }   // 0x1cdec825c, 0x1cded911c, 0x1d014ba60
                .onReceive(controller.viewModel.artwork.displayedTreatmentSubject) { fn_1cdedb5c4($0) }   // 0x1cded78c8, 0x1cdee62fc, 0x1d014bb60
                .onChange(of: windowProperties.isViewTransitioning, initial: false) { fn_1cded9040() }   // 0x1cdebcc98, 0x1ce215b18, 0x1cded911c, 0x1d014ba60
                .onReceive(fn_1cded8688.map { $0.isVideoObscuringContentSubject.eraseToAnyPublisher() } ?? Just(false).eraseToAnyPublisher()) { fn_1cdece038($0) }   // 0x1cded8688, 0x1d01475f0, 0x1d01619b0, 0x1cdece130, 0x1d014bb60
        }

        // 0x1cded8688, 0x1cded8ae4
        var fn_1cded8688: MCUI.NowPlayingVideoPlayerDelegate? {
            viewControllerProxy.viewController.map { fn_1cdee4964($0) }
        }

        // 0x1ce18bfec
        func fn_1ce18bfec() {
            isVideoObscuringContent = fn_1cded8688?.isVideoObscuringContentSubject.value ?? false   // 0x1d01619a0, 0x1d014c890
            fn_1cdeb648c(nil)
        }

        // 0x1cded9040
        func fn_1cded9040() {
            fn_1cdeb648c(nil)
        }

        // 0x1ce18c0bc
        func fn_1ce18c0bc() {
            fn_1cdeb648c(nil)
            fn_1cdedb468(nil)
        }

        // 0x1cdedb5c4
        func fn_1cdedb5c4(_ treatment: any MCUI.NPVM.NowPlayingArtworkTreatment) {
            fn_1cdeb648c(treatment)
            fn_1cdedb468(treatment)
        }

        // 0x1cdece038
        func fn_1cdece038(_ isObscuring: Bool) {
            if isObscuring != isVideoObscuringContent {   // 0x1d014c880
                isVideoObscuringContent = isObscuring   // 0x1d014c890
                fn_1cdeb648c(nil)
            }
        }

        // 0x1cdedb468
        func fn_1cdedb468(_ treatmentOverride: (any MCUI.NPVM.NowPlayingArtworkTreatment)?) {
            let treatment = treatmentOverride ?? artworkTreatment   // 0x1cdece54c, 0x1cded7934
            let isFullBleed = fn_1ce18c4bc(treatment)
            let backdrop = backdrop   // 0x1cdee4b20
            backdrop.isLegibilityOverlayShown = isFullBleed ? true : hostedContent != nil   // 0x1cdec8c80, 0x1ce2158e0, 0x1ce215908
        }

        // 0x1ce18c4bc
        func fn_1ce18c4bc(_ treatment: any MCUI.NPVM.NowPlayingArtworkTreatment) -> Bool {
            guard treatment.placements(for: deviceMetrics).contains(.background) else { return false }   // 0x1cded7ea4, 0x1cdec2854, 0x1cdeefc48
            if deviceMetrics.layout == .regularExtended { return true }   // 0x1cdec2854
            return hostedContent == nil   // 0x1cdec8c80
        }

        // 0x1cdeb648c
        func fn_1cdeb648c(_ treatmentOverride: (any MCUI.NPVM.NowPlayingArtworkTreatment)?) {
            let treatment = treatmentOverride ?? artworkTreatment   // 0x1cdece54c, 0x1cded7934
            if windowProperties.isViewTransitioning {   // 0x1cdebcc98, 0x1ce215b18
                fn_1ce18c158("view transition")
                return
            }
            if activeTransition != nil {   // 0x1cded8b28
                fn_1ce18c158("active hosted content transition")
                return
            }
            let phase = lifecycle.transitionPhase   // 0x1cdee477c, 0x1ce215aa8
            if phase != .expanded && phase != .collapsed {
                fn_1ce18c158("transition phase: \(lifecycle.transitionPhase.rawValue)")   // 0x1cdee477c, 0x1ce215aa8
                return
            }
            if scenePhase != .active {   // 0x1cdec825c, 0x1d013d450
                fn_1ce18c158("scene phase: " + String(describing: scenePhase))   // 0x1d013d560
                return
            }
            if environmentMonitor.thermalLevel.rawValue >= 20 {   // 0x1d0148170, 0x1ce215ad0, 0x1ce215af8
                fn_1ce18c158("thermal pressure: \(environmentMonitor.thermalLevel.rawValue)")   // 0x1d013eb60
                return
            }
            if lifecycle.transitionPhase != .expanded {   // 0x1cdee477c, 0x1ce215aa8
                fn_1ce18c158("player not expanded")
                return
            }
            if isVideoObscuringContent {   // 0x1ce18bb54
                fn_1ce18c158("video is full-screen")
                return
            }
            if fn_1ce18c4bc(treatment) {
                fn_1ce18c158("full bleed artwork obscuring backdrop")
                return
            }
            if contrast == .standard {   // 0x1cded828c, 0x1d013d450
                fn_1ce18c5f8()
            } else {
                fn_1ce18c158("increased contrast mode enabled")
            }
        }

        // 0x1ce18c158
        func fn_1ce18c158(_ reason: String) {
            if backdrop.isPaused {   // 0x1cdee4b20, 0x1ce215928, 0x1ce215950
                unpauseBackdropTask?.cancel()   // 0x1d013dc10
                unpauseBackdropTask = nil   // 0x1d014c890
                return
            }
            MCUI.logger_1e790d230.log("Pausing backdrop. reason: \(reason, privacy: .public)")   // 0x1d013f470
            backdrop.isPaused = true   // 0x1d01475d0
        }

        // 0x1ce18c5f8
        func fn_1ce18c5f8() {
            guard backdrop.isPaused == true else { return }   // 0x1cdee4b20, 0x1ce215928, 0x1ce215950
            guard unpauseBackdropTask == nil else { return }   // 0x1d014c880
            unpauseBackdropTask = Task { @MainActor in   // 0x1d0140180, 0x1ce215b60, 0x1ce215b58, 0x1d014c890
                try? await Task.sleep(for: .seconds(1), clock: .continuous)   // 0x1ce18c9c0, 0x1d013f000, 0x1ce216568, 0x1ce19b9d0
                if Task.isCancelled { return }   // 0x1ce18cd04, 0x1d014cfa0
                MCUI.logger_1e790d230.log("Unpausing backdrop")   // 0x1d013f470
                backdrop.isPaused = false   // 0x1d01475d0
                unpauseBackdropTask = nil   // 0x1d014c890
            }
        }
    }
}

extension MCUI {
    // 0x1e790d230, 0x1ce18d4b0
    static let logger_1e790d230 = Logger(subsystem: "com.apple.amp.MediaCoreUI", category: "NowPlayingBackgroundView")
}

extension MCUI {
    // 0x1ce240a2c, 0x1cdedd81c
    struct PPTRunnerModifier<A: NowPlayingController>: ViewModifier {
        var controller: A

        // 0x1ce043c88
        func body(content: Content) -> some View { fn_1ce03ce74(content) }

        // 0x1ce03ce74
        func fn_1ce03ce74(_ content: Content) -> some View {
            content
                .onTest(PPTTestCase.Name("NowPlayingPresentation")) { test in fn_1ce043d18(test, controller) }   // 0x1ce03d600, 0x1ce03d67c
                .onTest(PPTTestCase.Name("NowPlayingPresentationQueueOpen")) { test in fn_1ce043d5c(test, controller) }   // 0x1ce03d6c4, 0x1ce03d72c
                .onTest(PPTTestCase.Name("NowPlayingTabSelect")) { test in fn_1ce043da0(test, controller) }   // 0x1ce03d78c, 0x1ce03d7fc
                .onTest(PPTTestCase.Name("NowPlayingTrackChange")) { test in fn_1ce043de4(test, controller) }   // 0x1ce03d860, 0x1ce03d8c8
                .onTest(PPTTestCase.Name("NowPlayingTrackChangeRapid")) { test in fn_1ce043e28(test, controller) }   // 0x1ce03d928, 0x1ce03d99c
                .onTest(PPTTestCase.Name("NowPlayingTrackChangeDuringTabSelect")) { test in fn_1ce043e6c(test, controller) }   // 0x1ce03d9fc, 0x1ce03da6c
                .onTest(PPTTestCase.Name("NowPlayingTrackChangeQueue")) { test in fn_1ce043eb0(test, controller) }   // 0x1ce03dac8, 0x1ce03db34
                .onTest(PPTTestCase.Name("NowPlayingTrackChangeQueueRapid")) { test in fn_1ce043ef4(test, controller) }   // 0x1ce03db90, 0x1ce03dbf4
#if MCUI_APPLE_INTERNAL
                .onTest(PPTTestCase.Name("NowPlayingScrubberTooltipPresentation")) { test in fn_1ce043f38(test, controller) }   // 0x1ce03dc54, 0x1ce03dcbc
                .onTest(PPTTestCase.Name("NowPlayingScrubberProgressAnimation")) { test in fn_1ce043f7c(test, controller) }   // 0x1ce03dd18, 0x1ce03dd8c
#endif
        }

        // 0x1ce03e174
        func fn_1ce03e174(_ test: PPTTestCase, _ controller: A, _ action: @escaping (A, PPTTestCase) -> Void) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2, qos: .unspecified, flags: []) {   // 0x1ce03e568
                action(controller, test)
            }
        }

        // 0x1ce043d18
        func fn_1ce043d18(_ test: PPTTestCase, _ controller: A) {
            fn_1ce03e174(test, controller, Self.fn_1ce03dde4)   // 0x1ce045b10
        }

        // 0x1ce043d5c
        func fn_1ce043d5c(_ test: PPTTestCase, _ controller: A) {
            fn_1ce03e174(test, controller, Self.fn_1ce03e5e8)   // 0x1ce045858
        }

        // 0x1ce043da0
        func fn_1ce043da0(_ test: PPTTestCase, _ controller: A) {
            fn_1ce03e174(test, controller, Self.fn_1ce03e694)   // 0x1ce045504
        }

        // 0x1ce043de4
        func fn_1ce043de4(_ test: PPTTestCase, _ controller: A) {
            fn_1ce03e174(test, controller) { controller, test in Self.fn_1ce040b7c(controller, test, Self.fn_1ce03fe90) }   // 0x1ce045364
        }

        // 0x1ce043e28
        func fn_1ce043e28(_ test: PPTTestCase, _ controller: A) {
            fn_1ce03e174(test, controller) { controller, test in Self.fn_1ce040b7c(controller, test, Self.fn_1ce04055c) }   // 0x1ce045218
        }

        // 0x1ce043e6c
        func fn_1ce043e6c(_ test: PPTTestCase, _ controller: A) {
            fn_1ce03e174(test, controller) { controller, test in Self.fn_1ce040b7c(controller, test, Self.fn_1ce040ed0) }   // 0x1ce0450d4
        }

        // 0x1ce043eb0
        func fn_1ce043eb0(_ test: PPTTestCase, _ controller: A) {
            fn_1ce03e174(test, controller) { controller, test in Self.fn_1ce041fac(controller, test, Self.fn_1ce0419a4) }   // 0x1ce044f90
        }

        // 0x1ce043ef4
        func fn_1ce043ef4(_ test: PPTTestCase, _ controller: A) {
            fn_1ce03e174(test, controller) { controller, test in Self.fn_1ce041fac(controller, test, Self.fn_1ce042308) }   // 0x1ce044d70
        }

        // 0x1ce03dde4
        static func fn_1ce03dde4(_ controller: A, _ test: PPTTestCase) {
            controller.viewModel.hostedContent.select(content: nil, reason: .explicit, flag: false)   // 0x1ce03de48
        }

        // 0x1ce03e5e8
        static func fn_1ce03e5e8(_ controller: A, _ test: PPTTestCase) {
            controller.viewModel.hostedContent.select(content: .queue, reason: .explicit, flag: false)   // 0x1ce03e654
        }

        // 0x1ce03e694
        static func fn_1ce03e694(_ controller: A, _ test: PPTTestCase) {
            controller.viewModel.hostedContent.select(content: nil, reason: .explicit, flag: false)   // 0x1ce03e7cc
            controller.fn_1ce12a50c(to: .fullScreen, animated: false)   // 0x1ce03e7f0
            test.startTest()   // 0x1ce03e7f8
            Task { @MainActor in   // 0x1ce03e9e8
                await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in   // 0x1ce03ebe4
                    fn_1ce03eda8(continuation, controller)   // 0x1ce03ebf8
                }
                test.finishTest()   // 0x1ce03ed6c
            }
        }

        // 0x1ce03eda8
        static func fn_1ce03eda8(_ continuation: CheckedContinuation<Void, Never>, _ controller: A) {
            let captured = MCUI.Unchecked(value: controller)
            Task.detached {   // 0x1ce03f054
                try await fn_1ce03f054(captured, continuation)
            }
        }

        // 0x1ce03f054
        @MainActor static func fn_1ce03f054(_ captured: MCUI.Unchecked<A>, _ continuation: CheckedContinuation<Void, Never>) async throws {
            let controller = captured.value
            try await Task.sleep(for: .seconds(2))   // 0x1ce03f1fc
            await controller.viewModel.hostedContent.select(content: .queue, reason: .explicit, flag: true)   // 0x1ce03f604
            try await Task.sleep(for: .seconds(2))   // 0x1ce03f6e8
            await controller.viewModel.hostedContent.select(content: nil, reason: .explicit, flag: true)   // 0x1ce03fa14
            try await Task.sleep(for: .seconds(2))   // 0x1ce03faf8
            continuation.resume()   // 0x1ce03fd24
        }

        // 0x1ce040b7c
        static func fn_1ce040b7c(_ controller: A, _ test: PPTTestCase, _ body: @escaping @MainActor (A, PPTTestCase) async throws -> Void) {
            controller.viewModel.hostedContent.select(content: nil, reason: .explicit, flag: false)   // 0x1ce040cb8
            controller.fn_1ce12a50c(to: .fullScreen, animated: false)   // 0x1ce040cdc
            test.startTest()   // 0x1ce040ce4
            Task { @MainActor in   // 0x1ce040e9c
                try await body(controller, test)
            }
        }

        // 0x1ce041fac
        static func fn_1ce041fac(_ controller: A, _ test: PPTTestCase, _ body: @escaping @MainActor (A, PPTTestCase) async throws -> Void) {
            controller.viewModel.hostedContent.select(content: .queue, reason: .explicit, flag: false)   // 0x1ce0420f0
            controller.fn_1ce12a50c(to: .fullScreen, animated: false)   // 0x1ce042114
            test.startTest()   // 0x1ce04211c
            Task { @MainActor in   // 0x1ce0422d4
                try await body(controller, test)
            }
        }

        // 0x1ce03fe90
        @MainActor static func fn_1ce03fe90(_ controller: A, _ test: PPTTestCase) async throws {
            for _ in 0..<10 {
                try await Task.sleep(for: .seconds(1))   // 0x1ce040020, 0x1ce040148, 0x1ce0401f4
                withAnimation(.default) { fn_1ce0454a8(controller) }   // 0x1ce040388, 0x1ce0403b4
            }
            test.finishTest()   // 0x1ce0403d4
        }

        // 0x1ce04055c
        @MainActor static func fn_1ce04055c(_ controller: A, _ test: PPTTestCase) async throws {
            for _ in 0..<10 {
                try await Task.sleep(for: .milliseconds(300))   // 0x1ce0406f4, 0x1ce040814
                withAnimation(.default) { fn_1ce0454a8(controller) }   // 0x1ce040a54, 0x1ce040a80
            }
            test.finishTest()   // 0x1ce040aa0
        }

        // 0x1ce040ed0
        @MainActor static func fn_1ce040ed0(_ controller: A, _ test: PPTTestCase) async throws {
            for _ in 0..<3 {
                try await Task.sleep(for: .seconds(2))   // 0x1ce041088
                await controller.viewModel.hostedContent.select(content: .queue, reason: .explicit, flag: true)   // 0x1ce041248
                try await Task.sleep(for: .milliseconds(300))   // 0x1ce0412cc
                withAnimation(.default) { fn_1ce0454a8(controller) }   // 0x1ce0414f8, 0x1ce041524
                try await Task.sleep(for: .seconds(1))   // 0x1ce0415a8
                await controller.viewModel.hostedContent.select(content: nil, reason: .explicit, flag: true)   // 0x1ce0417d8
            }
            test.finishTest()   // 0x1ce0417f8
        }

        // 0x1ce0419a4
        @MainActor static func fn_1ce0419a4(_ controller: A, _ test: PPTTestCase) async throws {
            for _ in 0..<10 {
                try await Task.sleep(for: .seconds(1))   // 0x1ce041b3c, 0x1ce041c5c, 0x1ce041cb4
                withAnimation(.default) { fn_1ce0454a8(controller) }   // 0x1ce041e9c, 0x1ce041ec8
            }
            test.finishTest()   // 0x1ce041ee8
        }

        // 0x1ce042308
        @MainActor static func fn_1ce042308(_ controller: A, _ test: PPTTestCase) async throws {
            for _ in 0..<10 {
                try await Task.sleep(for: .milliseconds(300))   // 0x1ce0424a0, 0x1ce0425c0
                withAnimation(.default) { fn_1ce0454a8(controller) }   // 0x1ce042800, 0x1ce04282c
            }
            test.finishTest()   // 0x1ce04284c
        }

        // 0x1ce0454a8
        @MainActor static func fn_1ce0454a8(_ controller: A) {
            controller.performTrailingTransportAction(.tap)   // 0x1ce0454c0
        }

#if MCUI_APPLE_INTERNAL
        // 0x1ce043f38
        func fn_1ce043f38(_ test: PPTTestCase, _ controller: A) {
            fn_1ce03e174(test, controller, Self.fn_1ce042910)   // 0x1ce044bb4
        }

        // 0x1ce043f7c
        func fn_1ce043f7c(_ test: PPTTestCase, _ controller: A) {
            fn_1ce03e174(test, controller, Self.fn_1ce043398)   // 0x1ce043fc0
        }

        // 0x1ce042910
        static func fn_1ce042910(_ controller: A, _ test: PPTTestCase) {
            controller.fn_1ce12a50c(to: .fullScreen, animated: false)   // 0x1ce042a48
            controller.viewModel.trackSections.fn_1ce01f788([
                NowPlayingTrackSection(title: "This is a very loooooooong title", startTime: 0.0, endTime: 600.0),
                NowPlayingTrackSection(title: "Chapter 2", startTime: 600.0, endTime: 1500.0),
                NowPlayingTrackSection(title: "Chapter 3", startTime: 1500.0, endTime: 1600.0)
            ], nil, controller.viewModel.timeControl.snapshot)   // 0x1ce042a64, 0x1ce042b14, 0x1ce042bb8
            test.startTest()   // 0x1ce042bcc
            Task { @MainActor in   // 0x1ce042df0
                await fn_1cdf6e9bc(controller, 0.2)   // 0x1ce043068
                await fn_1cdf6e9bc(controller, 0.4)   // 0x1ce0431e4
                test.finishTest()   // 0x1ce043364
            }
        }

        // 0x1ce043398
        static func fn_1ce043398(_ controller: A, _ test: PPTTestCase) {
            controller.fn_1ce12a50c(to: .fullScreen, animated: false)   // 0x1ce0434d0
            controller.viewModel.trackSections.fn_1ce01f788([
                NowPlayingTrackSection(title: "This is a very loooooooong title", startTime: 0.0, endTime: 600.0),
                NowPlayingTrackSection(title: "Chapter 2", startTime: 600.0, endTime: 1500.0),
                NowPlayingTrackSection(title: "Chapter 3", startTime: 1500.0, endTime: 1600.0)
            ], nil, controller.viewModel.timeControl.snapshot)   // 0x1ce0434e4, 0x1ce04359c, 0x1ce04363c
            test.startTest()   // 0x1ce043650
            Task { @MainActor in   // 0x1ce043854
                try await Task.sleep(for: .seconds(30))   // 0x1ce043a30
                test.finishTest()   // 0x1ce043bb8
            }
        }
#endif
    }

    // 0x1ce24af44
    final class EnvironmentMonitor: NSObject, ObservableObject, @unchecked Sendable {
        @Published var isNetworkConstrained: Bool
        @Published var thermalLevel: OSThermalPressureLevel

        // 0x1ce1894c0, 0x1e7926bc0
        nonisolated(unsafe) static let shared = EnvironmentMonitor()

        // 0x1ce189cb4, 0x1ce1895c4
        override init() {
            _isNetworkConstrained = Published(initialValue: false)   // 0x1ce189754
            _thermalLevel = Published(initialValue: OSThermalPressureLevel(rawValue: 0))   // 0x1ce189798
            super.init()   // 0x1ce1897d0
            Task {   // 0x1ce1898ec, 0x1ce18a680, 0x1ce189920, 0x1ce1899c8
                let monitor = MCUI.Unchecked(value: ICEnvironmentMonitor.shared())   // 0x1ce189a14
                Task { await self.fn_1ce189ea0(monitor.value) }   // 0x1ce189b5c, 0x1ce18a580
                Task { await self.fn_1ce18a1d4(monitor.value) }   // 0x1ce189c44, 0x1ce18a734
                monitor.value.registerObserver(self)   // 0x1ce189c5c
            }
        }

        // 0x1ce189cdc
        deinit {
            ICEnvironmentMonitor.shared().unregisterObserver(self)   // 0x1ce189cf8, 0x1ce189d0c
        }

        // 0x1ce189e80, 0x1ce189f80, 0x1ce2154d0
        @objc func environmentMonitorDidChangeNetworkReachability(_ monitor: ICEnvironmentMonitor) {
            let monitor = MCUI.Unchecked(value: monitor)
            Task { await self.fn_1ce189ea0(monitor.value) }   // 0x1ce18a07c, 0x1ce18a580
        }

        // 0x1ce189f60, 0x1ce189f80, 0x1ce2154c0
        @objc func environmentMonitorDidChangeThermalLevel(_ monitor: ICEnvironmentMonitor) {
            let monitor = MCUI.Unchecked(value: monitor)
            Task { await self.fn_1ce18a1d4(monitor.value) }   // 0x1ce18a07c, 0x1ce18a4c0
        }

        // 0x1ce189ea0, 0x1ce189ec0
        nonisolated func fn_1ce189ea0(_ monitor: ICEnvironmentMonitor) async {
            let isNetworkConstrained = monitor.isNetworkConstrained   // 0x1ce189eec
            await MainActor.run {   // 0x1ce189f5c, 0x1cded1d3c
                if self.isNetworkConstrained != isNetworkConstrained {   // 0x1cded1da4, 0x1cded1db4
                    self.isNetworkConstrained = isNetworkConstrained   // 0x1cded1dfc
                }
            }
        }

        // 0x1ce18a1d4, 0x1ce18a1f4
        nonisolated func fn_1ce18a1d4(_ monitor: ICEnvironmentMonitor) async {
            let thermalLevel = OSThermalPressureLevel(rawValue: UInt32(monitor.currentThermalLevel))   // 0x1ce18a220, 0x1ce18a22c
            await MainActor.run {   // 0x1ce18a298, 0x1cded2098
                if self.thermalLevel != thermalLevel {   // 0x1cded2104, 0x1cded2114
                    self.thermalLevel = thermalLevel   // 0x1cded2158
                }
            }
        }
    }
}

extension View {
    // 0x1cdee1c54
    func fn_1cdee1c54<A: MCUI.NowPlayingController>(_ controller: A) -> ModifiedContent<Self, MCUI.PPTRunnerModifier<A>> {
        modifier(MCUI.PPTRunnerModifier(controller: controller))   // 0x1cdedd81c, 0x1d014ba30
    }
}
#endif

extension MCUI {
    // 0x1ce2435d4
    class HostedScenePhaseModel: ObservableObject {
        // 0x1ce09aff4
        static let logger_1e790d250 = Logger(subsystem: "com.apple.amp.MediaCoreUI", category: "ScenePhase")

        @Published var scenePhase: ScenePhase {
            // 0x1cdef1518
            didSet {
                Self.logger_1e790d250.log("Updated scenePhase to \(String(describing: self.scenePhase), privacy: .public).")
            }
        }
        var notificationObservers: [Any] {
            // 0x1ce099bd8
            willSet {
                for observer in notificationObservers {
                    NotificationCenter.default.removeObserver(observer)
                }
            }
        }
        var sceneConnectionObserver: Any?

        // 0x1ce099920
        init() {
            _scenePhase = Published(initialValue: .background)   // 0x1ce099ad0
            notificationObservers = []   // 0x1ce099b18
            sceneConnectionObserver = nil   // 0x1ce099b2c
            fn_1ce099cfc()   // 0x1ce099b34
        }

        // 0x1ce099cfc
        func fn_1ce099cfc() {
            let scenes = UIApplication.shared.connectedScenes   // 0x1ce099dd8, 0x1ce099de8, 0x1ce099e4c
            guard let scene = scenes.first(where: { $0.session.role == .windowApplication || $0.session.role == .role_1e63651c0 }) else { return }   // 0x1ce099f94, 0x1ce099fa4, 0x1ce09a03c
            let pairs: [(Notification.Name, ScenePhase)] = [   // 0x1ce09a240
                (UIScene.didActivateNotification, .active),   // 0x1ce09a258, 0x1e0104a18
                (UIScene.willDeactivateNotification, .inactive),   // 0x1ce09a2b0, 0x1e0104a20
                (UIScene.willEnterForegroundNotification, .inactive),   // 0x1ce09a2f0
                (UIScene.didEnterBackgroundNotification, .background),   // 0x1ce09a338, 0x1e0104a10
            ]
            notificationObservers = pairs.map { name, phase -> Any in   // 0x1ce09a3b0, 0x1ce09a678
                NotificationCenter.default.addObserver(forName: name, object: scene, queue: .main) { [weak self] _ in   // 0x1ce09a5a8, 0x1cdef142c, 0x1cdef1854
                    nonisolated(unsafe) let owner = self
                    MainActor.assumeIsolated {   // 0x1cdef17d0, 0x1ce0eb460
                        Self.fn_1ce09a858(name, owner, phase)   // 0x1ce09b254
                    }
                }
            }
            let phase: ScenePhase   // 0x1ce09a680
            switch scene.activationState {
            case .foregroundActive:
                phase = .active
            case .foregroundInactive:
                phase = .inactive
            default:
                phase = .background
            }
            if scenePhase != phase {   // 0x1ce09a758
                scenePhase = phase   // 0x1ce09a7f8, 0x1cdef1518
            }
        }

        // 0x1ce09a858
        static func fn_1ce09a858(_ name: Notification.Name, _ model: HostedScenePhaseModel?, _ phase: ScenePhase) {
            logger_1e790d250.log("Received scene notification \(name.rawValue, privacy: .public).")   // 0x1ce09aa88
            guard let model else { return }   // 0x1ce09ab18
            if model.scenePhase != phase {   // 0x1ce09abac
                model.scenePhase = phase   // 0x1ce09ac28, 0x1cdef1518
            }
        }
    }

    // 0x1ce243684
    struct HostedScenePhaseSupport: ViewModifier {
        @StateObject var model = HostedScenePhaseModel()   // 0x1ce099920

        // 0x1cdedf7a4
        func body(content: Content) -> some View {
            content.environment(\.scenePhase, model.scenePhase)   // 0x1ce205668, 0x1ce205540
        }
    }
}

extension UISceneSession.Role {
    // 0x1ce099cc4
    static let role_1e63651c0 = UISceneSession.Role(rawValue: "SBUIBackgroundContentSceneSessionRole")
}

