import CoreGraphics

enum PageDotsPlacement {
    static let gap: CGFloat = 8
    static let pillHeight: CGFloat = 23

    static func centerY(container: CGRect, bar: CGRect, button: CGRect) -> CGFloat {
        let underBar = bar.isNull ? container.height - 96 : bar.minY - container.minY - gap - pillHeight / 2
        guard !button.isNull, container.width > 0 else { return underBar }
        let shown = max(0, 1 - abs(button.midX - container.midX) / container.width)
        let aboveButton = min(underBar, button.minY - container.minY - gap - pillHeight / 2)
        return underBar + (aboveButton - underBar) * shown
    }
}
