import Testing
@testable import BackroomCore

struct DeluxeFoldTests {
    private func sameWhen(_ pairs: [String: String], unknown: Set<String> = []) -> (String, String) -> Bool? {
        { standard, deluxe in
            if unknown.contains("\(standard)|\(deluxe)") { return nil }
            return pairs[standard] == deluxe
        }
    }

    @Test func deluxeThatAddsSongsIsOneAlbum() {
        let plan = DeluxeFold.plan(standard: ["s1", "s2", "s3"], deluxe: ["d1", "d2", "d3", "x1", "x2"],
                                   same: sameWhen(["s1": "d1", "s2": "d2", "s3": "d3"]))
        #expect(plan == .oneAlbum(extras: ["x1", "x2"]), "every standard song is on the deluxe: one page with the extras under Deluxe")
    }

    @Test func remasterOnTheDeluxeSwipes() {
        let plan = DeluxeFold.plan(standard: ["s1", "s2", "s3"], deluxe: ["d1", "d2", "d3", "x1"],
                                   same: sameWhen(["s1": "d1", "s3": "d3"]))
        #expect(plan == .swipe, "a standard song that is another master on the deluxe keeps the swipe")
    }

    @Test func reorderedTracksAreStillOneAlbum() {
        let plan = DeluxeFold.plan(standard: ["s1", "s2", "s3"], deluxe: ["x1", "d3", "d1", "x2", "d2"],
                                   same: sameWhen(["s1": "d1", "s2": "d2", "s3": "d3"]))
        #expect(plan == .oneAlbum(extras: ["x1", "x2"]), "order does not matter; the extras keep the deluxe's order")
    }

    @Test func deluxeThatDropsASongSwipes() {
        let plan = DeluxeFold.plan(standard: ["s1", "s2", "s3"], deluxe: ["d1", "d2", "x1"],
                                   same: sameWhen(["s1": "d1", "s2": "d2"]))
        #expect(plan == .swipe, "a deluxe missing a standard song is not standard plus extras")
    }

    @Test func sameSongsOnlyIsOneAlbumWithNoExtras() {
        let plan = DeluxeFold.plan(standard: ["s1", "s2"], deluxe: ["d2", "d1"],
                                   same: sameWhen(["s1": "d1", "s2": "d2"]))
        #expect(plan == .oneAlbum(extras: []))
    }

    @Test func unheardPairsWait() {
        let notYet = DeluxeFold.plan(standard: ["s1", "s2"], deluxe: ["d1", "d2", "x1"],
                                     same: sameWhen(["s1": "d1"], unknown: ["s2|d2"]))
        #expect(notYet == .waiting, "a standard song not compared yet decides nothing")
        let extraUnknown = DeluxeFold.plan(standard: ["s1"], deluxe: ["d1", "x1"],
                                           same: sameWhen(["s1": "d1"], unknown: ["s1|x1"]))
        #expect(extraUnknown == .waiting, "a deluxe song not compared yet is not called an extra")
        let differs = DeluxeFold.plan(standard: ["s1", "s2"], deluxe: ["d1", "d2"],
                                      same: sameWhen([:], unknown: ["s1|d1"]))
        #expect(differs == .swipe, "a standard song every deluxe song was heard against swipes at once")
    }

    @Test func emptyEditionsSwipe() {
        #expect(DeluxeFold.plan(standard: [], deluxe: ["d1"], same: { _, _ in true }) == .swipe)
        #expect(DeluxeFold.plan(standard: ["s1"], deluxe: [], same: { _, _ in true }) == .swipe)
    }

    @Test func aDeluxeFolderOfOnlyItsExtrasFoldsIn() {
        #expect(DeluxeFold.onlyExtras(standard: ["one", "two"], deluxe: ["three", "four"]),
                "a deluxe downloaded as just its extra songs sits under the standard")
        #expect(!DeluxeFold.onlyExtras(standard: ["one", "two"], deluxe: ["two", "three"]),
                "a deluxe that has a standard song too is compared by sound")
        #expect(!DeluxeFold.onlyExtras(standard: ["one"], deluxe: []))
        #expect(!DeluxeFold.onlyExtras(standard: [], deluxe: ["one"]))
    }
}
