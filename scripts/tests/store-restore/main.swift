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

await run()
if failures > 0 { exit(1) }
print("store restore: ok")
