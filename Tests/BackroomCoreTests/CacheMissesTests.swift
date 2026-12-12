import Foundation
import Testing
@testable import BackroomCore

struct CacheMissesTests {
    @Test func missesWaitThenRetry() {
        var misses = CacheMisses()
        let start = Date(timeIntervalSince1970: 1_000_000)
        #expect(misses.mayTry("k", now: start), "a cover never missed is tried")
        misses.missed("k", now: start)
        #expect(!misses.mayTry("k", now: start.addingTimeInterval(10)), "a cover just missed is not asked again at once")
        #expect(misses.mayTry("k", now: start.addingTimeInterval(CacheMisses.firstWait)),
                "a miss is tried again after the first wait, never kept until relaunch")
        #expect(misses.mayTry("other", now: start), "one cover's miss never holds another")
        misses.missed("k", now: start)
        #expect(!misses.mayTry("k", now: start.addingTimeInterval(CacheMisses.firstWait)), "each miss in a row waits longer")
        #expect(misses.mayTry("k", now: start.addingTimeInterval(2 * CacheMisses.firstWait)), "the second wait is double")
        for _ in 0..<40 { misses.missed("k", now: start) }
        #expect(misses.mayTry("k", now: start.addingTimeInterval(CacheMisses.longestWait)), "no wait is longer than the longest")
        misses.found("k")
        #expect(misses.mayTry("k", now: start), "a found cover forgets its misses")
        #expect(misses.wait(after: 0) == 0, "nothing missed means no wait")
    }

    @Test func ownWaits() {
        var misses = CacheMisses(firstWait: 60, longestWait: 120)
        let start = Date(timeIntervalSince1970: 1_000_000)
        misses.missed("k", now: start)
        #expect(!misses.mayTry("k", now: start.addingTimeInterval(59)), "a store's own first wait is kept")
        #expect(misses.mayTry("k", now: start.addingTimeInterval(60)), "a store's own first wait ends")
        for _ in 0..<5 { misses.missed("k", now: start) }
        #expect(misses.mayTry("k", now: start.addingTimeInterval(120)), "a store's own longest wait is kept")
    }
}
