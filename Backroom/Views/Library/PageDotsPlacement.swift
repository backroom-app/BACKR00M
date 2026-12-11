import CoreGraphics

enum PageDotsPlacement {
    static let gap: CGFloat = Design.Space.m
    static let pillHeight: CGFloat = Design.Library.pageDotsPillHeight
    static let besideRoom: CGFloat = pillHeight + gap

    struct Spot: Equatable {
        var center: CGPoint
        var degrees: CGFloat
    }

    static func turn(container: CGRect, lane: BottomStack.Lane?, button: CGRect) -> CGFloat {
        guard let lane, !button.isNull, container.width > 0 else { return 0 }
        let near = max(0, min(1, 1 - abs(button.maxX - lane.maxX) / container.width))
        let widest = lane.maxX - lane.minX - besideRoom - button.height
        guard widest > 0 else { return near }
        let wide = max(0, min(1, (button.width - button.height) / widest))
        return near * wide
    }

    static func dotsButton(measured: CGRect, morph: CGFloat?, lane: BottomStack.Lane?) -> CGRect {
        guard let morph, let lane, !measured.isNull else { return measured }
        let height = measured.height
        let widest = max(0, lane.maxX - lane.minX - besideRoom - height)
        let width = height + widest * morph
        return CGRect(x: lane.maxX - width, y: measured.minY, width: width, height: height)
    }

    static func spot(container: CGRect, lane: BottomStack.Lane?, button: CGRect) -> Spot {
        let restY = lane.map { $0.maxY - container.minY - pillHeight / 2 } ?? container.height - 96
        let home = CGPoint(x: container.width / 2, y: restY)
        let progress = turn(container: container, lane: lane, button: button)
        guard let lane, progress > 0 else { return Spot(center: home, degrees: 0) }
        let beside = CGPoint(x: lane.minX - container.minX + pillHeight / 2,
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

    static func pillRight(container: CGRect, lane: BottomStack.Lane, morph: CGFloat, count: Int) -> CGFloat? {
        let button = dotsButton(measured: CGRect(x: lane.maxX, y: lane.maxY, width: 0, height: 0), morph: morph, lane: lane)
        let spot = spot(container: container, lane: lane, button: button)
        guard spot.degrees > 0 else { return nil }
        return container.minX + spot.center.x + turnedBounds(pillSize(count: count), degrees: spot.degrees).width / 2
    }

    static func activeDot(page: Int, dragX: CGFloat, pageWidth: CGFloat, count: Int) -> CGFloat {
        guard count > 1 else { return 0 }
        let moved = pageWidth > 0 ? -dragX / pageWidth : 0
        return min(CGFloat(count - 1), max(0, CGFloat(page) + moved))
    }

    static func dotShade(_ dot: Int, active: CGFloat) -> CGFloat {
        let pitch = Design.Stats.pageDotSize + Design.Stats.pageDotGap
        return min(1, abs(CGFloat(dot) - active) * pitch / Design.Stats.pageDotSize)
    }

    static func push(pillMaxX: CGFloat?, laneMinX: CGFloat) -> CGFloat {
        guard let pillMaxX else { return 0 }
        return max(0, pillMaxX + gap - laneMinX)
    }
}
