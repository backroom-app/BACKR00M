import CoreGraphics

enum BottomStack {
    struct Lane: Equatable {
        var minX: CGFloat
        var maxX: CGFloat
        var maxY: CGFloat
    }

    struct Insets: Equatable {
        var leading: CGFloat
        var trailing: CGFloat
        var bottom: CGFloat
    }

    static func measuredGap(bar: CGRect, tabBar: CGRect) -> CGFloat? {
        guard shown(bar), shown(tabBar) else { return nil }
        let gap = tabBar.minY - bar.maxY
        return gap > 0 ? gap : nil
    }

    static func lane(bar: CGRect, tabBar: CGRect, screen: CGRect, remembered: CGFloat?) -> Lane? {
        let parts = [bar, tabBar].filter(shown)
        guard let highest = parts.min(by: { $0.minY < $1.minY }) else { return nil }
        let top = parts.filter { $0.minY < highest.maxY }.reduce(CGRect.null) { $0.union($1) }
        let fallback = shown(tabBar) ? screen.maxY - tabBar.maxY : nil
        guard let gap = measuredGap(bar: bar, tabBar: tabBar) ?? remembered ?? fallback.flatMap({ $0 > 0 ? $0 : nil }) else {
            return nil
        }
        return Lane(minX: top.minX, maxX: top.maxX, maxY: top.minY - gap)
    }

    static func insets(lane: Lane, page: CGRect, push: CGFloat) -> Insets? {
        guard lane.maxX <= page.width + 0.5, lane.maxY <= page.maxY + 0.5, lane.maxY > page.minY else { return nil }
        return Insets(leading: lane.minX + push, trailing: page.width - lane.maxX, bottom: page.maxY - lane.maxY)
    }

    private static func shown(_ frame: CGRect) -> Bool {
        !frame.isNull && frame.width > 0 && frame.height > 0
    }
}
