import Testing
@testable import BackroomCore

struct LRUCacheTests {
    @Test func leastRecentGoesFirst() {
        var cache = LRUCache<String, Int>(limit: 2)
        cache.set(1, for: "a")
        cache.set(2, for: "b")
        _ = cache.value(for: "a")
        cache.set(3, for: "c")
        #expect(cache.peek("a") == 1, "a value just read stays when the cache is full")
        #expect(cache.peek("b") == nil, "the value read longest ago goes when the cache is full")
        #expect(cache.count == 2, "the cache never holds more than its limit")
    }

    @Test func oldestAddedGoesFirst() {
        var cache = LRUCache<String, Int>(limit: 2, eviction: .oldestAdded)
        cache.set(1, for: "a")
        cache.set(2, for: "b")
        _ = cache.value(for: "a")
        cache.set(1, for: "a")
        cache.set(3, for: "c")
        #expect(cache.peek("a") == nil, "a first-in cache drops the oldest added, read or written again or not")
        #expect(cache.peek("b") == 2 && cache.peek("c") == 3, "a first-in cache keeps the newer values")
    }

    @Test func everythingGoesWhenFull() {
        var cache = LRUCache<String, Int>(limit: 2, eviction: .everything)
        cache.set(1, for: "a")
        cache.set(2, for: "b")
        cache.set(2, for: "b")
        #expect(cache.count == 2, "writing a held key again never empties the cache")
        cache.set(3, for: "c")
        #expect(cache.count == 1 && cache.peek("c") == 3, "a clear-when-full cache drops everything but the new value")
    }

    @Test func costLimit() {
        var cache = LRUCache<String, Int>(limit: 100, costLimit: 10)
        cache.set(1, for: "a", cost: 4)
        cache.set(2, for: "b", cost: 4)
        #expect(cache.totalCost == 8, "the cost of what is held is counted")
        cache.set(3, for: "c", cost: 4)
        #expect(cache.peek("a") == nil && cache.totalCost == 8, "the cache drops values until it is within its cost")
        cache.set(9, for: "big", cost: 11)
        #expect(cache.peek("big") == nil, "a value costing more than the whole limit is not kept")
        #expect(cache.totalCost <= 10, "the cost never stays over its limit")
        cache.set(4, for: "c", cost: 1)
        #expect(cache.totalCost == cache.keys.reduce(0) { total, key in total + (key == "c" ? 1 : 4) },
                "writing a key again counts only its new cost")
        cache.removeAll(where: { key, _ in key == "c" })
        #expect(cache.peek("c") == nil && cache.totalCost == cache.count * 4, "a removed value gives back its cost")
        cache.removeAll()
        #expect(cache.count == 0 && cache.totalCost == 0, "an emptied cache costs nothing")
    }

    @Test func rewriteCountsOnlyTheNewCost() {
        var cache = LRUCache<String, Int>(limit: 100, costLimit: 10)
        cache.set(1, for: "a", cost: 4)
        cache.set(2, for: "a", cost: 4)
        #expect(cache.totalCost == 4, "writing a held key again counts only its new cost")
        cache.set(3, for: "b", cost: 4)
        #expect(cache.peek("a") == 2 && cache.peek("b") == 3, "a rewritten key never pushes the cache over its cost early")
        #expect(cache.totalCost == 8, "the cost is the sum of what is held")
        cache.set(4, for: "c", cost: 4)
        #expect(cache.peek("a") == nil && cache.count == 2, "the cache still drops the oldest once it really is over its cost")
    }

    @Test func setTellsWhichKeysWereEvicted() {
        var cache = LRUCache<String, Int>(limit: 2)
        let first = cache.set(1, for: "a")
        #expect(first.isEmpty, "a write that fits evicts nothing")
        cache.set(2, for: "b")
        let over = cache.set(3, for: "c")
        #expect(over == ["a"], "a write past the limit names the key it evicted")
        let again = cache.set(4, for: "c")
        #expect(again.isEmpty, "rewriting a held key evicts nothing")
    }

    @Test func setNamesEveryEvictedKeyByCost() {
        var cache = LRUCache<String, Int>(limit: 100, costLimit: 10)
        cache.set(1, for: "a", cost: 4)
        cache.set(2, for: "b", cost: 4)
        let room = cache.set(3, for: "c", cost: 9)
        #expect(Set(room) == ["a", "b"], "every key dropped to make room is named")
        let big = cache.set(9, for: "big", cost: 11)
        #expect(big == ["c", "big"], "a value over the whole limit is named as evicted too")
    }

    @Test func clearWhenFullNamesEverythingItDropped() {
        var cache = LRUCache<String, Int>(limit: 2, eviction: .everything)
        cache.set(1, for: "a")
        cache.set(2, for: "b")
        let dropped = cache.set(3, for: "c")
        #expect(Set(dropped) == ["a", "b"], "a clear-when-full cache names every key it dropped, not the new one")
    }

    @Test func removalsTellWhatLeft() {
        var cache = LRUCache<String, Int>(limit: 10)
        cache.set(1, for: "a")
        cache.set(2, for: "b")
        let held = cache.removeValue(forKey: "a")
        #expect(held, "removing a held key says it left")
        let missing = cache.removeValue(forKey: "a")
        #expect(!missing, "removing a missing key says nothing left")
        let filtered = cache.removeAll(where: { key, _ in key == "b" })
        #expect(filtered == ["b"], "a filtered removal names the keys it removed")
    }
}
