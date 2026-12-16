import TrackerKit
import AVFoundation
import Combine
import Foundation
import MediaPlayer
import Observation
import os
import SwiftUI
import UIKit

@MainActor
final class PlaybackCoordinator: ObservableObject {
    enum RepeatMode: Equatable { case off, all, one }

    struct PlaybackError: LocalizedError, Equatable, ListenerFacingError {
        let reason: String
        var errorDescription: String? { reason }
    }

    @Published var currentTrack: MediaItem?

    var videoPlayer: AVPlayer? { currentTrack?.isMusicVideo == true ? avPlayer : nil }
    @Published var isPlaying = false
    var loadingTrackID: String? { SongLoading.shared.song?.id }
    var loadingWatch: AnyCancellable?
    var scrubTarget: CMTime?
    var scrubSeeking = false
    var scrubbing = false
    let clock = PlaybackClock()
    var currentTime: TimeInterval { clock.time }
    @Published var duration: TimeInterval = 0
    @Published var volume: Float = 1
    @Published var repeatMode: RepeatMode = .off
    @Published var isShuffled = false
    var listOrder: [MediaItem] = []
    var unshuffledOrder: [MediaItem] { isShuffled ? listOrder : queue }
    var shuffleOrder: PlaybackRules.ShuffleOrder = PlaybackRules.randomOrder
    static let crossfadeKey = "AMRCrossfadeEnabled"
    @Published var isCrossfadeEnabled: Bool =
        FileDefaults.shared.bool(forKey: PlaybackCoordinator.crossfadeKey)
    @Published var playbackRate: Float = 1.0

    enum SleepTimerMode: Equatable {
        case off
        case untilDate(Date)
        case endOfCurrentTrack
    }
    @Published var sleepTimerMode: SleepTimerMode = .off
    var sleepTimerRemainingSeconds: TimeInterval? {
        switch sleepTimerMode {
        case .off: return nil
        case .untilDate(let end): return max(0, end.timeIntervalSinceNow)
        case .endOfCurrentTrack: return duration > 0 ? max(0, duration - currentTime) : nil
        }
    }
    var sleepFadeStartedAt: Date?
    static let sleepFadeLength: TimeInterval = 5

    var listen = ListenClock()
    var plays = Newest()
    var resolvingPlay: Newest.Ticket?
    var endHeldDuringResolve: AVPlayerItem?
    var overlaps = Newest()
    var overlapResolving = false
    var currentPlayerItem: AVPlayerItem?
    struct OverlapState {
        var incoming: AVPlayer
        var incomingItem: AVPlayerItem
        var track: MediaItem
        var index: Int
        var elapsed: TimeInterval
        var window: TimeInterval
        var oldBaseVolume: Float
        var newTargetVolume: Float
        var url: URL
    }
    var overlap: OverlapState?
    var overlapEndObserver: AnyCancellable?
    var overlapExhaustedTrackID: String?
    struct Preloaded { let url: URL; let asset: AVURLAsset?; let at: Date }
    var preloaded: [String: Preloaded] = [:]
    var preloadTask: Task<Void, Never>?
    var preloadIDs: [String] = []
    var diskPreloadEnabled = false
    var cacheWanted: [MediaItem] = []
    var cacheTasks: [String: Task<Void, Never>] = [:]
    var cacheTokens: [String: UUID] = [:]
    static let cacheConcurrency = 3
    var cacheTries = CacheMisses.flat(.infinity, after: 2)
    var cacheRefused = CacheMisses.untilForgotten
    var envelopeWarmedID: String?
    weak var bufferingItem: AVPlayerItem?
    var bufferWatch: AnyCancellable?
    var keptThisSession: [String] = []
    private var settingsBag = Set<AnyCancellable>()
    static let sessionCap = 60
    @Published var queue: [MediaItem] = []
    @Published var queuePosition = 0

    let scrobbles: Scrobblers
    private let playHistory = PlayHistoryStore.shared

    var streamResolver: (@MainActor (MediaItem) async throws -> URL)?

    var streamGaveUp: (@MainActor (MediaItem) -> Void)?

    var animatedArtworkProvider: (@MainActor (PlaybackCoordinator, MediaItem) -> MPMediaItemAnimatedArtwork?)?

    var onPlaybackStarted: (@MainActor (PlaybackCoordinator, MediaItem) -> Void)?

    var avPlayer: AVPlayer?
    let deadLinks = DeadLinkRecovery()
    var pausedByUser = false {
        didSet { if pausedByUser, !oldValue, bufferingItem != nil { pumpCache() } }
    }
    var avEndObserver: AnyCancellable?
    var tickTimer: Timer?
    var remoteCommandsWired = false
    var lastSessionSaveAt = Date.distantPast
    var lastSessionFingerprint = ""
    var pendingSeekTarget: TimeInterval?
    var seekIssuedAt: Date?
    var silentElapsed: TimeInterval = 0

    convenience init(scrobbles service: ScrobbleService) {
        self.init(scrobbles: Scrobblers([service]))
    }

    init(scrobbles: Scrobblers) {
        self.scrobbles = scrobbles
        restoreLastSession()
        LibraryState.shared.watch(.refreshed) { [weak self] in
            guard let self else { return false }
            self.revalidateCurrentTrack()
            return true
        }
        NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.cacheTries.forgetAll()
                self?.cacheRefused.forgetAll()
                self?.schedulePreload()
                SystemVolume.prepare()
                self?.stopVolumeWatch()
                self?.startVolumeWatch()
            }
        }
        NotificationCenter.default.addObserver(
            forName: UIApplication.willResignActiveNotification, object: nil, queue: .main
        ) { [weak self] _ in Work.onMain { [weak self] in self?.stopVolumeWatch() } }
        if UIApplication.shared.applicationState == .active { startVolumeWatch() }
        NetworkPath.start()
        ModSettings.shared.$preloadWindow.dropFirst()
            .receive(on: Work.main)
            .sink { [weak self] _ in self?.schedulePreload() }
            .store(in: &settingsBag)
        ModSettings.shared.$preloadWifiOnly.dropFirst()
            .receive(on: Work.main)
            .sink { [weak self] _ in self?.pumpCache() }
            .store(in: &settingsBag)
        NotificationCenter.default.publisher(for: .AMRNetworkPathChanged)
            .sink { [weak self] _ in self?.networkChanged() }
            .store(in: &settingsBag)
        NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)
            .receive(on: Work.main)
            .sink { [weak self] note in self?.handleInterruption(note) }
            .store(in: &settingsBag)
        NotificationCenter.default.publisher(for: AVAudioSession.routeChangeNotification)
            .receive(on: Work.main)
            .sink { [weak self] note in self?.handleRouteChange(note) }
            .store(in: &settingsBag)
    }

    var waitingForNetwork = false

    func reportPlayFailure(_ error: Error, for track: MediaItem) {
        let fromModule = track.source.isStream && !track.isTrackerStream
        guard let report = PlainReason.report(error, provider: sourceName(for: track), online: NetworkPath.isOnline, fromModule: fromModule) else { return }
        if report.waitsForNetwork { waitingForNetwork = true }
        Toast.show(report.notice, action: report.opensModules ? Self.openModules : nil)
    }

    private static let openModules = Toast.Action(title: "Modules") {
        HostedSheet.present(ModulesView().fittedSheetHeights())
    }

    private func sourceName(for track: MediaItem) -> String? {
        switch track.source {
        case .localFile:
            return nil
        case .moduleTrack(let moduleID, _):
            return ModuleRegistry.shared.installed.first { $0.moduleID == moduleID }?.name ?? "The music source"
        case .createTrack:
            return "Create"
        case .catalogTrack:
            if track.isTrackerStream { return "The tracker" }
            return ModuleRegistry.shared.playbackSource?.name ?? "The music source"
        }
    }

    var pausedByInterruption = false

    var stall = StallWatch()

    @Published var currentTrackMissing = false

    func reset() {
        plays.next()
        deadLinks.stop()
        cancelOverlap()
        pause()
        endLoading()
        SongLoudness.shared.clear()
        currentTrack = nil
        currentTrackMissing = false
        isPlaying = false
        clock.time = 0
        duration = 0
        avPlayer = nil
        currentPlayerItem = nil
        avEndObserver?.cancel()
        tickTimer?.invalidate()
        tickTimer = nil
        persistSession()
    }


    func play(_ track: MediaItem, queue newQueue: [MediaItem]? = nil,
              startAt: TimeInterval = 0, shuffle: Bool? = nil) async throws {
        let signpost = LaunchProbe.signposter.beginInterval("Play start", id: LaunchProbe.signposter.makeSignpostID())
        defer { LaunchProbe.signposter.endInterval("Play start", signpost) }
        var track = AlbumFactsStore.resolved(track)
        let newQueue = newQueue.map(AlbumFactsStore.resolved)
        let myGen = plays.next()
        overlaps.next()
        resolvingPlay = myGen
        cancelOverlap()
        defer { finishResolving(myGen) }
        loadingWatch = nil
        SongLoading.shared.set(savedOnPhone(track) ? nil : LoadingSong(id: track.id, key: CatalogMerge.matchKey(title: track.title, artist: track.artistName)))
        pausedByUser = false
        isPlaying = true
        var engineStarted = false
        defer {
            if !engineStarted, plays.holds(myGen) {
                endLoading()
                isPlaying = avPlayer?.timeControlStatus == .playing
            }
        }
        if let shuffle { isShuffled = shuffle }
        if let newQueue {
            SessionRecorder.shared.queueReplaced()
            listOrder = newQueue
            queue = PlaybackRules.queueOrder(newQueue, startingWith: track, shuffled: isShuffled)
            queuePosition = queue.firstIndex(where: { $0.id == track.id }) ?? 0
        } else if queue.isEmpty {
            queue = [track]
            queuePosition = 0
        }
        if case .localFile(let url) = track.source,
           !FileManager.default.fileExists(atPath: url.path) {
            let songs = await LibraryState.shared.songsOnceLoaded()
            guard plays.holds(myGen) else { return }
            if let twin = Self.libraryTwin(for: track, in: songs) {
                queue = queue.map { $0.id == track.id ? twin : $0 }
                listOrder = listOrder.map { $0.id == track.id ? twin : $0 }
                track = twin
            } else {
                queue.removeAll { $0.id == track.id && $0.source.isLocalFile }
                throw PlaybackError(reason: "Audio file was deleted.")
            }
        }
        let tapAt = CFAbsoluteTimeGetCurrent()
        let url = try await playbackURL(for: track)
        amrTimingLog("\"\(track.title)\" url in \(Int((CFAbsoluteTimeGetCurrent() - tapAt) * 1000))ms (local=\(url.isFileURL ? 1 : 0))")
        guard plays.holds(myGen) else { return }
        cancelOverlap()
        try await startEngine(for: track, url: url, startAt: startAt)
        engineStarted = true
        amrTimingLog("\"\(track.title)\" engine started at \(Int((CFAbsoluteTimeGetCurrent() - tapAt) * 1000))ms")
        timingTapAt = tapAt
        guard plays.holds(myGen) else { return }
        schedulePreload()
        wireRemoteCommandsIfNeeded()
        startTicker()
        scrobbles.playbackStarted(track: track)
        onPlaybackStarted?(self, track)
        persistSession()
    }

    func recordListen(of track: MediaItem) {
        guard let heard = listen.take() else { return }
        playHistory.record(track, secondsListened: heard, completed: true, counted: PlayCount.counts(heard))
    }

    private func finishResolving(_ gen: Newest.Ticket) {
        guard resolvingPlay == gen else { return }
        resolvingPlay = nil
        guard let held = endHeldDuringResolve else { return }
        endHeldDuringResolve = nil
        guard held === currentPlayerItem else { return }
        Self.log.info("Replaying a track end held while a new song was loading")
        Task { @MainActor in self.trackDidFinish(item: held) }
    }


    var lengthWatch: AnyCancellable?

    var lastUserVolumeAt = Date.distantPast

    var volumeWatch: NSKeyValueObservation?

    static let log = Logger(subsystem: "backroom", category: "Playback")
    static let resolvedLinkLifetime: TimeInterval = 300
    static let restartThreshold: TimeInterval = 3

    var timingTapAt: CFAbsoluteTime?

    var lastLockScreen: LockScreenSync.State?

    static let animated3x4Key = MPNowPlayingInfoProperty3x4AnimatedArtwork
    static let animated1x1Key = MPNowPlayingInfoProperty1x1AnimatedArtwork
}
