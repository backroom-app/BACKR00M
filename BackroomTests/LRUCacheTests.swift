import XCTest
@testable import Backroom

final class LRUCacheTests: XCTestCase {
    private struct Probe: Hashable {
        nonisolated(unsafe) static var compared = 0
        let id: Int
        static func == (a: Probe, b: Probe) -> Bool {
            compared += 1
            return a.id == b.id
        }
        func hash(into hasher: inout Hasher) { hasher.combine(id) }
    }

    func testEvictsLeastRecentlyUsed() {
        var cache = LRUCache<String, Int>(limit: 2)
        cache.set(1, for: "a")
        cache.set(2, for: "b")
        _ = cache.value(for: "a")
        cache.set(3, for: "c")
        XCTAssertNil(cache.peek("b"))
        XCTAssertEqual(cache.peek("a"), 1)
        XCTAssertEqual(cache.peek("c"), 3)
        XCTAssertEqual(cache.count, 2)
    }

    func testPeekDoesNotPromote() {
        var cache = LRUCache<String, Int>(limit: 2)
        cache.set(1, for: "a")
        cache.set(2, for: "b")
        _ = cache.peek("a")
        cache.set(3, for: "c")
        XCTAssertNil(cache.peek("a"))
        XCTAssertEqual(cache.peek("b"), 2)
    }

    func testOverwritePromotes() {
        var cache = LRUCache<String, Int>(limit: 2)
        cache.set(1, for: "a")
        cache.set(2, for: "b")
        cache.set(9, for: "a")
        cache.set(3, for: "c")
        XCTAssertNil(cache.peek("b"))
        XCTAssertEqual(cache.peek("a"), 9)
    }

    func testRepeatedOverwriteNeverEvicts() {
        var cache = LRUCache<String, Int>(limit: 2)
        cache.set(1, for: "a")
        cache.set(2, for: "a")
        cache.set(3, for: "a")
        cache.set(4, for: "b")
        XCTAssertEqual(cache.count, 2)
        XCTAssertEqual(cache.peek("a"), 3)
        XCTAssertEqual(cache.peek("b"), 4)
    }

    func testRemovalFreesASlot() {
        var cache = LRUCache<String, Int>(limit: 2)
        cache.set(1, for: "a")
        cache.set(2, for: "b")
        cache.removeValue(forKey: "a")
        cache.set(3, for: "c")
        XCTAssertEqual(cache.peek("b"), 2)
        XCTAssertEqual(cache.peek("c"), 3)
        XCTAssertEqual(cache.count, 2)
    }

    func testLimitZeroActsAsOne() {
        var cache = LRUCache<String, Int>(limit: 0)
        cache.set(1, for: "a")
        cache.set(2, for: "b")
        XCTAssertEqual(cache.count, 1)
        XCTAssertNil(cache.peek("a"))
        XCTAssertEqual(cache.peek("b"), 2)
    }

    func testCachedNilIsAnEntry() {
        var cache = LRUCache<String, Int?>(limit: 2)
        cache.set(nil, for: "a")
        cache.set(1, for: "b")
        cache.set(nil, for: "a")
        cache.set(2, for: "c")
        XCTAssertNil(cache.peek("b"))
        XCTAssertEqual(cache.peek("a"), .some(.none))
        XCTAssertEqual(cache.count, 2)
    }

    func testThousandHitsDoNotCompareEveryKey() {
        var cache = LRUCache<Probe, Int>(limit: 1000)
        for i in 0..<1000 { cache.set(i, for: Probe(id: i)) }
        Probe.compared = 0
        for i in 0..<1000 { _ = cache.value(for: Probe(id: i)) }
        XCTAssertLessThan(Probe.compared, 20_000)
    }
}
