import XCTest
@testable import Backroom

final class WorkTests: XCTestCase {
    private struct Boom: Error {}

    func testIOWritesRunInTheOrderTheyWereSent() {
        let log = Locked<[Int]>([])
        for n in 0..<200 {
            Work.io.write { log.withLock { $0.append(n) } }
        }
        Work.io.flushBlocking()
        XCTAssertEqual(log.current, Array(0..<200))
    }

    func testIOFlushWaitsForEarlierWrites() async {
        let done = Locked(false)
        Work.io.write {
            Thread.sleep(forTimeInterval: 0.1)
            done.set(true)
        }
        await Work.io.flush()
        XCTAssertTrue(done.current)
    }

    func testReadSeesEarlierWrites() async {
        let n = Locked(0)
        Work.io.write { n.set(7) }
        let v = await Work.io.read { n.current }
        XCTAssertEqual(v, 7)
    }

    func testIsCurrentIsTrueOnlyInsideTheLane() {
        let inside = Locked<Bool?>(nil)
        Work.io.write { inside.set(Work.io.isCurrent) }
        Work.io.flushBlocking()
        XCTAssertEqual(inside.current, true)
        XCTAssertFalse(Work.io.isCurrent)
    }

    func testFlushBlockingInsideTheLaneDoesNotDeadlock() {
        let finished = expectation(description: "write block returned")
        Work.io.write {
            Work.io.flushBlocking()
            finished.fulfill()
        }
        let result = XCTWaiter().wait(for: [finished], timeout: 2)
        XCTAssertEqual(result, .completed)
        guard result == .completed else { return }
        Work.io.flushBlocking()
    }

    func testLaterTaskSeesCancel() async {
        let started = Locked(false)
        let sawCancel = Locked(false)
        let task = Work.later {
            started.set(true)
            let deadline = Date().addingTimeInterval(1.5)
            while !Task.isCancelled && Date() < deadline { await Task.yield() }
            sawCancel.set(Task.isCancelled)
        }
        while !started.current { await Task.yield() }
        task.cancel()
        await task.value
        XCTAssertTrue(sawCancel.current)
    }

    func testLaterTaskIsNotCancelledUnlessAsked() async {
        let ran = Locked(false)
        let cancelled = Locked(true)
        let task = Work.later {
            cancelled.set(Task.isCancelled)
            ran.set(true)
        }
        await task.value
        XCTAssertTrue(ran.current)
        XCTAssertFalse(cancelled.current)
    }

    func testBackgroundReturnsTheValue() async {
        let value = await Work.background { () async -> Int in 6 * 7 }
        XCTAssertEqual(value, 42)
    }

    func testBackgroundThrowsTheBodysError() async {
        do {
            _ = try await Work.background { () async throws -> Int in throw Boom() }
            XCTFail("expected the error to come out")
        } catch {
            XCTAssertTrue(error is Boom)
        }
    }

    func testBackgroundReturnsTheThrowingBodysValue() async throws {
        let value = try await Work.background { () async throws -> String in "ok" }
        XCTAssertEqual(value, "ok")
    }
    func testDeadlineReturnsTheValueInTime() async throws {
        let value = try await Work.deadline(.seconds(5)) { 42 }
        XCTAssertEqual(value, 42)
    }

    func testDeadlineThrowsWhenTheBodyIsTooSlow() async {
        do {
            _ = try await Work.deadline(.milliseconds(50)) { () async throws -> Int in
                try await Task.sleep(for: .seconds(5))
                return 1
            }
            XCTFail("expected the deadline to pass")
        } catch {
            XCTAssertTrue(error is Work.DeadlinePassed)
        }
    }

    func testValueWithinGivesUpAtTheLimit() async {
        let slow = Task { () -> Int in
            try? await Task.sleep(for: .seconds(30))
            return 1
        }
        let started = ContinuousClock.now
        let value = await Work.value(of: slow, within: .milliseconds(50))
        XCTAssertNil(value)
        XCTAssertLessThan(ContinuousClock.now - started, .seconds(5))
        slow.cancel()
    }

    func testValueWithinReturnsAnAnswerThatLands() async {
        let quick = Task { 7 }
        let value = await Work.value(of: quick, within: .seconds(5))
        XCTAssertEqual(value, 7)
    }
}
