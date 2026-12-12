import Foundation

struct BoundedIntake: Sendable {
    let limit: Int
    let onlyTooBigRefused: Bool
    private var data = Data()
    private var started = false
    private var ending: Outcome?
    private var tooBig = false

    init(limit: Int, onlyTooBigRefused: Bool = false) {
        self.limit = limit
        self.onlyTooBigRefused = onlyTooBigRefused
    }

    mutating func start(status: Int?, expected: Int64) -> Bool {
        guard !started, ending == nil, limit >= 0, Self.isGoodAnswer(status: status),
              Self.fits(expected: expected, limit: limit) else {
            if !started, ending == nil, Self.isGoodAnswer(status: status) { tooBig = !Self.fits(expected: expected, limit: limit) }
            ending = ending ?? (Self.isServerError(status: status) ? .failed : .refused)
            return false
        }
        started = true
        if expected > 0 { data.reserveCapacity(Int(expected)) }
        return true
    }

    mutating func add(_ chunk: Data) -> Bool {
        guard started, ending == nil, chunk.count <= limit - data.count else {
            if started, ending == nil { tooBig = true }
            ending = ending ?? .refused
            data = Data()
            return false
        }
        data.append(chunk)
        return true
    }

    mutating func finish(failed: Bool, cancelled: Bool = false, timedOut: Bool = false) -> Outcome {
        let outcome = ended(failed: failed, cancelled: cancelled, timedOut: timedOut)
        return onlyTooBigRefused && outcome == .refused && !tooBig ? .failed : outcome
    }

    private mutating func ended(failed: Bool, cancelled: Bool, timedOut: Bool) -> Outcome {
        defer { data = Data() }
        if let ending { return ending }
        if cancelled || timedOut { return .refused }
        if failed { return .failed }
        return started ? .data(data) : .refused
    }

    enum Outcome: Equatable, Sendable {
        case data(Data)
        case refused
        case failed

        var data: Data? {
            guard case .data(let data) = self else { return nil }
            return data
        }

        var isWorthRetrying: Bool { self == .failed }
    }

    static func isServerError(status: Int?) -> Bool {
        guard let status else { return false }
        return (500..<600).contains(status)
    }

    static func isGoodAnswer(status: Int?) -> Bool {
        guard let status else { return false }
        return (200..<300).contains(status)
    }

    static func fits(expected: Int64, limit: Int) -> Bool {
        expected < 0 || expected <= Int64(limit)
    }

    static func isWebAddress(_ url: URL?) -> Bool {
        guard let url, let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https",
              let host = url.host, !host.isEmpty else { return false }
        return true
    }
}
