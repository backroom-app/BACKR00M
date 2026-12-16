import Foundation

enum SongSwipe {
    static func deleteReveal(base: CGFloat, travel: CGFloat, reach: CGFloat) -> CGFloat {
        min(reach, max(0, base + travel))
    }

    static func deleteOpens(offset: CGFloat, travel: CGFloat, reveal: CGFloat) -> Bool {
        offset > reveal * 0.5 || travel > 100
    }
}
