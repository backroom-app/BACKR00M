import Foundation
import Testing
@testable import BackroomCore

struct ImportPaceTests {
    let start = Date(timeIntervalSince1970: 1_000_000)

    @Test func aFullMinuteGoesAtOnceThenOneEveryThreeSeconds() {
        var pace = ImportPace(now: start)
        for _ in 0..<20 { #expect(pace.take(now: start) == 0, "Apple's catalog takes about 20 searches a minute, so the first 20 go at once") }
        #expect(abs(pace.take(now: start) - 3) < 0.001, "the 21st waits for one search's share of the minute")
        #expect(pace.take(now: start.addingTimeInterval(3)) == 0)
        #expect(!pace.isHeld(now: start), "a wait for the rate alone is not a refusal")
    }

    @Test func aRefusalWaitsWhatAppleAsked() {
        var pace = ImportPace(now: start)
        _ = pace.take(now: start)
        pace.refused(retryAfter: 40, now: start)
        #expect(pace.isHeld(now: start.addingTimeInterval(39)))
        #expect(abs(pace.take(now: start.addingTimeInterval(10)) - 30) < 0.001, "the Retry-After wait counts down")
        #expect(pace.take(now: start.addingTimeInterval(40)) == 0, "the import goes on by itself once the wait is over")
        #expect(!pace.isHeld(now: start.addingTimeInterval(40)))
    }

    @Test func withoutRetryAfterTheWaitIsOneWindowAndDoublesUntilAnAnswer() {
        var pace = ImportPace(now: start)
        pace.refused(retryAfter: nil, now: start)
        #expect(abs(pace.take(now: start) - 60) < 0.001, "one full minute, the window Apple's limit counts in")
        let later = start.addingTimeInterval(60)
        pace.refused(retryAfter: nil, now: later)
        #expect(abs(pace.take(now: later) - 120) < 0.001)
        var stubborn = ImportPace(now: start)
        for _ in 0..<10 { stubborn.refused(retryAfter: nil, now: start) }
        #expect(abs(stubborn.take(now: start) - ImportPace.longestBackoff) < 0.001, "the backoff stops growing at ten minutes")
        let answered = later.addingTimeInterval(120)
        #expect(pace.take(now: answered) == 0)
        pace.answered()
        pace.refused(retryAfter: nil, now: answered)
        #expect(abs(pace.take(now: answered) - 60) < 0.001, "an answer starts the backoff over")
    }

    @Test func retryAfterReadsSecondsAndDates() {
        #expect(ImportPace.retryAfter("40", now: start) == 40)
        #expect(ImportPace.retryAfter(" 7 ", now: start) == 7)
        #expect(ImportPace.retryAfter(nil, now: start) == nil)
        #expect(ImportPace.retryAfter("soon", now: start) == nil)
        #expect(ImportPace.retryAfter("-5", now: start) == nil)
        let now = Date(timeIntervalSince1970: 1_445_412_420)
        #expect(ImportPace.retryAfter("Wed, 21 Oct 2015 07:28:00 GMT", now: now) == 60)
        #expect(ImportPace.retryAfter("Wed, 21 Oct 2015 07:28:00 GMT", now: now.addingTimeInterval(100)) == 0)
    }

    @Test func theLineSaysHowLongTheWaitIs() {
        #expect(ImportPace.line(done: 12, total: 300, waitingUntil: nil, now: start) == "Importing… 12 of 300 songs")
        #expect(ImportPace.line(done: 12, total: 300, waitingUntil: start.addingTimeInterval(39.2), now: start) == "Waiting for Apple, 40 s · 12 of 300 songs")
        #expect(ImportPace.line(done: 12, total: 300, waitingUntil: start, now: start.addingTimeInterval(1)) == "Importing… 12 of 300 songs", "a wait that is over is not shown")
    }
}
