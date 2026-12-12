import Foundation

enum SavedFiles {
    static func report(_ log: String, _ message: String) {}
}

@MainActor final class ImageStore {
    static let shared = ImageStore()
    var row: CacheRow { CacheRow(name: "Images", entries: 0, hits: 0, misses: 0) }
}

var failures = 0
@MainActor func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

@MainActor final class Slow {
    private var waiting: CheckedContinuation<String, Never>?
    var isWaiting: Bool { waiting != nil }
    func answer() async -> String { await withCheckedContinuation { waiting = $0 } }
    func finish(_ words: String) { waiting?.resume(returning: words); waiting = nil }
}

@MainActor final class Pane {
    var turns = Newest()
    func ask(_ work: () async -> String) async -> String? {
        let ticket = turns.latest
        let answer = await work()
        return turns.holds(ticket) ? answer : nil
    }
}

@MainActor func run() async {
    let pane = Pane()
    let site = Slow()

    pane.turns.next()
    let same = Task { @MainActor in await pane.ask { await site.answer() } }
    while !site.isWaiting { await Task.yield() }
    site.finish("this song")
    let kept = await same.value
    check(kept == "this song", "an answer for the song still showing is used")

    let late = Task { @MainActor in await pane.ask { await site.answer() } }
    while !site.isWaiting { await Task.yield() }
    pane.turns.next()
    site.finish("previous song")
    let dropped = await late.value
    check(dropped == nil, "an answer that arrives after the song changed is thrown away")

    let after = Task { @MainActor in await pane.ask { await site.answer() } }
    while !site.isWaiting { await Task.yield() }
    site.finish("new song")
    let next = await after.value
    check(next == "new song", "asking again for the new song works")

    exit(failures == 0 ? 0 : 1)
}

Task { @MainActor in await run() }
RunLoop.main.run()
