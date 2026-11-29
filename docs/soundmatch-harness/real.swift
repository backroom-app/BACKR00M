import Foundation
@main struct M { static func main() async {
let dir = CommandLine.arguments[1]
func load(_ n: String) async -> SoundMatch.Audio { await SoundMatch.load(URL(fileURLWithPath: dir + "/" + n))! }
let pairs: [(String, String, String)] = [
 ("squad.flac","squad96.m4a","same?: ffmpeg aac 96k"), ("squad.flac","squad_apple128.m4a","same: apple aac 128"), ("squad.flac","squad_apple256.m4a","same: apple aac 256"), ("squad.flac","squad_shift256.m4a","same: 1.5s delay quieter apple256"), ("king_full.flac","king_apple128.m4a","same: king apple 128"), ("king_full.flac","king320.mp3","same: mp3 320"),
 ("king_full.flac","king_full128.mp3","same: mp3 128k"), ("king_full.flac","king_loud.m4a","same: +2dB aac"),
 ("king_full.flac","king_nohh.flac","diff: no hihat"), ("king_full.flac","king_nocrash.flac","diff: no crash"),
 ("king_full.flac","king_nosnare.flac","diff: no snare"), ("king_full.flac","king_eq2db.flac","?: +2dB eq at 3k"),
 ("king_full.flac","king_narrow.flac","diff: narrower stereo"), ("squad.flac","squad192.mp3","same: mp3 192"), ("squad.flac","squad_narrow.flac","diff: squad narrower"), ("squad.flac","squad_eq.flac","diff: squad eq"), ("squad.flac","king_full.flac","diff: other song")]
for (a, b, label) in pairs {
  let x = await load(a), y = await load(b); let t = Date(); let v = SoundMatch.compare(x, y)
  print(v.isSame ? "SAME" : "DIFF", String(format: "%.4f", v.differentShare), label, String(format: "%.2fs", Date().timeIntervalSince(t)))
}
}}
