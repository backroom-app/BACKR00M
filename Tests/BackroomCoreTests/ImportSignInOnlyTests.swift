import Foundation
import Testing
@testable import BackroomCore

struct ImportSignInOnlyTests {
    @Test func spotifyAndYouTubeMusicNeedNoExportFile() {
        #expect(!ImportService.spotify.readsExportFile, "owner Dec 14: Spotify imports without a CSV or export file")
        #expect(!ImportService.youtubeMusic.readsExportFile, "owner Dec 15: YouTube Music imports without Google Takeout")
        #expect(ImportService.tidal.readsExportFile && ImportService.appleMusic.readsExportFile)
    }

    @Test func stepsNameNoExportFileForSignInServices() {
        for service in [ImportService.spotify, .youtubeMusic] {
            #expect(!service.steps.contains { $0.contains("Choose Export File") || $0.contains("takeout") }, "\(service.rawValue) steps still ask for a file")
        }
    }
}
