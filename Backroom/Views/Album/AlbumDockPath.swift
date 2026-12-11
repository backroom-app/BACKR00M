import Foundation

enum AlbumDockPath {
    static func start(_ home: CGPoint, dock: CGRect) -> CGPoint {
        CGPoint(x: home.x, y: max(home.y, dock.midY))
    }

    static func point(from: CGPoint, to: CGPoint, progress: CGFloat) -> CGPoint {
        CGPoint(x: from.x + (to.x - from.x) * progress, y: from.y + (to.y - from.y) * progress)
    }
}
