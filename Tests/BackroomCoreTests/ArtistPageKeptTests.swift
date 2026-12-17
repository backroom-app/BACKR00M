import Foundation
import Testing
@testable import BackroomCore

struct ArtistPageKeptTests {
    @Test func keptFacts() {
        var saved = AppleArtistPage()
        saved.bannerURL = URL(string: "https://example.com/old.jpg")
        saved.bio = "Saved bio"
        saved.bornDate = "1986-10-24"
        saved.origin = "Toronto"

        var refreshed = AppleArtistPage()
        refreshed.bannerURL = URL(string: "https://example.com/new.jpg")

        let kept = AppleArtistPage.kept(old: saved, new: refreshed, scraped: true)
        #expect(kept?.bannerURL == refreshed.bannerURL, "a refreshed page wins")
        #expect(kept?.bornDate == "1986-10-24", "a failed facts lookup keeps the saved birth date")
        #expect(kept?.origin == "Toronto", "a failed facts lookup keeps the saved hometown")
        #expect(kept?.bio == "Saved bio", "a failed bio lookup keeps the saved bio")

        refreshed.origin = "Compton"
        refreshed.bio = "New bio"
        let updated = AppleArtistPage.kept(old: saved, new: refreshed, scraped: true)
        #expect(updated?.origin == "Compton" && updated?.bio == "New bio", "new facts replace saved ones")
    }

    @Test func totalFailure() {
        var saved = AppleArtistPage()
        saved.bio = "Saved bio"
        #expect(!AppleArtistPage.isTotalFailure(landedParts: 0, page: saved), "an Apple page that loaded is saved even when songs, albums and videos all failed")
        #expect(AppleArtistPage.isTotalFailure(landedParts: 0, page: nil), "nothing loaded is a failure")
        #expect(!AppleArtistPage.isTotalFailure(landedParts: 1, page: nil), "one part loaded is not a failure")
    }
}
