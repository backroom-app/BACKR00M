import CoreGraphics

enum PageDotsPlacement {
    static let gap: CGFloat = 8
    static let pillHeight: CGFloat = 23
    static let buttonInset: CGFloat = 16
    static let besideRoom: CGFloat = pillHeight + gap

    struct Spot: Equatable {
        var center: CGPoint
        var degrees: CGFloat
    }

    static func turn(container: CGRect, button: CGRect) -> CGFloat {
        guard !button.isNull, container.width > 0 else { return 0 }
        let settledMaxX = container.maxX - buttonInset
        return max(0, min(1, 1 - abs(button.maxX - settledMaxX) / container.width))
    }

    static func spot(container: CGRect, bar: CGRect, button: CGRect) -> Spot {
        let underBar = bar.isNull ? container.height - 96 : bar.minY - container.minY - gap - pillHeight / 2
        let home = CGPoint(x: container.width / 2, y: underBar)
        let progress = turn(container: container, button: button)
        guard progress > 0 else { return Spot(center: home, degrees: 0) }
        let beside = CGPoint(x: buttonInset + pillHeight / 2,
                             y: button.midY - container.minY)
        return Spot(center: CGPoint(x: home.x + (beside.x - home.x) * progress,
                                    y: home.y + (beside.y - home.y) * progress),
                    degrees: 90 * progress)
    }

    static func pillSize(count: Int) -> CGSize {
        CGSize(width: CGFloat(count) * 7 + CGFloat(max(0, count - 1)) * 7 + 22, height: pillHeight)
    }

    static func turnedBounds(_ size: CGSize, degrees: CGFloat) -> CGSize {
        let r = degrees * .pi / 180
        return CGSize(width: abs(size.width * cos(r)) + abs(size.height * sin(r)),
                      height: abs(size.width * sin(r)) + abs(size.height * cos(r)))
    }

    static func glassPath(_ size: CGSize, degrees: CGFloat, in rect: CGRect) -> CGPath {
        let pill = CGRect(x: -size.width / 2, y: -size.height / 2, width: size.width, height: size.height)
        var turn = CGAffineTransform(translationX: rect.midX, y: rect.midY).rotated(by: degrees * .pi / 180)
        return CGPath(roundedRect: pill, cornerWidth: size.height / 2, cornerHeight: size.height / 2, transform: &turn)
    }

    static func push(pillMaxX: CGFloat?, laneMinX: CGFloat) -> CGFloat {
        guard let pillMaxX else { return 0 }
        return max(0, pillMaxX + gap - laneMinX)
    }
}
