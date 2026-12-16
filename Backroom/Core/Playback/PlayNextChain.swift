import Foundation

struct PlayNextChain: Equatable {
    enum Step: Equatable {
        case hold
        case insert(at: Int)
    }

    private var anchorID: String?
    private var added = 0

    mutating func step(currentID: String?, position: Int, queueCount: Int, adding: Int) -> Step {
        guard let currentID, queueCount > 0 else {
            anchorID = nil
            added = 0
            return .hold
        }
        if currentID != anchorID {
            anchorID = currentID
            added = 0
        }
        let at = min(position + 1 + added, queueCount)
        added = at - position - 1 + adding
        return .insert(at: at)
    }
}
