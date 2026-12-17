import Foundation

enum LibraryPinKind: String, CaseIterable {
    case album, playlist, artist

    var noun: String {
        switch self {
        case .album: "Album"
        case .playlist: "Playlist"
        case .artist: "Artist"
        }
    }
}

struct LibraryPin: Hashable, Identifiable {
    let kind: LibraryPinKind
    let key: String

    var id: String { kind.rawValue + ":" + key }

    init(kind: LibraryPinKind, key: String) {
        self.kind = kind
        self.key = key
    }

    init?(id: String) {
        guard let colon = id.firstIndex(of: ":"),
              let kind = LibraryPinKind(rawValue: String(id[..<colon])) else { return nil }
        let key = String(id[id.index(after: colon)...])
        guard !key.isEmpty else { return nil }
        self.init(kind: kind, key: key)
    }
}

enum LibraryPinList {
    static let limit = 8

    static func decode(_ ids: [String]) -> [LibraryPin] {
        var seen = Set<String>()
        return ids.compactMap(LibraryPin.init(id:)).filter { seen.insert($0.id).inserted }.prefix(limit).map { $0 }
    }

    static func encode(_ pins: [LibraryPin]) -> [String] { pins.map(\.id) }

    static func canPin(_ pins: [LibraryPin]) -> Bool { pins.count < limit }

    static func makingRoom(in pins: [LibraryPin], shown: [LibraryPin]) -> [LibraryPin] {
        canPin(pins) ? pins : shown
    }

    static func pinning(_ pin: LibraryPin, in pins: [LibraryPin], at index: Int? = nil) -> [LibraryPin] {
        guard !pins.contains(pin), canPin(pins) else { return pins }
        var next = pins
        next.insert(pin, at: min(max(index ?? next.count, 0), next.count))
        return next
    }

    static func dropping(_ payloads: [String], in pins: [LibraryPin]) -> [LibraryPin] {
        guard let pin = payloads.lazy.compactMap(LibraryPin.init(id:)).first else { return pins }
        return pinning(pin, in: pins)
    }

    static func unpinning(_ pin: LibraryPin, in pins: [LibraryPin]) -> [LibraryPin] {
        pins.filter { $0 != pin }
    }

    static func reordering(_ ids: [String], in pins: [LibraryPin]) -> [LibraryPin] {
        let shown = decode(ids).filter { pins.contains($0) }
        return shown + pins.filter { !shown.contains($0) }
    }

    static func moving(_ pin: LibraryPin, to index: Int, in pins: [LibraryPin]) -> [LibraryPin] {
        guard let from = pins.firstIndex(of: pin) else { return pins }
        var next = pins
        next.remove(at: from)
        next.insert(pin, at: min(max(index, 0), next.count))
        return next
    }

    static let historyLimit = 50

    static func decodeHistory(_ ids: [String]) -> [LibraryPin] {
        var seen = Set<String>()
        return ids.compactMap(LibraryPin.init(id:)).filter { seen.insert($0.id).inserted }.prefix(historyLimit).map { $0 }
    }

    static func remembering(_ pin: LibraryPin, in history: [LibraryPin]) -> [LibraryPin] {
        Array(([pin] + history.filter { $0 != pin }).prefix(historyLimit))
    }

    static func earlier(_ history: [LibraryPin], pins: [LibraryPin]) -> [LibraryPin] {
        history.filter { !pins.contains($0) }
    }

    static func keeping(_ pins: [LibraryPin], exists: (LibraryPin) -> Bool) -> [LibraryPin] {
        pins.filter(exists)
    }
}

struct LibraryHomeShelves {
    enum PlaylistsHeader: String {
        case seeAll, add
    }

    static let favorites = "favorites"

    enum Shelf: String {
        case pinned, playlists, recentlyAdded, artists, songs
    }

    static let fullHome = 10
    static let artistColumns = 6
    static let artistItems = 36

    static func home(recentlyAdded: Int) -> [Shelf] {
        let always: [Shelf] = [.pinned, .playlists, .recentlyAdded]
        return recentlyAdded < fullHome ? always : always + [.artists, .songs]
    }

    struct Entry<Value> {
        let key: String
        let songs: [String]
        let value: Value
    }

    private let pinned: Set<LibraryPin>
    private var shown: Set<Set<String>> = []

    init(pins: [LibraryPin], pinnedSongs: [[String]]) {
        pinned = Set(pins)
        for songs in pinnedSongs where !songs.isEmpty { shown.insert(Set(songs)) }
    }

    func playlists(_ ids: [String], limit: Int) -> (header: PlaylistsHeader, ids: [String]) {
        guard !ids.isEmpty else { return (.add, [Self.favorites]) }
        let rest = ids.filter { !pinned.contains(LibraryPin(kind: .playlist, key: $0)) }
        return (.seeAll, [Self.favorites] + rest.prefix(max(limit - 1, 0)))
    }

    mutating func pick<Value>(_ entries: some Sequence<Entry<Value>>, pinnedAs kind: LibraryPinKind?, limit: Int) -> [Value] {
        var picked: [Value] = []
        guard limit > 0 else { return picked }
        for entry in entries {
            if let kind, pinned.contains(LibraryPin(kind: kind, key: entry.key)) { continue }
            let songs = Set(entry.songs)
            guard songs.isEmpty || shown.insert(songs).inserted else { continue }
            picked.append(entry.value)
            if picked.count == limit { break }
        }
        return picked
    }
}
