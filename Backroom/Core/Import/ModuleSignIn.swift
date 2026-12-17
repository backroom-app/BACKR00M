import Foundation

enum ModuleSignIn {
    struct Rule: Equatable, Sendable {
        let service: String
        let domain: String
        let tokenHosts: [String]
    }

    struct Field: Equatable, Sendable {
        let name: String
        let value: String
    }

    struct Recipe: Equatable, Sendable {
        let service: String
        let open: URL
        let params: [Field]
        let redirect: URL
        let token: URL
        let fields: [Field]
        let shows: [String]
    }

    struct Attempt: Equatable, Sendable {
        let recipe: Recipe
        let verifier: String
        let state: String

        var address: URL {
            var parts = URLComponents(url: recipe.open, resolvingAgainstBaseURL: false)!
            parts.queryItems = recipe.params.map { URLQueryItem(name: $0.name, value: $0.value) } + [
                URLQueryItem(name: "code_challenge_method", value: "S256"),
                URLQueryItem(name: "code_challenge", value: ModuleSignIn.challenge(verifier)),
                URLQueryItem(name: "redirect_uri", value: recipe.redirect.absoluteString),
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

    static let rules: [Rule] = [
        Rule(service: "spotify", domain: "spotify.com", tokenHosts: ["accounts.spotify.com"]),
    ]

    static let mostFields = 16
    static let mostShown = 10
    static let longestValue = 1000
    private static let reserved: Set<String> = ["code_challenge", "code_challenge_method", "state", "redirect_uri", "code", "code_verifier"]
    private static let unreserved = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789")

    static func recipe(_ raw: Any?, service: String, moduleHosts: [String]) -> Recipe? {
        guard let rule = rules.first(where: { $0.service == service }), let fields = raw as? [String: Any],
              fields["catch"] as? String == "code",
              let open = address(fields["open"]), let host = open.host?.lowercased(), within(host, rule.domain),
              moduleHosts.contains(host),
              let redirect = address(fields["redirect"]), let redirectHost = redirect.host?.lowercased(),
              !within(redirectHost, rule.domain),
              let token = address(fields["token"]), let tokenHost = token.host?.lowercased(),
              rule.tokenHosts.contains(tokenHost), moduleHosts.contains(tokenHost),
              let params = self.fields(fields["params"]), params.contains(Field(name: "response_type", value: "code")),
              params.contains(where: { $0.name == "client_id" && !$0.value.isEmpty }),
              let tokenFields = self.fields(fields["fields"]), tokenFields.contains(Field(name: "grant_type", value: "authorization_code"))
        else { return nil }
        let listed = (fields["shows"] as? [Any] ?? []).prefix(mostShown).compactMap { ($0 as? String)?.lowercased() }
        let shows = ([host] + listed).filter { shown in
            !shown.isEmpty && shown.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "." || $0 == "-") }
                && !within(shown, redirectHost)
        }
        return Recipe(service: service, open: open, params: params, redirect: redirect, token: token, fields: tokenFields,
                      shows: shows.reduce(into: []) { kept, shown in if !kept.contains(shown) { kept.append(shown) } })
    }

    private static func within(_ host: String, _ domain: String) -> Bool {
        host == domain || host.hasSuffix("." + domain)
    }

    private static func address(_ raw: Any?) -> URL? {
        guard let text = raw as? String, let url = URL(string: text), url.scheme?.lowercased() == "https",
              url.host?.isEmpty == false, url.user == nil, url.password == nil, url.port == nil,
              url.query == nil, url.fragment == nil else { return nil }
        return url
    }

    private static func fields(_ raw: Any?) -> [Field]? {
        guard let object = raw as? [String: Any], object.count <= mostFields else { return nil }
        var kept: [Field] = []
        for (name, value) in object {
            guard !reserved.contains(name), !name.isEmpty, name.count <= 40,
                  name.allSatisfy({ $0.isASCII && ($0.isLowercase || $0 == "_") }),
                  let text = value as? String, text.count <= longestValue else { return nil }
            kept.append(Field(name: name, value: text))
        }
        return kept.sorted { $0.name < $1.name }
    }

    static func attempt(_ recipe: Recipe) -> Attempt {
        Attempt(recipe: recipe, verifier: random(64), state: random(32))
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

    private static func path(_ url: URL) -> String {
        url.path.isEmpty ? "/" : url.path
    }

    static func isRedirect(_ url: URL?, attempt: Attempt) -> Bool {
        let redirect = attempt.recipe.redirect
        guard let url, url.scheme?.lowercased() == "https", url.host?.lowercased() == redirect.host?.lowercased(),
              url.port == nil, url.user == nil else { return false }
        return path(url) == path(redirect)
    }

    static func callback(_ url: URL?, attempt: Attempt) -> Answer? {
        guard isRedirect(url, attempt: attempt), let url else { return nil }
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        let value = { (name: String) in items.first { $0.name == name }?.value }
        guard value("state") == attempt.state else { return .failed }
        if let error = value("error") { return error == "access_denied" ? .cancelled : .failed }
        guard let code = value("code"), !code.isEmpty, code.count < 4096 else { return .failed }
        return .code(code)
    }

    static func shows(_ url: URL?, attempt: Attempt) -> Bool {
        guard let url, url.scheme?.lowercased() == "https", let host = url.host?.lowercased() else { return false }
        return attempt.recipe.shows.contains(host)
    }

    static func tokenBody(code: String, attempt: Attempt) -> Data {
        let fields = attempt.recipe.fields + [
            Field(name: "code", value: code),
            Field(name: "redirect_uri", value: attempt.recipe.redirect.absoluteString),
            Field(name: "code_verifier", value: attempt.verifier),
        ]
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~")
        let text = fields.map { field in
            "\(field.name)=\(field.value.addingPercentEncoding(withAllowedCharacters: allowed) ?? "")"
        }.joined(separator: "&")
        return Data(text.utf8)
    }

    static func token(from data: Data) -> String? {
        guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let token = object["access_token"] as? String, !token.isEmpty, token.count < 4096,
              token.allSatisfy({ $0.isASCII && !$0.isWhitespace && !$0.isNewline }) else { return nil }
        return token
    }

    static func notice(_ answer: Answer) -> Notice {
        switch answer {
        case .cancelled: "You didn't allow access on the sign-in page, so nothing was read. Tap Sign In Again to try once more."
        case .failed, .code: "The sign-in didn't finish. Tap Sign In Again."
        }
    }

    static func noModule(_ title: String) -> Notice {
        "Signing in to \(name: title) comes from the Import module. Add it in Settings › Modules, then try again."
    }
}
