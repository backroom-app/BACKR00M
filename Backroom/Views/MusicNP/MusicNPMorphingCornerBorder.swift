import SwiftUI
import UIKit

struct MusicNPCornerBorder {
    enum Placement {
        case inner
        case outer
        case centered
    }

    enum StrokeStyle {
        case dashed([CGFloat])
        case solid
    }

    var color: Color
    var width: CGFloat
    var placement: Placement
    var strokeStyle: StrokeStyle
    var blendMode: BlendMode

    // 0x100d1dfe4
    init(color: Color, width: CGFloat, placement: Placement, strokeStyle: StrokeStyle, blendMode: BlendMode) {
        self.color = color
        self.width = width
        self.placement = placement
        self.strokeStyle = strokeStyle
        self.blendMode = blendMode
    }

    // 0x100d200f0
    static var artwork: MusicNPCornerBorder {
        let color = Color(uiColor: UIColor { traits in
            if traits.userInterfaceStyle == .light {
                return UIColor.black.withAlphaComponent(0.08)
            }
            return UIColor.white.withAlphaComponent(0.1)
        })
        return MusicNPCornerBorder(color: color, width: 0.5, placement: .inner, strokeStyle: .solid, blendMode: .normal)
    }

    // 0x1006c1458
    static var clear: MusicNPCornerBorder {
        MusicNPCornerBorder(color: .clear, width: 0, placement: .inner, strokeStyle: .solid, blendMode: .normal)
    }
}

struct MusicNPCornerShape: Shape {
    var corner: MusicNPCorner
    var inset: CGFloat = 0

    // 0x100d1f3a4
    func path(in rect: CGRect) -> Path {
        switch corner {
        case .radius(let radius, let rectCorners):
            if rectCorners == -1 {
                return RoundedRectangle(cornerSize: CGSize(width: radius, height: radius), style: .continuous)
                    .inset(by: inset)
                    .path(in: rect)
            }
            let path = UIBezierPath(roundedRect: rect.insetBy(dx: inset, dy: inset),
                                    byRoundingCorners: UIRectCorner(rawValue: UInt(bitPattern: rectCorners)),
                                    cornerRadii: CGSize(width: radius, height: radius))
            return Path(path.cgPath)
        case .concentric(let minimum):
            return ConcentricRectangle(corners: .concentric(minimum: .fixed(minimum)), isUniform: true)
                .path(in: rect.insetBy(dx: inset, dy: inset))
        case .rounded:
            return Capsule(style: .continuous)
                .inset(by: inset)
                .path(in: rect)
        }
    }
}

struct MusicNPCornerRadiusModifier: ViewModifier {
    let corner: MusicNPCorner

    func body(content: Content) -> some View {
        content
            .compositingGroup()
            .clipShape(MusicNPCornerShape(corner: corner))
    }
}

struct MusicNPCornerBorderViewModifier: ViewModifier {
    let border: MusicNPCornerBorder
    let corner: MusicNPCorner

    private var inset: CGFloat {
        switch border.placement {
        case .inner: return border.width * 0.5
        case .outer: return border.width * -0.5
        case .centered: return 0
        }
    }

    private var style: StrokeStyle {
        switch border.strokeStyle {
        case .solid: return StrokeStyle(lineWidth: border.width)
        case .dashed(let pattern): return StrokeStyle(lineWidth: border.width, dash: pattern)
        }
    }

    // 0x100d1e864
    func body(content: Content) -> some View {
        content
            .overlay(
                MusicNPCornerShape(corner: corner, inset: inset)
                    .stroke(border.color.blendMode(border.blendMode), style: style)
            )
    }
}

extension View {
    // 0x100d1e5fc
    func corner(_ corner: MusicNPCorner) -> some View {
        modifier(MusicNPCornerRadiusModifier(corner: corner))
    }

    // 0x100d1e758
    func border(_ border: MusicNPCornerBorder, corner: MusicNPCorner) -> some View {
        modifier(MusicNPCornerBorderViewModifier(border: border, corner: corner))
    }
}
