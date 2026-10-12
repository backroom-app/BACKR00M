import Foundation
import os

/// A playlist as a **row** sees it: enough to paint the list before the page
/// has been fetched, exactly like `OnlineAlbum`. The page fills in the rest.
struct OnlinePlaylist: Identifiable, Hashable, Sendable {
    /// Apple's store id — `pl.…`, never numeric.
    let id: String
    let title: String
    /// The curator: "Apple Music Hits", "Rap Life", a user's display name.
    var curator: String? = nil
    /// Apple's own line for the row, e.g. "Playlist · Apple Music Hits".
    var subtitle: String? = nil
    var artworkURL: URL? = nil
    var url: URL? = nil
    var trackCount: Int? = nil
    var isExplicit: Bool = false
}

/// A playlist page, read out of the same `serialized-server-data` payload the
/// search ranking and the artist page already parse.
///
/// This exists because Apple ships **no** playlist API: `amp-api` answers 401
/// without a developer token, and the public lookup endpoint we lean on for
/// ranking rows knows nothing about playlists at all (an id like
/// `pl.f4d106fed2bd41149aaacabb233eb5eb` returns zero results). The
/// server-rendered page carries the whole thing, measured on Today's Hits:
///
/// * `playlist-detail-header-section - <id>` — title, curator
///   (`subtitleLinks[0].title` → "Apple Music Hits"), `quaternaryTitle`
///   ("Updated Friday"), `trackCount`, artwork template, `showExplicitBadge`.
/// * `track-list - <id>` — the ordered tracks, **50 of 50 carrying a
///   `contentDescriptor.identifiers.storeAdamID`** plus `artistName`,
///   `duration` (ms) and artwork.
/// * `track-list-footer-section - <id>` — the description, when there is one.
///
/// So a playlist becomes as playable here as an album: the ids go through
/// `AppleStoreLookup`, which turns them into fully-described rows (album,
/// duration, 600 px artwork, preview) in the playlist's own order, and
/// `PlaybackResolver` upgrades them at play time the same way it does a search
/// hit. Nothing about playback is playlist-specific.
struct ApplePlaylist: Sendable, Hashable, Identifiable {
    let id: String
    var title: String = ""
    var curator: String? = nil
    /// The header's `quaternaryTitle` — "Updated Friday". Rendered next to the
    /// curator rather than invented.
    var note: String? = nil
    /// Editorial blurb. Absent on most playlists; never invented.
    var description: String? = nil
    var artworkURL: URL? = nil
    var url: URL? = nil
    var trackCount: Int? = nil
    var isExplicit: Bool = false
    /// Ordered store ids, exactly what `AppleStoreLookup` wants.
    var trackIDs: [String] = []

    /// What the screen needs before the fetch lands.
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

/// One page fetch per playlist, however many rows point at it — a playlist is
/// opened from a search row, a search row is re-painted constantly (ranking,
/// caching, a new keystroke), and re-scraping per paint would be Apple's
/// traffic for nothing.
@MainActor
final class ApplePlaylistStore {
    static let shared = ApplePlaylistStore()

    private var cache: [String: ApplePlaylist] = [:]
    private var cacheOrder: [String] = []
    private let cacheLimit = 12

    private init() {}

    /// The full playlist, or nil when the page could not be read. Never throws:
    /// a playlist we cannot scrape leaves the row with the metadata it already
    /// had (Apple's title, artwork and subtitle) rather than an error screen.
    func playlist(id: String, url: URL?) async -> ApplePlaylist? {
        if let hit = cache[id] { return hit }
        guard !id.isEmpty, let html = await Self.html(id: id, url: url) else { return nil }
        guard var page = Self.parse(html, id: id) else {
            os_log(.info, "[ApplePlaylist] unreadable payload for %{public}@", id)
            return nil
        }
        page.url = page.url ?? url ?? Self.pageURL(id: id)
        cache[id] = page
        cacheOrder.append(id)
        if cacheOrder.count > cacheLimit { cache[cacheOrder.removeFirst()] = nil }
        return page
    }

    /// Playable rows in the playlist's own order. `AppleStoreLookup` batches
    /// the ids (50 per request) and caches them, so re-opening a playlist costs
    /// nothing.
    func tracks(for playlist: ApplePlaylist) async -> [MediaItem] {
        await AppleStoreLookup.shared.rows(for: playlist.trackIDs)
    }

    /// A playlist's own page, when the caller only had an id.
    nonisolated static func pageURL(id: String) -> URL? {
        URL(string: "https://music.apple.com/us/playlist/x/\(id)")
    }

    private nonisolated static func html(id: String, url: URL?) async -> String? {
        // Prefer the URL Apple itself gave us (the search row's, or a card's):
        // it is already canonical, so no redirect. The constructed fallback is
        // slug-agnostic — Apple serves `/playlist/x/<pl.id>` and redirects to
        // the real slug.
        let target = (url?.host?.hasSuffix("music.apple.com") == true
                      && url?.path.contains("/playlist/") == true)
            ? url!
            : pageURL(id: id)
        guard let target else { return nil }

        var request = URLRequest(url: target)
        request.setValue(AppleArtistPageFetch.safariUA, forHTTPHeaderField: "User-Agent")
        request.setValue("en-US,en;q=0.9", forHTTPHeaderField: "Accept-Language")
        request.timeoutInterval = 12
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode),
                  let html = String(data: data, encoding: .utf8) else { return nil }
            return html
        } catch {
            os_log(.info, "[ApplePlaylist] unreachable: %{public}@", error.localizedDescription)
            return nil
        }
    }

    /// The first whitespace-separated token of a section id — Apple appends the
    /// container id after " - " (`track-list - pl.…`), and the footer section is
    /// `track-list-footer-section - pl.…`, so a plain `hasPrefix("track-list")`
    /// would swallow the description as a track.
    private nonisolated static func stem(_ id: String?) -> String? {
        guard let id else { return nil }
        return id.split(separator: " ").first.map(String.init)
    }

    /// Read a playlist out of one page. Pure string/JSON work, so it can be
    /// called from anywhere and tested against a saved payload without a
    /// network or an actor hop.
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
        // A page that yielded no title and no tracks is not a playlist we can
        // show — nil here keeps the caller's own row metadata on screen.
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

    /// One track row's store id. `AppleStoreLookup` fills in everything else,
    /// so the id is all this needs to keep — and the one thing it must not
    /// lose, because order is the playlist.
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
