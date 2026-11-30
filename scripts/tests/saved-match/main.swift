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

struct Gone: Error, Equatable { let upload: String }
struct Offline: Error {}

@MainActor final class Source {
    var found: Result<String, Error> = .success("first upload")
    var dead: Set<String> = []
    var searches = 0
    func search() async throws -> String {
        searches += 1
        return try found.get()
    }
    func link(_ upload: String) async throws -> String {
        if dead.contains(upload) { throw Gone(upload: upload) }
        return "link to \(upload)"
    }
}

@MainActor struct Song {
    let store: Store<String, String>
    let matches: SavedMatches<String>
    let source = Source()

    init(_ folder: URL, _ name: String) {
        store = Store(StorePolicy(name: name, version: 1, memoryLimit: 10, isFresh: { _, _ in true }),
                      directory: folder.appendingPathComponent(name))
        matches = SavedMatches(store, same: ==)
    }

    func play() async -> Result<String, Error> {
        let source = source
        do {
            return .success(try await matches.play("song", search: { try await source.search() },
                                                   use: { try await source.link($0) }))
        } catch {
            return .failure(error)
        }
    }

    var kept: String? { store.peek("song").value }
}

extension Result where Success == String, Failure == Error {
    var link: String? { try? get() }
    var gone: String? {
        if case .failure(let error) = self { (error as? Gone)?.upload } else { nil }
    }
}

@MainActor func run() async {
    let folder = URL(fileURLWithPath: CommandLine.arguments[1])

    let replaced = Song(folder, "replaced")
    var answer = await replaced.play()
    check(answer.link == "link to first upload" && replaced.kept == "first upload", "a new match plays and is saved")
    answer = await replaced.play()
    check(replaced.source.searches == 1, "a saved match that works is not searched again")
    replaced.source.dead = ["first upload"]
    replaced.source.found = .success("second upload")
    answer = await replaced.play()
    check(answer.link == "link to second upload", "a dead saved match is searched again and the new one plays")
    check(replaced.kept == "second upload", "the working match replaces the dead one")

    let same = Song(folder, "same")
    _ = await same.play()
    same.source.dead = ["first upload"]
    answer = await same.play()
    check(answer.gone == "first upload" && same.kept == "first upload", "finding the same upload keeps it and shows the failure")
    check(same.source.searches == 2, "a dead match is searched for once per play")

    let offline = Song(folder, "offline")
    _ = await offline.play()
    offline.source.dead = ["first upload"]
    offline.source.found = .failure(Offline())
    answer = await offline.play()
    check(answer.gone == "first upload" && offline.kept == "first upload", "a failed search loses nothing")

    let bothDead = Song(folder, "both-dead")
    _ = await bothDead.play()
    bothDead.source.dead = ["first upload", "second upload"]
    bothDead.source.found = .success("second upload")
    answer = await bothDead.play()
    check(bothDead.kept == "first upload" && answer.link == nil, "a new match that fails too is not saved")

    let brandNew = Song(folder, "brand-new")
    brandNew.source.dead = ["first upload"]
    answer = await brandNew.play()
    check(brandNew.source.searches == 1 && answer.gone == "first upload", "a match found just now is not searched twice")

    let stopped = Song(folder, "stopped")
    _ = await stopped.play()
    let cancelled: String? = try? await stopped.matches.play("song", search: { try await stopped.source.search() },
                                                            use: { _ -> String in throw CancellationError() })
    check(cancelled == nil && stopped.source.searches == 1, "a cancelled play is not a dead match")

    let diedPlaying = Song(folder, "died-playing")
    _ = await diedPlaying.play()
    diedPlaying.matches.doubt("song")
    diedPlaying.source.found = .success("second upload")
    answer = await diedPlaying.play()
    check(answer.link == "link to second upload" && diedPlaying.kept == "second upload",
          "after the audio died, the next play takes the source's new match")
    answer = await diedPlaying.play()
    check(diedPlaying.source.searches == 2, "the doubt is checked once")

    let blip = Song(folder, "blip")
    _ = await blip.play()
    blip.matches.doubt("song")
    blip.source.found = .failure(Offline())
    answer = await blip.play()
    check(answer.link == "link to first upload" && blip.kept == "first upload", "after the audio died, the saved match still plays when searching fails")

    exit(failures == 0 ? 0 : 1)
}

Task { @MainActor in await run() }
RunLoop.main.run()
