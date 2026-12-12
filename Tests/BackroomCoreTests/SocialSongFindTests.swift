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
}
