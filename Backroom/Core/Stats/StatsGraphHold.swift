import Foundation

enum StatsGraphHold {
    static let pressSeconds: TimeInterval = 0.15
    static let stillSlop: CGFloat = 10

    static func bar(at x: CGFloat, width: CGFloat, count: Int) -> Int? {
        guard count > 0, width > 0 else { return nil }
        return min(count - 1, max(0, Int((x / (width / CGFloat(count))).rounded(.down))))
    }

    static func center(of bar: Int, width: CGFloat, count: Int) -> CGFloat {
        (CGFloat(bar) + 0.5) * width / CGFloat(max(count, 1))
    }

    static func cardLeft(center: CGFloat, width: CGFloat, card: CGFloat, overhang: CGFloat) -> CGFloat {
        min(max(center - card / 2, -overhang), width - card + overhang)
    }
}
