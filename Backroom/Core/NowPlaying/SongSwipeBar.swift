import Foundation

enum SongSwipeBar {
    static func slide(textSlide: CGFloat, textSpan: CGFloat, barWidth: CGFloat) -> CGFloat {
        textSlide
    }

    static func incomingOffset(toNext: Bool, textSpan: CGFloat, barWidth: CGFloat) -> CGFloat {
        toNext ? textSpan : -textSpan
    }

    static func outgoingOpacity(textSlide: CGFloat, textSpan: CGFloat) -> Double {
        1 - travelled(textSlide: textSlide, textSpan: textSpan)
    }

    static func incomingOpacity(textSlide: CGFloat, textSpan: CGFloat) -> Double {
        travelled(textSlide: textSlide, textSpan: textSpan)
    }

    private static func travelled(textSlide: CGFloat, textSpan: CGFloat) -> Double {
        guard textSpan > 0 else { return 0 }
        return Double(min(abs(textSlide) / textSpan, 1))
    }
}
