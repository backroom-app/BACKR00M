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

@MainActor final class Site {
    var asked = 0
    var answer: Result<Lyrics?, Error> = .failure(LyricsUnreachable())
    func fetch() async throws -> Lyrics? {
        asked += 1
        return try answer.get()
    }
}

struct Down: Error {}

@MainActor func run() async {
    let folder = URL(fileURLWithPath: CommandLine.arguments[1])
    func store(_ name: String, keptFor: TimeInterval = 30 * 60) -> Store<String, Lyrics?> {
        Store(LyricLookup.policy(nothingKeptFor: keptFor), directory: folder.appendingPathComponent(name))
    }
    let words = Lyrics(lines: [LyricLine(time: 1, text: "good words")], source: "LRCLIB")
    let pick = Lyrics(lines: [LyricLine(time: nil, text: "my pick")], source: "Attached")

    let sources = ["down", "empty"]
    let allFailedOrEmpty: [String]? = try? await LyricLookup.rows(from: sources) { source in
        if source == "down" { throw Down() }
        return []
    }
    check(allFailedOrEmpty == nil, "one source failing and the rest empty counts as could not load")
    let empty: [String]? = try? await LyricLookup.rows(from: sources) { _ in [] }
    check(empty == [], "every source answering with nothing is an answer")
    let some: [String]? = try? await LyricLookup.rows(from: sources) { source in
        if source == "down" { throw Down() }
        return ["row"]
    }
    check(some == ["row"], "lyrics from another source win over a failed one")
    do {
        _ = try await LyricLookup.rows(from: sources) { _ -> [String] in throw CancellationError() }
        check(false, "a cancelled lookup is not an answer")
    } catch {
        check(error.isCancellation, "a cancelled lookup stays cancelled")
    }

    let failing = store("failing")
    let site = Site()
    let first = await LyricLookup.outcome("song", in: failing, label: "song") { try await site.fetch() }
    check(first == .unreachable, "a failed lookup says could not load")
    check(failing.cached("song").value == nil, "a failed lookup is not remembered")
    site.answer = .success(words)
    let second = await LyricLookup.outcome("song", in: failing, label: "song") { try await site.fetch() }
    check(site.asked == 2, "the next open tries again")
    check(second == .found(words), "the retry shows the lyrics")
    _ = await LyricLookup.outcome("song", in: failing, label: "song") { try await site.fetch() }
    check(site.asked == 2, "found lyrics are remembered")

    let none = store("none")
    let quiet = Site()
    quiet.answer = .success(nil)
    let missing = await LyricLookup.outcome("song", in: none, label: "song") { try await quiet.fetch() }
    let again = await LyricLookup.outcome("song", in: none, label: "song") { try await quiet.fetch() }
    check(missing == .nothing && again == .nothing, "no site having the song says no lyrics")
    check(quiet.asked == 1, "no lyrics is remembered")

    let old = store("old", keptFor: 0)
    let later = Site()
    later.answer = .success(nil)
    _ = await LyricLookup.outcome("song", in: old, label: "song") { try await later.fetch() }
    later.answer = .failure(LyricsUnreachable())
    let expired = await LyricLookup.outcome("song", in: old, label: "song") { try await later.fetch() }
    check(expired == .unreachable, "a failed retry of an old no lyrics says could not load")
    check(old.cached("song").value == nil, "a failed retry forgets the old no lyrics")

    let chosen = store("chosen", keptFor: 0)
    _ = await LyricLookup.outcome("song", in: chosen, label: "song") { nil }
    _ = await LyricLookup.outcome("song", in: chosen, label: "song") {
        chosen.put(pick, for: "song")
        throw LyricsUnreachable()
    }
    check(chosen.cached("song").value == .some(pick), "lyrics picked during a failing lookup are kept")

    check((try? LyricLookup.synced(words, unreachable: true)) == .some(words), "synced lyrics that were found are used")
    check((try? LyricLookup.synced(nil, unreachable: false)) == .some(nil), "no synced lyrics anywhere is an answer")
    check((try? LyricLookup.synced(nil, unreachable: true)) == nil, "no synced lyrics while a site failed is not remembered")
}

await run()
if failures > 0 { print("\(failures) failed"); exit(1) }
print("ok: lyric retry")
