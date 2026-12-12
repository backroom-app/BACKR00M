import Foundation
import Testing
@testable import BackroomCore

struct SocialSongFindTests {
    let espresso = ImportedSong(title: "Espresso", artist: "Sabrina Carpenter")
    let birds = ImportedSong(title: "BIRDS OF A FEATHER", artist: "Billie Eilish")

    @Test func theCopyOnThePhoneComesFirst() {
        #expect(SocialSongFind.source(espresso, onPhone: true, kept: ("Espresso", "Sabrina Carpenter")) == .phone)
        #expect(SocialSongFind.source(espresso, onPhone: true, kept: nil) == .phone)
    }

    @Test func aKeptMatchOfTheSameSongPlaysWithoutASearch() {
        #expect(SocialSongFind.source(espresso, onPhone: false, kept: ("Espresso", "Sabrina Carpenter")) == .kept)
        #expect(SocialSongFind.source(espresso, onPhone: false, kept: ("espresso", "Sabrina Carpenter & Friends")) == .kept)
    }

    @Test func aKeptMatchOfAnotherSongIsDoubted() {
        #expect(SocialSongFind.source(espresso, onPhone: false, kept: ("Espresso", "Some Cover Band")) == .doubted)
        #expect(SocialSongFind.source(espresso, onPhone: false, kept: ("Please Please Please", "Sabrina Carpenter")) == .doubted)
    }

    @Test func nothingKeptMeansTheCatalog() {
        #expect(SocialSongFind.source(espresso, onPhone: false, kept: nil) == .catalog)
    }

    @Test func theSameRecordingIsPickedAmongTheHitsNotTheTopOne() {
        let hits = [("Espresso (Karaoke)", "Sing King"), ("Espresso", "Lofi Covers"), ("Espresso", "Sabrina Carpenter")]
        #expect(SocialSongFind.pick(espresso, among: hits) == 2)
    }

    @Test func noHitByThatArtistKeepsNothing() {
        #expect(SocialSongFind.pick(espresso, among: [("Espresso", "Lofi Covers"), ("Espresso", "Piano Tribute")]) == nil)
        #expect(SocialSongFind.pick(espresso, among: []) == nil)
    }

    @Test func onlyTheFirstFiveHitsCount() {
        let filler = Array(repeating: ("Espresso", "Somebody Else"), count: SocialSongFind.searchSize)
        #expect(SocialSongFind.pick(espresso, among: filler + [("Espresso", "Sabrina Carpenter")]) == nil)
        #expect(SocialSongFind.searchSize == 5)
    }

    @Test func theFifthHitStillCounts() {
        let filler = Array(repeating: ("Espresso", "Somebody Else"), count: SocialSongFind.searchSize - 1)
        #expect(SocialSongFind.pick(espresso, among: filler + [("Espresso", "Sabrina Carpenter")]) == SocialSongFind.searchSize - 1,
                "the same recording at the last searched place is picked (review c, tests-6)")
    }

    @Test func oneTitleByTwoArtistsWarmsBoth() {
        let other = ImportedSong(title: "Espresso", artist: "Lofi Covers")
        #expect(SocialSongFind.warming([espresso, other], ready: { _ in false }) == [espresso, other], "two songs that share a title are two songs (review c, tests-6)")
    }

    @Test func aProfileWarmsOnlySongsNotFoundYet() {
        let ready: Set<String> = ["Espresso"]
        let warmed = SocialSongFind.warming([espresso, birds], ready: { ready.contains($0.title) })
        #expect(warmed == [birds])
    }

    @Test func aProfileWarmsEachSongOnce() {
        let again = ImportedSong(title: "espresso", artist: "Sabrina Carpenter feat. Nobody")
        #expect(SocialSongFind.warming([espresso, again, birds], ready: { _ in false }) == [espresso, birds])
    }

    @Test func aProfileSpendsAtMostFourSearches() {
        let many = (1...9).map { ImportedSong(title: "Song \($0)", artist: "Artist \($0)") }
        let warmed = SocialSongFind.warming(many, ready: { _ in false })
        #expect(warmed == Array(many.prefix(4)))
        #expect(SocialSongFind.warmMost == 4)
    }

    func item(_ title: String, _ artist: String) -> MediaItem {
        MediaItem(id: "\(title) \(artist)", title: title, artistName: artist, albumTitle: nil, albumArtistName: nil,
                  duration: nil, artworkURL: nil, source: .createTrack(trackID: title))
    }

    @MainActor @Test func aKeptMatchGivesTheItemAndNeverSearches() async {
        let kept = item("Espresso", "Sabrina Carpenter")
        var searches = 0
        var drops = 0
        let found = await SocialSongFind.item(espresso, onPhone: nil, kept: kept, drop: { drops += 1 }) {
            searches += 1
            return item("Espresso", "Lofi Covers")
        }
        #expect(found == kept)
        #expect(searches == 0)
        #expect(drops == 0)
    }

    @MainActor @Test func thePhonesCopyGivesTheItemAndNeverSearches() async {
        let local = item("Espresso", "Sabrina Carpenter")
        var searches = 0
        let found = await SocialSongFind.item(espresso, onPhone: local, kept: nil, drop: {}) {
            searches += 1
            return nil
        }
        #expect(found == local)
        #expect(searches == 0)
    }

    @MainActor @Test func aDoubtedKeptMatchIsDroppedThenSearchedOnce() async {
        let fresh = item("Espresso", "Sabrina Carpenter")
        var steps: [String] = []
        let found = await SocialSongFind.item(espresso, onPhone: nil, kept: item("Espresso", "Some Cover Band"), drop: { steps.append("drop") }) {
            steps.append("search")
            return fresh
        }
        #expect(found == fresh)
        #expect(steps == ["drop", "search"])
    }

    @MainActor @Test func nothingKeptSearchesOnceAndDropsNothing() async {
        var steps: [String] = []
        let found = await SocialSongFind.item(birds, onPhone: nil, kept: nil, drop: { steps.append("drop") }) {
            steps.append("search")
            return nil
        }
        #expect(found == nil)
        #expect(steps == ["search"])
    }

    @Test func readyIsThePhonesCopyOrAKeptMatchOnly() {
        let local = item("Espresso", "Sabrina Carpenter")
        let kept = item("espresso", "Sabrina Carpenter")
        #expect(SocialSongFind.ready(espresso, onPhone: local, kept: kept) == local)
        #expect(SocialSongFind.ready(espresso, onPhone: nil, kept: kept) == kept)
        #expect(SocialSongFind.ready(espresso, onPhone: nil, kept: item("Espresso", "Some Cover Band")) == nil)
        #expect(SocialSongFind.ready(espresso, onPhone: nil, kept: nil) == nil)
    }

    @Test func chosenIsTheHitOfTheSameRecording() {
        let hits = [item("Espresso (Karaoke)", "Sing King"), item("Espresso", "Sabrina Carpenter")]
        #expect(SocialSongFind.chosen(espresso, among: hits) == hits[1])
        #expect(SocialSongFind.chosen(espresso, among: [item("Espresso", "Lofi Covers")]) == nil)
    }

    @MainActor final class Shelf: SocialSongFind.Shelf {
        var memory: [String: MediaItem] = [:]
        var saved: [String: MediaItem] = [:]
        var restores: [String] = []
        var dropped: [String] = []

        func cached(_ key: String) -> StoreLookup<MediaItem> {
            memory[key].map { .fresh($0) } ?? .notReady
        }

        func restore(_ key: String) async -> MediaItem? {
            restores.append(key)
            return saved[key]
        }

        func put(_ value: MediaItem, for key: String) {
            memory[key] = value
        }

        func invalidate(_ key: String) {
            dropped.append(key)
            memory[key] = nil
        }
    }

    @Test func theKeyIsTheSongsMatchKey() {
        #expect(SocialSongFind.key(espresso) == CatalogMerge.matchKey(title: "Espresso", artist: "Sabrina Carpenter"))
        #expect(SocialSongFind.query(espresso) == "Sabrina Carpenter Espresso", "the catalog is searched for the artist and the title")
    }

    @Test func thePhonesCopyIsFoundByItsKey() {
        let local = item("espresso", "SABRINA CARPENTER")
        #expect(SocialSongFind.onPhone(espresso, among: [item("Taste", "Sabrina Carpenter"), local]) == local)
        #expect(SocialSongFind.onPhone(espresso, among: [item("Taste", "Sabrina Carpenter")]) == nil)
    }

    @MainActor @Test func readyReadsTheKeptMatchUnderTheSongsKey() {
        let shelf = Shelf()
        let kept = item("Espresso", "Sabrina Carpenter")
        shelf.memory[SocialSongFind.key(espresso)] = kept
        #expect(SocialSongFind.ready(espresso, phone: [], shelf: shelf) == kept, "a song found once plays from its kept match")
        #expect(SocialSongFind.ready(birds, phone: [], shelf: shelf) == nil, "another song's match is not this one's")
        let local = item("Espresso", "Sabrina Carpenter")
        #expect(SocialSongFind.ready(espresso, phone: [local], shelf: Shelf()) == local)
    }

    @MainActor @Test func aFoundSongIsKeptUnderItsKeySoItPlaysAtOnceNextTime() async {
        let shelf = Shelf()
        let real = item("Espresso", "Sabrina Carpenter")
        var asked: [String] = []
        var limits: [Int] = []
        let found = await SocialSongFind.item(espresso, phone: [], shelf: shelf) { words, limit in
            asked.append(words)
            limits.append(limit)
            return [item("Espresso (Karaoke)", "Sing King"), real]
        }
        #expect(found == real)
        #expect(asked == ["Sabrina Carpenter Espresso"])
        #expect(limits == [SocialSongFind.searchSize])
        #expect(shelf.memory[SocialSongFind.key(espresso)] == real)
        #expect(SocialSongFind.ready(espresso, phone: [], shelf: shelf) == real)
    }

    @MainActor @Test func aMatchSavedByAnEarlierLaunchIsReadBeforeSearching() async {
        let shelf = Shelf()
        let real = item("Espresso", "Sabrina Carpenter")
        shelf.saved[SocialSongFind.key(espresso)] = real
        var searches = 0
        let found = await SocialSongFind.item(espresso, phone: [], shelf: shelf) { _, _ in
            searches += 1
            return []
        }
        #expect(found == real)
        #expect(searches == 0)
        #expect(shelf.restores == [SocialSongFind.key(espresso)])
    }

    @MainActor @Test func theCopyOnThePhoneNeedsNoSavedMatch() async {
        let shelf = Shelf()
        let local = item("Espresso", "Sabrina Carpenter")
        let found = await SocialSongFind.item(espresso, phone: [local], shelf: shelf) { _, _ in [] }
        #expect(found == local)
        #expect(shelf.restores.isEmpty)
    }

    @MainActor @Test func aDoubtedKeptMatchIsDroppedUnderItsKey() async {
        let shelf = Shelf()
        let key = SocialSongFind.key(espresso)
        shelf.memory[key] = item("Espresso", "Some Cover Band")
        let real = item("Espresso", "Sabrina Carpenter")
        let found = await SocialSongFind.item(espresso, phone: [], shelf: shelf) { _, _ in [real] }
        #expect(found == real)
        #expect(shelf.dropped == [key])
        #expect(shelf.memory[key] == real)
    }
}
