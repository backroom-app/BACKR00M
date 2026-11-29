import CoreGraphics

enum PageDotsPlacement {
    static let gap: CGFloat = 8
    static let pillHeight: CGFloat = 23

    static func centerY(container: CGRect, bar: CGRect, button: CGRect) -> CGFloat {
        let underBar = bar.isNull ? container.height - 96 : bar.minY - container.minY - gap - pillHeight / 2
        guard !button.isNull, button.midX > container.minX, button.midX < container.maxX else { return underBar }
        return min(underBar, button.minY - container.minY - gap - pillHeight / 2)
    }
}
