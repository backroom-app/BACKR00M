import Foundation
import Observation
import UIKit

@MainActor
@Observable
final class CleanJobs {
    static let shared = CleanJobs()

    private(set) var runs: [String: CleanRun] = [:]
    private(set) var progress: [String: [CleanStep: Double]] = [:]
    @ObservationIgnored private var tasks: [String: Task<Void, Never>] = [:]
    @ObservationIgnored private var triedAhead: Set<String> = []

    private init() {}

    func run(for id: String) -> CleanRun? { runs[id] }

    func ring(_ step: CleanStep, of id: String) -> Double {
        progress[id]?[step] ?? 0
    }

    var isBusy: Bool { !tasks.isEmpty }

    func start(_ track: MediaItem, quiet: Bool = false) {
        guard CleanAccess.allowed, tasks[track.id] == nil else { return }
        let id = track.id
        runs[id] = CleanRun()
        progress[id] = [:]
        let background = BackgroundTime("Clean song")
        tasks[id] = Task { [weak self] in
            do {
                _ = try await CleanPipeline.run(track) { event in
                    self?.apply(event, to: id)
                }
                if !quiet { Haptics.success() }
                await Self.replay(track)
                if quiet { self?.clear(id, finished: true) }
            } catch let failure as CleanFailure {
                self?.runs[id]?.fail(failure.message)
            } catch {
                self?.runs[id]?.fail(CleanFailure.unreadable.message)
            }
            self?.tasks[id] = nil
            background.end()
        }
    }

    func cleanAhead(_ track: MediaItem?) {
        #if DEBUG
        guard let track, !triedAhead.contains(track.id), Self.wantsAhead(track) else { return }
        triedAhead.insert(track.id)
        start(track, quiet: true)
        #endif
    }

    private static func wantsAhead(_ track: MediaItem) -> Bool {
        guard CleanAccess.allowed, ModSettings.shared.cleanAhead, track.isExplicit, VocalSplitter.isAvailable,
              CleanLibrary.shared.record(for: track.id) == nil else { return false }
        if let local = track.localFileURL { return FileManager.default.fileExists(atPath: local.path) }
        return OfflineDownloadManager.localURL(forRemoteID: track.id) != nil
    }

    func clear(_ id: String, finished: Bool = false) {
        guard finished || tasks[id] == nil else { return }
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

@MainActor
private final class BackgroundTime {
    private var id = UIBackgroundTaskIdentifier.invalid

    init(_ name: String) {
        id = UIApplication.shared.beginBackgroundTask(withName: name) { [weak self] in
            MainActor.assumeIsolated { self?.end() }
        }
    }

    func end() {
        guard id != .invalid else { return }
        UIApplication.shared.endBackgroundTask(id)
        id = .invalid
    }
}
