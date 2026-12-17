import Foundation
import Testing
@testable import BackroomCore

struct PagerPagesTests {
    @Test func shownPageStaysInRange() {
        #expect(PagerPages.shown(5, count: 3) == 2, "a page past the end shows the last page")
        #expect(PagerPages.shown(2, count: 3) == 2, "the last page shows itself")
        #expect(PagerPages.shown(-1, count: 3) == 0, "a page before the start shows the first page")
        #expect(PagerPages.shown(4, count: 0) == 0, "an empty pager shows page 0")
        #expect(PagerPages.built(around: 9, count: 3) == [1, 2], "pages built around a page past the end stop at the last page")
        #expect(PagerPages.built(around: 0, count: 0) == [], "an empty pager builds no pages")
    }
}
