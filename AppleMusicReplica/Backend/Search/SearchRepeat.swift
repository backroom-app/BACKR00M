import Foundation

struct SearchRepeat {
    static let reuseFor: TimeInterval = 5 * 60

    private(set) var shown: String?

    static func reuses(finished: Bool, age: TimeInterval) -> Bool {
        finished && age < reuseFor
    }

    static func finished(complete: Bool, albums: Bool, spotifyWanted: Bool, spotifyAnswered: Bool) -> Bool {
        complete && albums && (!spotifyWanted || spotifyAnswered)
    }

    mutating func begin(_ query: String) -> Bool {
        if !query.isEmpty, query == shown { return false }
        shown = nil
        return true
    }

    mutating func finish(_ query: String, answered: Bool) {
        shown = answered ? query : nil
    }
}
