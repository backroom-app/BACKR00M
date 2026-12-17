import Foundation

enum CommunityModules {
    struct Entry: Codable, Equatable, Hashable, Sendable, Identifiable {
        var id: String { fullName }
        let fullName: String
        let name: String
        let owner: String
        let description: String
        let stars: Int
        let moduleURL: URL
        let repoURL: URL
    }

    enum Answer: Equatable, Sendable {
        case found([Entry])
        case limited(until: Date?)
        case failed
    }

    static let topic = "backroom-module"
    static let fileName = "module.js"
    static let title = "Made by People"
    static let unverified = "Made by people, not Backroom. Each one shows its servers before it's added."
    static let mostShown = 50
    static let freshFor: TimeInterval = 10 * 60

    static var searchURL: URL {
        var parts = URLComponents()
        parts.scheme = "https"
        parts.host = "api.github.com"
        parts.path = "/search/repositories"
        parts.queryItems = [
            URLQueryItem(name: "q", value: "topic:\(topic)"),
            URLQueryItem(name: "sort", value: "stars"),
            URLQueryItem(name: "order", value: "desc"),
            URLQueryItem(name: "per_page", value: String(mostShown)),
        ]
        return parts.url!
    }

    static func moduleURL(fullName: String, branch: String) -> URL? {
        guard isSafeName(fullName, slashes: 1), isSafeName(branch, slashes: nil) else { return nil }
        return URL(string: "https://raw.githubusercontent.com/\(fullName)/\(branch)/\(fileName)")
    }

    static func answer(status: Int, header: (String) -> String?, body: Data, now: Date) -> Answer {
        if status == 429 || (status == 403 && header("x-ratelimit-remaining") == "0") {
            return .limited(until: limitEnds(header: header, now: now))
        }
        guard (200..<300).contains(status), let entries = entries(from: body) else { return .failed }
        return .found(entries)
    }

    static func waitText(until: Date?, now: Date) -> String {
        guard let until, until > now else { return "GitHub asked Backroom to wait. Try again in a minute." }
        let minutes = Int((until.timeIntervalSince(now) / 60).rounded(.up))
        return minutes <= 1 ? "GitHub asked Backroom to wait. Try again in a minute."
            : "GitHub asked Backroom to wait. Try again in \(minutes) minutes."
    }

    static func entries(from body: Data) -> [Entry]? {
        guard let root = try? JSONSerialization.jsonObject(with: body) as? [String: Any],
              let items = root["items"] as? [Any] else { return nil }
        var seen: Set<String> = []
        var found: [Entry] = []
        for case let item as [String: Any] in items {
            guard let entry = entry(item), seen.insert(entry.fullName.lowercased()).inserted else { continue }
            found.append(entry)
            if found.count == mostShown { break }
        }
        return found
    }

    static func notInstalled(_ entries: [Entry], installed: [URL]) -> [Entry] {
        let have = Set(installed.map { $0.absoluteString.lowercased() })
        return entries.filter { !have.contains($0.moduleURL.absoluteString.lowercased()) }
    }

    private static func entry(_ item: [String: Any]) -> Entry? {
        guard item["private"] as? Bool != true, item["archived"] as? Bool != true, item["disabled"] as? Bool != true,
              let fullName = item["full_name"] as? String,
              let branch = item["default_branch"] as? String,
              let moduleURL = moduleURL(fullName: fullName, branch: branch),
              let repoURL = URL(string: "https://github.com/\(fullName)") else { return nil }
        let parts = fullName.split(separator: "/").map(String.init)
        let owner = (item["owner"] as? [String: Any])?["login"] as? String ?? parts.first ?? ""
        let name = (item["name"] as? String).flatMap { isSafeName($0, slashes: 0) ? $0 : nil } ?? parts.last ?? fullName
        let description = (item["description"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let stars = item["stargazers_count"] as? Int ?? (item["stargazers_count"] as? NSNumber)?.intValue ?? 0
        return Entry(fullName: fullName, name: name, owner: owner,
                     description: String(description.prefix(200)), stars: max(stars, 0),
                     moduleURL: moduleURL, repoURL: repoURL)
    }

    private static func isSafeName(_ text: String, slashes: Int?) -> Bool {
        guard !text.isEmpty, text.count <= 200 else { return false }
        let allowed = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_./")
        guard text.unicodeScalars.allSatisfy(allowed.contains) else { return false }
        let pieces = text.split(separator: "/", omittingEmptySubsequences: false)
        guard pieces.allSatisfy({ !$0.isEmpty && $0 != "." && $0 != ".." }) else { return false }
        if let slashes { return pieces.count == slashes + 1 }
        return true
    }

    private static func limitEnds(header: (String) -> String?, now: Date) -> Date? {
        if let wait = header("retry-after").flatMap(Double.init), wait >= 0 {
            return now.addingTimeInterval(wait)
        }
        if let reset = header("x-ratelimit-reset").flatMap(Double.init), reset > 0 {
            return Date(timeIntervalSince1970: reset)
        }
        return nil
    }
}
