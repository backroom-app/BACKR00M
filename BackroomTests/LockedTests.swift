import XCTest
@testable import Backroom

final class LockedTests: XCTestCase {
    private struct Boom: Error {}

    func testThousandConcurrentIncrementsAreAllCounted() {
        let counter = Locked(0)
        DispatchQueue.concurrentPerform(iterations: 1000) { _ in
            counter.withLock { $0 += 1 }
        }
        XCTAssertEqual(counter.current, 1000)
    }

    func testConcurrentAppendsKeepEveryItem() {
        let list = Locked<[Int]>([])
        DispatchQueue.concurrentPerform(iterations: 1000) { n in
            list.withLock { $0.append(n) }
        }
        XCTAssertEqual(list.current.sorted(), Array(0..<1000))
    }

    func testWithLockReturnsTheBodysResult() {
        let box = Locked(["a": 1])
        let count = box.withLock { value -> Int in
            value["b"] = 2
            return value.count
        }
        XCTAssertEqual(count, 2)
        XCTAssertEqual(box.current, ["a": 1, "b": 2])
    }

    func testSetReplacesTheValue() {
        let box = Locked("old")
        box.set("new")
        XCTAssertEqual(box.current, "new")
    }

    func testWithLockRethrowsAndUnlocks() {
        let box = Locked(1)
        XCTAssertThrowsError(try box.withLock { value -> Int in
            value = 5
            throw Boom()
        }) { XCTAssertTrue($0 is Boom) }
        XCTAssertEqual(box.current, 5)
        box.set(6)
        XCTAssertEqual(box.current, 6)
    }
}
