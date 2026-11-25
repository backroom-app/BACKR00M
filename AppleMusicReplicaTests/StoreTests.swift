import XCTest
@testable import AppleMusicReplica

@MainActor
final class StoreTests: XCTestCase {
    private final class Counter {
        var calls = 0
    }

    private func makeStore(_ directory: URL, version: Int = 1) -> Store<String, Int> {
        Store(StorePolicy(name: "StoreTests", version: version, memoryLimit: 4,
                          isFresh: { _, age in age < 60 }),
              directory: directory)
    }

    private func scratch() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    }

    func testConcurrentValueCallsShareOneLoad() async throws {
        let store = makeStore(scratch())
        let counter = Counter()
        let started = AsyncStream.makeStream(of: Void.self)
        let gate = AsyncStream.makeStream(of: Void.self)
        let first = Task {
            try await store.value("k") { load in
                counter.calls += 1
                load.publish(1)
                started.continuation.yield()
                for await _ in gate.stream {}
                return 10
            }
        }
        for await _ in started.stream { break }
        let second = try await store.value("k", onUpdate: { _ in gate.continuation.finish() }) { _ in
            counter.calls += 1
            gate.continuation.finish()
            return 20
        }
        let firstValue = try await first.value
        XCTAssertEqual(second, 10)
        XCTAssertEqual(firstValue, 10)
        XCTAssertEqual(counter.calls, 1)
    }

    func testCachedAnswersFromMemoryOnly() async {
        let directory = scratch()
        let writer = makeStore(directory)
        writer.put(5, for: "k")
        await writer.flush()
        let reader = makeStore(directory)
        XCTAssertNil(reader.cached("k").value)
        XCTAssertEqual(writer.cached("k").value, 5)
    }

    func testSavedValueSurvivesRelaunch() async throws {
        let directory = scratch()
        let writer = makeStore(directory)
        writer.put(7, for: "k")
        writer.put(8, for: "k")
        await writer.flush()
        let counter = Counter()
        let reader = makeStore(directory)
        let value = try await reader.value("k") { _ in
            counter.calls += 1
            return 0
        }
        XCTAssertEqual(value, 8)
        XCTAssertEqual(counter.calls, 0)
    }

    func testOtherVersionIsIgnored() async throws {
        let directory = scratch()
        let writer = makeStore(directory, version: 1)
        writer.put(7, for: "k")
        await writer.flush()
        let reader = makeStore(directory, version: 2)
        let value = try await reader.value("k") { _ in 9 }
        XCTAssertEqual(value, 9)
    }
}
