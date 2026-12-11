import Foundation
import Testing
@testable import BackroomCore

struct ArtistSectionOrderTests {
    @Test func order() {
        let standard = ArtistSectionOrder.arranged(saved: [])
        #expect(standard == [.topSongs, .essentials, .albums, .groups, .videos, .playlists, .singles, .appearsOn,
                          .moreToHear, .about, .similar], "Apple's order, with your groups right below Albums and above Music Videos")
        #expect(ArtistSectionOrder.arranged(saved: ArtistSectionOrder.saved(standard)) == standard, "a saved order reads back the same")

        let groupsFirst = ArtistSectionOrder.moving(standard, from: IndexSet(integer: 3), to: 0)
        #expect(groupsFirst.first == .groups, "dragging your groups to the top puts them first")
        #expect(Array(groupsFirst.dropFirst()) == standard.filter { $0 != .groups }, "the other sections keep their order")
        #expect(ArtistSectionOrder.arranged(saved: ArtistSectionOrder.saved(groupsFirst)) == groupsFirst, "the moved order is kept")

        let down = ArtistSectionOrder.moving(standard, from: IndexSet(integer: 0), to: 3)
        #expect(Array(down.prefix(4)) == [.essentials, .albums, .topSongs, .groups], "dragging Top Songs down lands where it was dropped")
        #expect(ArtistSectionOrder.moving(standard, from: IndexSet(integer: 10), to: 11) == standard, "dropping a section in its own place changes nothing")

        let partly: Set<ArtistShelf> = [.similar, .topSongs, .videos]
        #expect(ArtistSectionOrder.arranged(saved: ["similar", "topSongs", "videos"]).filter(partly.contains) == [.similar, .topSongs, .videos], "saved sections keep their saved order")
        let older = ArtistSectionOrder.arranged(saved: ["albums", "topSongs", "videos", "essentials"])
        #expect(older.firstIndex(of: .groups).map { $0 - 1 }.map { older[$0] } == .albums, "a section the saved order doesn't know yet lands right after the one it follows in Apple's order")
        #expect(ArtistSectionOrder.arranged(saved: ["gone", "albums", "albums"]).filter { $0 == .albums }.count == 1, "unknown and repeated saved names are dropped")
        #expect(Set(ArtistSectionOrder.arranged(saved: ["gone"])).count == ArtistShelf.allCases.count, "every section is always there once")

        #expect(ArtistSectionOrder.libraryPages(standard) == [.albums, .groups, .singles, .compilations, .featured], "See All pages follow the page's order: Albums, your groups, Singles & EPs, then Appears On")
        #expect(ArtistSectionOrder.libraryPages(ArtistSectionOrder.moving(standard, from: IndexSet(integer: 6), to: 0)) == [.singles, .albums, .groups, .compilations, .featured], "moving Singles & EPs up moves its See All page up too")
        #expect(ArtistSectionOrder.libraryPage(for: .singles) == .singles, "See All on Singles & EPs opens that page")
        #expect(ArtistSectionOrder.libraryPage(for: .appearsOn) == .featured, "See All on Appears On opens the features page")
        #expect(ArtistSectionOrder.libraryPage(for: .videos) == nil, "Music Videos has no library page")
    }
}
