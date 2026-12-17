import Foundation

enum DeluxeFold {
    enum Plan: Equatable, Sendable {
        case oneAlbum(extras: [String])
        case swipe
        case waiting
    }

    static func plan(standard: [String], deluxe: [String], same: (String, String) -> Bool?) -> Plan {
        guard !standard.isEmpty, !deluxe.isEmpty else { return .swipe }
        var heard: [String: [String: Bool?]] = [:]
        for song in standard {
            heard[song] = Dictionary(deluxe.map { ($0, same(song, $0)) }, uniquingKeysWith: { first, _ in first })
        }
        var unsure = false
        for song in standard {
            let verdicts = deluxe.map { heard[song]?[$0] ?? nil }
            if verdicts.contains(true) { continue }
            if verdicts.contains(where: { $0 == nil }) { unsure = true } else { return .swipe }
        }
        if unsure { return .waiting }
        var extras: [String] = []
        for song in deluxe {
            let against = standard.map { heard[$0]?[song] ?? nil }
            if against.contains(true) { continue }
            if against.contains(where: { $0 == nil }) { return .waiting }
            extras.append(song)
        }
        return .oneAlbum(extras: extras)
    }

    static func onlyExtras(standard: [String], deluxe: [String]) -> Bool {
        !standard.isEmpty && !deluxe.isEmpty && Set(standard).isDisjoint(with: deluxe)
    }
}
