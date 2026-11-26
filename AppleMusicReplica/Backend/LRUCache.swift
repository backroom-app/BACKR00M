struct LRUCache<Key: Hashable, Value> {
    private struct Entry {
        var value: Value
        var used: UInt64
    }

    private var entries: [Key: Entry] = [:]
    private var clock: UInt64 = 0
    private let limit: Int

    init(limit: Int) {
        self.limit = max(1, limit)
    }

    var count: Int { entries.count }

    mutating func value(for key: Key) -> Value? {
        guard let index = entries.index(forKey: key) else { return nil }
        clock += 1
        entries.values[index].used = clock
        return entries.values[index].value
    }

    func peek(_ key: Key) -> Value? {
        entries[key]?.value
    }

    mutating func set(_ value: Value, for key: Key) {
        clock += 1
        entries[key] = Entry(value: value, used: clock)
        if entries.count > limit, let oldest = entries.min(by: { $0.value.used < $1.value.used })?.key {
            entries[oldest] = nil
        }
    }

    mutating func removeValue(forKey key: Key) {
        entries[key] = nil
    }
}
