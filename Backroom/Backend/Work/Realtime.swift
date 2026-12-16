import os
import Synchronization

final class RealtimeValue<Value: Sendable>: Sendable {
    private let stamp = Atomic<UInt64>(1)
    private let box: OSAllocatedUnfairLock<Value>

    init(_ value: Value) {
        box = OSAllocatedUnfairLock(initialState: value)
    }

    func set(_ value: Value) {
        box.withLock { $0 = value }
        stamp.add(1, ordering: .releasing)
    }

    var current: Value {
        box.withLock { $0 }
    }

    func newer(than seen: UInt64) -> (value: Value, stamp: UInt64)? {
        let now = stamp.load(ordering: .acquiring)
        guard now != seen, let value = box.withLockIfAvailable({ $0 }) else { return nil }
        return (value, now)
    }
}

final class RealtimeSlot<State>: @unchecked Sendable {
    let number: Int
    fileprivate let taken = Atomic<Bool>(false)
    var state: State?

    fileprivate init(number: Int) {
        self.number = number
    }
}

final class RealtimeSlots<State>: @unchecked Sendable {
    private let slots: [RealtimeSlot<State>]

    init(count: Int) {
        slots = (1...max(count, 1)).map { RealtimeSlot(number: $0) }
    }

    func take() -> RealtimeSlot<State>? {
        slots.first { $0.taken.compareExchange(expected: false, desired: true, ordering: .acquiringAndReleasing).exchanged }
    }

    func slot(_ number: Int) -> RealtimeSlot<State>? {
        guard number >= 1, number <= slots.count else { return nil }
        let slot = slots[number - 1]
        return slot.taken.load(ordering: .acquiring) ? slot : nil
    }

    func giveBack(_ number: Int) {
        guard let slot = slot(number) else { return }
        slot.state = nil
        slot.taken.store(false, ordering: .releasing)
    }
}
