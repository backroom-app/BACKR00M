import Foundation
import Testing
@testable import BackroomCore

struct RetryTests {
    private actor Asked {
        var waits: [Duration] = []
        func add(_ length: Duration) { waits.append(length) }
    }

    @Test func aFirstSuccessWaitsForNothing() async {
        let asked = Asked()
        var tries = 0
        let ok = await Retry.run(waits: [.seconds(2), .seconds(4)], sleep: { await asked.add($0) }) {
            tries += 1
            return true
        }
        #expect(ok)
        #expect(tries == 1, "a success ends the retries")
        #expect(await asked.waits.isEmpty, "no wait before the first try or after a success")
    }

    @Test func eachFailureWaitsItsTurnThenTriesAgain() async {
        let asked = Asked()
        var tries = 0
        let ok = await Retry.run(waits: [.seconds(2), .seconds(4)], sleep: { await asked.add($0) }) {
            tries += 1
            return tries == 3
        }
        #expect(ok, "the third try succeeds")
        #expect(tries == 3)
        #expect(await asked.waits == [.seconds(2), .seconds(4)], "the waits come in order, one between tries")
    }

    @Test func runningOutOfWaitsGivesUpWithoutATrailingWait() async {
        let asked = Asked()
        var tries = 0
        let ok = await Retry.run(waits: [.seconds(1), .seconds(1)], sleep: { await asked.add($0) }) {
            tries += 1
            return false
        }
        #expect(!ok)
        #expect(tries == 3, "one try more than there are waits")
        #expect(await asked.waits.count == 2, "no wait after the last try")
    }

    @Test func aCancelledWaitStopsTheRetries() async {
        var tries = 0
        let ok = await Retry.run(waits: [.seconds(2), .seconds(4)], sleep: { _ in throw CancellationError() }) {
            tries += 1
            return false
        }
        #expect(!ok)
        #expect(tries == 1, "after a cancelled wait nothing is tried again")
    }

    @Test func aCancelledTaskTriesNothing() async {
        let task = Task { () -> Int in
            withUnsafeCurrentTask { $0?.cancel() }
            var tries = 0
            _ = await Retry.run(waits: [.seconds(2)], sleep: { _ in }) {
                tries += 1
                return false
            }
            return tries
        }
        #expect(await task.value == 0, "a cancelled task never starts a try")
    }
}
