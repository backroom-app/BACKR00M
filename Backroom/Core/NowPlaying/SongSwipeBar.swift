import Foundation

enum SongSwipeBar {
    static func slide(textSlide: CGFloat, textSpan: CGFloat, barWidth: CGFloat) -> CGFloat {
        guard textSpan > 0 else { return 0 }
        return textSlide * barWidth / textSpan
    }

    static func incomingOffset(toNext: Bool, textSpan: CGFloat, barWidth: CGFloat) -> CGFloat {
        toNext ? barWidth : -barWidth
    }

    static func outgoingOpacity(textSlide: CGFloat, textSpan: CGFloat) -> Double {
        1
    }

    static func incomingOpacity(textSlide: CGFloat, textSpan: CGFloat) -> Double {
        1
    }
}
