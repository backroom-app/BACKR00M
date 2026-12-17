import Foundation
import Testing
@testable import BackroomCore

struct DownloadResumeTests {
    @Test func aBackgroundBatchIsDropped() {
        #expect(DownloadPlan.resumeRoute(automatic: true, favorites: nil) == .drop, "Auto Download plans again at launch, so its saved batch is not resumed")
    }

    @Test func aUserBatchResumes() {
        #expect(DownloadPlan.resumeRoute(automatic: false, favorites: nil) == .batch, "a batch the user started resumes whole at launch")
        #expect(DownloadPlan.resumeRoute(automatic: nil, favorites: false) == .batch, "a saved entry from before the flags resumes as a batch")
    }

    @Test func aFavoriteSongResumesIntoFavorites() {
        #expect(DownloadPlan.resumeRoute(automatic: false, favorites: true) == .favoritesSong, "a single song downloaded for Favorites resumes into the Favorites folder, never into the library, after the app closes mid-download")
    }
}
