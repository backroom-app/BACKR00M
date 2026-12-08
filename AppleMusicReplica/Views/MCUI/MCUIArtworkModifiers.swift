
import SwiftUI


extension MCUI {
    struct ArtworkCornerStyleKey: EnvironmentKey {
        static let defaultValue = ArtworkCornerStyle(radius: 0, style: .circular)   // 0x1ce0ac988
    }
}

extension EnvironmentValues {
    var artworkCornerStyle: MCUI.ArtworkCornerStyle {
        get { self[MCUI.ArtworkCornerStyleKey.self] }
        set { self[MCUI.ArtworkCornerStyleKey.self] = newValue }
    }
}

// 0x1ce243a40

extension MCUI {
    struct ArtworkShadow: Equatable {   // 0x1ce0ab360, 0x1ce0ab3a0
        var color: Color
        var opacity: CGFloat
        var radius: CGFloat
        var xOffset: CGFloat
        var yOffset: CGFloat

        // 0x1ce0a8e68, 0x1ce0a8fc4, 0x1ce205e40, 0x1ce205ee0
        static let none = ArtworkShadow(color: .clear, opacity: 0, radius: 0, xOffset: 0, yOffset: 0)   // 0x1e79268a8
        static let header = ArtworkShadow(color: .black, opacity: 0.3, radius: 8, xOffset: 0, yOffset: 2)  // 0x1e6378570
        static let miniPlayerFloating = ArtworkShadow(color: .black, opacity: 0.5, radius: 4, xOffset: 0, yOffset: 4)  // 0x1e6378548
        static let defaultClass1 = ArtworkShadow(color: .black, opacity: 0.15, radius: 6, xOffset: 0, yOffset: 1)      // 0x1e63784f8
        static let defaultClass1Expanded = ArtworkShadow(color: .black, opacity: 0.45, radius: 24, xOffset: 0, yOffset: 10)  // 0x1e6378520
        static let defaultOther = ArtworkShadow(color: .black, opacity: 0.15, radius: 8, xOffset: 0, yOffset: 4)       // 0x1e63784a8
        static let defaultOtherExpanded = ArtworkShadow(color: .black, opacity: 0.45, radius: 32, xOffset: 0, yOffset: 16)  // 0x1e63784d0
    }
}

// 0x1ce243b14, 0x1ce0a91dc

extension MCUI {
    struct ArtworkClipShape: ViewModifier {
        @Environment(\.artworkCornerStyle) var cornerStyle

        func body(content: Content) -> some View {
            content.clipShape(RoundedRectangle(cornerSize: CGSize(width: cornerStyle.radius, height: cornerStyle.radius),
                                               style: cornerStyle.style))   // 0x1ce0a92e8
        }
    }
}

// 0x1ce243a88, 0x1ce0ab624, 0x1ce0ab214

extension MCUI {
    struct ArtworkShadowModifier: ViewModifier {
        let shadow: ArtworkShadow
        @Environment(\.artworkCornerStyle) var cornerStyle

        func body(content: Content) -> some View {
            content
                .background(alignment: .center) {                                        // 0x1ce0ab6a8
                    if shadow != .none {                                                  // 0x1ce0ab360..0x1ce0ab3a0
                        RoundedRectangle(cornerSize: CGSize(width: cornerStyle.radius, height: cornerStyle.radius),
                                         style: cornerStyle.style)                       // 0x1ce0ab434..0x1ce0ab474
                            .inset(by: 1)                                                 // 0x1ce0ab488
                            .fill(Color.white)   // 0x1ce0ab490
                            .shadow(color: shadow.color.opacity(shadow.opacity), radius: shadow.radius,
                                    x: shadow.xOffset, y: shadow.yOffset)                 // 0x1ce0ab4d0..0x1ce0ab508
                            .transition(AnyTransition(.identity))                         // 0x1ce0ab510, 0x1ce0ab574
                    }
                }
                .compositingGroup()
        }
    }
}

// 0x1ce243ad0, 0x1ce0a8e64, 0x1ce0a8a74

extension MCUI {
    struct ArtworkInnerStrokeModifier<S: ShapeStyle>: ViewModifier {
        let shapeStyle: S
        let lineWidth: CGFloat
        @Environment(\.artworkCornerStyle) var cornerStyle

        func body(content: Content) -> some View {
            content.overlay(alignment: .center) {                                         // 0x1ce0a8aac, 0x1ce0a8bc8
                RoundedRectangle(cornerSize: CGSize(width: cornerStyle.radius, height: cornerStyle.radius),
                                 style: cornerStyle.style)                               // 0x1ce0a8cdc..0x1ce0a8ce8
                    .stroke(shapeStyle, style: SwiftUI.StrokeStyle(lineWidth: lineWidth)) // 0x1ce0a8e08..0x1ce0a8e18
            }
        }
    }
}


#if MCUI_CHECK
private struct A: ShapeStyle {
    func resolve(in environment: EnvironmentValues) -> Color { .clear }
}
enum MCUICheckModifiers {
    static let bodies: [(String, Any.Type)] = [
        ("ArtworkClipShape", MCUI.ArtworkClipShape.Body.self),
        ("ArtworkShadowModifier", MCUI.ArtworkShadowModifier.Body.self),
        ("ArtworkInnerStrokeModifier", MCUI.ArtworkInnerStrokeModifier<A>.Body.self),
    ]
}
#endif
