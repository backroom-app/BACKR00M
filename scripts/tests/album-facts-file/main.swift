import Foundation

typealias Facts = AppleSearchSuggestions.AlbumFacts

let work = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let oldKey = "AMRAlbumFacts.v2"
var failures = 0
var round = 0

@MainActor func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

@MainActor func folder() -> URL {
    round += 1
    let root = work.appendingPathComponent("case\(round)", isDirectory: true)
    try? FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    return root
}

func settings(_ root: URL) -> FileDefaults {
    FileDefaults(url: root.appendingPathComponent("settings.json"), backupURL: root.appendingPathComponent("settings.backup.json"))
}

func factsFile(_ url: URL) -> SavedFile<AlbumFactsStore.Saved> {
    SavedFile(url: url, backupURL: url.appendingPathExtension("backup"), format: .json)
}

func onDisk(_ url: URL) -> AlbumFactsStore.Saved? {
    (try? Data(contentsOf: url)).flatMap { try? JSONDecoder().decode(AlbumFactsStore.Saved.self, from: $0) }
}

func settingsOnDisk(_ root: URL) -> [String: Any]? {
    (try? Data(contentsOf: root.appendingPathComponent("settings.json")))
        .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
}

let saved: AlbumFactsStore.Saved = [
    "red|taylor swift": Facts(headerLine: "Pop · 2012", notes: "Notes", artworkURL: "https://is1-ssl.mzstatic.com/a.jpg", artworkFile: "red.jpg"),
    "bully|ye": Facts(headerLine: nil, notes: nil, artworkURL: "https://is1-ssl.mzstatic.com/b.jpg", artworkFile: nil),
]
let blob = try! JSONEncoder().encode(saved)

do {
    let root = folder()
    let defaults = settings(root)
    defaults.set(blob, forKey: oldKey)
    defaults.set(true, forKey: "amr.other.setting")
    Work.io.flushBlocking()
    let url = root.appendingPathComponent("Album Facts.json")
    let file = factsFile(url)
    AlbumFactsStore.moveFromSettings(file: file, defaults: defaults)
    check(file.value?["red|taylor swift"]?.artworkFile == "red.jpg", "the moved facts are there at once, cover file included")
    check(file.value?.count == 2, "every album's facts move")
    Work.io.flushBlocking()
    check(onDisk(url)?["red|taylor swift"]?.notes == "Notes", "the facts are saved in their own file")
    check(defaults.data(forKey: oldKey) == nil, "once the file is saved the old settings key is removed")
    check(settingsOnDisk(root)?[oldKey] == nil, "settings.json on disk no longer carries the facts")
    check(settingsOnDisk(root)?["amr.other.setting"] as? Bool == true, "other settings stay")
    AlbumFactsStore.moveFromSettings(file: factsFile(url), defaults: defaults)
    Work.io.flushBlocking()
    check(onDisk(url)?.count == 2, "a second launch moves nothing again")
}

do {
    let root = folder()
    let defaults = settings(root)
    defaults.set(blob, forKey: oldKey)
    let blocker = root.appendingPathComponent("blocker")
    try? Data("x".utf8).write(to: blocker)
    let file = factsFile(blocker.appendingPathComponent("Album Facts.json"))
    AlbumFactsStore.moveFromSettings(file: file, defaults: defaults)
    Work.io.flushBlocking()
    check(defaults.data(forKey: oldKey) == blob, "when the facts file can't be saved the old settings key stays")
    check(settingsOnDisk(root)?[oldKey] != nil, "and settings.json on disk keeps it for the next launch")
}

do {
    let root = folder()
    let defaults = settings(root)
    defaults.set(blob, forKey: oldKey)
    let url = root.appendingPathComponent("Album Facts.json")
    let newer: AlbumFactsStore.Saved = ["utopia|travis scott": Facts(headerLine: "Hip-Hop", notes: nil, artworkURL: nil, artworkFile: "utopia.jpg")]
    try? JSONEncoder().encode(newer).write(to: url)
    let file = factsFile(url)
    AlbumFactsStore.moveFromSettings(file: file, defaults: defaults)
    Work.io.flushBlocking()
    check(file.value?.keys.sorted() == ["utopia|travis scott"], "an existing facts file is never replaced by the old settings")
    check(defaults.data(forKey: oldKey) == nil, "a move cut off before the old key went finishes at the next launch")
}

do {
    let root = folder()
    let defaults = settings(root)
    defaults.set(Data("not facts".utf8), forKey: oldKey)
    let url = root.appendingPathComponent("Album Facts.json")
    AlbumFactsStore.moveFromSettings(file: factsFile(url), defaults: defaults)
    Work.io.flushBlocking()
    check(!FileManager.default.fileExists(atPath: url.path), "unreadable old facts write no file")
    check(defaults.data(forKey: oldKey) != nil, "unreadable old facts stay where they are")
}

do {
    let root = folder()
    let defaults = settings(root)
    let url = root.appendingPathComponent("Album Facts.json")
    AlbumFactsStore.moveFromSettings(file: factsFile(url), defaults: defaults)
    Work.io.flushBlocking()
    check(!FileManager.default.fileExists(atPath: url.path), "with nothing to move no file is written")
}

do {
    let root = folder()
    let defaults = settings(root)
    defaults.set(blob, forKey: oldKey)
    let url = root.appendingPathComponent("Album Facts.json")
    let file = factsFile(url)
    AlbumFactsStore.moveFromSettings(file: file, defaults: defaults)
    file.update(default: [:]) { $0["utopia|travis scott"] = Facts(headerLine: "Hip-Hop", notes: nil, artworkURL: nil, artworkFile: nil) }
    AlbumFactsStore.moveFromSettings(file: file, defaults: defaults)
    Work.io.flushBlocking()
    check(onDisk(url)?.count == 3, "facts saved right after the move are kept with the moved ones")
}

if failures > 0 { exit(1) }
print("album facts file: ok")
