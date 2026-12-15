import Foundation

enum SongCover {
    enum Art: Hashable, Sendable {
        case file(URL, waiting: Bool)
        case remote(URL)
        case none
    }

    struct Shown: Hashable, Sendable {
        var art: Art
        var dimmed: Bool = false

        static let none = Shown(art: .none)
        static func file(_ url: URL, waiting: Bool) -> Shown { Shown(art: .file(url, waiting: waiting)) }
        static func remote(_ url: URL) -> Shown { Shown(art: .remote(url)) }

        var url: URL? {
            switch art {
            case .file(let url, _), .remote(let url): url
            case .none: nil
            }
        }

        var picture: URL? {
            switch art {
            case .file(let url, _): url
            case .remote(let url): PictureAddress.same(url)
            case .none: nil
            }
        }

        var isWaiting: Bool {
            if case .file(_, true) = art { return true }
            return false
        }
    }

    struct Facts: Sendable {
        var own: URL?
        var chosen: URL? = nil
        var savedApple: URL? = nil
        var artworkFolder: URL
        var audioGone: Bool = false
    }

    static func pick(_ facts: Facts, exists: (URL) -> Bool) -> Shown {
        var shown = art(facts, exists: exists)
        shown.dimmed = facts.audioGone && shown.art != .none
        return shown
    }

    private static func art(_ facts: Facts, exists: (URL) -> Bool) -> Shown {
        if let chosen = present(facts.chosen, folder: facts.artworkFolder, exists: exists) {
            return .file(chosen, waiting: false)
        }
        if let apple = present(facts.savedApple, folder: facts.artworkFolder, exists: exists) {
            return .file(apple, waiting: false)
        }
        guard let own = rebased(facts.own, folder: facts.artworkFolder, exists: exists) else { return .none }
        guard own.isFileURL else { return .remote(own) }
        return .file(own, waiting: !exists(own))
    }

    static func known(_ url: URL?, audioGone: Bool) -> Shown {
        var shown: Shown
        if let url { shown = url.isFileURL ? .file(url, waiting: false) : .remote(url) } else { shown = .none }
        shown.dimmed = audioGone && url != nil
        return shown
    }

    static func rebased(_ url: URL?, folder: URL, exists: (URL) -> Bool) -> URL? {
        guard let url else { return nil }
        guard url.isFileURL else { return url }
        if inFolder(url, folder) || exists(url) { return url }
        let name = url.lastPathComponent
        guard !name.isEmpty else { return nil }
        let live = folder.appendingPathComponent(name)
        return exists(live) ? live : url
    }

    static func latest(_ held: MediaItem, in library: (String) -> MediaItem?) -> MediaItem {
        guard let current = library(held.id), current.artworkURL != held.artworkURL else { return held }
        return held.withArtwork(current.artworkURL)
    }

    static func isCurrent(_ answer: URL, for shown: Shown) -> Bool {
        guard let picture = shown.picture else { return false }
        return answer.isFileURL ? answer == picture : PictureAddress.same(answer) == picture
    }

    static func listCover(_ songs: [MediaItem]) -> URL? {
        songs.lazy.compactMap(\.artworkURL).first
    }

    static func mosaic(_ songs: [MediaItem], most: Int = 4) -> [MediaItem] {
        var albums = Set<String>()
        var pictures = Set<String>()
        var picked: [MediaItem] = []
        for song in songs where picked.count < most {
            guard let url = song.artworkURL else { continue }
            let picture = url.isFileURL ? url.standardizedFileURL.path : PictureAddress.same(url).absoluteString
            let title = (song.albumTitle ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let album = title.isEmpty ? nil : title + "\n" + song.coverArtist.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            guard !pictures.contains(picture), album.map({ !albums.contains($0) }) ?? true else { continue }
            pictures.insert(picture)
            if let album { albums.insert(album) }
            picked.append(song)
        }
        return picked
    }

    static func tag(_ cover: URL?) -> String {
        guard let cover else { return "none" }
        let identity = cover.isFileURL ? cover.lastPathComponent : PictureAddress.same(cover).absoluteString
        var hash: UInt64 = 0xcbf29ce484222325
        for byte in identity.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x100000001b3
        }
        return String(hash, radix: 36)
    }

    private static func present(_ url: URL?, folder: URL, exists: (URL) -> Bool) -> URL? {
        guard let url = rebased(url, folder: folder, exists: exists), url.isFileURL, exists(url) else { return nil }
        return url
    }

    private static func inFolder(_ url: URL, _ folder: URL) -> Bool {
        canonical(url.deletingLastPathComponent().path) == canonical(folder.path)
    }

    private static func canonical(_ path: String) -> String {
        let trimmed = path.hasSuffix("/") && path.count > 1 ? String(path.dropLast()) : path
        return trimmed.hasPrefix("/var/") ? "/private" + trimmed : trimmed
    }
}
