import Foundation

var failures = 0
func expect(_ actual: String, _ expected: String, _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual), expected \(expected)"); failures += 1 }
}

expect(ModuleMoves.current("https://raw.githubusercontent.com/gliddd4/backroom-ytmusic/main/modules/youtubeMusicDirect.js"),
       "https://raw.githubusercontent.com/backroom-app/streaming/main/modules/youtubeMusicDirect.js",
       "YouTube Music Direct installed from the personal account moves to the BACKD00R account")
expect(ModuleMoves.current("https://example.com/other.js"), "https://example.com/other.js", "other modules keep their address")

func check(_ ok: Bool, _ name: String) { if !ok { print("FAIL \(name)"); failures += 1 } }
check(ModuleMoves.blocked(url: "https://raw.githubusercontent.com/gliddd4/audius-module/main/audius.js", moduleID: "audius"), "Audius stays removed")
check(ModuleMoves.blocked(url: "https://example.com/m.js", moduleID: "torrentio-music"), "Torrentio stays removed")
check(!ModuleMoves.blocked(url: "https://raw.githubusercontent.com/backroom-app/streaming/main/modules/youtubeMusicDirect.js", moduleID: "youtube-music-direct"), "YouTube Music Direct is allowed")
expect(ModuleMoves.current("https://raw.githubusercontent.com/gliddd4/backroom-ytmusic/main/modules/youtubeMusicDirect.js"),
       ModuleMoves.youtubeMusicDirect, "the move lands on the catalog's YouTube address")
check(ModuleMoves.hiddenFromSearch.contains("internet-archive-audio"), "the retired archive module stays out of search")

expect(ModuleMoves.current("https://raw.githubusercontent.com/gliddd4/web-catalog/main/modules/web.js"),
       "https://raw.githubusercontent.com/backroom-app/web-catalog/main/modules/web.js",
       "Web Catalog installed from the personal account moves to the BACKD00R account")
expect(ModuleMoves.current("https://raw.githubusercontent.com/gliddd4/trackers/main/modules/trackers.js"),
       "https://raw.githubusercontent.com/backroom-app/trackers/main/modules/trackers.js",
       "Trackers installed from the personal account moves to the BACKD00R account")

if failures > 0 { print("\(failures) failed"); exit(1) }
print("ok: module moves")
