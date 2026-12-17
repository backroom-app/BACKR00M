import Foundation

enum SongMark: Equatable, Sendable {
    case ring
    case bars
    case number

    static func of(loading: Bool, active: Bool) -> SongMark {
        if loading { return .ring }
        return active ? .bars : .number
    }
}
