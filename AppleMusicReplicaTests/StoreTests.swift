import XCTest
@testable import Backroom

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
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        addTeardownBlock {
            Work.io.flushBlocking()
            try? FileManager.default.removeItem(at: folder)
        }
        return folder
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
        await Work.io.flush()
        let reader = makeStore(directory)
        XCTAssertNil(reader.cached("k").value)
        XCTAssertEqual(writer.cached("k").value, 5)
    }

    func testSavedValueSurvivesRelaunch() async throws {
        let directory = scratch()
        let writer = makeStore(directory)
        writer.put(7, for: "k")
        writer.put(8, for: "k")
        await Work.io.flush()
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
        await Work.io.flush()
        let reader = makeStore(directory, version: 2)
        let value = try await reader.value("k") { _ in 9 }
        XCTAssertEqual(value, 9)
    }

    private struct Broken: Error {}

    private final class Shown {
        var values: [Int] = []
    }

    private func staleStore(_ directory: URL) -> Store<String, Int> {
        Store(StorePolicy(name: "StoreTests", version: 1, memoryLimit: 4, isFresh: { _, _ in false }),
              directory: directory)
    }

    func testValueNotWorthSavingStaysOffDisk() async throws {
        let directory = scratch()
        let writer = Store<String, Int>(StorePolicy(name: "StoreTests", version: 1, memoryLimit: 4,
                                                    isFresh: { _, age in age < 60 }, shouldSave: { _ in false }),
                                        directory: directory)
        writer.put(4, for: "k")
        await Work.io.flush()
        let value = try await makeStore(directory).value("k") { _ in 9 }
        XCTAssertEqual(value, 9)
    }

    func testInvalidateRemovesTheSavedCopy() async throws {
        let directory = scratch()
        let writer = makeStore(directory)
        writer.put(7, for: "k")
        await Work.io.flush()
        writer.invalidate("k")
        await Work.io.flush()
        let value = try await makeStore(directory).value("k") { _ in 9 }
        XCTAssertEqual(value, 9)
    }

    func testOldSavedValueShowsWhileTheLoaderRuns() async throws {
        let directory = scratch()
        let writer = staleStore(directory)
        writer.put(3, for: "k")
        await Work.io.flush()
        let shown = Shown()
        let value = try await staleStore(directory).value("k", onUpdate: { shown.values.append($0) }) { _ in 4 }
        XCTAssertEqual(value, 4)
        XCTAssertEqual(shown.values, [3])
    }

    func testFailedLoadIsForgotten() async throws {
        let store = makeStore(scratch())
        do {
            _ = try await store.value("k") { _ in throw Broken() }
            XCTFail("the load should throw")
        } catch {}
        XCTAssertFalse(store.isLoading("k"))
        let value = try await store.value("k") { _ in 2 }
        XCTAssertEqual(value, 2)
    }

    func testLookupValue() {
        XCTAssertEqual(StoreLookup<Int>.fresh(1).value, 1)
        XCTAssertEqual(StoreLookup<Int>.stale(2).value, 2)
        XCTAssertNil(StoreLookup<Int>.notReady.value)
    }

    func testDiskNamesAreUniqueAndShort() {
        XCTAssertNotEqual("Queen/A.b".fileName, "Queen.A/b".fileName)
        let long = "local./var/mobile/Containers/Data/Application/" + String(repeating: "Ólafur Arnalds ", count: 40)
        XCTAssertLessThanOrEqual((long.fileName + ".json").utf8.count, 255)
    }

    func testClearedKeyStartsANewLoadAndTheOlderLoadDoesNotComeBack() async throws {
        let store = makeStore(scratch())
        let started = AsyncStream.makeStream(of: Void.self)
        let gate = AsyncStream.makeStream(of: Void.self)
        let old = Task {
            try await store.value("k") { _ in
                started.continuation.yield()
                for await _ in gate.stream {}
                return 1
            }
        }
        for await _ in started.stream { break }
        store.invalidate("k")
        let fresh = Task { try await store.value("k") { _ in 2 } }
        gate.continuation.finish()
        _ = try await old.value
        let freshValue = try await fresh.value
        XCTAssertEqual(freshValue, 2)
        XCTAssertEqual(store.cached("k").value, 2)
    }

    func testPutDuringALoadIsNotOverwrittenByThatLoad() async throws {
        let store = makeStore(scratch())
        let started = AsyncStream.makeStream(of: Void.self)
        let gate = AsyncStream.makeStream(of: Void.self)
        let load = Task {
            try await store.value("k") { _ in
                started.continuation.yield()
                for await _ in gate.stream {}
                return 1
            }
        }
        for await _ in started.stream { break }
        store.put(5, for: "k")
        gate.continuation.finish()
        _ = try await load.value
        XCTAssertEqual(store.cached("k").value, 5)
    }

    func testFailedRefreshGivesTheOlderCopy() async throws {
        let store = staleStore(scratch())
        store.put(3, for: "k")
        var answer: Int?
        do {
            answer = try await store.value("k") { _ in throw Broken() }
        } catch {
            answer = nil
        }
        XCTAssertEqual(answer, 3)
    }

    func testGoneAnswerIsNotCoveredByTheOlderCopy() async throws {
        let store = staleStore(scratch())
        store.put(3, for: "k")
        do {
            _ = try await store.value("k") { _ in throw StoreGone() }
            XCTFail("a gone answer should throw")
        } catch {
            XCTAssertTrue(error is StoreGone)
        }
    }

    func testMemoryOnlyStoreNeverReadsTheDisk() async throws {
        let directory = scratch()
        let writer = makeStore(directory)
        writer.put(7, for: "k")
        await Work.io.flush()
        let reader = Store<String, Int>(StorePolicy(name: "StoreTests", version: 1, memoryLimit: 4,
                                                    isFresh: { _, age in age < 60 }, persistence: .memory),
                                        directory: directory)
        let value = try await reader.value("k") { _ in 9 }
        XCTAssertEqual(value, 9)
    }

    func testRestoreReadsTheSavedCopyWithoutStartingALoad() async {
        let directory = scratch()
        let writer = makeStore(directory)
        writer.put(7, for: "k")
        await Work.io.flush()
        let reader = makeStore(directory)
        let restored = await reader.restore("k")
        XCTAssertEqual(restored, 7)
        XCTAssertEqual(reader.cached("k").value, 7)
        let missing = await reader.restore("missing")
        XCTAssertNil(missing)
        XCTAssertFalse(reader.isLoading("missing"))
    }

    func testAnswerFromDiskCountsAsAHitAndNotAMiss() async throws {
        let name = "StoreCount\(UUID().uuidString.prefix(8))"
        let directory = scratch()
        let policy = StorePolicy<Int>(name: name, version: 1, memoryLimit: 4, isFresh: { _, age in age < 60 })
        let writer = Store<String, Int>(policy, directory: directory)
        writer.put(7, for: "k")
        await Work.io.flush()
        let reader = Store<String, Int>(policy, directory: directory)
        let value = try await reader.value("k") { _ in 0 }
        let rows = CacheBook.rows.filter { $0.name == name }
        XCTAssertEqual(value, 7)
        XCTAssertEqual(rows.map(\.hits).reduce(0, +), 1)
        XCTAssertEqual(rows.map(\.misses).reduce(0, +), 0)
        withExtendedLifetime((writer, reader)) {}
    }

    func testSavedFilesPastTheAgeLimitAreSweptWhenTheCacheStarts() async throws {
        let directory = scratch()
        let files = FileManager.default
        try files.createDirectory(at: directory, withIntermediateDirectories: true)
        let old = directory.appendingPathComponent("old.json")
        let recent = directory.appendingPathComponent("recent.json")
        try Data("{}".utf8).write(to: old)
        try Data("{}".utf8).write(to: recent)
        try files.setAttributes([.modificationDate: Date(timeIntervalSinceNow: -40 * 24 * 60 * 60)], ofItemAtPath: old.path)
        let store = makeStore(directory)
        await Work.io.flush()
        XCTAssertFalse(files.fileExists(atPath: old.path))
        XCTAssertTrue(files.fileExists(atPath: recent.path))
        withExtendedLifetime(store) {}
    }

    func testAnswerSaysWhereItCameFrom() async throws {
        let directory = scratch()
        let writer = makeStore(directory)
        writer.put(7, for: "saved")
        await Work.io.flush()
        let store = makeStore(directory)
        let fromDisk = try await store.answer("saved") { _ in 0 }
        let fromMemory = try await store.answer("saved") { _ in 0 }
        let loaded = try await store.answer("new") { _ in 3 }
        XCTAssertEqual(fromDisk.value, 7)
        XCTAssertEqual(fromDisk.origin, .disk)
        XCTAssertEqual(fromMemory.origin, .memory)
        XCTAssertEqual(loaded.value, 3)
        XCTAssertEqual(loaded.origin, .loaded)
    }

    func testFailedLoadIsListedAsNoResult() async {
        let name = "StoreFail\(UUID().uuidString.prefix(8))"
        let store = Store<String, Int>(StorePolicy(name: name, version: 1, memoryLimit: 4, isFresh: { _, _ in true }),
                                       directory: scratch())
        do {
            _ = try await store.value("k") { _ in throw Broken() }
        } catch {}
        ActivityFeed.shared.refresh()
        let row = ActivityFeed.shared.recent.first { $0.title == "Loading \(name): k" }
        XCTAssertEqual(row?.detail, "No result")
    }
}
