import Foundation
import Observation
import UIKit

@MainActor
@Observable
final class CleanJobs {
    static let shared = CleanJobs()

    private(set) var book = CleanBook()
    @ObservationIgnored private var triedAhead = CacheMisses(firstWait: .infinity, longestWait: .infinity)

    private init() {}

    func run(for id: String) -> CleanRun? { book.run(for: id) }

    func ring(_ step: CleanStep, of id: String) -> Double { book.ring(step, of: id) }

    var isBusy: Bool { book.isBusy }

    @discardableResult
    func start(_ track: MediaItem, quiet: Bool = false) -> Bool {
        guard CleanAccess.allowed else { return false }
        let id = track.id
        guard book.begin(id, quiet: quiet) else { return false }
        let background = BackgroundTime("Clean song")
        Task { [weak self] in
            do {
                _ = try await CleanPipeline.run(track) { event in
                    self?.book.apply(event, to: id)
                }
                if !quiet { Haptics.success() }
                await Self.replay(track)
                self?.book.succeeded(id)
            } catch let failure as CleanFailure {
                self?.book.failed(id, failure.message)
            } catch {
                self?.book.failed(id, CleanFailure.stopped(error).message)
            }
            background.end()
        }
        return true
    }

    func cleanAhead(_ track: MediaItem?) {
        #if DEBUG
        guard let track, triedAhead.mayTry(track.id, now: Date()), Self.wantsAhead(track) else { return }
        if start(track, quiet: true) { triedAhead.missed(track.id, now: Date()) }
        #endif
    }

    private static func wantsAhead(_ track: MediaItem) -> Bool {
        guard CleanAccess.allowed, ModSettings.shared.cleanAhead, track.isExplicit, VocalSplitter.isAvailable,
              CleanLibrary.shared.record(for: track.id) == nil else { return false }
        return hasAudio(track)
    }

    static func hasAudio(_ track: MediaItem) -> Bool {
        audioFile(for: track) != nil
    }

    static func audioFile(for track: MediaItem) -> URL? {
        if let local = track.localFileURL, FileManager.default.fileExists(atPath: local.path) { return local }
        return AlbumDownloads.savedFile(for: track)
    }

    func clear(_ id: String) {
        book.clear(id)
    }

    func setClean(_ on: Bool, for track: MediaItem) {
        CleanLibrary.shared.setPlayClean(on, for: track.id)
        Task { await Self.replay(track) }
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
