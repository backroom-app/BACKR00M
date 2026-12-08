import Foundation
import Observation

@MainActor
@Observable
final class CleanJobs {
    static let shared = CleanJobs()

    private(set) var runs: [String: CleanRun] = [:]
    private(set) var progress: [String: [CleanStep: Double]] = [:]
    @ObservationIgnored private var tasks: [String: Task<Void, Never>] = [:]

    private init() {}

    func run(for id: String) -> CleanRun? { runs[id] }

    func ring(_ step: CleanStep, of id: String) -> Double {
        progress[id]?[step] ?? 0
    }

    var isBusy: Bool { !tasks.isEmpty }

    func start(_ track: MediaItem, listenFully: Bool = false) {
        guard tasks[track.id] == nil else { return }
        let id = track.id
        runs[id] = CleanRun()
        progress[id] = [:]
        tasks[id] = Task { [weak self] in
            do {
                _ = try await CleanPipeline.run(track, listenFully: listenFully) { event in
                    self?.apply(event, to: id)
                }
                Haptics.success()
                await Self.replay(track)
            } catch let failure as CleanFailure {
                self?.runs[id]?.fail(failure.message)
            } catch {
                self?.runs[id]?.fail(CleanFailure.unreadable.message)
            }
            self?.tasks[id] = nil
        }
    }

    func clear(_ id: String) {
        guard tasks[id] == nil else { return }
        runs[id] = nil
        progress[id] = nil
    }

    func setClean(_ on: Bool, for track: MediaItem) {
        CleanLibrary.shared.setPlayClean(on, for: track.id)
        Task { await Self.replay(track) }
    }

    private func apply(_ event: CleanEvent, to id: String) {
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

    private static func replay(_ track: MediaItem) async {
        let player = MusicBackend.shared.player
        guard player.currentTrack?.id == track.id else { return }
        let time = player.currentTime
        let wasPlaying = player.isPlaying
        try? await player.play(track, startAt: time)
        if !wasPlaying { player.pause() }
    }
}
