import Foundation
import Testing
@testable import BackroomCore

struct PageDotsTests {
    @Test func placement() {
        let pager = CGRect(x: 0, y: 0, width: 390, height: 844)
        let bar = CGRect(x: 16, y: 700, width: 358, height: 56)
        let lane = BottomStack.Lane(minX: bar.minX, maxX: bar.maxX, maxY: bar.minY - 8)

        let home = PageDotsPlacement.center(container: pager, lane: lane)
        #expect(abs(home.y - (700 - 8 - 11.5)) < 0.01, "the dots sit one gap above the music bar")
        #expect(abs(home.x - 195) < 0.01, "the dots lie flat in the middle; nothing in the bottom row turns them")

        let smallBar = CGRect(x: 92, y: 770, width: 210, height: 40)
        let smallLane = BottomStack.Lane(minX: smallBar.minX, maxX: smallBar.maxX, maxY: 753)
        let onSmall = PageDotsPlacement.center(container: pager, lane: smallLane)
        #expect(abs(onSmall.x - smallBar.midX) < 0.01, "with the music bar shrunk, the dots line up with the small bar (centered on it), not the wide one (got \(onSmall.x) vs \(smallBar.midX))")
        let inset = CGRect(x: 0, y: 0, width: 390, height: 844).offsetBy(dx: 0, dy: 0)
        #expect(abs(PageDotsPlacement.center(container: inset, lane: lane).x - bar.midX) < 0.01, "at rest the dots are centered on the music bar")

        #expect(PageDotsPlacement.shade(openProgress: 0, popupOpen: false) == 1, "with Now Playing closed the dots show")
        #expect(PageDotsPlacement.shade(openProgress: 0.1, popupOpen: false) < 1 && PageDotsPlacement.shade(openProgress: 0.1, popupOpen: false) > 0, "as Now Playing starts opening the dots fade with it")
        #expect(PageDotsPlacement.shade(openProgress: 0.3, popupOpen: true) == 0, "a short way into the opening the dots are gone, so they never ride up with Now Playing")
        #expect(PageDotsPlacement.shade(openProgress: 1, popupOpen: true) == 0, "with Now Playing open the dots are hidden")
        #expect(PageDotsPlacement.shade(openProgress: 0, popupOpen: true) == 0, "a Now Playing that reports no opening progress still hides the dots while open")
        let flying = BottomStack.Lane(minX: 21, maxX: 369, maxY: 200)
        #expect(PageDotsPlacement.lane(live: flying, held: lane, shade: 0.5) == lane, "while Now Playing opens the dots keep their place instead of following the music bar up")
        #expect(PageDotsPlacement.lane(live: lane, held: flying, shade: 1) == lane, "with Now Playing closed the dots follow the music bar again")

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
