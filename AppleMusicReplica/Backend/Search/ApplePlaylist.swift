import Foundation
import os

struct OnlinePlaylist: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    var curator: String? = nil
    var subtitle: String? = nil
    var artworkURL: URL? = nil
    var url: URL? = nil
    var trackCount: Int? = nil
    var isExplicit: Bool = false
}

struct ApplePlaylist: Sendable, Hashable, Identifiable, Codable {
    let id: String
    var title: String = ""
    var curator: String? = nil
    var note: String? = nil
    var description: String? = nil
    var artworkURL: URL? = nil
    var url: URL? = nil
    var trackCount: Int? = nil
    var isExplicit: Bool = false
    var trackIDs: [String] = []

    var row: OnlinePlaylist {
        OnlinePlaylist(id: id,
                       title: title,
                       curator: curator,
                       artworkURL: artworkURL,
                       url: url,
                       trackCount: trackCount,
                       isExplicit: isExplicit)
    }
}

@MainActor
final class ApplePlaylistStore {
    static let shared = ApplePlaylistStore()

    private struct Unreadable: Error {}

    private let pages = Store<String, ApplePlaylist>(StorePolicy(
        name: "ApplePlaylists",
        version: 1,
        memoryLimit: 12,
        isFresh: { _, age in age < 60 * 60 }
    ))

    private init() {}

    func playlist(id: String, url: URL?) async -> ApplePlaylist? {
        if case .fresh(let hit) = pages.cached(id) { return hit }
        guard !id.isEmpty else { return nil }
        let page = try? await pages.value(id) { _ in
            guard let html = await Self.html(id: id, url: url) else { throw Unreadable() }
            guard var page = Self.parse(html, id: id) else {
                os_log(.info, "[ApplePlaylist] unreadable payload for %{public}@", id)
                throw Unreadable()
            }
            page.url = page.url ?? url ?? Self.pageURL(id: id)
            return page
        }
        return page ?? pages.cached(id).value
    }

    func tracks(for playlist: ApplePlaylist) async -> [MediaItem] {
        await AppleStoreLookup.shared.rows(for: playlist.trackIDs)
    }

    nonisolated static func pageURL(id: String) -> URL? {
        URL(string: "https://music.apple.com/us/playlist/x/\(id)")
    }

    private nonisolated static func html(id: String, url: URL?) async -> String? {
        let target = (url?.host?.hasSuffix("music.apple.com") == true
                      && url?.path.contains("/playlist/") == true)
            ? url!
            : pageURL(id: id)
        guard let target, target.host?.hasSuffix("music.apple.com") == true else { return nil }
        var path = String(target.path.drop { $0 == "/" })
        if let query = target.query { path += "?" + query }
        return await ModuleRegistry.shared.webPage(path)
    }

    private nonisolated static func stem(_ id: String?) -> String? {
        guard let id else { return nil }
        return id.split(separator: " ").first.map(String.init)
    }

    nonisolated static func parse(_ html: String, id: String) -> ApplePlaylist? {
        guard let json = AppleSearchRanking.payload(in: html),
              let root = try? JSONSerialization.jsonObject(with: json) as? [String: Any],
              let pages = root["data"] as? [[String: Any]] else { return nil }

        var page = ApplePlaylist(id: id)
        var sawHeader = false
        for entry in pages {
            guard let data = entry["data"] as? [String: Any] else { continue }
            if page.url == nil, let canonical = data["canonicalURL"] as? String {
                page.url = URL(string: canonical)
            }
            for section in (data["sections"] as? [[String: Any]]) ?? [] {
                let items = (section["items"] as? [[String: Any]]) ?? []
                switch stem(section["id"] as? String) {
                case "playlist-detail-header-section":
                    if let item = items.first {
                        header(item, into: &page)
                        sawHeader = true
                    }
                case "track-list":
                    for item in items { append(item, to: &page) }
                case "track-list-footer-section":
                    if page.description == nil, let item = items.first {
                        page.description = text(item["description"])
                    }
                default:
                    break
                }
            }
        }
        guard sawHeader || !page.trackIDs.isEmpty else { return nil }
        return page
    }

    private nonisolated static func header(_ item: [String: Any], into page: inout ApplePlaylist) {
        if let title = item["title"] as? String, !title.isEmpty { page.title = title }
        if let links = item["subtitleLinks"] as? [[String: Any]],
           let curator = links.first?["title"] as? String, !curator.isEmpty {
            page.curator = curator
        }
        if let note = item["quaternaryTitle"] as? String, !note.isEmpty { page.note = note }
        if let count = item["trackCount"] as? NSNumber { page.trackCount = count.intValue }
        page.isExplicit = item["showExplicitBadge"] as? Bool ?? false
        page.artworkURL = AppleSearchRanking.artwork(from: item["artwork"])
        if page.description == nil { page.description = text(item["description"]) }
        if let descriptor = item["contentDescriptor"] as? [String: Any],
           let url = descriptor["url"] as? String, page.url == nil {
            page.url = URL(string: url)
        }
    }

    private nonisolated static func append(_ item: [String: Any], to page: inout ApplePlaylist) {
        guard let descriptor = item["contentDescriptor"] as? [String: Any],
              (descriptor["kind"] as? String) == "song",
              let identifiers = descriptor["identifiers"] as? [String: Any],
              let storeID = identifiers["storeAdamID"] as? String, !storeID.isEmpty,
              !page.trackIDs.contains(storeID) else { return }
        page.trackIDs.append(storeID)
    }

    /// The footer's `description` is a string on the playlists that have one,
    /// but Apple has shipped it as a dictionary before — take either rather
    /// than dropping the blurb on a shape change.
    private nonisolated static func text(_ raw: Any?) -> String? {
        if let text = raw as? String, !text.isEmpty { return text }
        if let dict = raw as? [String: Any] {
            for key in ["text", "value", "title"] {
                if let text = dict[key] as? String, !text.isEmpty { return text }
            }
        }
        return nil
    }
}
