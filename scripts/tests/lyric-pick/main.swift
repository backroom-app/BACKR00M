import Foundation

var failures = 0
func expect(_ actual: String?, _ expected: String?, _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual ?? "nil"), expected \(expected ?? "nil")"); failures += 1 }
}

func sheet(_ text: String, synced: Bool, offered: Bool? = nil) -> Lyrics {
    var lyrics = Lyrics(lines: [LyricLine(time: synced ? 1 : nil, text: text)])
    lyrics.offered = offered
    return lyrics
}

let plain = sheet("plain", synced: false)
let wrong = sheet("wrong", synced: true, offered: true)
let right = sheet("right", synced: true)
expect([plain, wrong, right].automaticSynced?.lines.first?.text, "right", "a thrown-out sheet is passed over")
expect([plain, wrong].automaticSynced?.lines.first?.text, nil, "only thrown-out synced sheets means none")
expect([plain, right].automaticSynced?.lines.first?.text, "right", "a normal synced sheet is picked")

let saved = Data(#"{"lines":[{"text":"old","words":[]}],"source":"LRCLIB","altSources":[]}"#.utf8)
expect((try? JSONDecoder().decode(Lyrics.self, from: saved))?.lines.first?.text, "old", "lyrics saved before this still open")

if failures > 0 { print("\(failures) failed"); exit(1) }
print("ok: lyric pick")
