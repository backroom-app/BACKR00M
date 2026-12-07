import Foundation

var failures = 0
@MainActor func check(_ ok: Bool, _ message: @autoclosure () -> String) {
    if !ok { print("FAIL \(message())"); failures += 1 }
}

func loopFilename(ofOverrideKey key: String) -> String {
    guard let slash = key.lastIndex(of: "/") else { return key }
    return String(key[key.index(after: slash)...])
}

func loopFilePath(ofOverrideKey key: String) -> String? {
    if key.hasPrefix("/") { return key }
    guard key.hasPrefix("Documents/") else { return nil }
    return "/private/var/container/" + key
}

func loopMatch(_ name: String, _ map: [String: Int], fileExists: (String) -> Bool) -> Int? {
    var hits: [Int] = []
    hits.reserveCapacity(1)
    for (k, v) in map where loopFilename(ofOverrideKey: k) == name {
        guard let path = loopFilePath(ofOverrideKey: k), !fileExists(path) else { continue }
        hits.append(v)
        if hits.count > 1 { break }
    }
    return hits.count == 1 ? hits[0] : nil
}

let folders = [
    "/private/var/mobile/Containers/Data/Application/A/Documents/Artist/Album",
    "/var/mobile/Containers/Data/Application/B/Documents/Artist/Album",
    "Documents/Artist/Album", "Documents/Artist/Other Album", "Documents", "Documents/Favorites/Artist/Album",
    "/private/var/elsewhere", "Music/Not Documents",
]
let names = [
    "01 - Song.mp3", "01 - song.mp3", "01 - Song.m4a", "01 - Song", "Song.mp3", "Caf\u{E9}.flac", "Cafe\u{301}.flac",
    "Song.MP3", ".mp3", "two words.mp3", "tracker.sheet.12", "",
]
let bareKeys = ["tracker.sheet.12", "catalog.991", "Song.mp3", "01 - Song.mp3"]

var rng = SystemRandomNumberGenerator()
var compared = 0
var matched = 0
for round in 0..<4000 {
    var map: [String: Int] = [:]
    for n in 0..<Int.random(in: 0...14, using: &rng) {
        let key: String
        if Int.random(in: 0..<6, using: &rng) == 0 {
            key = bareKeys.randomElement(using: &rng)!
        } else {
            key = folders.randomElement(using: &rng)! + "/" + names.randomElement(using: &rng)!
        }
        map[key] = round * 100 + n
    }
    var missing = Set<String>()
    for key in map.keys where Bool.random(using: &rng) {
        if let path = loopFilePath(ofOverrideKey: key) { missing.insert(path) }
    }
    let exists: (String) -> Bool = { !missing.contains($0) }
    let index = TagOverrideMatch.keysByFilename(map.keys)
    var asked = Set(names)
    for key in map.keys { asked.insert(loopFilename(ofOverrideKey: key)) }
    for name in asked {
        let old = loopMatch(name, map, fileExists: exists)
        let indexed = TagOverrideMatch.lone(named: name, in: map, byFilename: index) { key in
            loopFilePath(ofOverrideKey: key).map { !exists($0) } ?? false
        }
        let scanned = TagOverrideMatch.lone(named: name, in: map, byFilename: nil) { key in
            loopFilePath(ofOverrideKey: key).map { !exists($0) } ?? false
        }
        check(indexed == old, "the filename index picks \(String(describing: indexed)) for \(name) where the key loop picks \(String(describing: old)) in \(map) (missing \(missing))")
        check(scanned == old, "the unindexed match picks \(String(describing: scanned)) for \(name) where the key loop picks \(String(describing: old))")
        compared += 1
        if old != nil { matched += 1 }
    }
}
check(matched > 1000, "too few names matched a moved file's key (\(matched)); the comparison proves little")

let twoStale = ["Documents/A/Song.mp3": 1, "Documents/B/Song.mp3": 2]
let twoIndex = TagOverrideMatch.keysByFilename(twoStale.keys)
check(TagOverrideMatch.lone(named: "Song.mp3", in: twoStale, byFilename: twoIndex) { _ in true } == nil,
      "a filename shared by two moved files' keys picks one of them")
check(TagOverrideMatch.lone(named: "Song.mp3", in: twoStale, byFilename: twoIndex) { $0.contains("/B/") } == 2,
      "a moved file's key is not used when the other key with that filename still has its file")
check(TagOverrideMatch.lone(named: "song.mp3", in: twoStale, byFilename: twoIndex) { _ in true } == nil,
      "a filename that differs only in case picks a moved file's key, which the key loop never does")
check(TagOverrideMatch.keysByFilename(["Documents/A/Caf\u{E9}.mp3"])["Cafe\u{301}.mp3"] != nil,
      "the index does not treat the two spellings of an accented filename as one name, as the key loop does")

let folder = CommandLine.arguments[1]
let artwork = folder + "/Documents/Artwork"
try? FileManager.default.createDirectory(atPath: artwork + "/Sub", withIntermediateDirectories: true)
try? FileManager.default.createDirectory(atPath: folder + "/Old/Artwork", withIntermediateDirectories: true)
for file in ["/Documents/Artwork/here.jpg", "/Documents/Artwork/moved.jpg", "/Documents/Artwork/Sub/deep.jpg", "/Old/Artwork/kept.jpg"] {
    FileManager.default.createFile(atPath: folder + file, contents: Data([1]))
}
ArtworkStore.artworkFolder = URL(fileURLWithPath: artwork, isDirectory: true)

func loopRebased(_ url: URL?) -> URL? {
    guard let url else { return nil }
    guard url.isFileURL else { return url }
    if FileManager.default.fileExists(atPath: url.path) { return url }
    let name = url.lastPathComponent
    guard !name.isEmpty else { return nil }
    let live = ArtworkStore.artworkFolder.appendingPathComponent(name)
    if FileManager.default.fileExists(atPath: live.path) { return live }
    return url
}

let covers: [URL?] = [
    nil,
    URL(string: "https://example.com/a.jpg"),
    URL(fileURLWithPath: artwork + "/here.jpg"),
    URL(fileURLWithPath: artwork + "/gone.jpg"),
    URL(fileURLWithPath: artwork + "/Sub/deep.jpg"),
    URL(fileURLWithPath: artwork + "/Sub/here.jpg"),
    URL(fileURLWithPath: artwork + "/./here.jpg"),
    URL(fileURLWithPath: folder + "/Old/Artwork/kept.jpg"),
    URL(fileURLWithPath: folder + "/Old/Artwork/moved.jpg"),
    URL(fileURLWithPath: folder + "/Old/Artwork/missing.jpg"),
    URL(fileURLWithPath: "/"),
    URL(fileURLWithPath: artwork),
]
for cover in covers {
    let old = loopRebased(cover)
    let new = ArtworkStore.rebasedArtworkURL(cover)
    check(old == new, "rebasedArtworkURL gives \(String(describing: new)) for \(String(describing: cover)) where the stat path gives \(String(describing: old))")
}
check(ArtworkStore.isDirectlyInArtworkFolder(artwork + "/here.jpg"), "a cover file directly in the Artwork folder still gets a disk check")
check(!ArtworkStore.isDirectlyInArtworkFolder(artwork + "/Sub/deep.jpg"), "a cover in a folder inside Artwork skips the disk check that can move it to the live folder")
check(!ArtworkStore.isDirectlyInArtworkFolder(folder + "/Old/Artwork/moved.jpg"), "a cover from an old container skips the disk check that moves it to the live folder")

if failures == 0 { print("library decode: \(compared) override matches the same with and without the filename index") }
exit(failures == 0 ? 0 : 1)
