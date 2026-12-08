import Foundation

var failures = 0
func expect(_ actual: [String], _ expected: [String], _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual), expected \(expected)"); failures += 1 }
}
func ids(_ pins: [LibraryPin]) -> [String] { pins.map(\.id) }

let album = LibraryPin(kind: .album, key: "a1")
let playlist = LibraryPin(kind: .playlist, key: "p1")
let artist = LibraryPin(kind: .artist, key: "Lizzo: Live")

var pins = LibraryPinList.pinning(album, in: [])
pins = LibraryPinList.pinning(playlist, in: pins)
pins = LibraryPinList.pinning(artist, in: pins)
expect(ids(pins), ["album:a1", "playlist:p1", "artist:Lizzo: Live"], "pins keep pin order and mix kinds")
expect(ids(LibraryPinList.pinning(album, in: pins)), ids(pins), "pinning twice keeps one")
expect(ids(LibraryPinList.decode(LibraryPinList.encode(pins))), ids(pins), "saved list reads back, colons in names kept")
expect(ids(LibraryPinList.decode(["album:a1", "junk", "song:s1", "album:a1", "artist:"])), ["album:a1"], "unknown, repeated and empty entries dropped")

var full: [LibraryPin] = []
for n in 1...10 { full = LibraryPinList.pinning(LibraryPin(kind: .album, key: "x\(n)"), in: full) }
expect(ids(full), (1...8).map { "album:x\($0)" }, "at most 8 pins")
if LibraryPinList.canPin(full) { print("FAIL canPin is false at 8"); failures += 1 }
expect(ids(LibraryPinList.decode((1...10).map { "album:y\($0)" })), (1...8).map { "album:y\($0)" }, "saved list over 8 is cut to 8")

expect(ids(LibraryPinList.unpinning(playlist, in: pins)), ["album:a1", "artist:Lizzo: Live"], "unpin removes only that one")
expect(ids(LibraryPinList.moving(artist, to: 0, in: pins)), ["artist:Lizzo: Live", "album:a1", "playlist:p1"], "drag moves a pin")
expect(ids(LibraryPinList.moving(album, to: 99, in: pins)), ["playlist:p1", "artist:Lizzo: Live", "album:a1"], "drag past the end lands last")
expect(ids(LibraryPinList.pinning(LibraryPin(kind: .album, key: "new"), in: pins, at: 1)), ["album:a1", "album:new", "playlist:p1", "artist:Lizzo: Live"], "drop into a spot pins it there")
expect(ids(LibraryPinList.keeping(pins) { $0.kind != .playlist }), ["album:a1", "artist:Lizzo: Live"], "pins whose item is gone are dropped")

expect(ids(LibraryPinList.dropping(["playlist:p9"], in: pins)), ["album:a1", "playlist:p1", "artist:Lizzo: Live", "playlist:p9"], "a drop anywhere on the drop box pins it last")
expect(ids(LibraryPinList.dropping(["junk", "artist:Ye"], in: pins)), ["album:a1", "playlist:p1", "artist:Lizzo: Live", "artist:Ye"], "a drop pins the first item it can read")
expect(ids(LibraryPinList.dropping(["album:a1"], in: pins)), ids(pins), "dropping something already pinned changes nothing")
expect(ids(LibraryPinList.dropping(["album:more"], in: full)), ids(full), "a drop on a full list changes nothing")
expect(ids(LibraryPinList.dropping(["song:s1"], in: pins)), ids(pins), "a song drop changes nothing")
expect(ids(LibraryPinList.dropping(["album:b2"], in: pins)), ids(pins) + ["album:b2"], "an album drop is pinned")
expect(ids(LibraryPinList.reordering(["artist:Lizzo: Live", "album:a1"], in: pins)), ["artist:Lizzo: Live", "album:a1", "playlist:p1"], "reordering the shown pins keeps the hidden ones")
expect(ids(LibraryPinList.makingRoom(in: pins, shown: [album])), ids(pins), "gone pins are kept while there is room")
expect(ids(LibraryPinList.pinning(LibraryPin(kind: .album, key: "z"), in: LibraryPinList.makingRoom(in: full, shown: Array(full.prefix(7))))), (1...7).map { "album:x\($0)" } + ["album:z"], "a full list makes room by letting go of gone pins")

let older = LibraryPinList.remembering(album, in: [])
expect(ids(LibraryPinList.remembering(playlist, in: older)), ["playlist:p1", "album:a1"], "an unpinned item goes first in the history")
expect(ids(LibraryPinList.remembering(album, in: LibraryPinList.remembering(playlist, in: older))), ["album:a1", "playlist:p1"], "unpinning one again moves it to the top, once")
expect(ids(LibraryPinList.earlier([album, playlist, artist], pins: [playlist])), ["album:a1", "artist:Lizzo: Live"], "earlier lists only what is not pinned now")
expect([String(LibraryPinList.decodeHistory((1...80).map { "album:h\($0)" }).count)], [String(LibraryPinList.historyLimit)], "the history keeps its newest 50")
expect(ids(LibraryPinList.decodeHistory(["album:a1", "junk", "album:a1"])), ["album:a1"], "history reads back without junk or repeats")

if failures > 0 { exit(1) }
print("library pins: ok")
