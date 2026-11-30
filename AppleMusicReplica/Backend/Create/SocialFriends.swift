import Foundation

enum SocialFriends {
    struct Person: Decodable, Hashable, Identifiable {
        let id: String
        let handle: String?
        let displayName: String?

        enum CodingKeys: String, CodingKey {
            case id, handle
            case displayName = "display_name"
        }

        var name: String { displayName ?? handle.map { "@\($0)" } ?? "No name yet" }
    }

    struct Friendship: Decodable, Hashable {
        let requester: String
        let addressee: String
        let status: String
    }

    enum State: Equatable {
        case none, requested, incoming, friends
    }

    static let searchLimit = 25

    static func cleaned(_ text: String) -> String {
        let kept = text.unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) || $0 == " " || $0 == "." || $0 == "-" || $0 == "'" }
        return String(String.UnicodeScalarView(kept))
            .split(separator: " ", omittingEmptySubsequences: true)
            .joined(separator: " ")
    }

    static func searchPath(for text: String, me: String) -> String? {
        let typed = cleaned(text)
        guard typed.count >= 2 else { return nil }
        let pattern = "\"*\(typed)*\""
        let filter = "(handle.ilike.\(pattern),display_name.ilike.\(pattern))"
        var parts = URLComponents()
        parts.queryItems = [
            URLQueryItem(name: "select", value: "id,handle,display_name"),
            URLQueryItem(name: "or", value: filter),
            URLQueryItem(name: "id", value: "neq.\(me)"),
            URLQueryItem(name: "limit", value: String(searchLimit)),
        ]
        guard let query = parts.plusSafeQuery else { return nil }
        return "rest/v1/profiles?" + query
    }

    static func profilesPath(ids: [String]) -> String? {
        guard !ids.isEmpty else { return nil }
        return "rest/v1/profiles?select=id,handle,display_name&id=in.(\(ids.joined(separator: ",")))"
    }

    static func pairPath(me: String, other: String) -> String {
        "rest/v1/friendships?or=(and(requester.eq.\(me),addressee.eq.\(other)),and(requester.eq.\(other),addressee.eq.\(me)))"
    }

    static func state(of other: String, me: String, in rows: [Friendship]) -> State {
        guard let row = rows.first(where: {
            ($0.requester == me && $0.addressee == other) || ($0.requester == other && $0.addressee == me)
        }) else { return .none }
        if row.status == "accepted" { return .friends }
        return row.requester == me ? .requested : .incoming
    }

    static func others(me: String, in rows: [Friendship]) -> [String] {
        rows.map { $0.requester == me ? $0.addressee : $0.requester }
    }

    static func userID(fromAccessToken token: String) -> String? {
        let parts = token.split(separator: ".")
        guard parts.count == 3 else { return nil }
        var body = parts[1].replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        body += String(repeating: "=", count: (4 - body.count % 4) % 4)
        guard let data = Data(base64Encoded: body),
              let claims = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        return claims["sub"] as? String
    }
}
