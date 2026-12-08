import Foundation

enum CleanStep: Int, CaseIterable, Identifiable, Sendable {
    case split, listen, find, fade, save

    var id: Int { rawValue }

    var working: String {
        switch self {
        case .split: "Splitting vocals"
        case .listen: "Listening to lyrics"
        case .find: "Finding explicit words"
        case .fade: "Cleaning vocals"
        case .save: "Saving clean version"
        }
    }
}

enum CleanStepState: Equatable, Sendable {
    case waiting
    case working
    case done
}

struct CleanRun: Equatable, Sendable {
    private(set) var states: [CleanStep: CleanStepState] = Dictionary(
        uniqueKeysWithValues: CleanStep.allCases.map { ($0, .waiting) })
    private(set) var wordsFound: Int?

    var started: Bool { states.values.contains { $0 != .waiting } }
    var current: CleanStep? { CleanStep.allCases.first { states[$0] != .done } }
    var finished: Bool { current == nil }

    func state(of step: CleanStep) -> CleanStepState { states[step] ?? .waiting }

    mutating func start(_ step: CleanStep) {
        guard state(of: step) == .waiting else { return }
        states[step] = .working
    }

    mutating func finish(_ step: CleanStep, wordsFound found: Int? = nil) {
        guard state(of: step) == .working else { return }
        if step == .find { wordsFound = found ?? 0 }
        states[step] = .done
    }

    func text(for step: CleanStep) -> String {
        guard state(of: step) == .done else { return step.working }
        switch step {
        case .split: return "Vocals split"
        case .listen: return "Lyrics heard"
        case .find: return CleanText.found(wordsFound ?? 0)
        case .fade: return "Vocals cleaned"
        case .save: return "Saved"
        }
    }
}

enum CleanText {
    static func found(_ count: Int) -> String {
        switch count {
        case ...0: "No explicit words found"
        case 1: "Found 1 explicit word"
        default: "Found \(count) explicit words"
        }
    }
}
