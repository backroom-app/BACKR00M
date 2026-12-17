import Foundation
import Testing
@testable import BackroomCore

struct SpotifyImportProblemTests {
    @Test func spotifysAnswersBecomePlainReasons() {
        #expect(SpotifyImportProblem.of(status: 200, retryAfter: nil) == nil)
        #expect(SpotifyImportProblem.of(status: 404, retryAfter: nil) == .notReadable, "Spotify answers 404 for its own mixes and private playlists")
        #expect(SpotifyImportProblem.of(status: 403, retryAfter: nil) == .notReadable)
        #expect(SpotifyImportProblem.of(status: 429, retryAfter: 29.2) == .limited(seconds: 30))
        #expect(SpotifyImportProblem.of(status: 500, retryAfter: nil) == .answered(status: 500))
        #expect(SpotifyImportProblem.notReadable.notice.text.contains("Discover Weekly"))
        #expect(SpotifyImportProblem.limited(seconds: 30).notice.text.contains("30 s"))
        #expect(!SpotifyImportProblem.limited(seconds: nil).notice.text.contains(" s before"))
        #expect(SpotifyImportProblem.noAppKey.notice.text.contains("Import from Spotify"), "the link needs an app key; the reason names the way that doesn't")
    }

    @Test func aShortWaitIsWaitedALongOneIsReported() {
        #expect(SpotifyImportProblem.wait(retryAfter: 30, refusals: 1) == 30, "Spotify's own Retry-After is waited")
        #expect(SpotifyImportProblem.wait(retryAfter: 86_400, refusals: 1) == nil, "a wait of a day is reported, not waited")
        #expect(SpotifyImportProblem.wait(retryAfter: nil, refusals: 1) == 60)
        #expect(SpotifyImportProblem.wait(retryAfter: nil, refusals: 2) == 120)
        #expect(SpotifyImportProblem.wait(retryAfter: 1, refusals: SpotifyImportProblem.refusalsInARow) == nil, "five refusals in a row stop the read")
    }

    @Test func eachSignInSiteNamesAWayItHas() {
        #expect(WebImportSite.spotify.readFailed.text.contains("Sign In Again"))
        #expect(!WebImportSite.spotify.readFailed.text.contains("Export File"), "Spotify has no Choose Export File")
        #expect(!WebImportSite.youtubeMusic.readFailed.text.contains("Export File"), "YouTube Music has no Choose Export File")
        for site in [WebImportSite.tidal, .soundcloud, .deezer] {
            #expect(site.readFailed.text.contains("Choose Export File"))
        }
        #expect(!ImportService.spotify.readsExportFile && !ImportService.youtubeMusic.readsExportFile)
    }

    @Test func aPastedLinkThatIsNotAPlaylistSaysWhy() {
        #expect(LibraryImportFile.spotifyLinkProblem("https://spotify.link/AbC123").text.contains("short spotify.link"))
        #expect(LibraryImportFile.spotifyLinkProblem("https://open.spotify.com/album/4aawyAB9vmqN3uQ7FjRGTy").text.contains("playlists only"))
        #expect(LibraryImportFile.spotifyLinkProblem("https://open.spotify.com/track/7ouMYWpwJ422jRcDASZB7P?si=1").text.contains("playlists only"))
        #expect(LibraryImportFile.spotifyLinkProblem(nil).text.hasPrefix("Copy a Spotify playlist link"))
        #expect(LibraryImportFile.spotifyLinkProblem("hello").text.hasPrefix("Copy a Spotify playlist link"))
    }
}
