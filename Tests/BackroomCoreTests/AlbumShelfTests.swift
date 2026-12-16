import Foundation
import Testing
@testable import BackroomCore

struct AlbumShelfTests {
    struct Card {
        let id: String
        var versions: [String] = []
    }

    func order(_ cards: [Card]) -> [String] {
        AlbumShelfOrder.releases(cards, id: \.id) { card in
            card.versions.count > 1 ? card.versions.map { Card(id: $0) } : [card]
        }.map(\.id)
    }

    struct Listing {
        let id: String
        let name: String
        var explicit = true
    }

    func one(_ items: [Listing], keeping kept: Set<String> = []) -> [String] {
        AlbumShelfOrder.oneEach(items, keeping: kept, id: \.id, name: \.name, isExplicit: \.explicit).map(\.id)
    }

    @Test func shelfOrder() {
        let carti = [
            Card(id: "MUSIC", versions: ["MUSIC", "MUSIC - SORRY 4 DA WAIT"]),
            Card(id: "Whole Lotta Red"),
            Card(id: "Die Lit"),
        ]
        let albums = order(carti)
        #expect(albums == ["MUSIC", "MUSIC - SORRY 4 DA WAIT", "Whole Lotta Red", "Die Lit"], "on an artist page a deluxe is its own entry, right after its regular album, in release order")

        let both = [
            Card(id: "Donda", versions: ["Donda", "Donda (Deluxe)"]),
            Card(id: "Donda (Deluxe)"),
            Card(id: "Jesus Is King"),
        ]
        #expect(order(both) == ["Donda", "Donda (Deluxe)", "Jesus Is King"], "a deluxe the page lists itself shows once")

        let deluxeCard = [Card(id: "Graduation (Deluxe)", versions: ["Graduation", "Graduation (Deluxe)"]), Card(id: "Yeezus")]
        #expect(order(deluxeCard) == ["Graduation", "Graduation (Deluxe)", "Yeezus"], "a card for the deluxe still keeps the regular first")

        let shelf = AlbumShelf(albums, opening: "Whole Lotta Red", by: { $0 })
        #expect(shelf?.index == 2, "the album opens at its own place in the section")
        #expect(shelf.map { $0.entries[$0.index - 1] } == "MUSIC - SORRY 4 DA WAIT", "swiping back from Whole Lotta Red reaches the MUSIC deluxe")
        #expect(shelf?.arrows == PagerArrows(back: true, forward: true), "a middle album shows arrows both ways")

        let first = AlbumShelf(albums, opening: "MUSIC", by: { $0 })
        #expect(first?.arrows == PagerArrows(back: false, forward: true), "the section's first album only points forward")
        let last = AlbumShelf(albums, opening: "Die Lit", by: { $0 })
        #expect(last?.arrows == PagerArrows(back: true, forward: false), "the section's last album only points back")
        #expect(AlbumShelf(["Donda"], opening: "Donda", by: { $0 })?.arrows == PagerArrows.none, "a lone album shows no arrows")
        #expect(AlbumShelf(albums, opening: "Yeezus", by: { $0 }) == nil, "an album missing from the section opens on its own")
        #expect(PagerArrows.at(5, count: 2) == PagerArrows(back: true, forward: false), "a page past the end points back only")

        let pluto = [
            Listing(id: "p1", name: "pluto x baby pluto"),
            Listing(id: "p2", name: "pluto x baby pluto", explicit: false),
            Listing(id: "d1", name: "pluto x baby pluto (deluxe)"),
            Listing(id: "d2", name: "pluto x baby pluto (deluxe)", explicit: false),
        ]
        #expect(one(pluto) == ["p1", "d1"], "Apple's clean twin of an album is not a second card (Pluto x Baby Pluto showed four times)")
        #expect(one(pluto, keeping: ["d2"]) == ["p1", "d2"], "the listing the page itself shows is the one kept")
        let atake = [
            Listing(id: "15", name: "eternal atake 2"),
            Listing(id: "19", name: "eternal atake 2"),
            Listing(id: "16", name: "eternal atake 2", explicit: false),
        ]
        #expect(one(atake, keeping: ["19"]) == ["19"], "three listings of one album show once, as the page's own listing")
        #expect(one(atake) == ["15"], "with no page listing the first explicit one is kept")
        let cleanOnly = [Listing(id: "c", name: "kids album", explicit: false), Listing(id: "x", name: "other")]
        #expect(one(cleanOnly) == ["c", "x"], "an album Apple has only clean still shows")
        #expect(one([Listing(id: "w1", name: "weezer"), Listing(id: "w2", name: "weezer"), Listing(id: "w3", name: "weezer", explicit: false)],
                 keeping: ["w1", "w2"]) == ["w1", "w2"], "two albums the page itself lists under one name both stay")
        #expect(one([Listing(id: "a", name: "a", explicit: false), Listing(id: "b", name: "a")]) == ["b"], "the explicit listing takes the clean one's place, not a later one")
    }
}
