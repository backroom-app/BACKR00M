import Foundation

enum CleanStep: Int, CaseIterable, Identifiable, Sendable {
    case download, mapFound, match, split, listen, check, find, fade, save

    var id: Int { rawValue }

    static let full: [CleanStep] = [.split, .listen, .find, .fade, .save]
    static let fromMap: [CleanStep] = [.mapFound, .match, .split, .check, .fade, .save]

    var working: String {
        switch self {
        case .download: "Downloading song"
        case .mapFound: "Looking for a clean map"
        case .match: "Matching your copy"
        case .split: "Splitting vocals"
        case .listen: "Listening to lyrics"
        case .check: "Checking words"
        case .find: "Finding explicit words"
        case .fade: "Cleaning vocals"
        case .save: "Saving clean version"
        }
    }
}

enum CleanEvent: Sendable {
    case follow([CleanStep])
    case prepend(CleanStep)
    case start(CleanStep)
    case progress(CleanStep, Double)
    case finish(CleanStep, words: Int?)
    case unclear([Double])
}

struct CleanBook: Sendable {
    private(set) var runs: [String: CleanRun] = [:]
    private var progress: [String: [CleanStep: Double]] = [:]
    private var working: [String: Bool] = [:]

    var isBusy: Bool { !working.isEmpty }

    func run(for id: String) -> CleanRun? { runs[id] }

    func ring(_ step: CleanStep, of id: String) -> Double { progress[id]?[step] ?? 0 }

    mutating func begin(_ id: String, quiet: Bool) -> Bool {
        if let wasQuiet = working[id] {
            if wasQuiet, !quiet { working[id] = false }
            return false
        }
        if quiet, isBusy { return false }
        working[id] = quiet
        runs[id] = CleanRun()
        progress[id] = [:]
        return true
    }

    mutating func apply(_ event: CleanEvent, to id: String) {
        guard working[id] != nil else { return }
        switch event {
        case .follow(let path): runs[id]?.follow(path)
        case .prepend(let step): runs[id]?.prepend(step)
        case .start(let step):
            runs[id]?.start(step)
            progress[id]?[step] = 0
        case .progress(let step, let value): progress[id]?[step] = value
        case .finish(let step, let words):
            progress[id]?[step] = 1
            runs[id]?.finish(step, wordsFound: words)
        case .unclear(let times): runs[id]?.markUnclear(times)
        }
    }

    mutating func succeeded(_ id: String) {
        guard let quiet = working.removeValue(forKey: id) else { return }
        if quiet { forget(id) }
    }

    mutating func failed(_ id: String, _ message: String) {
        guard let quiet = working.removeValue(forKey: id) else { return }
        if quiet { forget(id) } else { runs[id]?.fail(message) }
    }

    mutating func clear(_ id: String) {
        guard working[id] == nil else { return }
        forget(id)
    }

    private mutating func forget(_ id: String) {
        runs[id] = nil
        progress[id] = nil
    }
}

enum CleanStepState: Equatable, Sendable {
    case waiting
    case working
    case done
}

struct CleanRun: Equatable, Sendable {
    private(set) var steps: [CleanStep]
    private(set) var states: [CleanStep: CleanStepState] = [:]
    private(set) var wordsFound: Int?
    private(set) var unclear: [Double] = []
    private(set) var failure: String?

    init(steps: [CleanStep] = CleanStep.full) {
        self.steps = steps
    }

    var started: Bool { states.values.contains { $0 != .waiting } }
    var current: CleanStep? { steps.first { state(of: $0) != .done } }
    var finished: Bool { current == nil }

    func state(of step: CleanStep) -> CleanStepState { states[step] ?? .waiting }

    mutating func follow(_ path: [CleanStep]) {
        let done = steps.filter { state(of: $0) == .done }
        let kept = path.filter { !done.contains($0) }
        steps = done + kept
        states = states.filter { done.contains($0.key) }
    }

    mutating func prepend(_ step: CleanStep) {
        guard !steps.contains(step) else { return }
        steps.insert(step, at: 0)
    }

    mutating func start(_ step: CleanStep) {
        guard steps.contains(step), state(of: step) == .waiting else { return }
        states[step] = .working
    }

    mutating func finish(_ step: CleanStep, wordsFound found: Int? = nil) {
        guard state(of: step) == .working else { return }
        if step == .find || step == .check { wordsFound = found ?? 0 }
        states[step] = .done
    }

    mutating func markUnclear(_ times: [Double]) {
        unclear = times
    }

    mutating func fail(_ message: String) {
        failure = message
    }

    func text(for step: CleanStep) -> String {
        guard state(of: step) == .done else { return step.working }
        switch step {
        case .download: return "Song downloaded"
        case .mapFound: return "Clean map found"
        case .match: return "Exact match"
        case .split: return "Vocals split"
        case .listen: return "Lyrics heard"
        case .check: return CleanText.checked(wordsFound ?? 0)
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

    static func checked(_ count: Int) -> String {
        count == 1 ? "1 word checked" : "\(count) words checked"
    }

    static func unclear(_ count: Int) -> String? {
        switch count {
        case ...0: nil
        case 1: "Couldn't hear 1 part clearly"
        default: "Couldn't hear \(count) parts clearly"
        }
    }
}
