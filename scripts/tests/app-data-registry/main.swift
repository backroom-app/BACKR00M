import Foundation

let work = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let names = ["settings.json", "Playlists.json"]
var failures = 0
var round = 0

@MainActor func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

@MainActor func fresh() -> URL {
    round += 1
    let root = work.appendingPathComponent("case\(round)", isDirectory: true)
    try? FileManager.default.createDirectory(at: root.appendingPathComponent("Music"), withIntermediateDirectories: true)
    return root
}

func launch(_ root: URL) -> AppDataRegistry {
    AppDataRegistry(folder: root.appendingPathComponent("Music"),
                    outsideFiles: root.appendingPathComponent("AppData"), tracked: names)
}

func file(_ root: URL, _ name: String) -> URL {
    root.appendingPathComponent("Music").appendingPathComponent(name)
}

func put(_ text: String, _ name: String, _ root: URL) {
    try? Data(text.utf8).write(to: file(root, name))
}

func date(_ root: URL, _ name: String, _ when: Date) {
    try? FileManager.default.setAttributes([.modificationDate: when], ofItemAtPath: file(root, name).path)
}

func hashed(_ body: () -> Void) -> Int {
    hashes.set(0)
    body()
    return hashes.current
}

func hex(_ text: String) -> String {
    Hashing.digest(Data(text.utf8)).hex
}

func record(_ root: URL, _ entries: [String: [String: String]]) {
    let outside = root.appendingPathComponent("AppData")
    try? FileManager.default.createDirectory(at: outside, withIntermediateDirectories: true)
    try? JSONSerialization.data(withJSONObject: entries).write(to: outside.appendingPathComponent("manifest.json"))
}

let past = Date(timeIntervalSinceReferenceDate: 700_000_000)

do {
    let root = fresh()
    try? launch(root).write(Data(#"{"a":1}"#.utf8), to: file(root, "settings.json"))
    try? launch(root).write(Data("[1]".utf8), to: file(root, "Playlists.json"))
    var found: [AppDataRegistry.Change] = []
    let reads = hashed { found = launch(root).changes() }
    check(found.isEmpty, "files the app saved itself are not asked about at the next launch")
    check(reads == 0, "files the app saved itself are not read and hashed again at the next launch (hashed \(reads))")
}

do {
    let root = fresh()
    try? launch(root).write(Data(#"{"a":1}"#.utf8), to: file(root, "settings.json"))
    put(#"{"a":100}"#, "settings.json", root)
    check(launch(root).changes().map(\.name) == ["settings.json"], "an outside edit that changes the size is asked about")
}

do {
    let root = fresh()
    try? launch(root).write(Data(#"{"a":1}"#.utf8), to: file(root, "settings.json"))
    put(#"{"a":2}"#, "settings.json", root)
    date(root, "settings.json", past)
    check(launch(root).changes().map(\.name) == ["settings.json"], "an outside edit of the same size with its own date is asked about")
}

do {
    let root = fresh()
    try? launch(root).write(Data(#"{"a":1}"#.utf8), to: file(root, "settings.json"))
    try? FileManager.default.removeItem(at: file(root, "settings.json"))
    let found = launch(root).changes()
    check(found.map(\.name) == ["settings.json"] && found.first?.kind == .deleted, "a file deleted outside is asked about")
}

do {
    let root = fresh()
    put(#"{"a":1}"#, "settings.json", root)
    record(root, ["settings.json": ["sha256": hex(#"{"a":2}"#), "previous": hex(#"{"a":1}"#)]])
    check(launch(root).changes().isEmpty, "a save cut off after the record but before the file is not asked about")
    let reads = hashed { _ = launch(root).changes() }
    check(reads == 0, "after the cut-off save is accepted once, the file is not hashed again (hashed \(reads))")
}

do {
    let root = fresh()
    put(#"{"a":1}"#, "settings.json", root)
    record(root, ["settings.json": ["sha256": hex(#"{"a":1}"#)]])
    let first = hashed { check(launch(root).changes().isEmpty, "a record from an older version without sizes still matches") }
    check(first == 1, "a record from an older version is hashed once (hashed \(first))")
    let second = hashed { _ = launch(root).changes() }
    check(second == 0, "after that the file is not hashed again (hashed \(second))")
}

do {
    let root = fresh()
    try? launch(root).write(Data(#"{"a":1}"#.utf8), to: file(root, "settings.json"))
    put(#"{"a":1}"#, "settings.json", root)
    date(root, "settings.json", past)
    check(launch(root).changes().isEmpty, "the same content copied back with another date is not asked about")
    let reads = hashed { _ = launch(root).changes() }
    check(reads == 0, "and is not hashed again at the launch after (hashed \(reads))")
}

do {
    let root = fresh()
    try? launch(root).write(Data(#"{"a":1}"#.utf8), to: file(root, "settings.json"))
    try? launch(root).write(Data(#"{"a":22}"#.utf8), to: file(root, "settings.json"))
    put(#"{"a":3}"#, "settings.json", root)
    let second = launch(root)
    check(second.changes().map(\.name) == ["settings.json"], "an outside edit after two saves is asked about")
    check(second.revert("settings.json"), "undo puts the last saved copy back")
    check((try? String(contentsOf: file(root, "settings.json"), encoding: .utf8)) == #"{"a":22}"#, "undo brings back the last app copy")
    let reads = hashed { check(launch(root).changes().isEmpty, "after undo the next launch asks nothing") }
    check(reads == 0, "after undo the file is not hashed again (hashed \(reads))")
}

do {
    let root = fresh()
    try? launch(root).write(Data(#"{"a":1}"#.utf8), to: file(root, "settings.json"))
    put(#"{"a":300}"#, "settings.json", root)
    let second = launch(root)
    check(!second.changes().isEmpty, "an outside edit is asked about before keeping it")
    second.snapshot()
    let reads = hashed { check(launch(root).changes().isEmpty, "keeping the outside edit asks nothing at the next launch") }
    check(reads == 0, "a kept outside edit is not hashed again (hashed \(reads))")
}

if failures > 0 { exit(1) }
print("app data registry: ok")
