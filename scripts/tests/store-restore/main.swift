import Foundation

final class ReadGate: @unchecked Sendable {
    private let lock = NSLock()
    private var holding = false
    let reading = DispatchSemaphore(value: 0)
    let resume = DispatchSemaphore(value: 0)

    func holdNextRead() {
        lock.lock()
        holding = true
        lock.unlock()
    }

    func pass() {
        lock.lock()
        let held = holding
        holding = false
        lock.unlock()
        guard held else { return }
        reading.signal()
        resume.wait()
    }
}

enum Reads {
    static let gate = ReadGate()
}

struct Quality: Codable, Sendable, Equatable {
    let label: String

    init(_ label: String) {
        self.label = label
    }

    init(from decoder: Decoder) throws {
        label = try decoder.singleValueContainer().decode(String.self)
        Reads.gate.pass()
    }

    func encode(to encoder: Encoder) throws {
        var box = encoder.singleValueContainer()
        try box.encode(label)
    }
}

var failures = 0
@MainActor func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

@MainActor func isNotSaved(_ answer: StoreRestore<Quality>) -> Bool {
    if case .notSaved = answer { return true }
    return false
}

func readStarted() async {
    await withCheckedContinuation { (done: CheckedContinuation<Void, Never>) in
        Thread.detachNewThread {
            Reads.gate.reading.wait()
            done.resume()
        }
    }
}

@MainActor func run() async {
    let folder = URL(fileURLWithPath: CommandLine.arguments[1])
    let policy = StorePolicy<Quality>(name: "StoreRestoreTest", version: 1, memoryLimit: 10,
                                      isFresh: { _, _ in true }, discardAfter: .infinity)
    let writer = Store<String, Quality>(policy, directory: folder)
    writer.put(Quality("Lossless"), for: "saved")
    writer.put(Quality("MP3"), for: "other")
    await Work.io.flush()

    let reader = Store<String, Quality>(policy, directory: folder)
    check(isNotSaved(await reader.restoring("never")), "a key the disk has no file for is reported as not saved")
    check(await reader.restore("never") == nil, "restore still gives nothing for a key that was never saved")
    let found = await reader.restoring("saved")
    check(found.value == Quality("Lossless") && !isNotSaved(found), "a saved entry is read back from disk")
    check(reader.peek("saved").value == Quality("Lossless"), "a read entry stays in memory")
    check(await reader.restoring("saved").value == Quality("Lossless"), "an entry already in memory is answered from memory")

    let racing = Store<String, Quality>(policy, directory: folder)
    Reads.gate.holdNextRead()
    let pending = Task { await racing.restoring("saved") }
    await readStarted()
    racing.invalidate("other")
    Reads.gate.resume.signal()
    let dropped = await pending.value
    check(dropped.value == nil, "a read that another key's clear overtook is not kept")
    check(!isNotSaved(dropped), "a read dropped because another key was cleared meanwhile is not reported as not saved")
    check(await racing.restoring("saved").value == Quality("Lossless"), "the next restore after a dropped read finds the saved entry")
    check(isNotSaved(await racing.restoring("other")), "the cleared key is not saved any more")
}

final class DropLog: @unchecked Sendable {
    private let lock = NSLock()
    private var keys: [String] = []
    private var unlockedEveryTime = true
    var shelf: Shelf<String, Int>?

    func add(_ key: String) {
        let read = DispatchSemaphore(value: 0)
        let shelf = shelf
        Thread.detachNewThread {
            _ = shelf?.count
            read.signal()
        }
        let free = read.wait(timeout: .now() + 2) == .success
        lock.lock()
        keys.append(key)
        if !free { unlockedEveryTime = false }
        lock.unlock()
    }

    func take() -> [String] {
        lock.lock()
        defer { keys = []; lock.unlock() }
        return keys.sorted()
    }

    var ranOutsideTheLock: Bool {
        lock.lock()
        defer { lock.unlock() }
        return unlockedEveryTime
    }
}

@MainActor func shelfDrops() {
    let log = DropLog()
    let shelf = Shelf<String, Int>("ShelfDropTest", limit: 2, dropped: { log.add($0) })
    log.shelf = shelf
    shelf.put(1, for: "a")
    shelf.put(2, for: "b")
    check(log.take().isEmpty, "a shelf with room drops nothing")
    shelf.put(3, for: "c")
    check(log.take() == ["a"], "a shelf tells which key its limit evicted")
    shelf.update("d") { _ in 4 }
    check(log.take() == ["b"], "a shelf tells which key an update evicted")
    shelf.remove("c")
    check(log.take() == ["c"], "a shelf tells which key was removed")
    shelf.remove("c")
    check(log.take().isEmpty, "removing a key the shelf does not hold tells nothing")
    shelf.put(5, for: "e")
    shelf.removeAll(where: { key, _ in key == "e" })
    check(log.take() == ["e"], "a shelf tells which keys a filtered removal took")
    shelf.put(6, for: "f")
    shelf.removeAll()
    check(log.take() == ["d", "f"], "a shelf tells every key it held when emptied")
    check(log.ranOutsideTheLock, "the shelf tells what left after letting go of its lock")
    let costly = Shelf<String, Int>("ShelfCostDropTest", limit: 10, costLimit: 10, dropped: { log.add($0) })
    costly.put(1, for: "small", cost: 4)
    costly.put(2, for: "huge", cost: 11)
    check(log.take() == ["huge", "small"], "a shelf tells when a value over its whole cost limit is not kept, and what it dropped for it")
}

await run()
shelfDrops()
if failures > 0 { exit(1) }
print("store restore: ok")
