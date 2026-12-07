import Foundation

var failures = 0
@MainActor func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

let current = "/var/mobile/Containers/Data/Application/CURRENT-ID/Documents"
let spellings = [
    current,
    "/private" + current,
    "/var/mobile/Containers/Data/Application/OLD-ID/Documents",
    "/private/var/mobile/Containers/Data/Application/OLDER-ID/Documents",
    "/var/mobile/Containers/Shared/AppGroup/GROUP/Documents",
    "/tmp/elsewhere",
]
let files = ["Song.m4a", "Artist/Album/01 Song.m4a", "Favorites/Saved.mp3", "Archive/Old.flac"]

var seed: UInt64 = 0x9e37_79b9_7f4a_7c15
@MainActor func next(_ bound: Int) -> Int {
    seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
    return Int((seed >> 33) % UInt64(bound))
}

for documents in [current, "/private" + current, "/Users/test/Documents"] {
    for round in 0..<200 {
        var stored: [String: String] = [:]
        for i in 0..<next(12) {
            stored["id\(i)"] = spellings[next(spellings.count)] + "/" + files[next(files.count)]
        }
        let loaded = OfflineDownloadMap.rebased(stored, documents: documents)
        var saved = loaded
        let added = documents + "/" + files[next(files.count)]
        saved["new\(round)"] = DatabaseStore.canonicalLocalPath(added)
        if next(3) == 0, let gone = saved.keys.sorted().first { saved.removeValue(forKey: gone) }
        let rebuilt = OfflineDownloadMap.rebased(saved, documents: documents)
        check(rebuilt == saved, "the download map kept in memory after a save is the map read back from settings (\(documents), round \(round))")
    }
}

if failures > 0 { exit(1) }
print("download map cache: ok")
