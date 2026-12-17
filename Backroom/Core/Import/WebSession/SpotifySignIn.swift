import Foundation

enum SpotifySignIn {
    static let clientID = "9950ac751e34487dbbe027c4fd7f8e99"
    static let redirect = URL(string: "https://exportify.app/")!
    static let scopes = "playlist-read-private playlist-read-collaborative user-library-read"
    static let authorizeAddress = URL(string: "https://accounts.spotify.com/authorize")!
    static let tokenAddress = URL(string: "https://accounts.spotify.com/api/token")!

    private static let unreserved = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789")

    struct Attempt: Equatable, Sendable {
        let verifier: String
        let state: String

        var address: URL {
            var parts = URLComponents(url: SpotifySignIn.authorizeAddress, resolvingAgainstBaseURL: false)!
            parts.queryItems = [
                URLQueryItem(name: "response_type", value: "code"),
                URLQueryItem(name: "client_id", value: SpotifySignIn.clientID),
                URLQueryItem(name: "scope", value: SpotifySignIn.scopes),
                URLQueryItem(name: "code_challenge_method", value: "S256"),
                URLQueryItem(name: "code_challenge", value: SpotifySignIn.challenge(verifier)),
                URLQueryItem(name: "redirect_uri", value: SpotifySignIn.redirect.absoluteString),
                URLQueryItem(name: "state", value: state),
            ]
            return parts.url!
        }
    }

    enum Answer: Equatable, Sendable {
        case code(String)
        case cancelled
        case failed
    }

    static func attempt() -> Attempt {
        Attempt(verifier: random(64), state: random(32))
    }

    private static func random(_ count: Int) -> String {
        var generator = SystemRandomNumberGenerator()
        return String((0..<count).map { _ in unreserved[Int(generator.next(upperBound: UInt64(unreserved.count)))] })
    }

    static func challenge(_ verifier: String) -> String {
        Data(Hashing.sha256(Data(verifier.utf8))).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    static func isRedirect(_ url: URL?) -> Bool {
        guard let url, url.scheme?.lowercased() == "https", url.host?.lowercased() == redirect.host,
              url.port == nil, url.user == nil else { return false }
        return url.path.isEmpty || url.path == "/"
    }

    static func callback(_ url: URL?, attempt: Attempt) -> Answer? {
        guard isRedirect(url), let url else { return nil }
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        let value = { (name: String) in items.first { $0.name == name }?.value }
        guard value("state") == attempt.state else { return .failed }
        if let error = value("error") { return error == "access_denied" ? .cancelled : .failed }
        guard let code = value("code"), !code.isEmpty, code.count < 4096 else { return .failed }
        return .code(code)
    }

    static func tokenBody(code: String, attempt: Attempt) -> Data {
        let fields = [
            ("client_id", clientID),
            ("grant_type", "authorization_code"),
            ("code", code),
            ("redirect_uri", redirect.absoluteString),
            ("code_verifier", attempt.verifier),
        ]
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~")
        let text = fields.map { name, value in
            "\(name)=\(value.addingPercentEncoding(withAllowedCharacters: allowed) ?? "")"
        }.joined(separator: "&")
        return Data(text.utf8)
    }

    static func token(from data: Data) -> String? {
        guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let token = object["access_token"] as? String else { return nil }
        return SpotifyLibrary.bearer(from: token)
    }

    static func notice(_ answer: Answer) -> Notice {
        switch answer {
        case .cancelled: "You didn't allow access on Spotify's page, so nothing was read. Tap Sign In Again to try once more."
        case .failed, .code: "Spotify didn't finish the sign-in. Tap Sign In Again, or close this and tap Use Exportify."
        }
    }
}
