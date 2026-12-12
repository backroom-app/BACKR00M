import Foundation
import Testing
@testable import BackroomCore

struct NoticeTests {
    struct Reason: LocalizedError {
        let errorDescription: String?
    }

    @Test func aCancelledRequestMakesNoNotice() {
        #expect(Notice.error(CancellationError()) == nil, "a task stopped on purpose shows nothing (owner, Dec 12: a toast that just says cancelled)")
        #expect(Notice.error(URLError(.cancelled)) == nil, "a request URLSession stopped shows nothing")
        #expect(Notice.error(NSError(domain: NSURLErrorDomain, code: NSURLErrorCancelled)) == nil, "the same request as an NSError shows nothing")
    }

    @Test func anErrorSaysWhyThroughErrorNotice() {
        #expect(Notice.error(Reason(errorDescription: "The album has no songs."))?.text == "The album has no songs.")
        #expect(Notice.error(Reason(errorDescription: "  ")) == nil, "an error with no words shows nothing")
        #expect(Notice.error(URLError(.notConnectedToInternet)) != nil, "a real network failure still shows")
    }

    @Test func fixedTextIsItsOwnNotice() {
        let notice: Notice = "Couldn't find this song."
        #expect(notice.text == "Couldn't find this song.")
        #expect(notice.description == notice.text, "printed, a notice is its text")
        let spaced: Notice = " Saved \(2) of \(name: " Mix ") "
        #expect(spaced.text == " Saved 2 of  Mix  ", "a notice keeps its words as written, spaces included (review c, tests-8)")
        let padded: Notice = " Saved "
        #expect(padded.text == " Saved ", "a fixed notice keeps its spaces too")
    }

    @Test func namesAndNumbersComposeANotice() {
        let notice: Notice = "Added \(3) songs to \(name: "Road Trip")"
        #expect(notice.text == "Added 3 songs to Road Trip")
        let inner: Notice = "It took too long to answer."
        let outer: Notice = "\(name: "YouTube Music") isn't working right now. \(inner)"
        #expect(outer.text == "YouTube Music isn't working right now. It took too long to answer.", "a notice can hold another notice")
    }

    @Test func anErrorInsideAComposedNoticeStillGoesThroughErrorNotice() {
        let failed = Notice.error(CancellationError()).map { reason -> Notice in "Big.wav: \(reason)" }
        #expect(failed == nil, "a cancelled upload names no file")
        let refused = Notice.error(Reason(errorDescription: "too big")).map { reason -> Notice in "\(name: "Big.wav"): \(reason)" }
        #expect(refused?.text == "Big.wav: too big")
    }
}
