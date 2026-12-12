import Foundation
import Testing
@testable import BackroomCore

struct ErrorNoticeTests {
    struct Reason: LocalizedError {
        let errorDescription: String?
    }

    @Test func aCancelledRequestGivesNoNotice() {
        #expect(ErrorNotice.text(CancellationError()) == nil, "a task stopped on purpose (owner, Dec 12: a toast that just says cancelled)")
        #expect(ErrorNotice.text(URLError(.cancelled)) == nil, "a request URLSession stopped")
        #expect(ErrorNotice.text(NSError(domain: NSURLErrorDomain, code: NSURLErrorCancelled)) == nil, "the same request as an NSError")
        #expect(ErrorNotice.text(CancellationError()) { "Import failed: \($0)" } == nil, "no wrapped notice either")
    }

    @Test func everyKindOfCancelIsCancellation() {
        #expect(CancellationError().isCancellation)
        #expect(URLError(.cancelled).isCancellation)
        #expect(NSError(domain: NSURLErrorDomain, code: NSURLErrorCancelled).isCancellation, "a cancel reported as a plain system error")
        #expect(!URLError(.timedOut).isCancellation, "a timeout is a real failure")
        #expect(!NSError(domain: "Backroom", code: NSURLErrorCancelled).isCancellation, "the same number in another domain is not a cancel")
    }

    @Test func realErrorsSayWhy() {
        #expect(ErrorNotice.text(Reason(errorDescription: "The album has no songs.")) == "The album has no songs.")
        #expect(ErrorNotice.text(Reason(errorDescription: "offline")) { "Couldn't load: \($0)" } == "Couldn't load: offline")
        #expect(ErrorNotice.text(URLError(.notConnectedToInternet)) != nil, "a real network failure still shows")
    }

    @Test func anEmptyDescriptionIsNoNotice() {
        #expect(ErrorNotice.text(Reason(errorDescription: "  ")) == nil)
    }
}
