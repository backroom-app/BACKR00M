import Foundation

/// One bounded key-value cache for the whole backend — the six hand-rolled
/// `cache + cacheOrder + cacheLimit` trios it replaces all had the same
/// shape and two shared defects:
///
/// 1. FIFO, not LRU: hits never refreshed position, so the hottest entry
///    (the song on repeat, the query being typed) was evicted first.
/// 2. Refresh-append: three of them appended to the order array on every
///    set — including overwrites of a key already present — so the order
///    array outgrew the dict and live entries were evicted early.
///
/// Reads touch (a hit becomes most-recent); writes touch too. Eviction
/// drops the least-recently-used key past `limit`. `limit` is per cache,
/// set at the call site from the old per-file bound (unchanged sizes).
struct LRUCache<Key: Hashable, Value> {
    private var values: [Key: Value] = [:]
    /// Oldest first. Only ever holds keys present in `values`.
    private var order: [Key] = []
    let limit: Int

    init(limit: Int) {
        self.limit = max(1, limit)
    }

    var count: Int { values.count }
    var isEmpty: Bool { values.isEmpty }

    /// Hit test + value, promoting the key to most-recent.
    mutating func value(for key: Key) -> Value? {
        guard let value = values[key] else { return nil }
        touch(key)
        return value
    }

    /// Hit test without disturbing recency — for scans over many keys
    /// (missing-set filters) where touching each would churn the order.
    func peek(_ key: Key) -> Value? {
        values[key]
    }

    /// Presence test that stays correct for Optional values: a cached miss
    /// IS present (`values[key] == nil` cannot tell the two apart — the
    /// `[String: T?]` trap). Backs the negative-caching call sites.
    func contains(_ key: Key) -> Bool {
        values.index(forKey: key) != nil
    }

    mutating func set(_ value: Value, for key: Key) {
        if values[key] == nil {
            order.append(key)
            while order.count > limit, let oldest = order.first {
                order.removeFirst()
                values.removeValue(forKey: oldest)
            }
        } else {
            touch(key)
        }
        values[key] = value
    }

    mutating func removeValue(forKey key: Key) {
        values.removeValue(forKey: key)
        order.removeAll { $0 == key }
    }

    mutating func removeAll() {
        values.removeAll()
        order.removeAll()
    }

    private mutating func touch(_ key: Key) {
        order.removeAll { $0 == key }
        order.append(key)
    }
}
