import Foundation

struct ModuleSecrets: Sendable {
    struct Secret: Equatable, Sendable {
        let value: String
        let hosts: [String]
        let signs: Bool
    }

    struct Request: Equatable, Sendable {
        let url: String
        let headers: [String: String]
        let body: Data?
    }

    static let secretTypes: Set = ["secret", "password"]
    static let opening = "brsecret"
    static let closing = "terces"
    static let refusal = "fetch: a key can go only to the server it was given for"

    private(set) var minted: [String: Secret] = [:]

    static func isSecret(type: String) -> Bool {
        secretTypes.contains(type)
    }

    static func sendsTo(_ declared: [String]?, hosts: [String], servers: [String: ModuleServer] = [:]) -> [String] {
        guard let declared else { return hosts + servers.values.map(\.origin).sorted() }
        let named = declared.compactMap(ModuleHosts.name)
        return hosts.filter(named.contains) + declared.compactMap { servers[$0]?.origin }
    }

    static func sendsToProblem(label: String, declared: [String]?, hosts: [String], serverKeys: [String] = []) -> String? {
        guard let declared else { return nil }
        let named = declared.map { ModuleHosts.name($0) }
        guard let stray = zip(declared, named).first(where: {
            !serverKeys.contains($0.0) && ($0.1 == nil || !hosts.contains($0.1 ?? ""))
        })?.0 else { return nil }
        return "Its setting \(ModuleReview.shownName(label)) sends a key to \(ModuleReview.shownName(stray)), which isn't one of its servers."
    }

    mutating func placeholder(for value: String, hosts: [String], signs: Bool,
                              random: () -> String = { String(UInt64.random(in: .min ... .max), radix: 16) + String(UInt64.random(in: .min ... .max), radix: 16) }) -> String {
        let secret = Secret(value: value, hosts: hosts, signs: signs)
        if let known = minted.first(where: { $0.value == secret })?.key { return known }
        var mark: String
        repeat { mark = Self.opening + random() + Self.closing } while minted[mark] != nil
        minted[mark] = secret
        return mark
    }

    func holds(_ text: String) -> Bool {
        text.contains(Self.opening)
    }

    func fill(_ text: String, host: String) -> String? {
        fill(text, places: [host])
    }

    func fill(_ text: String, places: [String]) -> String? {
        var filled = text
        for (mark, secret) in minted where filled.contains(mark) {
            guard secret.hosts.contains(where: places.contains) else { return nil }
            filled = filled.replacingOccurrences(of: mark, with: secret.value)
        }
        return filled
    }

    func fill(_ data: Data, host: String) -> Data? {
        fill(data, places: [host])
    }

    func fill(_ data: Data, places: [String]) -> Data? {
        guard data.range(of: Data(Self.opening.utf8)) != nil else { return data }
        var filled = data
        for (mark, secret) in minted {
            let markBytes = Data(mark.utf8)
            guard filled.range(of: markBytes) != nil else { continue }
            if !secret.hosts.contains(where: places.contains) { return nil }
            filled = Self.replacing(markBytes, with: Data(secret.value.utf8), in: filled)
        }
        return filled
    }

    func fill(_ request: Request) -> Request? {
        guard holds(request.url) || request.headers.contains(where: { holds($0.key) || holds($0.value) })
                || request.body.map({ $0.range(of: Data(Self.opening.utf8)) != nil }) == true else { return request }
        guard let places = places(of: request.url) else { return nil }
        guard let url = fill(request.url, places: places) else { return nil }
        var headers: [String: String] = [:]
        for (key, value) in request.headers {
            guard !holds(key), let filled = fill(value, places: places) else { return nil }
            headers[key] = filled
        }
        var body: Data?
        if let given = request.body {
            guard let filled = fill(given, places: places) else { return nil }
            body = filled
        }
        return Request(url: url, headers: headers, body: body)
    }

    func signing(_ data: Data) -> Data? {
        guard data.range(of: Data(Self.opening.utf8)) != nil else { return data }
        var filled = data
        for (mark, secret) in minted {
            let markBytes = Data(mark.utf8)
            guard filled.range(of: markBytes) != nil else { continue }
            guard secret.signs else { return nil }
            filled = Self.replacing(markBytes, with: Data(secret.value.utf8), in: filled)
        }
        return filled
    }

    func hide(_ text: String) -> String {
        var hidden = text
        for (mark, secret) in minted.sorted(by: { $0.value.value.count > $1.value.value.count })
        where secret.value.count >= 4 && hidden.contains(secret.value) {
            hidden = hidden.replacingOccurrences(of: secret.value, with: mark)
        }
        return hidden
    }

    func host(of url: String) -> String? {
        guard let parts = unmarked(url), let raw = parts.percentEncodedHost else { return nil }
        return ModuleHosts.name(raw) ?? ModuleServer.hostName(raw)
    }

    func places(of url: String) -> [String]? {
        guard let parts = unmarked(url), let raw = parts.percentEncodedHost else { return nil }
        let places = [ModuleHosts.name(raw), ModuleServer.origin(of: parts)].compactMap { $0 }
        return places.isEmpty ? nil : places
    }

    private func unmarked(_ url: String) -> URLComponents? {
        var marked = url
        for mark in minted.keys { marked = marked.replacingOccurrences(of: mark, with: "%E0") }
        marked = marked.replacingOccurrences(of: Self.opening, with: "%E0").replacingOccurrences(of: Self.closing, with: "%E0")
        guard let parts = URLComponents(string: marked), let raw = parts.percentEncodedHost, !raw.contains("%"),
              parts.percentEncodedUser == nil, parts.percentEncodedPassword == nil else { return nil }
        return parts
    }

    private static func replacing(_ mark: Data, with value: Data, in data: Data) -> Data {
        var out = Data()
        var rest = data[...]
        while let found = rest.range(of: mark) {
            out.append(rest[rest.startIndex..<found.lowerBound])
            out.append(value)
            rest = rest[found.upperBound...]
        }
        out.append(rest)
        return out
    }
}
