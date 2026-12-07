import Foundation

struct MediaItem: Codable, Sendable {
    var title: String
    var appleStoreID: String?
}

enum ITunesProvider {
    enum Endpoint { case lookup }
    static func results(_ endpoint: Endpoint, _ query: [String: String], what: String) async throws -> [[String: Any]] { [] }
    static func item(from entry: [String: Any]) -> MediaItem? {
        guard let id = entry["trackId"] as? Int else { return nil }
        return MediaItem(title: "Song \(id)", appleStoreID: String(id))
    }
}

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

@MainActor final class Gate {
    var open: CheckedContinuation<Void, Never>?
}

@MainActor func run() async {
    let folder = URL(fileURLWithPath: CommandLine.arguments[1])
    let store = Store<String, MediaItem?>(StorePolicy(name: "AppleStoreLookupTest", version: 1, memoryLimit: 10,
                                                      isFresh: { _, _ in true }), directory: folder)
    let gate = Gate()
    var asked: [[String]] = []
    let lookup = AppleStoreLookup(items: store) { ids in
        asked.append(ids)
        if asked.count == 1 {
            await withCheckedContinuation { gate.open = $0 }
            throw URLError(.timedOut)
        }
        if asked.count == 2 {
            gate.open?.resume()
            gate.open = nil
            for _ in 0..<2000 { await Task.yield() }
        }
        return ids.compactMap { Int($0) }.map { ["kind": "song", "trackId": $0] }
    }

    let first = Task { await lookup.rows(for: ["1"]) }
    while gate.open == nil { await Task.yield() }
    let second = await lookup.rows(for: ["2", "1"])
    _ = await first.value

    check(second.map(\.title).contains("Song 2"), "the second search gets its own song")
    let later = await lookup.rows(for: ["1"])
    check(later.map(\.title) == ["Song 1"], "a song whose shared lookup failed is asked again, not saved as missing")

    let savedFolder = folder.appendingPathComponent("saved", isDirectory: true)
    let disk = StoreDisk<String, MediaItem?>(directory: savedFolder, version: 1, discardAfter: 3600)
    for id in ["4", "5"] { disk.write(MediaItem(title: "Old \(id)", appleStoreID: id), key: id, savedAt: Date()) }
    let savedStore = Store<String, MediaItem?>(StorePolicy(name: "AppleStoreLookupSaved", version: 1, memoryLimit: 10,
                                                           isFresh: { _, _ in true }), directory: savedFolder)
    var batches: [[String]] = []
    let batched = AppleStoreLookup(items: savedStore) { ids in
        batches.append(ids)
        return ids.compactMap { Int($0) }.map { ["kind": "song", "trackId": $0] }
    }
    let three = await batched.rows(for: ["3", "4", "5"])
    check(batches == [["3", "4", "5"]], "three songs are asked in one lookup")
    check(three.map(\.title) == ["Song 3", "Song 4", "Song 5"],
          "songs the shared lookup already answered are each read from disk again instead of taken from the answer")
}

Task { @MainActor in
    await run()
    if failures > 0 { exit(1) }
    print("apple-store-lookup ok")
    exit(0)
}
dispatchMain()
