import Foundation

var failures = 0
func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

let folder = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let song = folder.appendingPathComponent("01 - Song.m4a")
let lrc = folder.appendingPathComponent("01 - Song.lrc")
let looked = "[00:01.00]a guess the app looked up"

check(LyricSidecar.userText(for: song, type: "lrc", appExport: nil) == nil, "no lyrics file, nothing to read")
try! "[00:01.00]my own words".write(to: lrc, atomically: true, encoding: .utf8)
check(LyricSidecar.userText(for: song, type: "lrc", appExport: nil) != nil, "a lyrics file you added is read")
check(LyricSidecar.userText(for: song, type: "lrc", appExport: looked) != nil, "your own file still wins over the app's saved copy")
try! looked.write(to: lrc, atomically: true, encoding: .utf8)
check(LyricSidecar.userText(for: song, type: "lrc", appExport: looked) == nil, "a copy the app wrote beside the song is not treated as your file")

let own = "[00:01.00]my own words"
try! own.write(to: lrc, atomically: true, encoding: .utf8)
let keptAfterShowing = LyricSidecar.keepsAppCopy(source: LyricSidecar.label) ? own : nil
check(LyricSidecar.userText(for: song, type: "lrc", appExport: keptAfterShowing) != nil, "your own file is still read after the app has shown it once")
check(LyricSidecar.keepsAppCopy(source: "Some module"), "looked-up lyrics are still saved inside the app")

if failures > 0 { exit(1) }
print("lyric-sidecar ok")
