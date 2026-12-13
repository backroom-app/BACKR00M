import Foundation
import Testing
@testable import BackroomCore

@MainActor
private final class Gate {
    var waits: [Duration] = []
    private var held: [CheckedContinuation<Void, Error>] = []

    func hold(_ length: Duration) async throws {
        waits.append(length)
        try await withCheckedThrowingContinuation { held.append($0) }
    }

    func open() {
        let waiting = held
        held = []
        waiting.forEach { $0.resume() }
    }
}

@MainActor
private final class Runs {
    var names: [String] = []
    func ran(_ name: String) { names.append(name) }
}

@MainActor
struct DebounceTests {
    private func settle() async {
        for _ in 0..<50 { await Task.yield() }
    }

    @Test func theBodyRunsOnlyAfterTheQuietPeriod() async {
        let gate = Gate()
        let runs = Runs()
        let debounce = Debounce(after: .milliseconds(200)) { try await gate.hold($0) }
        debounce.call { runs.ran("typed") }
        await settle()
        #expect(runs.names.isEmpty, "nothing runs while the quiet period is still going")
        #expect(gate.waits == [.milliseconds(200)], "the wait asked for is the whole quiet period")
        gate.open()
        await settle()
        #expect(runs.names == ["typed"], "once the quiet period ends the call runs")
    }

    @Test func theLastCallWins() async {
        let gate = Gate()
        let runs = Runs()
        let debounce = Debounce(after: .milliseconds(200)) { try await gate.hold($0) }
        debounce.call { runs.ran("k") }
        debounce.call { runs.ran("ka") }
        debounce.call { runs.ran("kan") }
        await settle()
        gate.open()
        await settle()
        #expect(runs.names == ["kan"], "calls overtaken by a newer one never run")
    }

    @Test func aCancelledCallDoesNothing() async {
        let gate = Gate()
        let runs = Runs()
        let debounce = Debounce(after: .seconds(1)) { try await gate.hold($0) }
        debounce.call { runs.ran("cancelled") }
        debounce.cancel()
        await settle()
        gate.open()
        await settle()
        #expect(runs.names.isEmpty, "a cancelled call never runs, even when its wait ends")
        debounce.call { runs.ran("later") }
        await settle()
        gate.open()
        await settle()
        #expect(runs.names == ["later"], "a call after the cancel still runs")
    }

    @Test func aNewCallStopsABodyStillRunning() async {
        let gate = Gate()
        let runs = Runs()
        let debounce = Debounce(after: .milliseconds(200)) { try await gate.hold($0) }
        var sawCancel = false
        debounce.call {
            debounce.call { runs.ran("second") }
            sawCancel = Task.isCancelled
            runs.ran("first")
        }
        await settle()
        gate.open()
        await settle()
        #expect(sawCancel, "the running body is told it was overtaken")
        #expect(runs.names == ["first"], "the newer call still waits its own quiet period")
        gate.open()
        await settle()
        #expect(runs.names == ["first", "second"])
    }
}
