import SwiftUI
import CoreText

#if MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
extension MCUI {
    // 0x1ce240970
    struct SymbolTransportButton: View {
        let symbol: String
        let action: () -> Void
        // 0x1cdec32fc
        var body: some View {
            Button(action: action) {   // 0x1ce03c670
                MCUI.fn_1cdedfb10(Image(systemName: symbol))   // 0x1cdec7234, 0x1cdee8938, 0x1cdedfb10
            }
            .contentShape(Rectangle())                                            // 0x1cdee8fe4
        }

        // 0x1ce2409c0
        struct ButtonLayout: Layout {
            typealias Cache = Void   // 0x1cdef0478

            // 0x1cdee0478
            func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
                subviews[0].sizeThatFits(proposal)
            }

            // 0x1cdee87cc
            func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
                subviews[1].place(at: CGPoint(x: bounds.midX, y: bounds.midY), anchor: .center, proposal: proposal)
            }
        }
    }

    // 0x1ce240940
    struct AnimatedTransportButton: View {
        let packageName: String
        let isAnimating: Bool
        let action: () -> Void
        @Environment(\.font) var font
        @Environment(\.fontResolutionContext) var fontContext
        // 0x1ce039978
        var body: some View {
            Button(action: action) {   // 0x1ce03c7b0, 0x1ce03c81c, 0x1cded8714
                MCUI.fn_1ce0397ac(self)   // 0x1ce03c814
            }
        }
    }
}
#endif

#if MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
extension MCUI {
    // 0x1cdedfb10
    static func fn_1cdedfb10(_ image: Image) -> some View {
        let content = ZStack(alignment: .center) {
            image.padding(.all, 10)
        }
        return content.accessibilityRepresentation {   // 0x1cdef0c14
            ZStack(alignment: .center) {
                image.padding(.all, 10)
            }
        }
    }

    // 0x1ce0397ac
    static func fn_1ce0397ac(_ view: AnimatedTransportButton) -> some View {
        // UNREAD 0x1ce0397ac
        let scale = fn_1ce0394c0(view)
        return ZStack(alignment: .center) {
            AnimatedCAPackageView(
                packageName: view.packageName,
                isAnimating: view.isAnimating,
                selectedState: nil,
                state: StateObject(wrappedValue: AnimatedViewState(loggingContext: nil))   // 0x1ce0ebd18
            )
            .scaleEffect(x: scale, y: scale, anchor: .center)
        }
    }

    // 0x1ce0394c0
    static func fn_1ce0394c0(_ view: AnimatedTransportButton) -> CGFloat {
        let bodySize = CTFontGetSize(Font.body.resolve(in: view.fontContext).ctFont)
        guard let font = view.font else {
            return 0.7
        }
        let size = CTFontGetSize(font.resolve(in: view.fontContext).ctFont)
        if bodySize > 0 {
            return 0.7 * size / bodySize
        }
        return 0.7
    }
}
#endif
