import Foundation
import Testing
@testable import BackroomCore

struct AlbumOrderTests {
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

    func flippedIDs(_ sort: AlbumSort) -> [String] {
        AlbumOrder.arrange(recent, sort: sort, flipped: true, saved: [], keys: keys).map(\.id)
    }

    func near(_ actual: Double, _ expected: Double) -> Bool {
        abs(actual - expected) <= 0.5
    }

    func rect(_ column: Int, _ row: Int) -> CGRect { CGRect(x: column * 100, y: row * 100, width: 90, height: 90) }

    func shade(_ r: Double, _ g: Double, _ b: Double) -> CoverShade? {
        CoverShade.of(pixels: Array(repeating: (r, g, b), count: 10))
    }

    @Test func sortOrders() {
        #expect(ids(.recentlyAdded) == ["c", "a", "b"], "recently added keeps the newest first")
        var keysBuilt = 0
        let counted: (A) -> AlbumSortKeys = { keysBuilt += 1; return keys($0) }
        #expect(AlbumOrder.arrange(recent, sort: .recentlyAdded, saved: [], keys: counted).map(\.id) == ["c", "a", "b"],
                "recently added with counted keys")
        #expect(AlbumOrder.arrange(recent, sort: .recentlyAdded, flipped: true, saved: [], keys: counted).map(\.id) == ["b", "a", "c"],
                "recently added flipped with counted keys")
        #expect(["\(keysBuilt)"] == ["0"], "recently added never builds sort keys")
        #expect(ids(.title) == ["a", "b", "c"], "title ignores case")
        #expect(ids(.artist) == ["b", "c", "a"], "artist A to Z")
        #expect(ids(.year) == ["c", "b", "a"], "year newest first")
        let collab = [
            AlbumSortKeys(id: "carti", title: "Die Lit", artist: "Playboi Carti", year: nil, collaborators: ["Playboi Carti"]),
            AlbumSortKeys(id: "both", title: "16*29", artist: "Playboi Carti, Lil Uzi Vert", year: nil,
                          collaborators: ["Playboi Carti", "Lil Uzi Vert"]),
            AlbumSortKeys(id: "uzi", title: "Eternal Atake", artist: "Lil Uzi Vert", year: nil, collaborators: ["Lil Uzi Vert"]),
            AlbumSortKeys(id: "trio", title: "Trio", artist: "A, B, Z", year: nil, collaborators: ["A", "B", "Z"]),
        ]
        #expect(AlbumOrder.arrange(collab, sort: .artist, saved: [], keys: { $0 }).map(\.id) == ["trio", "uzi", "both", "carti"],
                "an album by exactly two artists sits between them; three or more sort like any album")
        #expect(ids(.custom, saved: ["b", "c", "a"]) == ["b", "c", "a"], "custom keeps the saved order")
        #expect(ids(.custom, saved: ["b", "gone", "a"]) == ["c", "b", "a"], "new albums go on top, deleted ones drop out")
        #expect(ids(.custom, saved: []) == ["c", "a", "b"], "no saved order falls back to recently added")
    }

    @Test func movingAndSaving() {
        #expect(AlbumOrder.moving(["a", "b", "c", "d"], "a", to: "c") == ["b", "c", "a", "d"], "drag forward lands on the target spot")
        #expect(AlbumOrder.moving(["a", "b", "c", "d"], "d", to: "b") == ["a", "d", "b", "c"], "drag back lands on the target spot")
        #expect(AlbumOrder.decode(AlbumOrder.encode(["x,y", "z\u{0}w"])) == ["x,y", "z\u{0}w"], "saved order survives odd album keys")
        #expect([AlbumOrder.dropZone(x: 0.5, y: 0.5), AlbumOrder.dropZone(x: 0.1, y: 0.5), AlbumOrder.dropZone(x: 0.9, y: 0.4),
                 AlbumOrder.dropZone(x: 0.5, y: 0.95)].map { $0 == .merge ? "merge" : "move" }
                == ["merge", "move", "move", "move"], "only the middle of an album's cover merges; its sides and title move")
        #expect(AlbumOrder.decode("not json") == [], "a broken saved order reads as empty")
    }

    @Test func edgeScrolling() {
        let band = AlbumOrder.edgeBand
        let top = 100.0, bottom = 800.0
        #expect(near(AlbumOrder.edgeScrollSpeed(y: 450, top: top, bottom: bottom), 0), "a finger in the middle doesn't scroll")
        #expect(near(AlbumOrder.edgeScrollSpeed(y: top + band + 1, top: top, bottom: bottom), 0), "just outside the top band doesn't scroll")
        #expect(near(AlbumOrder.edgeScrollSpeed(y: top, top: top, bottom: bottom), -AlbumOrder.edgeMaxSpeed), "at the top edge it scrolls up at full speed")
        #expect(near(AlbumOrder.edgeScrollSpeed(y: bottom, top: top, bottom: bottom), AlbumOrder.edgeMaxSpeed), "at the bottom edge it scrolls down at full speed")
        #expect(near(AlbumOrder.edgeScrollSpeed(y: bottom - band / 2, top: top, bottom: bottom), AlbumOrder.edgeMaxSpeed / 2), "halfway into the bottom band is half speed")
        #expect(near(AlbumOrder.edgeScrollSpeed(y: top - 50, top: top, bottom: bottom), -AlbumOrder.edgeMaxSpeed), "above the top edge stays at full speed")
    }

    @Test func dragSlots() {
        let grid = ["a": rect(0, 0), "b": rect(1, 0), "c": rect(0, 1), "d": rect(1, 1)]
        var slots = AlbumOrder.Slots(ids: ["a", "b", "c", "d"], frames: grid)
        let overC = CGPoint(x: 40, y: 140)
        #expect(slots.hit(overC, excluding: "a").map { [$0] } ?? [] == ["c"], "the finger over a tile picks that tile")
        #expect(slots.hit(CGPoint(x: 40, y: 40), excluding: "a").map { [$0] } ?? [] == [], "the dragged tile never picks itself")
        if let target = slots.hit(overC, excluding: "a") { slots.move("a", over: target) }
        #expect(slots.ids == ["b", "c", "a", "d"], "dragging a over c puts a in c's place")
        if let again = slots.hit(overC, excluding: "a") { slots.move("a", over: again) }
        #expect(slots.ids == ["b", "c", "a", "d"], "more finger moves in the same spot don't swap the tiles back and forth")
        #expect(slots.hit(overC, excluding: "a").map { [$0] } ?? [] == [], "after the move the spot under the finger is a's own slot")
        #expect(AlbumOrder.reconciled(["b", "a"], ["a", "b"]) == ["b", "a"], "a late save of the same albums keeps the dragged order")
        #expect(AlbumOrder.reconciled(["b", "a"], ["a", "b", "z"]) == ["a", "b", "z"], "a new album resets to the library's order")
    }

    @Test func flippedSorts() {
        #expect(flippedIDs(.title) == ["c", "b", "a"], "title flipped is Z to A")
        #expect(flippedIDs(.artist) == ["a", "c", "b"], "artist flipped is Z to A")
        #expect(flippedIDs(.year) == ["a", "b", "c"], "year flipped is oldest first")
        #expect(flippedIDs(.recentlyAdded) == ["b", "a", "c"], "recently added flipped is oldest first")
        #expect(AlbumOrder.arrange(recent, sort: .custom, flipped: true, saved: ["b", "c", "a"], keys: keys).map(\.id) == ["a", "c", "b"],
                "custom flipped reverses the saved order")
        let undated = recent + [A(id: "n", title: "No Year", artist: "Nobody", year: nil, added: 0)]
        #expect(AlbumOrder.arrange(undated, sort: .year, saved: [], keys: keys).map(\.id).last.map { [$0] } ?? [] == ["n"],
                "an album with no year sits last, newest first")
        #expect(AlbumOrder.arrange(undated, sort: .year, flipped: true, saved: [], keys: keys).map(\.id).last.map { [$0] } ?? [] == ["n"],
                "an album with no year sits last, oldest first too")
    }

    @Test func mostListenedAndChoice() {
        let plays = ["a": 3, "b": 9, "c": 3]
        let playKeys: (A) -> AlbumSortKeys = { AlbumSortKeys(id: $0.id, title: $0.title, artist: $0.artist, year: $0.year, plays: plays[$0.id] ?? 0) }
        #expect(AlbumOrder.arrange(recent, sort: .mostListened, saved: [], keys: playKeys).map(\.id) == ["b", "a", "c"],
                "most listened puts the most played first; ties go by title")
        #expect(AlbumOrder.arrange(recent, sort: .mostListened, flipped: true, saved: [], keys: playKeys).map(\.id) == ["a", "c", "b"],
                "most listened flipped puts the least played first; ties still go by title")

        let choice = AlbumSortChoice(raw: "title")
        #expect([choice.tapped(.title).raw] == ["title.flipped"], "tapping the selected sort again flips it")
        #expect([choice.tapped(.title).tapped(.title).raw] == ["title"], "tapping it a third time flips it back")
        #expect([choice.tapped(.title).tapped(.year).raw] == ["year"], "picking another sort starts it the usual way")
        #expect([AlbumSortChoice(raw: "year").raw, AlbumSortChoice(raw: "nonsense").raw] == ["year", "recentlyAdded"],
                "an old saved sort still loads; an unknown one falls back to recently added")
        #expect([AlbumSort.title, .artist, .year, .recentlyAdded, .mostListened, .color].map { AlbumSortChoice(sort: $0).arrowSymbol }
                == ["chevron.up", "chevron.up", "chevron.down", "chevron.down", "chevron.down", "chevron.up"],
                "A to Z and black-first point up; newest, latest and most played point down")
        #expect([AlbumSortChoice(sort: .title, flipped: true).arrowSymbol] == ["chevron.down"], "a flipped sort turns its chevron over")
    }

    @Test func colorSort() {
        let swatches: [(String, CoverShade?)] = [
            ("purple", shade(0.5, 0.1, 0.8)), ("white", shade(0.97, 0.96, 0.95)), ("green", shade(0.1, 0.7, 0.2)),
            ("black", shade(0.03, 0.03, 0.04)), ("orange", shade(0.95, 0.55, 0.1)), ("blue", shade(0.1, 0.3, 0.9)),
            ("gray", shade(0.5, 0.5, 0.52)), ("yellow", shade(0.95, 0.9, 0.15)), ("red", shade(0.85, 0.08, 0.1)),
            ("none", nil),
        ]
        let colorKeys: ((String, CoverShade?)) -> AlbumSortKeys = { AlbumSortKeys(id: $0.0, title: $0.0, artist: "", year: nil, shade: $0.1) }
        #expect(AlbumOrder.arrange(swatches, sort: .color, saved: [], keys: colorKeys).map(\.0)
                == ["black", "gray", "white", "red", "orange", "yellow", "green", "blue", "purple", "none"],
                "color goes black, gray, white, then the rainbow; a cover with no color yet sits last")
        #expect(AlbumOrder.arrange(swatches, sort: .color, flipped: true, saved: [], keys: colorKeys).map(\.0)
                == ["purple", "blue", "green", "yellow", "orange", "red", "white", "gray", "black", "none"],
                "color flipped runs the other way; no color still sits last")
        let mostlyBlack = Array(repeating: (0.02, 0.02, 0.02), count: 6) + Array(repeating: (0.9, 0.1, 0.1), count: 4)
        #expect([CoverShade.of(pixels: mostlyBlack)?.group.name ?? "none"] == ["black"], "the color covering most of the cover wins")
        #expect([shade(0.9, 0.1, 0.45)?.group.name ?? "none"] == ["red"], "pink counts as red")
        #expect([CoverShade.of(pixels: [])?.group.name ?? "none"] == ["none"], "an empty cover has no color")
    }
}
