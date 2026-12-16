import Foundation

enum ImportSteps {
    enum Session: String, Equatable, Sendable {
        case bearer
        case page
    }

    struct Service: Equatable, Sendable {
        let id: String
        let session: Session
        let hosts: [String]
    }

    struct Request: Equatable, Sendable {
        let id: String
        let url: URL
        let post: String?
    }

    struct Page: Equatable, Sendable {
        var lists: [ImportedList]
        var next: [Request]
    }

    static let mostRequests = 1500
    static let mostNext = 300
    static let mostBody = 64 * 1024
    static let mostReply = 5 * 1024 * 1024
    static let mostSongs = 20_000

    static let services: [Service] = [
        Service(id: "spotify", session: .bearer, hosts: ["api.spotify.com"]),
        Service(id: "youtubeMusic", session: .page, hosts: ["music.youtube.com"]),
    ]

    static func service(_ id: String, moduleHosts: [String]) -> Service? {
        guard let known = services.first(where: { $0.id == id }) else { return nil }
        let hosts = known.hosts.filter(moduleHosts.contains)
        return hosts.isEmpty ? nil : Service(id: known.id, session: known.session, hosts: hosts)
    }

    static func page(_ raw: Any?, service: Service) -> Page? {
        guard let fields = raw as? [String: Any] else { return nil }
        let next = (fields["next"] as? [Any] ?? [])
        guard next.count <= mostNext else { return nil }
        var requests: [Request] = []
        for entry in next {
            guard let request = request(entry, service: service) else { return nil }
            requests.append(request)
        }
        return Page(lists: lists(fields["lists"]), next: requests)
    }

    static func request(_ raw: Any?, service: Service) -> Request? {
        guard let fields = raw as? [String: Any], let id = fields["id"] as? String, !id.isEmpty, id.count <= 300,
              let text = fields["url"] as? String, let url = URL(string: text), url.scheme == "https",
              ModuleHosts.allows(url, hosts: service.hosts) else { return nil }
        let method = (fields["method"] as? String)?.uppercased() ?? "GET"
        switch method {
        case "GET":
            return fields["body"] == nil ? Request(id: id, url: url, post: nil) : nil
        case "POST":
            guard service.session == .page, let body = fields["body"] as? String, body.utf8.count <= mostBody else { return nil }
            return Request(id: id, url: url, post: body)
        default:
            return nil
        }
    }

    static func lists(_ raw: Any?) -> [ImportedList] {
        guard let rows = raw as? [[String: Any]] else { return [] }
        var total = 0
        return rows.compactMap { row -> ImportedList? in
            guard let name = line(row["name"]) else { return nil }
            let songs = (row["songs"] as? [[String: Any]] ?? []).compactMap { song -> ImportedSong? in
                guard total < mostSongs, let title = line(song["title"]), let artist = line(song["artist"]) else { return nil }
                total += 1
                return ImportedSong(title: title, artist: artist, album: line(song["album"]))
            }
            return songs.isEmpty ? nil : ImportedList(name: name, songs: songs)
        }
    }

    static func merged(_ lists: [ImportedList], into kept: inout [ImportedList]) {
        for list in lists {
            if let index = kept.firstIndex(where: { $0.name == list.name }) {
                kept[index].songs += list.songs
            } else {
                kept.append(list)
            }
        }
    }

    private static func line(_ raw: Any?) -> String? {
        guard let text = raw as? String else { return nil }
        let cleaned = text.components(separatedBy: .newlines).joined(separator: " ").trimmingCharacters(in: .whitespaces)
        return cleaned.isEmpty ? nil : String(cleaned.prefix(300))
    }
}
