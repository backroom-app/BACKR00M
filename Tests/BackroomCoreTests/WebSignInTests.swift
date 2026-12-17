import Foundation
import Testing
@testable import BackroomCore

struct WebSignInTests {
    @Test func spotifyOpensThroughExportifyWhoseSignInWorksInTheApp() {
        #expect(WebImportSite.spotify.address.host == "exportify.app", "owner, Dec 16: open.spotify.com sat on its sign-in page and nothing happened")
        #expect(WebImportSite.spotify.readsSession, "the token Exportify gets is read by Backroom itself")
        #expect(WebImportSite.spotify.before.contains("Get Started"), "the sheet says what to tap before the page opens")
    }

    @Test func everySignInSiteSaysWhatHappensFirst() {
        for site in [WebImportSite.spotify, .youtubeMusic, .soundcloud, .tidal, .deezer] {
            #expect(site.before.contains("shows them here"), "\(site.title): the line says the playlists come back to the sheet")
        }
    }

    @Test func pagesThatCannotFinishInsideTheAppAreNamed() {
        #expect(WebSignIn.stop(at: URL(string: "https://accounts.google.com/o/oauth2/auth?x=1")) == .google)
        #expect(WebSignIn.stop(at: URL(string: "https://m.facebook.com/login")) == .facebook)
        #expect(WebSignIn.stop(at: URL(string: "https://facebook.com/dialog/oauth")) == .facebook)
        #expect(WebSignIn.stop(at: URL(string: "spotify://open")) == .leavesForApp)
        #expect(WebSignIn.stop(at: URL(string: "itms-apps://apps.apple.com/app/id324684580")) == .leavesForApp)
        #expect(WebSignIn.stop(at: URL(string: "https://accounts.spotify.com/login")) == nil)
        #expect(WebSignIn.stop(at: URL(string: "https://appleid.apple.com/auth/authorize")) == nil, "Apple's sign-in works in a web page")
        #expect(WebSignIn.stop(at: URL(string: "https://notfacebook.com/x")) == nil)
        #expect(WebSignIn.stop(at: URL(string: "about:blank")) == nil)
        #expect(WebSignIn.stop(at: URL(string: "blob:https://exportify.app/123")) == nil)
        #expect(WebSignIn.stop(at: nil) == nil)
    }

    @Test func onlyRealLoadFailuresAreShown() {
        #expect(WebSignIn.failedToLoad(domain: NSURLErrorDomain, code: NSURLErrorNotConnectedToInternet))
        #expect(!WebSignIn.failedToLoad(domain: NSURLErrorDomain, code: NSURLErrorCancelled), "a page that moved on is not a failure")
        #expect(!WebSignIn.failedToLoad(domain: "WebKitErrorDomain", code: 102), "a file handed to the download is not a failure")
        #expect(WebSignIn.failedToLoad(domain: "WebKitErrorDomain", code: 101))
    }

    @Test func eachProblemSaysWhatToDoInstead() {
        #expect(WebSignIn.notice(.google, site: .spotify).text.contains("email and password"))
        #expect(WebSignIn.notice(.google, site: .spotify).text.contains("Use Exportify"))
        #expect(!WebSignIn.notice(.didNotLoad, site: .tidal).text.contains("Exportify"), "only Spotify has Use Exportify")
    }
}
