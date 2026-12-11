import CoreGraphics

enum PageDotsPlacement {
    static let gap: CGFloat = Design.Space.m
    static let pillHeight: CGFloat = Design.Library.pageDotsPillHeight

    static let fadeAfter: CGFloat = 0.2

    static func center(container: CGRect, lane: BottomStack.Lane?) -> CGPoint {
        guard let lane else { return CGPoint(x: container.width / 2, y: container.height - 96) }
        return CGPoint(x: (lane.minX + lane.maxX) / 2 - container.minX, y: lane.maxY - container.minY - pillHeight / 2)
    }

    static func shade(openProgress: CGFloat, popupOpen: Bool) -> CGFloat {
        if popupOpen && openProgress <= 0 { return 0 }
        return max(0, 1 - max(0, openProgress) / fadeAfter)
    }

    static func lane(live: BottomStack.Lane?, held: BottomStack.Lane?, shade: CGFloat) -> BottomStack.Lane? {
        shade < 1 ? held ?? live : live
    }

    static func pillSize(count: Int) -> CGSize {
        CGSize(width: CGFloat(count) * 7 + CGFloat(max(0, count - 1)) * 7 + 22, height: pillHeight)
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
}
