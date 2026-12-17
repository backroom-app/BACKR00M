import Foundation
import Testing
@testable import BackroomCore

struct ModuleSignInTests {
    private static let hosts = ["api.spotify.com", "accounts.spotify.com"]

    private static func raw(_ change: (inout [String: Any]) -> Void = { _ in }) -> [String: Any] {
        var fields: [String: Any] = [
            "catch": "code",
            "open": "https://accounts.spotify.com/authorize",
            "params": ["response_type": "code", "client_id": "9950ac751e34487dbbe027c4fd7f8e99",
                       "scope": "playlist-read-private user-library-read"],
            "redirect": "https://exportify.app/",
            "token": "https://accounts.spotify.com/api/token",
            "fields": ["client_id": "9950ac751e34487dbbe027c4fd7f8e99", "grant_type": "authorization_code"],
            "shows": ["accounts.spotify.com", "challenge.spotify.com", "appleid.apple.com"],
        ]
        change(&fields)
        return fields
    }

    private static func recipe(_ change: (inout [String: Any]) -> Void = { _ in }) -> ModuleSignIn.Recipe? {
        ModuleSignIn.recipe(raw(change), service: "spotify", moduleHosts: hosts)
    }

    private let attempt = ModuleSignIn.Attempt(recipe: Self.recipe()!, verifier: "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk", state: "s1")

    private func query(_ url: URL) -> [String: String] {
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
    }

    @Test func theChallengeIsTheVerifiersHashInBase64URL() {
        #expect(ModuleSignIn.challenge("dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk") == "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM",
                "RFC 7636's own example")
    }

    @Test func theModulesPageOpensWithBackroomsOwnCodeAndState() {
        let url = attempt.address
        #expect(url.host == "accounts.spotify.com")
        #expect(url.path == "/authorize")
        let fields = query(url)
        #expect(fields["client_id"] == "9950ac751e34487dbbe027c4fd7f8e99")
        #expect(fields["response_type"] == "code")
        #expect(fields["scope"] == "playlist-read-private user-library-read")
        #expect(fields["redirect_uri"] == "https://exportify.app/")
        #expect(fields["code_challenge_method"] == "S256")
        #expect(fields["code_challenge"] == "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM")
        #expect(fields["state"] == "s1")
    }

    @Test func eachAttemptHasItsOwnVerifierAndState() {
        let recipe = Self.recipe()!
        let one = ModuleSignIn.attempt(recipe)
        let two = ModuleSignIn.attempt(recipe)
        #expect(one.verifier != two.verifier)
        #expect(one.state != two.state)
        #expect((43...128).contains(one.verifier.count), "PKCE verifiers are 43 to 128 characters")
    }

    @Test func theSignInPageMustBeTheServicesOwn() {
        #expect(ModuleSignIn.recipe(Self.raw { $0["open"] = "https://evil.example/authorize" }, service: "spotify",
                                    moduleHosts: Self.hosts + ["evil.example"]) == nil, "a module cannot open another site's page as Spotify's sign-in")
        #expect(Self.recipe { $0["open"] = "https://spotify.com.evil.example/authorize" } == nil)
        #expect(Self.recipe { $0["open"] = "http://accounts.spotify.com/authorize" } == nil)
        #expect(Self.recipe { $0["open"] = "https://accounts.spotify.com/authorize?client_id=x" } == nil, "the address carries no query of its own")
        #expect(Self.recipe { $0["open"] = "https://challenge.spotify.com/authorize" } == nil,
                "the module lists the sign-in server among its own")
        #expect(ModuleSignIn.recipe(Self.raw(), service: "tidal", moduleHosts: Self.hosts) == nil, "only services Backroom knows")
        #expect(Self.recipe { $0["catch"] = "bearer" } == nil, "only the code trade is built")
    }

    @Test func theCodeIsTradedOnlyAtTheServicesTokenServer() {
        #expect(Self.recipe { $0["token"] = "https://evil.example/token" } == nil, "the code and verifier never go anywhere else")
        #expect(Self.recipe { $0["token"] = "https://api.spotify.com/token" } == nil)
        #expect(Self.recipe { $0["fields"] = ["client_id": "x", "grant_type": "password"] } == nil)
    }

    @Test func theModuleCannotSetWhatBackroomSets() {
        #expect(Self.recipe { $0["params"] = ["response_type": "code", "client_id": "x", "state": "fixed"] } == nil)
        #expect(Self.recipe { $0["params"] = ["response_type": "code", "client_id": "x", "redirect_uri": "https://evil.example/"] } == nil)
        #expect(Self.recipe { $0["fields"] = ["grant_type": "authorization_code", "code_verifier": "known"] } == nil)
        #expect(Self.recipe { $0["params"] = ["response_type": "token", "client_id": "x"] } == nil)
        #expect(Self.recipe { $0["params"] = ["response_type": "code"] } == nil, "an app key is needed")
    }

    @Test func theAnswersPageIsNeverShown() {
        #expect(Self.recipe { $0["redirect"] = "https://accounts.spotify.com/callback" } == nil, "the answer never lands on the sign-in pages")
        let recipe = Self.recipe { $0["shows"] = ["exportify.app", "www.exportify.app", "challenge.spotify.com"] }!
        #expect(recipe.shows == ["accounts.spotify.com", "challenge.spotify.com"], "the page the answer goes to is never shown")
        let attempt = ModuleSignIn.attempt(recipe)
        #expect(ModuleSignIn.shows(URL(string: "https://accounts.spotify.com/login"), attempt: attempt))
        #expect(!ModuleSignIn.shows(URL(string: "https://exportify.app/"), attempt: attempt))
        #expect(!ModuleSignIn.shows(URL(string: "http://accounts.spotify.com/login"), attempt: attempt))
    }

    @Test func theAnswerIsCaughtBeforeItsPageLoads() {
        #expect(ModuleSignIn.callback(URL(string: "https://exportify.app/?code=abc&state=s1"), attempt: attempt) == .code("abc"))
        #expect(ModuleSignIn.callback(URL(string: "https://exportify.app?code=abc&state=s1"), attempt: attempt) == .code("abc"))
        #expect(ModuleSignIn.callback(URL(string: "https://exportify.app/?error=access_denied&state=s1"), attempt: attempt) == .cancelled)
        #expect(ModuleSignIn.callback(URL(string: "https://exportify.app/?error=server_error&state=s1"), attempt: attempt) == .failed)
        #expect(ModuleSignIn.callback(URL(string: "https://exportify.app/"), attempt: attempt) == .failed)
    }

    @Test func anAnswerForAnotherAttemptIsRefused() {
        #expect(ModuleSignIn.callback(URL(string: "https://exportify.app/?code=abc&state=other"), attempt: attempt) == .failed)
        #expect(ModuleSignIn.callback(URL(string: "https://exportify.app/?code=abc"), attempt: attempt) == .failed)
    }

    @Test func onlyTheRedirectAddressIsTheAnswer() {
        #expect(ModuleSignIn.callback(URL(string: "https://accounts.spotify.com/login?code=abc&state=s1"), attempt: attempt) == nil)
        #expect(ModuleSignIn.callback(URL(string: "https://exportify.app.evil.example/?code=abc&state=s1"), attempt: attempt) == nil)
        #expect(ModuleSignIn.callback(URL(string: "http://exportify.app/?code=abc&state=s1"), attempt: attempt) == nil)
        #expect(ModuleSignIn.callback(URL(string: "https://exportify.app/playlists?code=abc&state=s1"), attempt: attempt) == nil)
        #expect(ModuleSignIn.callback(nil, attempt: attempt) == nil)
    }

    @Test func theCodeIsTradedWithTheVerifierAndTheSameRedirect() {
        let body = String(decoding: ModuleSignIn.tokenBody(code: "a+b/c", attempt: attempt), as: UTF8.self)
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

    @Test func theTokenIsReadFromTheAnswer() {
        #expect(ModuleSignIn.token(from: Data(#"{"access_token":"BQD1","token_type":"Bearer","expires_in":3600}"#.utf8)) == "BQD1")
        #expect(ModuleSignIn.token(from: Data(#"{"error":"invalid_grant"}"#.utf8)) == nil)
        #expect(ModuleSignIn.token(from: Data(#"{"access_token":"has space"}"#.utf8)) == nil)
        #expect(ModuleSignIn.token(from: Data("not json".utf8)) == nil)
    }
}
