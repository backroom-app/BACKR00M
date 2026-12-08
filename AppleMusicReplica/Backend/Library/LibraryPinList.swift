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
