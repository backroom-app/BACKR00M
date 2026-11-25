import SwiftUI

extension MCUI {
#if MCUI_NEEDS_MCUI
    // 0x1ce23cb7c
    struct NowPlayingMetadataAccessoryLayout {
        let layout: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingMetadataAccessoryID>  // 0x1ce23cb7c
    }

#if MCUI_APPLE_INTERNAL
    // 0x1ce23cc10
    struct MetadataAccessoryLayoutView<A: NowPlayingController>: View {
        @Environment(\.self) var environment
        let layout: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingMetadataAccessoryID>

        // 0x1cdfc9904
        init(layout: @escaping (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingMetadataAccessoryID>) {
            _environment = Environment(\.self)   // 0x1ce1f6308, 0x1cdeb0b54
            self.layout = layout
        }

        // 0x1cdfc9d84
        var body: some View { fn_1cdfc9a38() }

        // 0x1cdfc9a38
        func fn_1cdfc9a38() -> some View {
            let accessories = Self.fn_1ce11a560(layout(environment))   // 0x1cdee07b4
            return HStack(alignment: .center, spacing: 8) {
                fn_1cdfc9c64(accessories)   // 0x1cdfcafcc
            }
        }

        // 0x1cdfc9c64
        func fn_1cdfc9c64(_ accessories: [NowPlayingMetadataAccessoryID]) -> some View {
            ForEach(accessories, id: \.lookupID) { accessory in   // 0x1ce1f63b8, 0x1cdecf620, 0x1cdee8944
                MetadataAccessoryItemView<A>(accessory: accessory)   // 0x1cdfcaff0
            }
        }

        // 0x1ce11a560
        static func fn_1ce11a560(_ component: NowPlayingLayoutBuilder.Component<NowPlayingMetadataAccessoryID>) -> [NowPlayingMetadataAccessoryID] {
            component.values.flatMap { value -> [NowPlayingMetadataAccessoryID] in
                switch value {
                case .single(let accessory):
                    return [accessory]
                case .group(let accessories):
                    return accessories
                }
            }
        }
    }

    // 0x1ce23cca0
    struct MetadataAccessoryItemView<A: NowPlayingController>: View {
        let accessory: NowPlayingMetadataAccessoryID

        // 0x1cdfca694
        @ViewBuilder
        var body: some View {
            if case .internal("ContextMenuButton") = accessory.lookupID.id {   // 0x1cdfc9d88
                ContextMenuView<A>()   // 0x1cdfecea8
                    .buttonStyle(PlainButtonStyle())
                    .hoverEffect(.lift, isEnabled: true)
            } else {
                LookupItem<A>(lookupID: accessory.lookupID)   // 0x1cded0254, 0x1cdebdf88
                    .buttonStyle(MetadataAccessoryButtonStyle())
                    .modifier(ContextMenuStyle<A>(useIdealSizeForWidth: accessory.sizingBehavior.value == .idealWidth))   // 0x1cdfecf38
            }
        }   // 0x1cdecc424
    }

    // 0x1ce23cd54
    struct LookupItem<A: NowPlayingController>: View {
        let lookupID: NowPlayingLookupID
        @RootController<A> var controller

        init(lookupID: NowPlayingLookupID) {
            self.lookupID = lookupID
            _controller = RootController<A>()   // 0x1cdebdf88
        }

        // 0x1cdfca820
        var body: some View {
            controller.viewProvider.view(for: lookupID)   // 0x1cdfca698, 0x1cded78c8, 0x1cdeebf70
        }
    }

    // 0x1ce23cd18
    struct MetadataAccessoryButtonStyle: ButtonStyle {
        // 0x1cdfca9e0
        func makeBody(configuration: Configuration) -> some View {
            Circle()
                .fill(HierarchicalShapeStyle.secondary)
                .overlay(alignment: .center) { Self.fn_1cdfca824(configuration) }
                .opacity(configuration.isPressed ? 0.75 : 1)
                .hoverEffect(.lift, isEnabled: true)
        }

        // 0x1cdfca824
        static func fn_1cdfca824(_ configuration: Configuration) -> some View {
            configuration.label
                .environment(\.imageScale, .medium)   // 0x1ce1f66b8
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                .contentShape(Circle(), eoFill: false)
        }
    }

    // 0x1ce23deb4
    // 0x1ce23df2c
    struct Specs {
        var size: CGFloat?
        var font: Font
        var imageScale: Image.Scale

        // 0x1cdfee5bc
        static let global_1e6362150 = Specs(size: nil, font: Font.body.weight(.semibold), imageScale: .large)
        // 0x1cdfee4d8
        static let global_1e6362190 = fn_1cdfee4f8({ Font.body })
        // 0x1cdfee4b8
        static let global_1e6362170 = fn_1cdfee4f8({ Font.title3 })

        // 0x1cdfee4f8
        static func fn_1cdfee4f8(_ font: () -> Font) -> Specs {
            Specs(size: 32, font: font().weight(.bold), imageScale: .medium)
        }
    }

    struct ContextMenuStyle<A: NowPlayingController>: ViewModifier {
        // 0x1ce1f9360
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics
        @Environment(NPVM.Presentation.self) var presentation
        // 0x1ce1f93a0
        @Environment(\.colorSchemeContrast) var contrast
        // 0x1ce1f93d8
        @Environment(\.accessibilityShowButtonShapes) var accessibilityShowButtonShapes
        let useIdealSizeForWidth: Bool

        // 0x1cdfecf38
        init(useIdealSizeForWidth: Bool) {
            _presentation = Environment(NPVM.Presentation.self)   // 0x1cdecf7c8, 0x1d0148150
            self.useIdealSizeForWidth = useIdealSizeForWidth
        }

        // 0x1cdfee4b4
        func body(content: Content) -> some View {
            content
                .fixedSize(horizontal: useIdealSizeForWidth, vertical: false)   // 0x1cdfedb98
                .frame(width: useIdealSizeForWidth ? nil : fn_1cdfed6bc().size, height: fn_1cdfed6bc().size, alignment: .center)
                .font(fn_1cdfed6bc().font)
                .imageScale(fn_1cdfed6bc().imageScale)
                .foregroundStyle(fn_1cdfed860().0, fn_1cdfed860().1)
                .animation(nil, value: presentation.playerStyle)   // 0x1ce1f9490
        }

        // 0x1cdfed6bc
        func fn_1cdfed6bc() -> Specs {
            if presentation.playerStyle == .mini {   // 0x1ce1f9490
                return Specs.global_1e6362150
            }
            if accessibilityShowButtonShapes {   // 0x1cdedae08
                return Specs.global_1e6362190
            }
            return Specs.global_1e6362170
        }

        // 0x1cdfed860
        func fn_1cdfed860() -> (AnyShapeStyle, AnyShapeStyle) {
            if presentation.playerStyle == .mini {   // 0x1ce1f9490
                return global_1e6362138
            }
            let isIncreased = contrast == .increased   // 0x1cded828c
            if isIncreased {
                return accessibilityShowButtonShapes ? global_1e6362120 : global_1e6362108   // 0x1cdedae08
            }
            return accessibilityShowButtonShapes ? global_1e63620f0 : global_1e63620d8
        }
    }
#endif
#endif
}

#if MCUI_NEEDS_MCUI && MCUI_APPLE_INTERNAL
// 0x1cdfee94c
nonisolated(unsafe) fileprivate let global_1e6362138 = fn_1cdfee970({ Color.primary })
// 0x1cdfee878
nonisolated(unsafe) fileprivate let global_1e6362120 = (AnyShapeStyle(Color.accentColor), AnyShapeStyle(MCUI.global_1e63782a0))   // 0x1cdfe8038
// 0x1cdfee6a0
nonisolated(unsafe) fileprivate let global_1e6362108 = fn_1cdfee970({ Color.accentColor })
// 0x1cdfee6c4
nonisolated(unsafe) fileprivate let global_1e63620f0 = (AnyShapeStyle(Color.white), AnyShapeStyle(Color.white.opacity(0.08).blendMode(.plusLighter)))   // 0x1ce1f9190, 0x1ce1f0720
// 0x1cdfee67c
nonisolated(unsafe) fileprivate let global_1e63620d8 = fn_1cdfee970({ Color.white })

// 0x1cdfee970
fileprivate func fn_1cdfee970(_ color: () -> Color) -> (AnyShapeStyle, AnyShapeStyle) {
    (AnyShapeStyle(color()), AnyShapeStyle(Color.clear))
}
#endif
