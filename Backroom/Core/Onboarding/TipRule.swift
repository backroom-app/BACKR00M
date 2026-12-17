#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Foundation

enum TipRule {
    static func clearArea(screen: CGRect, top: CGFloat, bottomBars: [CGRect], within: CGRect? = nil) -> CGRect {
        let floor = bottomBars.filter { !$0.isNull && !$0.isEmpty && $0.minY > screen.midY }.map(\.minY).min()
        let bottom = min(floor ?? screen.maxY, screen.maxY)
        let area = CGRect(x: screen.minX, y: screen.minY + top, width: screen.width,
                          height: max(0, bottom - screen.minY - top))
        guard let within, !within.isNull else { return area }
        return area.intersection(within)
    }

    static func mayShow(target: CGRect, clear: CGRect, works: Bool) -> Bool {
        works && !target.isNull && !target.isEmpty && !clear.isNull && clear.contains(target)
    }
}
