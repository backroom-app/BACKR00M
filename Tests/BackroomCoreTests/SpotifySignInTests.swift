import Foundation
import Testing
@testable import BackroomCore

struct SpotifySignInTests {
    private let attempt = SpotifySignIn.Attempt(verifier: "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk", state: "s1")

    private func query(_ url: URL) -> [String: String] {
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
    }

    @Test func theChallengeIsTheVerifiersHashInBase64URL() {
        #expect(SpotifySignIn.challenge("dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk") == "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM",
                "RFC 7636's own example")
    }

    @Test func theSignInOpensSpotifysOwnPageWithExportifysKey() {
        let url = attempt.address
        #expect(url.scheme == "https")
        #expect(url.host == "accounts.spotify.com")
        #expect(url.path == "/authorize")
        let fields = query(url)
        #expect(fields["client_id"] == "9950ac751e34487dbbe027c4fd7f8e99")
        #expect(fields["redirect_uri"] == "https://exportify.app/")
        #expect(fields["response_type"] == "code")
        #expect(fields["code_challenge_method"] == "S256")
        #expect(fields["code_challenge"] == "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM")
        #expect(fields["state"] == "s1")
        #expect(fields["scope"] == "playlist-read-private playlist-read-collaborative user-library-read")
    }

    @Test func eachAttemptHasItsOwnVerifierAndState() {
        let one = SpotifySignIn.attempt()
        let two = SpotifySignIn.attempt()
        #expect(one.verifier != two.verifier)
        #expect(one.state != two.state)
        #expect((43...128).contains(one.verifier.count), "PKCE verifiers are 43 to 128 characters")
        #expect(one.verifier.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber) })
    }

    @Test func spotifysAnswerIsCaughtBeforeExportifysPageLoads() {
        #expect(SpotifySignIn.callback(URL(string: "https://exportify.app/?code=abc&state=s1"), attempt: attempt) == .code("abc"))
        #expect(SpotifySignIn.callback(URL(string: "https://exportify.app?code=abc&state=s1"), attempt: attempt) == .code("abc"))
        #expect(SpotifySignIn.callback(URL(string: "https://exportify.app/?error=access_denied&state=s1"), attempt: attempt) == .cancelled)
        #expect(SpotifySignIn.callback(URL(string: "https://exportify.app/?error=server_error&state=s1"), attempt: attempt) == .failed)
        #expect(SpotifySignIn.callback(URL(string: "https://exportify.app/"), attempt: attempt) == .failed,
                "Exportify's bare page is never shown: it is answered as a failed sign-in")
    }

    @Test func anAnswerForAnotherAttemptIsRefused() {
        #expect(SpotifySignIn.callback(URL(string: "https://exportify.app/?code=abc&state=other"), attempt: attempt) == .failed)
        #expect(SpotifySignIn.callback(URL(string: "https://exportify.app/?code=abc"), attempt: attempt) == .failed)
    }

    @Test func onlyExportifysOwnAddressIsTheAnswer() {
        #expect(SpotifySignIn.callback(URL(string: "https://accounts.spotify.com/login?code=abc&state=s1"), attempt: attempt) == nil)
        #expect(SpotifySignIn.callback(URL(string: "https://exportify.app.evil.example/?code=abc&state=s1"), attempt: attempt) == nil)
        #expect(SpotifySignIn.callback(URL(string: "http://exportify.app/?code=abc&state=s1"), attempt: attempt) == nil)
        #expect(SpotifySignIn.callback(URL(string: "https://exportify.app/playlists?code=abc&state=s1"), attempt: attempt) == nil)
        #expect(SpotifySignIn.callback(nil, attempt: attempt) == nil)
    }

    @Test func theCodeIsTradedWithTheVerifierAndTheSameRedirect() {
        let body = String(decoding: SpotifySignIn.tokenBody(code: "a+b/c", attempt: attempt), as: UTF8.self)
        let fields = Dictionary(body.split(separator: "&").map { pair -> (String, String) in
            let parts = pair.split(separator: "=", maxSplits: 1).map(String.init)
            return (parts[0], parts.count > 1 ? parts[1] : "")
        }, uniquingKeysWith: { first, _ in first })
        #expect(fields["grant_type"] == "authorization_code")
        #expect(fields["client_id"] == "9950ac751e34487dbbe027c4fd7f8e99")
        #expect(fields["code"] == "a%2Bb%2Fc", "a plus sign in the code would read as a space")
        #expect(fields["redirect_uri"] == "https%3A%2F%2Fexportify.app%2F")
        #expect(fields["code_verifier"] == "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk")
    }

    @Test func theTokenIsReadFromSpotifysAnswer() {
        #expect(SpotifySignIn.token(from: Data(#"{"access_token":"BQD1","token_type":"Bearer","expires_in":3600}"#.utf8)) == "BQD1")
        #expect(SpotifySignIn.token(from: Data(#"{"error":"invalid_grant"}"#.utf8)) == nil)
        #expect(SpotifySignIn.token(from: Data(#"{"access_token":"has space"}"#.utf8)) == nil)
        #expect(SpotifySignIn.token(from: Data("not json".utf8)) == nil)
    }
}
