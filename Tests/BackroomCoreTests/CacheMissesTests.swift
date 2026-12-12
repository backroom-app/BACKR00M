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

    @Test func flatWaitAfterFreeMisses() {
        var misses = CacheMisses.flat(60, after: 1)
        let start = Date(timeIntervalSince1970: 1_000_000)
        misses.missed("k", now: start)
        #expect(misses.mayTry("k", now: start), "the first miss is free when one miss is allowed")
        misses.missed("k", now: start)
        #expect(!misses.mayTry("k", now: start.addingTimeInterval(59)), "the second miss waits the flat time")
        #expect(misses.mayTry("k", now: start.addingTimeInterval(60)), "the flat wait ends")
        for _ in 0..<5 { misses.missed("k", now: start) }
        #expect(misses.mayTry("k", now: start.addingTimeInterval(60)), "a flat wait never grows")
        misses.missed("k", now: start.addingTimeInterval(100))
        #expect(!misses.mayTry("k", now: start.addingTimeInterval(150)), "each later miss starts the flat wait again")
        #expect(misses.count("k") == 8, "every miss is counted")
    }

    @Test func startsOverAfterWait() {
        var misses = CacheMisses.flat(60, after: 2, startsOver: true)
        let start = Date(timeIntervalSince1970: 1_000_000)
        for _ in 0..<3 { misses.missed("k", now: start) }
        #expect(!misses.mayTry("k", now: start.addingTimeInterval(30)), "three misses in a row bench the key")
        misses.missed("k", now: start.addingTimeInterval(61))
        #expect(misses.mayTry("k", now: start.addingTimeInterval(61)), "after the bench one miss alone is free again")
        #expect(misses.count("k") == 1, "the count starts over once the bench is served")
        misses.missed("k", now: start.addingTimeInterval(62))
        #expect(misses.count("k") == 2, "a miss before the free ones are used never starts over")
    }

    @Test func linearAndUntilForgotten() {
        let linear = CacheMisses(firstWait: 2, longestWait: 100, growth: .linear)
        #expect(linear.wait(after: 1) == 2 && linear.wait(after: 3) == 6, "a linear wait grows by the first wait each miss")
        #expect(linear.wait(after: 80) == 100, "a linear wait stops at the longest")
        var never = CacheMisses.untilForgotten
        let start = Date(timeIntervalSince1970: 1_000_000)
        never.missed("k", now: start)
        #expect(!never.mayTry("k", now: start.addingTimeInterval(1e9)), "a key missed until forgotten is never tried by time")
        never.forgetAll()
        #expect(never.mayTry("k", now: start), "forgetting every miss lets each key be tried again")
    }

    @Test func limitForgetsEverything() {
        var misses = CacheMisses.flat(30, limit: 2)
        let start = Date(timeIntervalSince1970: 1_000_000)
        misses.missed("a", now: start)
        misses.missed("b", now: start)
        misses.missed("b", now: start)
        #expect(!misses.mayTry("a", now: start), "a miss again of a held key never clears the list")
        misses.missed("c", now: start)
        #expect(misses.mayTry("a", now: start) && misses.mayTry("b", now: start), "a full list forgets every miss")
        #expect(!misses.mayTry("c", now: start), "the newest miss is kept after the list is cleared")
    }
}
