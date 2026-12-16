import Testing
@testable import BackroomCore

struct HomeChromeTests {
    @Test func eachPageKeepsItsOwnScroll() {
        var chrome = HomeChrome()
        chrome.show(.social)
        chrome.scrolled(.library, away: true)
        #expect(!chrome.hidden, "Library scrolling off screen never hides the top bar on Social")
        chrome.scrolled(.inbox, away: true)
        #expect(!chrome.hidden, "Inbox scrolled above never hides the top bar on the Social feed")
        chrome.scrolled(.social, away: true)
        #expect(chrome.hidden, "the shown page scrolled away hides the top bar")
        chrome.show(.library)
        #expect(chrome.hidden, "back on Library, which was scrolled away, the bar stays hidden")
        chrome.scrolled(.library, away: false)
        #expect(!chrome.hidden, "Library scrolled to the top shows the bar")
        chrome.show(.social)
        #expect(chrome.hidden, "Social is still scrolled away")
    }

    @Test func shownPlace() {
        #expect(HomeScroll.shown(.library, inboxOpen: true) == .library)
        #expect(HomeScroll.shown(.social, inboxOpen: true) == .inbox)
        #expect(HomeScroll.shown(.social, inboxOpen: false) == .social)
    }
}
