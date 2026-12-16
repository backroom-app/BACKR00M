import Foundation

struct CoverChoice: Equatable, Hashable, Sendable, Identifiable {
    let url: URL
    let thumb: URL
    let label: String
    let front: Bool

    var id: URL { url }

    static let most = 30

    static func list(_ rows: [[String: Any]], hosts: [String]) -> [CoverChoice] {
        var seen = Set<URL>()
        var fronts: [CoverChoice] = []
        var others: [CoverChoice] = []
        for row in rows {
            guard let url = address(row["url"], hosts: hosts), seen.insert(url).inserted else { continue }
            let thumb = address(row["thumb"], hosts: hosts) ?? url
            let kind = (row["kind"] as? String)?.lowercased() ?? "front"
            let choice = CoverChoice(url: url, thumb: thumb, label: label(row), front: kind == "front")
            if choice.front { fronts.append(choice) } else { others.append(choice) }
        }
        return Array((fronts + others).prefix(most))
    }

    static func query(album: String, artist: String, year: Int?) -> [String: Any]? {
        let title = album.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return nil }
        var query: [String: Any] = ["album": title, "artist": artist.trimmingCharacters(in: .whitespacesAndNewlines)]
        if let year { query["year"] = year }
        return query
    }

    private static func address(_ raw: Any?, hosts: [String]) -> URL? {
        guard var text = (raw as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else { return nil }
        if text.lowercased().hasPrefix("http://") { text = "https://" + text.dropFirst("http://".count) }
        guard let url = URL(string: text), url.scheme == "https", ModuleHosts.handsBack(url, hosts: hosts) else { return nil }
        return url
    }

    private static func label(_ row: [String: Any]) -> String {
        let parts = [row["release"], row["source"]].compactMap { ($0 as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .map { String($0.prefix(60)) }
        return parts.joined(separator: " · ")
    }
}
