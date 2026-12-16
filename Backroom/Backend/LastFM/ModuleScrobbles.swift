import Foundation

@MainActor
final class ModuleScrobbles {
    static let builtIn: Set = ["lastfm", "backroom"]

    private let file = SavedFile<[String: [ScrobbleItem]]>("Module Scrobble Queue.json", format: .json)
    private var queues: [String: [ScrobbleItem]]
    private var flushing = Set<String>()

    init() {
        queues = file.value ?? [:]
    }

    var pendingCount: Int { queues.values.reduce(0) { $0 + $1.count } }

    func nowPlaying(_ item: ScrobbleItem) {
        Task {
            for target in await readyTargets() {
                _ = await ModuleRegistry.shared.nowPlaying(target: target, item)
            }
        }
    }

    func submit(_ item: ScrobbleItem) {
        Task {
            for target in await readyTargets() {
                queues[target, default: []].append(item)
                save()
                await flush(target)
            }
        }
    }

    func flushAll() async {
        for target in queues.keys.sorted() where !(queues[target] ?? []).isEmpty {
            await flush(target)
        }
    }

    private func readyTargets() async -> [String] {
        await ModuleRegistry.shared.scrobbleTargets()
            .filter { $0.ready && !Self.builtIn.contains($0.id) }
            .map(\.id)
    }

    private func flush(_ target: String) async {
        guard flushing.insert(target).inserted else { return }
        defer { flushing.remove(target) }
        while let queue = queues[target], !queue.isEmpty {
            let batch = Array(queue.prefix(ScrobbleAnswer.mostAtOnce))
            switch await ModuleRegistry.shared.scrobble(target: target, batch) {
            case .sent, .rejected:
                queues[target] = Array(queue.dropFirst(batch.count))
                save()
            case .retry, .signedOut, nil:
                return
            }
        }
    }

    private func save() {
        queues = queues.filter { !$0.value.isEmpty }
        file.save(queues)
    }
}
