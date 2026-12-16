import Foundation
import Testing
@testable import BackroomCore

struct PageDotsTests {
    @Test func placement() {
        #expect(PageDotsPlacement.shade(openProgress: 0, popupOpen: false) == 1, "with Now Playing closed the dots show")
        #expect(PageDotsPlacement.shade(openProgress: 0.1, popupOpen: false) < 1 && PageDotsPlacement.shade(openProgress: 0.1, popupOpen: false) > 0, "as Now Playing starts opening the dots fade with it")
        #expect(PageDotsPlacement.shade(openProgress: 0.3, popupOpen: true) == 0, "a short way into the opening the dots are gone, so they never ride up with Now Playing")
        #expect(PageDotsPlacement.shade(openProgress: 1, popupOpen: true) == 0, "with Now Playing open the dots are hidden")
        #expect(PageDotsPlacement.shade(openProgress: 0, popupOpen: true) == 0, "a Now Playing that reports no opening progress still hides the dots while open")
        #expect(PageDotsPlacement.holds(shade: 0.5), "while Now Playing opens the dots keep their place instead of following the music bar up")
        #expect(!PageDotsPlacement.holds(shade: 1), "with Now Playing closed the dots follow the music bar again")

        let pill = PageDotsPlacement.pillSize(count: 2)
        #expect(pill == CGSize(width: 2 * 7 + 7 + 22, height: 23), "the pill is the dots plus padding (got \(pill))")

        func dot(_ page: Int, _ dragX: CGFloat, count: Int = 3) -> CGFloat {
            PageDotsPlacement.activeDot(page: page, dragX: dragX, pageWidth: 390, count: count)
        }
        #expect(dot(0, 0) == 0 && dot(2, 0) == 2, "at rest the bright dot sits on the page shown")
        #expect(abs(dot(0, -195) - 0.5) < 0.001, "halfway through a swipe the bright dot is halfway to the next dot (got \(dot(0, -195)))")
        #expect(abs(dot(0, -97.5) - 0.25) < 0.001 && abs(dot(1, 97.5) - 0.75) < 0.001, "the bright dot follows the finger both ways, not jumping when the page changes")
        #expect(abs(dot(0, -390) - dot(1, 0)) < 0.001, "landing on the next page leaves the bright dot where the slide put it")
        #expect(dot(0, 40) == 0 && dot(2, -40) == 2, "pulling past the first or last page keeps the bright dot on the end dot")
    }
}
