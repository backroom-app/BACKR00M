import Foundation

@MainActor
final class DownloadHostGate {
    private let limit: Int
    private var busy: [String: Int] = [:]
    private var waiting: [(host: String, resume: CheckedContinuation<Void, Never>)] = []

    init(limit: Int) {
        self.limit = limit
    }

    func enter(_ host: String?) async {
        guard let host else { return }
        if DownloadLanes.mayEnter(host, busy: busy, limit: limit) {
            busy[host, default: 0] += 1
            return
        }
        await withCheckedContinuation { waiting.append((host, $0)) }
    }

    func leave(_ host: String?) {
        guard let host else { return }
        busy[host] = max(0, busy[host, default: 0] - 1)
        guard let next = waiting.firstIndex(where: { DownloadLanes.mayEnter($0.host, busy: busy, limit: limit) }) else { return }
        let turn = waiting.remove(at: next)
        busy[turn.host, default: 0] += 1
        turn.resume.resume()
    }
}
