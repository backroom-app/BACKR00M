import Foundation
import Testing
@testable import BackroomCore

struct DuplicateFinderTests {
    typealias C = DuplicateFinder.Copy

    @Test func groupsKeepTheBestCopy() throws {
        let quality = [
            "n1": C(trackID: "n1", isLossless: true, bitrate: 1000, bytes: 52),
            "n2": C(trackID: "n2", isLossless: false, bitrate: 256, bytes: 10),
            "r1": C(trackID: "r1", isLossless: false, bitrate: 192, bytes: 7),
            "r2": C(trackID: "r2", isLossless: true, bitrate: 900, bytes: 38),
            "r3": C(trackID: "r3", isLossless: false, bitrate: 320, bytes: 12),
            "s1": C(trackID: "s1", isLossless: false, bitrate: 256, bytes: 9),
            "s2": C(trackID: "s2", isLossless: false, bitrate: 256, bytes: 11)
        ]
        let groups = DuplicateFinder.groups([["n2", "n1"], ["r1", "r2", "r3"], ["s1", "s2"], ["gone", "n9"]], quality: quality)
        try #require(groups.allSatisfy { !$0.ids.isEmpty } && Set(groups.map { $0.ids[0] }).count == groups.count, "every group names one distinct copy to keep")
        let byKeep = Dictionary(uniqueKeysWithValues: groups.map { ($0.ids[0], $0) })

        #expect(byKeep["n1"]?.archive == ["n2"], "the lossless copy is kept")
        #expect(byKeep["r2"]?.archive == ["r3", "r1"], "best quality kept, the rest listed best first")
        #expect(byKeep["s2"]?.archive == ["s1"], "same format: the bigger file is kept")
        #expect(groups.count == 3, "a group whose files are gone is dropped")
        #expect(DuplicateFinder.archiveCount(groups) == 4, "four copies to archive")
        var chosen = byKeep["r2"]!
        chosen = chosen.keeping(["r1"])
        #expect(chosen.keep == "r1" && Set(chosen.archive) == ["r2", "r3"], "keeping one other copy archives the rest")
        #expect(byKeep["r2"]!.keeping(["r1", "r2"]).archive == ["r3"], "keeping two copies archives only the third")
        #expect(byKeep["r2"]!.keeping([]).archive.isEmpty, "keeping none archives nothing (the button is off)")
        var review = DuplicateFinder.Review(groups)
        #expect(review.cards == ["n2", "r3", "r1", "s1"], "review shows every copy that would be archived, never the best copy")
        #expect(review.current == "n2" && review.next == "r3", "the first card is up and the next waits under it")
        review.decide(keep: false)
        review.decide(keep: true)
        #expect(review.current == "r1" && review.archived == ["n2"], "left archives, right keeps")
        #expect(review.remaining == ["r1", "s1"], "Keep Best during review archives only the cards not swiped yet")
        review.decide(keep: false)
        review.decide(keep: false)
        #expect(review.done && review.current == nil && review.archived == ["n2", "r1", "s1"], "after the last card the deck is done")
        review.decide(keep: false)
        #expect(review.archived.count == 3, "a swipe after the end does nothing")
    }

    @Test func progressCountsSongs() {
        let pairs = [("a", "b"), ("a", "c"), ("d", "e")]
        #expect(DuplicateFinder.songProgress(pairs, done: 0) == (0, 5), "progress counts songs, not pairs: 0 of 5 before listening")
        #expect(DuplicateFinder.songProgress(pairs, done: 1) == (1, 5), "a song is done once all its pairs are heard (b yes, a not yet)")
        #expect(DuplicateFinder.songProgress(pairs, done: 2) == (3, 5), "after a's last pair: a, b, c done")
        #expect(DuplicateFinder.songProgress(pairs, done: 3) == (5, 5), "all songs heard")
    }

    @Test func automaticTakesOnlyIdenticalTwins() {
        let twins = [
            "t1": C(trackID: "t1", isLossless: false, bitrate: 258, bytes: 9_900_000, codec: "AAC"),
            "t2": C(trackID: "t2", isLossless: false, bitrate: 256, bytes: 9_800_000, codec: "AAC"),
            "t3": C(trackID: "t3", isLossless: false, bitrate: 128, bytes: 4_900_000, codec: "AAC"),
            "t4": C(trackID: "t4", isLossless: true, bitrate: 900, bytes: 31_000_000, codec: "ALAC"),
            "t5": C(trackID: "t5", isLossless: false, bitrate: 256, bytes: 9_800_000, codec: "MP3"),
        ]
        let twinGroups = DuplicateFinder.groups([["t1", "t2", "t3", "t4", "t5"]], quality: twins)
        #expect(DuplicateFinder.automatic(twinGroups, quality: twins) == ["t2"], "only the same-quality twin goes without asking (\(DuplicateFinder.automatic(twinGroups, quality: twins)))")
        #expect(DuplicateFinder.automatic(twinGroups, quality: twins, keptByHand: ["t2"]).isEmpty, "a copy kept by hand is never removed automatically")
        #expect(!DuplicateFinder.identical(twins["t1"]!, twins["t3"]!), "a different bitrate is a question, not a removal")
        #expect(!DuplicateFinder.identical(twins["t2"]!, twins["t5"]!), "a different format is a question, not a removal")
        #expect(!DuplicateFinder.identical(C(trackID: "u1", isLossless: false, bitrate: 256, bytes: 1), C(trackID: "u2", isLossless: false, bitrate: 256, bytes: 1)), "an unknown format is never removed automatically")
    }
}
