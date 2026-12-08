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

let fm = FileManager.default
let music = folder.appendingPathComponent("Music", isDirectory: true)
let album = music.appendingPathComponent("Album", isDirectory: true)
let backup = music.appendingPathComponent("Lyrics/Old app copies", isDirectory: true)
try! fm.createDirectory(at: album, withIntermediateDirectories: true)
func put(_ text: String, _ url: URL) { try! text.write(to: url, atomically: true, encoding: .utf8) }
func read(_ url: URL) -> String? { try? String(contentsOf: url, encoding: .utf8) }
put("audio", album.appendingPathComponent("02 - Other.m4a"))
put("beside a song", album.appendingPathComponent("02 - Other.lrc"))
put("song is gone", music.appendingPathComponent("Deleted.LRC"))
check(LyricSidecar.hasAppCopy(beside: album.appendingPathComponent("02 - Other.m4a")), "a song with an old lyrics file is found")
check(LyricSidecar.setAsideAll(in: music, into: backup) == 2, "every old lyrics file in the music folder is cleared")
check(!LyricSidecar.hasAppCopy(beside: album.appendingPathComponent("02 - Other.m4a")), "nothing is left beside the song")
check(read(backup.appendingPathComponent("Album/02 - Other.lrc")) == "beside a song", "a cleared file is moved aside, not deleted")
check(read(backup.appendingPathComponent("Deleted.LRC")) == "song is gone", "a file whose song is gone is cleared too")
check(read(album.appendingPathComponent("02 - Other.m4a")) == "audio", "songs are untouched")
check(LyricSidecar.setAsideAll(in: music, into: backup) == 0, "files already moved aside are left alone")

if failures > 0 { exit(1) }
print("lyric-sidecar ok")
