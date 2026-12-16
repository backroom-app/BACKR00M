import Foundation

enum DeluxeFold {
    enum Plan: Equatable, Sendable {
        case oneAlbum(extras: [String])
        case swipe
        case waiting
    }

    static func plan(standard: [String], deluxe: [String], same: (String, String) -> Bool?) -> Plan {
        .swipe
    }
}
