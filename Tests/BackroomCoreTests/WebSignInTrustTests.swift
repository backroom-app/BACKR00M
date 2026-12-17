import Foundation
import Testing
@testable import BackroomCore

struct WebSignInTrustTests {
    private func origin(_ text: String) -> URL { URL(string: text)! }

    @Test func aTokenIsTakenOnlyFromTheSitesOwnMainPage() {
        #expect(WebSignIn.trusts(site: .tidal, origin: origin("https://listen.tidal.com"), mainFrame: true))
        #expect(WebSignIn.trusts(site: .soundcloud, origin: origin("https://soundcloud.com"), mainFrame: true))
        #expect(WebSignIn.trusts(site: .deezer, origin: origin("https://www.deezer.com"), mainFrame: true))
    }

    @Test func aFrameInsideThePageCannotHandBackroomAToken() {
        #expect(!WebSignIn.trusts(site: .tidal, origin: origin("https://listen.tidal.com"), mainFrame: false),
                "an ad or analytics frame on the page posts its own Bearer token")
    }

    @Test func anotherSiteCannotHandBackroomAToken() {
        #expect(!WebSignIn.trusts(site: .spotify, origin: origin("https://evil.example"), mainFrame: true))
        #expect(!WebSignIn.trusts(site: .spotify, origin: origin("https://listen.tidal.com"), mainFrame: true),
                "a Tidal token is never read as a Spotify one")
        #expect(!WebSignIn.trusts(site: .tidal, origin: origin("https://exportify.app"), mainFrame: true),
                "a Spotify token is never sent to Tidal")
        #expect(!WebSignIn.trusts(site: .spotify, origin: origin("https://notspotify.com"), mainFrame: true))
        #expect(!WebSignIn.trusts(site: .spotify, origin: origin("https://exportify.app.evil.example"), mainFrame: true))
        #expect(!WebSignIn.trusts(site: .deezer, origin: origin("https://evildeezer.com"), mainFrame: true),
                "a suffix match let any host ending in deezer.com feed made-up playlists")
        #expect(!WebSignIn.trusts(site: .spotify, origin: origin("http://exportify.app"), mainFrame: true),
                "a plain http page is not the site")
        #expect(!WebSignIn.trusts(site: .youtubeMusic, origin: origin("https://evil.example"), mainFrame: true))
        #expect(!WebSignIn.trusts(site: .tuneMyMusic, origin: origin("https://www.tunemymusic.com"), mainFrame: true),
                "the export-file pages read no token")
        #expect(!WebSignIn.trusts(site: .spotify, origin: origin("https://exportify.app"), mainFrame: true),
                "Spotify's token comes from the module's sign-in, never from a page")
        #expect(!WebSignIn.trusts(site: .spotify, origin: origin("https://open.spotify.com"), mainFrame: true))
        #expect(!WebSignIn.trusts(site: .spotify, origin: nil, mainFrame: true))
    }
}
