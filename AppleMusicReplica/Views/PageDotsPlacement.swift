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
}
