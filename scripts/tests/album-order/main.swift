import Foundation

var failures = 0
func expect(_ actual: [String], _ expected: [String], _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual), expected \(expected)"); failures += 1 }
}

struct A { let id: String; let title: String; let artist: String; let year: Int?; let added: Int }
let recent = [
    A(id: "c", title: "Cuz I Love You", artist: "Lizzo", year: 2019, added: 3),
    A(id: "a", title: "aquemini", artist: "OutKast", year: 1998, added: 2),
    A(id: "b", title: "Blonde", artist: "Frank Ocean", year: 2016, added: 1),
]
let keys: (A) -> AlbumSortKeys = { AlbumSortKeys(id: $0.id, title: $0.title, artist: $0.artist, year: $0.year) }
func ids(_ sort: AlbumSort, saved: [String] = []) -> [String] {
    AlbumOrder.arrange(recent, sort: sort, saved: saved, keys: keys).map(\.id)
}

expect(ids(.recentlyAdded), ["c", "a", "b"], "recently added keeps the newest first")
expect(ids(.title), ["a", "b", "c"], "title ignores case")
expect(ids(.artist), ["b", "c", "a"], "artist A to Z")
expect(ids(.year), ["c", "b", "a"], "year newest first")
let collab = [
    AlbumSortKeys(id: "carti", title: "Die Lit", artist: "Playboi Carti", year: nil, collaborators: ["Playboi Carti"]),
    AlbumSortKeys(id: "both", title: "16*29", artist: "Playboi Carti, Lil Uzi Vert", year: nil,
                  collaborators: ["Playboi Carti", "Lil Uzi Vert"]),
    AlbumSortKeys(id: "uzi", title: "Eternal Atake", artist: "Lil Uzi Vert", year: nil, collaborators: ["Lil Uzi Vert"]),
    AlbumSortKeys(id: "trio", title: "Trio", artist: "A, B, Z", year: nil, collaborators: ["A", "B", "Z"]),
]
expect(AlbumOrder.arrange(collab, sort: .artist, saved: [], keys: { $0 }).map(\.id), ["trio", "uzi", "both", "carti"],
       "an album by exactly two artists sits between them; three or more sort like any album")
expect(ids(.custom, saved: ["b", "c", "a"]), ["b", "c", "a"], "custom keeps the saved order")
expect(ids(.custom, saved: ["b", "gone", "a"]), ["c", "b", "a"], "new albums go on top, deleted ones drop out")
expect(ids(.custom, saved: []), ["c", "a", "b"], "no saved order falls back to recently added")
expect(AlbumOrder.moving(["a", "b", "c", "d"], "a", to: "c"), ["b", "c", "a", "d"], "drag forward lands on the target spot")
expect(AlbumOrder.moving(["a", "b", "c", "d"], "d", to: "b"), ["a", "d", "b", "c"], "drag back lands on the target spot")
expect(AlbumOrder.decode(AlbumOrder.encode(["x,y", "z\u{0}w"])), ["x,y", "z\u{0}w"], "saved order survives odd album keys")
expect([AlbumOrder.dropZone(x: 0.5, y: 0.5), AlbumOrder.dropZone(x: 0.1, y: 0.5), AlbumOrder.dropZone(x: 0.9, y: 0.4),
        AlbumOrder.dropZone(x: 0.5, y: 0.95)].map { $0 == .merge ? "merge" : "move" },
       ["merge", "move", "move", "move"], "only the middle of an album's cover merges; its sides and title move")
expect(AlbumOrder.decode("not json"), [], "a broken saved order reads as empty")

func near(_ actual: Double, _ expected: Double, _ name: String) {
    if abs(actual - expected) > 0.5 { print("FAIL \(name): got \(actual), expected \(expected)"); failures += 1 }
}
let band = AlbumOrder.edgeBand
let top = 100.0, bottom = 800.0
near(AlbumOrder.edgeScrollSpeed(y: 450, top: top, bottom: bottom), 0, "a finger in the middle doesn't scroll")
near(AlbumOrder.edgeScrollSpeed(y: top + band + 1, top: top, bottom: bottom), 0, "just outside the top band doesn't scroll")
near(AlbumOrder.edgeScrollSpeed(y: top, top: top, bottom: bottom), -AlbumOrder.edgeMaxSpeed, "at the top edge it scrolls up at full speed")
near(AlbumOrder.edgeScrollSpeed(y: bottom, top: top, bottom: bottom), AlbumOrder.edgeMaxSpeed, "at the bottom edge it scrolls down at full speed")
near(AlbumOrder.edgeScrollSpeed(y: bottom - band / 2, top: top, bottom: bottom), AlbumOrder.edgeMaxSpeed / 2, "halfway into the bottom band is half speed")
near(AlbumOrder.edgeScrollSpeed(y: top - 50, top: top, bottom: bottom), -AlbumOrder.edgeMaxSpeed, "above the top edge stays at full speed")

func rect(_ column: Int, _ row: Int) -> CGRect { CGRect(x: column * 100, y: row * 100, width: 90, height: 90) }
let grid = ["a": rect(0, 0), "b": rect(1, 0), "c": rect(0, 1), "d": rect(1, 1)]
var slots = AlbumOrder.Slots(ids: ["a", "b", "c", "d"], frames: grid)
let overC = CGPoint(x: 40, y: 140)
expect(slots.hit(overC, excluding: "a").map { [$0] } ?? [], ["c"], "the finger over a tile picks that tile")
expect(slots.hit(CGPoint(x: 40, y: 40), excluding: "a").map { [$0] } ?? [], [], "the dragged tile never picks itself")
if let target = slots.hit(overC, excluding: "a") { slots.move("a", over: target) }
expect(slots.ids, ["b", "c", "a", "d"], "dragging a over c puts a in c's place")
if let again = slots.hit(overC, excluding: "a") { slots.move("a", over: again) }
expect(slots.ids, ["b", "c", "a", "d"], "more finger moves in the same spot don't swap the tiles back and forth")
expect(slots.hit(overC, excluding: "a").map { [$0] } ?? [], [], "after the move the spot under the finger is a's own slot")
expect(AlbumOrder.reconciled(["b", "a"], ["a", "b"]), ["b", "a"], "a late save of the same albums keeps the dragged order")
expect(AlbumOrder.reconciled(["b", "a"], ["a", "b", "z"]), ["a", "b", "z"], "a new album resets to the library's order")

if failures > 0 { print("\(failures) failed"); exit(1) }
print("ok: album order")
