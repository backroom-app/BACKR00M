import Foundation

enum AlbumDockPath {
    static func start(_ home: CGPoint, dock: CGRect) -> CGPoint {
        CGPoint(x: home.x, y: max(home.y, dock.midY))
    }

    static func point(from: CGPoint, to: CGPoint, progress: CGFloat) -> CGPoint {
        CGPoint(x: from.x + (to.x - from.x) * progress, y: from.y + (to.y - from.y) * progress)
    }

    static func glass(from start: CGSize, to end: CGSize, progress: CGFloat) -> CGSize {
        let p = min(max(progress, 0), 1)
        return CGSize(width: start.width + (end.width - start.width) * p,
                      height: start.height + (end.height - start.height) * p)
    }

    static func labelShare(_ progress: CGFloat) -> CGFloat {
        min(max(1 - progress / 0.6, 0), 1)
    }

    static func emergeOpacity(_ progress: CGFloat) -> CGFloat {
        min(max(progress / 0.25, 0), 1)
    }
}
