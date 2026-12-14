struct LRUCache<Key: Hashable, Value> {
    enum Eviction: Sendable {
        case leastRecent
        case oldestAdded
        case everything
    }

    private typealias Entry = LRUEntry<Value>

    private var entries: [Key: Entry] = [:]
    private var clock: UInt64 = 0
    private let limit: Int
    private let costLimit: Int?
    private let eviction: Eviction
    private(set) var totalCost = 0

    init(limit: Int, costLimit: Int? = nil, eviction: Eviction = .leastRecent) {
        self.limit = max(1, limit)
        self.costLimit = costLimit.map { max(1, $0) }
        self.eviction = eviction
    }

    var count: Int { entries.count }

    var keys: [Key] { Array(entries.keys) }

    mutating func value(for key: Key) -> Value? {
        guard let index = entries.index(forKey: key) else { return nil }
        clock += 1
        entries.values[index].used = clock
        return entries.values[index].value
    }

    func peek(_ key: Key) -> Value? {
        entries[key]?.value
    }

    @discardableResult
    mutating func set(_ value: Value, for key: Key, cost: Int = 0) -> [Key] {
        clock += 1
        let cost = max(0, cost)
        let added = entries[key]?.added ?? clock
        totalCost += cost - (entries[key]?.cost ?? 0)
        entries[key] = Entry(value: value, used: clock, added: added, cost: cost)
        return trim(keeping: key)
    }

    @discardableResult
    mutating func removeValue(forKey key: Key) -> Bool {
        guard let gone = entries.removeValue(forKey: key) else { return false }
        totalCost -= gone.cost
        return true
    }

    mutating func removeAll() {
        entries = [:]
        totalCost = 0
    }

    @discardableResult
    mutating func removeAll(where shouldRemove: (Key, Value) -> Bool) -> [Key] {
        var removed: [Key] = []
        for (key, entry) in entries where shouldRemove(key, entry.value) {
            removeValue(forKey: key)
            removed.append(key)
        }
        return removed
    }

    private var isOver: Bool {
        entries.count > limit || costLimit.map { totalCost > $0 } == true
    }

    private mutating func trim(keeping newest: Key) -> [Key] {
        guard isOver else { return [] }
        var evicted: [Key] = []
        if eviction == .everything {
            let kept = entries[newest]
            evicted = keys.filter { $0 != newest }
            removeAll()
            if let kept, costLimit.map({ kept.cost <= $0 }) != false {
                entries[newest] = kept
                totalCost = kept.cost
            }
            return entries[newest] == nil ? evicted + [newest] : evicted
        }
        while isOver, entries.count > 1 {
            let order: (Entry) -> UInt64 = eviction == .leastRecent ? { $0.used } : { $0.added }
            guard let victim = entries.lazy.filter({ $0.key != newest }).min(by: { order($0.value) < order($1.value) })?.key
            else { break }
            removeValue(forKey: victim)
            evicted.append(victim)
        }
        if isOver { removeValue(forKey: newest) }
        return entries[newest] == nil ? evicted + [newest] : evicted
    }
}

extension LRUCache: Sendable where Key: Sendable, Value: Sendable {}

private struct LRUEntry<Value> {
    var value: Value
    var used: UInt64
    let added: UInt64
    let cost: Int
}

extension LRUEntry: Sendable where Value: Sendable {}
