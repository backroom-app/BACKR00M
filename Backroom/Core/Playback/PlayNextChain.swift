import Foundation

struct PlayNextChain: Equatable {
    enum Step: Equatable {
        case start
        case hold
        case insert(at: Int)
    }

    mutating func step(currentID: String?, position: Int, queueCount: Int, adding: Int) -> Step {
        guard currentID != nil, queueCount > 0 else { return .start }
        return .insert(at: queueCount)
    }
}
