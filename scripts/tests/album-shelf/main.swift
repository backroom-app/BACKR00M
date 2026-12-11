import Foundation

var failures = 0
func check(_ ok: Bool, _ what: String) {
    if ok { print("ok: \(what)") } else { print("FAIL: \(what)"); failures += 1 }
}

struct Card {
    let id: String
    var versions: [String] = []
}

func order(_ cards: [Card]) -> [String] {
    AlbumShelfOrder.releases(cards, id: \.id) { card in
        card.versions.count > 1 ? card.versions.map { Card(id: $0) } : [card]
    }.map(\.id)
}

let carti = [
    Card(id: "MUSIC", versions: ["MUSIC", "MUSIC - SORRY 4 DA WAIT"]),
    Card(id: "Whole Lotta Red"),
    Card(id: "Die Lit"),
]
let albums = order(carti)
check(albums == ["MUSIC", "MUSIC - SORRY 4 DA WAIT", "Whole Lotta Red", "Die Lit"],
      "on an artist page a deluxe is its own entry, right after its regular album, in release order")

let both = [
    Card(id: "Donda", versions: ["Donda", "Donda (Deluxe)"]),
    Card(id: "Donda (Deluxe)"),
    Card(id: "Jesus Is King"),
]
check(order(both) == ["Donda", "Donda (Deluxe)", "Jesus Is King"], "a deluxe the page lists itself shows once")

let deluxeCard = [Card(id: "Graduation (Deluxe)", versions: ["Graduation", "Graduation (Deluxe)"]), Card(id: "Yeezus")]
check(order(deluxeCard) == ["Graduation", "Graduation (Deluxe)", "Yeezus"], "a card for the deluxe still keeps the regular first")

let shelf = AlbumShelf(albums, opening: "Whole Lotta Red", by: { $0 })
check(shelf?.index == 2, "the album opens at its own place in the section")
check(shelf.map { $0.entries[$0.index - 1] } == "MUSIC - SORRY 4 DA WAIT", "swiping back from Whole Lotta Red reaches the MUSIC deluxe")
check(shelf?.arrows == PagerArrows(back: true, forward: true), "a middle album shows arrows both ways")

let first = AlbumShelf(albums, opening: "MUSIC", by: { $0 })
check(first?.arrows == PagerArrows(back: false, forward: true), "the section's first album only points forward")
let last = AlbumShelf(albums, opening: "Die Lit", by: { $0 })
check(last?.arrows == PagerArrows(back: true, forward: false), "the section's last album only points back")
check(AlbumShelf(["Donda"], opening: "Donda", by: { $0 })?.arrows == PagerArrows.none, "a lone album shows no arrows")
check(AlbumShelf(albums, opening: "Yeezus", by: { $0 }) == nil, "an album missing from the section opens on its own")
check(PagerArrows.at(5, count: 2) == PagerArrows(back: true, forward: false), "a page past the end points back only")

if failures > 0 { exit(1) }
