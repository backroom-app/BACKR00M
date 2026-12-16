import Foundation
import Testing
@testable import BackroomCore

struct SongSwipeBarTests {
    static let span: CGFloat = 240.33 + Design.NowPlaying.swipeTextGap
    static let barWidth: CGFloat = 342

    @Test func theBarRidesTheTextBoxsLeftEdge() {
        for slide: CGFloat in [-Self.span, -200, -37.5, 0, 12, 180, Self.span] {
            #expect(SongSwipeBar.slide(textSlide: slide, textSpan: Self.span, barWidth: Self.barWidth) == slide,
                    "the waveform bar moves exactly with the title box's left edge (text slid \(slide), bar slid \(SongSwipeBar.slide(textSlide: slide, textSpan: Self.span, barWidth: Self.barWidth)))")
        }
    }

    @Test func theNextSongsBarSitsWhereTheNextSongsTextSits() {
        #expect(SongSwipeBar.incomingOffset(toNext: true, textSpan: Self.span, barWidth: Self.barWidth) == Self.span,
                "the next song's bar trails the current one by the same window and gap as the next song's title")
        #expect(SongSwipeBar.incomingOffset(toNext: false, textSpan: Self.span, barWidth: Self.barWidth) == -Self.span,
                "the previous song's bar leads by the same window and gap as the previous song's title")
    }

    @Test func theBarsCrossFadeWithTheSwipe() {
        #expect(SongSwipeBar.outgoingOpacity(textSlide: 0, textSpan: Self.span) == 1, "at rest the playing bar is fully shown")
        #expect(SongSwipeBar.incomingOpacity(textSlide: 0, textSpan: Self.span) == 0, "at rest the next bar is not shown")
        for slide: CGFloat in [-Self.span, Self.span, -2 * Self.span] {
            #expect(SongSwipeBar.outgoingOpacity(textSlide: slide, textSpan: Self.span) == 0,
                    "a committed swipe has faded the old bar out (slide \(slide))")
            #expect(SongSwipeBar.incomingOpacity(textSlide: slide, textSpan: Self.span) == 1,
                    "a committed swipe has faded the new bar in (slide \(slide))")
        }
        let half = SongSwipeBar.outgoingOpacity(textSlide: -Self.span / 2, textSpan: Self.span)
        #expect(half > 0 && half < 1, "half way through the swipe the old bar is fading out (\(half))")
        #expect(SongSwipeBar.outgoingOpacity(textSlide: 60, textSpan: Self.span) == SongSwipeBar.outgoingOpacity(textSlide: -60, textSpan: Self.span),
                "the fade is the same swiping either way")
        #expect(SongSwipeBar.outgoingOpacity(textSlide: -100, textSpan: Self.span) < SongSwipeBar.outgoingOpacity(textSlide: -40, textSpan: Self.span),
                "the old bar fades more the further it slides")
    }
}
