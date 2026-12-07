import Foundation

enum Old {
    static func sidecar(for audio: URL, saved: () -> Lyrics?) -> Lyrics? {
        let appExport = saved().map(LyricsService.exportLRC)
        if let ttmlText = LyricSidecar.userText(for: audio, type: "ttml", appExport: appExport),
           let parsedTTML = TTMLParser.parse(ttmlText),
           !parsedTTML.lines.isEmpty {
            return parsedTTML
        }
        guard let text = LyricSidecar.userText(for: audio, type: "lrc", appExport: appExport) else { return nil }
        let parsed = LyricsService.parseLRC(text)
        return parsed.lines.isEmpty ? nil : parsed
    }

    static func savedLyrics(_ track: MediaItem, pinned: Lyrics?, saved: () -> Lyrics?, embedded: Lyrics?) -> Lyrics? {
        if let pinned { return pinned }
        if case .localFile(let url) = track.source, let sidecar = sidecar(for: url, saved: saved) { return sidecar }
        if case .localFile = track.source, let embedded { return embedded }
        return saved()
    }
}

struct Dice {
    var state: UInt64

    mutating func next() -> Int {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return Int(truncatingIfNeeded: state >> 33)
    }

    mutating func pick<T>(_ list: [T]) -> T { list[next() % list.count] }
}

var failures = 0
@MainActor func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

let folder = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let timed = Lyrics(lines: [LyricLine(time: 1, text: "saved one"), LyricLine(time: 2.5, text: "saved two")], source: "Module")
let plain = Lyrics(lines: [LyricLine(time: nil, text: "plain saved")], source: "Module")
let empty = Lyrics(lines: [], source: "Module")
let savedChoices: [Lyrics?] = [nil, timed, plain, empty]
let pinnedChoices: [Lyrics?] = [nil, nil, nil, Lyrics(lines: [LyricLine(time: nil, text: "pinned")]), Lyrics(lines: [])]
let embeddedChoices: [Lyrics?] = [nil, Lyrics(lines: [LyricLine(time: nil, text: "from the tags")], source: "Embedded")]
let ttml = #"<tt xmlns="http://www.w3.org/ns/ttml"><body><div><p begin="00:00:01.000" end="00:00:02.000">Café TTML ☕️</p></div></body></tt>"#
let lrcChoices: [String?] = [nil, nil, "[00:01.00]own words\n[00:02.50]second", "plain words", "", "[ar:Nobody]", "export"]
let ttmlChoices: [String?] = [nil, nil, nil, ttml, "<tt>", "export"]
let sources = ["local", "local", "local", "catalog", "module"]

var dice = Dice(state: 0x1a5)
var sidecarHits = 0
for n in 0..<600 {
    let audio = folder.appendingPathComponent("song \(n).m4a")
    let saved = dice.pick(savedChoices)
    let pinned = dice.pick(pinnedChoices)
    let embedded = dice.pick(embeddedChoices)
    let kept = saved.flatMap { $0.lines.isEmpty ? nil : $0 }
    let export = kept.map(LyricsService.exportLRC) ?? "[00:09.00]nothing saved"
    for (type, choice) in [("lrc", dice.pick(lrcChoices)), ("ttml", dice.pick(ttmlChoices))] {
        guard let choice else { continue }
        try! (choice == "export" ? export : choice).write(to: audio.deletingPathExtension().appendingPathExtension(type),
                                                         atomically: true, encoding: .utf8)
    }
    let source: TrackSource
    switch dice.pick(sources) {
    case "local": source = .localFile(fileURL: audio)
    case "catalog": source = .catalogTrack(provider: "itunes", trackID: "\(n)", streamURL: URL(string: "https://x.example/a.m4a")!)
    default: source = .moduleTrack(moduleID: "m", trackID: "\(n)")
    }
    let track = MediaItem(id: "song\(n)", title: "Song \(n)", artistName: "Artist", albumTitle: nil, albumArtistName: nil,
                          duration: 180, artworkURL: nil, source: source)

    var oldReads = 0
    let old = Old.savedLyrics(track, pinned: pinned, saved: { oldReads += 1; return kept }, embedded: embedded)
    var newReads = 0
    let read = LyricFileRead.read(track, pinned: pinned.map(LyricFileRead.texts), saved: { newReads += 1; return saved }())
    let shown = read.lines(embedded: read.audio == nil ? nil : embedded.map(LyricFileRead.texts))
    check(shown == old.map(LyricFileRead.texts), "song \(n): new reading gives \(String(describing: shown)), old gave \(String(describing: old.map(LyricFileRead.texts)))")
    check(newReads <= 1, "song \(n): the saved copy is read \(newReads) times")
    if pinned != nil { check(newReads == 0, "song \(n): a pinned song reads no saved copy") }
    if case .localFile = source, pinned == nil, oldReads == 2 { check(newReads == 1, "song \(n): the saved copy is read once, not twice") }
    if case .localFile = source {} else { check(read.audio == nil && read.embeddedKey == nil, "song \(n): only songs on the phone read tags") }
    if read.lines != nil, pinned == nil { sidecarHits += 1 }
}
check(sidecarHits > 50, "lyric files beside the song were found often enough to mean something (\(sidecarHits))")

let audio = folder.appendingPathComponent("tagged.m4a")
try! Data("audio".utf8).write(to: audio)
let song = MediaItem(id: "tagged", title: "Tagged", artistName: "Artist", albumTitle: nil, albumArtistName: nil,
                     duration: 180, artworkURL: nil, source: .localFile(fileURL: audio))
let first = LyricFileRead.read(song, pinned: nil, saved: nil)
check(first.audio == audio && first.embeddedKey != nil, "a song with no lyric file asks for its tags")
check(LyricFileRead.read(song, pinned: nil, saved: nil).embeddedKey == first.embeddedKey, "an unchanged file keeps its tag answer")
try! FileManager.default.setAttributes([.modificationDate: Date(timeIntervalSince1970: 1_000_000)], ofItemAtPath: audio.path)
check(LyricFileRead.read(song, pinned: nil, saved: nil).embeddedKey != first.embeddedKey, "a changed file reads its tags again")
check(LyricFileRead.read(song, pinned: nil, saved: timed).lines(embedded: ["tags"]) == ["tags"],
      "tags still win over the saved copy, as in the player")
check(LyricFileRead.read(song, pinned: nil, saved: timed).lines(embedded: nil) == ["saved one", "saved two"],
      "the saved copy shows when the tags have none")

let tagSheet = Lyrics(lines: [LyricLine(time: nil, text: "from the tags")], source: "Embedded")
check(TagLyrics.found(tagSheet).canKeep(cancelled: false), "tags that were read are kept")
check(TagLyrics.found(tagSheet).canKeep(cancelled: true), "tags read in full are kept even when the build stops after")
check(TagLyrics.nothing.canKeep(cancelled: false), "a finished read with no lyrics in the tags is kept")
check(!TagLyrics.nothing.canKeep(cancelled: true), "an empty answer from a cancelled build is not kept")
check(!TagLyrics.unread.canKeep(cancelled: false), "a tag read that failed is not kept")
check(!TagLyrics.unread.canKeep(cancelled: true), "a tag read cut short by cancelling is not kept")
check(TagLyrics.found(tagSheet).sheet == tagSheet && TagLyrics.nothing.sheet == nil && TagLyrics.unread.sheet == nil,
      "only tags that were found show lines")

if failures > 0 { exit(1) }
print("lyric-file-read ok")
