import Foundation

enum SkipSwipeZone {
    static func leavesToScrubber(windowY: CGFloat, scrubberTop: CGFloat?) -> Bool {
        guard let scrubberTop else { return false }
        return windowY >= scrubberTop
    }
}
