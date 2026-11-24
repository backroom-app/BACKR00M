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
expect(ids(.custom, saved: ["b", "c", "a"]), ["b", "c", "a"], "custom keeps the saved order")
expect(ids(.custom, saved: ["b", "gone", "a"]), ["c", "b", "a"], "new albums go on top, deleted ones drop out")
expect(ids(.custom, saved: []), ["c", "a", "b"], "no saved order falls back to recently added")
expect(AlbumOrder.moving(["a", "b", "c", "d"], "a", to: "c"), ["b", "c", "a", "d"], "drag forward lands on the target spot")
expect(AlbumOrder.moving(["a", "b", "c", "d"], "d", to: "b"), ["a", "d", "b", "c"], "drag back lands on the target spot")
expect(AlbumOrder.decode(AlbumOrder.encode(["x,y", "z\u{0}w"])), ["x,y", "z\u{0}w"], "saved order survives odd album keys")
expect(AlbumOrder.decode("not json"), [], "a broken saved order reads as empty")

if failures > 0 { print("\(failures) failed"); exit(1) }
print("ok: album order")
