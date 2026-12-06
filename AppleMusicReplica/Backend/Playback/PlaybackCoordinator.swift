import TrackerKit
import AVFoundation
import Combine
import Foundation
import MediaPlayer
import os
import SwiftUI
import UIKit

@MainActor
final class PlaybackCoordinator: ObservableObject {
    enum RepeatMode: Equatable { case off, all, one }

    struct PlaybackError: Error, Equatable {
        let reason: String
    }

    @Published private(set) var currentTrack: MediaItem?

    var videoPlayer: AVPlayer? { currentTrack?.isMusicVideo == true ? avPlayer : nil }
    @Published private(set) var isPlaying = false
    let clock = PlaybackClock()
    var currentTime: TimeInterval { clock.time }
    @Published private(set) var duration: TimeInterval = 0
    @Published private(set) var volume: Float = 1
    @Published private(set) var repeatMode: RepeatMode = .off
    @Published private(set) var isShuffled = false
    private var listOrder: [MediaItem] = []
    var shuffleOrder: PlaybackRules.ShuffleOrder = PlaybackRules.randomOrder
    private static let crossfadeKey = "AMRCrossfadeEnabled"
    @Published private(set) var isCrossfadeEnabled: Bool =
        FileDefaults.shared.bool(forKey: PlaybackCoordinator.crossfadeKey)
    @Published private(set) var playbackRate: Float = 1.0

    enum SleepTimerMode: Equatable {
        case off
        case untilDate(Date)
        case endOfCurrentTrack
    }
    @Published private(set) var sleepTimerMode: SleepTimerMode = .off
    @Published private(set) var sleepTimerRemainingSeconds: TimeInterval? = nil
    private var sleepFadeStartedAt: Date?
    private static let sleepFadeLength: TimeInterval = 5

    private var listen = ListenClock()
    private var playGeneration = 0
    private var resolvingPlayGeneration: Int?
    private var endHeldDuringResolve: AVPlayerItem?
    private var overlapGeneration = 0
    private var overlapResolving = false
    private var currentPlayerItem: AVPlayerItem?
    private struct OverlapState {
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
    private var overlap: OverlapState?
    private var overlapEndObserver: AnyCancellable?
    private var overlapExhaustedTrackID: String?
    private struct Preloaded { let url: URL; let asset: AVURLAsset?; let at: Date }
    private var preloaded: [String: Preloaded] = [:]
    private var preloadTask: Task<Void, Never>?
    private var preloadIDs: [String] = []
    private var diskPreloadEnabled = false
    private var cacheWanted: [MediaItem] = []
    private var cacheTasks: [String: Task<Void, Never>] = [:]
    private var cacheTokens: [String: UUID] = [:]
    private static let cacheConcurrency = 3
    private var cacheSkip: Set<String> = []
    private var cacheAttempts: [String: Int] = [:]
    private var envelopeWarmedID: String?
    private var keptThisSession: [String] = []
    private var settingsBag = Set<AnyCancellable>()
    private static let sessionCap = 60
    @Published private(set) var queue: [MediaItem] = []
    @Published private(set) var queuePosition = 0

    private let scrobbles: ScrobbleService
    private let playHistory = PlayHistoryStore.shared

    var streamResolver: (@MainActor (MediaItem) async throws -> URL)?

    var streamGaveUp: (@MainActor (MediaItem) -> Void)?

    var animatedArtworkProvider: (@MainActor (PlaybackCoordinator, MediaItem) -> MPMediaItemAnimatedArtwork?)?

    var onPlaybackStarted: (@MainActor (PlaybackCoordinator, MediaItem) -> Void)?

    private var avPlayer: AVPlayer?
    private let deadLinks = DeadLinkRecovery()
    private var pausedByUser = false
    private var avEndObserver: AnyCancellable?
    private var tickTimer: Timer?
    private var remoteCommandsWired = false
    private var lastSessionSaveAt = Date.distantPast
    private var lastSessionFingerprint = ""
    private var pendingSeekTarget: TimeInterval?
    private var seekIssuedAt: Date?
    private var silentElapsed: TimeInterval = 0

    init(scrobbles: ScrobbleService) {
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
                self?.cacheSkip.removeAll()
                self?.cacheAttempts.removeAll()
                self?.schedulePreload()
                _ = SystemVolume.isAvailable
                self?.startVolumeWatch()
                try? await Task.sleep(nanoseconds: 300_000_000)
                self?.syncVolumeFromSystem()
            }
        }
        NotificationCenter.default.addObserver(
            forName: UIApplication.willResignActiveNotification, object: nil, queue: .main
        ) { [weak self] _ in Task { @MainActor [weak self] in self?.stopVolumeWatch() } }
        if UIApplication.shared.applicationState == .active { startVolumeWatch() }
        NetworkPath.start()
        ModSettings.shared.$preloadWindow.dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.schedulePreload() }
            .store(in: &settingsBag)
        ModSettings.shared.$preloadWifiOnly.dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.pumpCache() }
            .store(in: &settingsBag)
        NotificationCenter.default.publisher(for: .AMRNetworkPathChanged)
            .sink { [weak self] _ in self?.networkChanged() }
            .store(in: &settingsBag)
        NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] note in self?.handleInterruption(note) }
            .store(in: &settingsBag)
    }

    private var waitingForNetwork = false

    private func networkChanged() {
        if waitingForNetwork, NetworkPath.isOnline == true {
            waitingForNetwork = false
            cacheSkip.removeAll()
            cacheAttempts.removeAll()
            schedulePreload()
        }
        pumpCache()
    }

    func reportPlayFailure(_ error: Error, for track: MediaItem) {
        if error is CancellationError || (error as? URLError)?.code == .cancelled { return }
        let online = NetworkPath.isOnline
        if online == false || PlainReason.isOffline(error) { waitingForNetwork = true }
        WarningToast.shared.show(PlainReason.playFailure(error, provider: sourceName(for: track), online: online))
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
            return "The music source"
        }
    }

    private var pausedByInterruption = false

    private func handleInterruption(_ note: Notification) {
        guard let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: raw) else { return }
        switch type {
        case .began:
            pausedByInterruption = isPlaying
            pause()
        case .ended:
            guard pausedByInterruption else { return }
            pausedByInterruption = false
            let options = AVAudioSession.InterruptionOptions(
                rawValue: note.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0)
            guard options.contains(.shouldResume) else { return }
            do {
                try configureAudioSession()
            } catch {
                Self.log.error("Resume after interruption failed: \(String(describing: error), privacy: .public)")
                return
            }
            setPlaying(true)
        @unknown default:
            break
        }
    }

    @Published private(set) var currentTrackMissing = false

    func isTrackMissing(_ track: MediaItem) -> Bool {
        guard case .localFile(let url) = track.source else { return false }
        return !FileManager.default.fileExists(atPath: url.path)
    }

    static func libraryTwin(for track: MediaItem, in library: [MediaItem]) -> MediaItem? {
        let files = library.filter { $0.source.isLocalFile }
        let found = LibraryTwin.matches(OfflineDownloadManager.twinSong(track),
                                        in: files.map(OfflineDownloadManager.twinSong),
                                        title: OfflineDownloadManager.sanitizedDownloadTitle,
                                        version: OfflineDownloadManager.versionNumber,
                                        editionKey: AlbumEditionKey.key)
        return found.lazy.map { files[$0] }.first { candidate in
            candidate.localFileURL.map { FileManager.default.fileExists(atPath: $0.path) } == true
        }
    }

    private func revalidateCurrentTrack() {
        currentTrackMissing = currentTrack.map(isTrackMissing) ?? false
    }

    func displayTitle(for track: MediaItem) -> String {
        isTrackMissing(track) ? "Now Playing" : track.title
    }
    func displayArtist(for track: MediaItem) -> String {
        if isTrackMissing(track) { return "" }
        if !track.artistName.isEmpty { return track.artistName }
        if let albumArtist = track.albumArtistName, !albumArtist.isEmpty { return albumArtist }
        return track.albumTitle ?? ""
    }
    func displayArtworkURL(for track: MediaItem) -> URL? {
        isTrackMissing(track) ? nil : track.artworkURL
    }

    func reset() {
        playGeneration += 1
        deadLinks.stop()
        cancelOverlap()
        pause()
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


    func persistSession() {
        guard let track = currentTrack else {
            PlaybackSessionStore.shared.clear()
            return
        }
        PlaybackSessionStore.shared.save(
            SavedPlaybackSession(track: track,
                                 queue: queue.isEmpty ? [track] : queue,
                                 queuePosition: queue.isEmpty ? 0 : queuePosition,
                                 elapsed: clock.time,
                                 queueDuration: duration > 0 ? duration : nil,
                                 shuffled: isShuffled,
                                 listOrder: listOrder)
        )
    }

    private static func pruningMissingFiles(_ items: [MediaItem]) -> [MediaItem] {
        items.filter {
            guard case .localFile(let url) = $0.source else { return true }
            return FileManager.default.fileExists(atPath: url.path)
        }
    }

    @discardableResult
    private func restoreLastSession() -> Bool {
        guard currentTrack == nil, queue.isEmpty else { return false }
        guard let saved = PlaybackSessionStore.shared.load() else { return false }

        let restored = saved.queue.isEmpty ? [saved.track] : saved.queue
        guard !restored.isEmpty else { return false }
        queue = restored
        queuePosition = min(max(saved.queuePosition, 0), queue.count - 1)
        isShuffled = saved.shuffled
        listOrder = saved.listOrder
        currentTrack = queue[queuePosition].id == saved.track.id ? queue[queuePosition] : saved.track
        revalidateCurrentTrack()
        let knownDuration = saved.queueDuration ?? currentTrack?.duration ?? 0
        let elapsed = max(0, min(saved.elapsed, knownDuration > 0 ? knownDuration - 0.5 : saved.elapsed))
        clock.time = elapsed
        duration = knownDuration
        isPlaying = false
        listen = ListenClock(at: elapsed)
        wireRemoteCommandsIfNeeded()
        republishNowPlaying()
        return true
    }

    private func resumeRestoredTrack() {
        guard let track = currentTrack else { return }
        let resumeAt = clock.time
        Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                try await self.play(track, startAt: resumeAt)
            } catch {
                Self.log.error("Resume of restored session failed: \(String(describing: error), privacy: .public)")
                self.reportPlayFailure(error, for: track)
            }
        }
    }


    func play(_ track: MediaItem, queue newQueue: [MediaItem]? = nil,
              startAt: TimeInterval = 0, shuffle: Bool? = nil) async throws {
        let signpost = LaunchProbe.signposter.beginInterval("Play start", id: LaunchProbe.signposter.makeSignpostID())
        defer { LaunchProbe.signposter.endInterval("Play start", signpost) }
        var track = AlbumFactsStore.resolved(track)
        let newQueue = newQueue.map(AlbumFactsStore.resolved)
        playGeneration += 1
        overlapGeneration += 1
        let myGen = playGeneration
        resolvingPlayGeneration = myGen
        cancelOverlap()
        defer { finishResolving(myGen) }
        if let shuffle { isShuffled = shuffle }
        if let newQueue {
            listOrder = newQueue
            queue = PlaybackRules.queueOrder(newQueue, startingWith: track, shuffled: isShuffled)
            queuePosition = queue.firstIndex(where: { $0.id == track.id }) ?? 0
        } else if queue.isEmpty {
            queue = [track]
            queuePosition = 0
        }
        if case .localFile(let url) = track.source,
           !FileManager.default.fileExists(atPath: url.path) {
            await MediaLibrary.shared.ready()
            guard myGen == playGeneration else { return }
            if let twin = Self.libraryTwin(for: track, in: LocalSearchIndex.shared.songs) {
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
        guard myGen == playGeneration else { return }
        cancelOverlap()
        try await startEngine(for: track, url: url, startAt: startAt)
        amrTimingLog("\"\(track.title)\" engine started at \(Int((CFAbsoluteTimeGetCurrent() - tapAt) * 1000))ms")
        timingTapAt = tapAt
        guard myGen == playGeneration else { return }
        schedulePreload()
        wireRemoteCommandsIfNeeded()
        startTicker()
        scrobbles.playbackStarted(track: track)
        onPlaybackStarted?(self, track)
        persistSession()
    }

    private func recordListen(of track: MediaItem) {
        let length = duration > 0 ? duration : track.duration
        guard let heard = listen.take(duration: length) else { return }
        playHistory.record(track, secondsListened: heard, completed: true)
    }

    private func restartCurrent() {
        guard let track = currentTrack else { return }
        recordListen(of: track)
        seek(to: 0)
        listen = ListenClock()
        scrobbles.playbackEnded(completed: false)
        scrobbles.playbackStarted(track: track)
    }

    private func stopAtQueueEnd() {
        if let track = currentTrack { recordListen(of: track) }
        pausedByUser = true
        cancelOverlap()
        avPlayer?.pause()
        isPlaying = false
        seek(to: 0)
        listen = ListenClock()
        updateNowPlayingInfo(rate: 0)
        persistSession()
    }

    private func finishResolving(_ gen: Int) {
        guard resolvingPlayGeneration == gen else { return }
        resolvingPlayGeneration = nil
        guard let held = endHeldDuringResolve else { return }
        endHeldDuringResolve = nil
        guard held === currentPlayerItem else { return }
        Self.log.info("Replaying a track end held while a new song was loading")
        Task { @MainActor in self.trackDidFinish(item: held) }
    }


    private func beginOverlap(track: MediaItem, index: Int, url: URL, window: TimeInterval) throws {
        guard let old = avPlayer else { throw PlaybackError(reason: "No current engine") }
        cancelOverlap()
        try configureAudioSession()
        let item = makePlayerItem(for: url)
        item.audioTimePitchAlgorithm = .varispeed
        let player = AVPlayer(playerItem: item)
        player.allowsExternalPlayback = false
        player.volume = 0
        overlapEndObserver = NotificationCenter.default
            .publisher(for: AVPlayerItem.didPlayToEndTimeNotification, object: item)
            .sink { [weak self, item] _ in
                Task { @MainActor in self?.trackDidFinish(item: item) }
            }
        overlap = OverlapState(
            incoming: player, incomingItem: item, track: track, index: index,
            elapsed: 0, window: window,
            oldBaseVolume: old.volume,
            newTargetVolume: SystemVolume.playerVolume(for: volume),
            url: url
        )
        player.playImmediately(atRate: playbackRate)
    }

    private func cancelOverlap() {
        overlapGeneration += 1
        guard let st = overlap else { return }
        overlap = nil
        overlapEndObserver = nil
        st.incoming.pause()
        if avPlayer !== st.incoming {
            avPlayer?.volume = SystemVolume.playerVolume(for: volume)
        }
    }

    private func completeOverlap() {
        guard let st = overlap else { return }
        overlap = nil
        overlapEndObserver = nil
        if let prev = currentTrack { recordListen(of: prev) }
        scrobbles.playbackEnded(completed: true)
        avPlayer?.pause()
        avPlayer = st.incoming
        currentPlayerItem = st.incomingItem
        currentTrack = st.track
        revalidateCurrentTrack()
        queuePosition = st.index
        duration = st.track.duration ?? 0
        clock.time = st.incoming.currentTime().seconds
        listen = ListenClock(at: currentTime)
        pendingSeekTarget = nil
        seekIssuedAt = nil
        schedulePreload()
        st.incoming.volume = SystemVolume.playerVolume(for: volume)
        avEndObserver?.cancel()
        avEndObserver = NotificationCenter.default
            .publisher(for: AVPlayerItem.didPlayToEndTimeNotification, object: st.incomingItem)
            .sink { [weak self, item = st.incomingItem] _ in
                Task { @MainActor in self?.trackDidFinish(item: item) }
            }
        Task {
            let seconds = (try? await st.incomingItem.asset.load(.duration).seconds) ?? 0
            if seconds.isFinite, seconds > 0, st.incomingItem === self.currentPlayerItem { self.duration = seconds }
        }
        isPlaying = true
        pausedByUser = false
        watchLink(st.incomingItem, track: st.track, url: st.url)
        updateNowPlayingInfo(rate: 1)
        scrobbles.playbackStarted(track: st.track)
        onPlaybackStarted?(self, st.track)
    }

    private func crossfadeTick() {
        if var st = overlap {
            guard isPlaying else { return }
            st.elapsed += 0.2
            let t = min(1.0, st.elapsed / max(0.01, st.window))
            avPlayer?.volume = st.oldBaseVolume * Float(1.0 - t)
            st.incoming.volume = st.newTargetVolume * Float(t)
            overlap = st
            if t >= 1.0 { completeOverlap() }
            return
        }
        guard resolvingPlayGeneration == nil,
              isCrossfadeEnabled, isPlaying, repeatMode != .one,
              sleepTimerMode != .endOfCurrentTrack, sleepFadeStartedAt == nil,
              let track = currentTrack, duration > 0,
              overlapExhaustedTrackID != track.id else { return }
        guard let idx = upcomingIndex(), queue.indices.contains(idx) else { return }
        let window = min(5.0, max(1.5, duration - 1.0))
        let remaining = duration - currentTime
        guard remaining <= window, remaining > 0.3 else { return }
        guard !overlapResolving else { return }
        let target = queue[idx]
        overlapGeneration += 1
        let gen = overlapGeneration
        overlapResolving = true
        Task {
            defer { overlapResolving = false }
            do {
                let url = try await playbackURL(for: target)
                guard gen == overlapGeneration, overlap == nil, avPlayer != nil else { return }
                try beginOverlap(track: target, index: idx, url: url, window: window)
            } catch {
                overlapExhaustedTrackID = track.id
            }
        }
    }

    func resolveStreamURL(for track: MediaItem, fromWeb: Bool = false) async throws -> URL {
        try await playbackURL(for: track, bypassPreload: true, localMatches: false, fromWeb: fromWeb)
    }

    private func playbackURL(for track: MediaItem, bypassPreload: Bool = false, localMatches: Bool = true,
                             fromWeb: Bool = false) async throws -> URL {
        if fromWeb || !localMatches {
            if !fromWeb, case .catalogTrack(_, let trackID, _) = track.source,
               let own = OfflineDownloadManager.localURL(forRemoteID: trackID) {
                return own
            }
        } else if case .catalogTrack(_, let trackID, _) = track.source {
            if let local = OfflineDownloadManager.localURL(forRemoteID: trackID)
                ?? OfflineDownloadManager.localURL(forRemoteID: track.id) {
                return local
            }
            if let local = OfflineDownloadManager.fallbackMatchURL(forRemoteID: trackID)
                ?? OfflineDownloadManager.fallbackMatchURL(forRemoteID: track.id) {
                return local
            }
            if let local = await OfflineDownloadManager.localFallback(for: track) {
                OfflineDownloadManager.recordFallbackMatch(remoteID: trackID, localURL: local)
                OfflineDownloadManager.recordFallbackMatch(remoteID: track.id, localURL: local)
                return local
            }
        } else if let local = OfflineDownloadManager.localURL(forRemoteID: track.id) {
            return local
        } else if track.source.isModuleTrack,
                  let local = OfflineDownloadManager.fallbackMatchURL(forRemoteID: track.id) {
            return local
        } else if track.source.isModuleTrack,
                  let local = await OfflineDownloadManager.localFallback(for: track) {
            OfflineDownloadManager.recordFallbackMatch(remoteID: track.id, localURL: local)
            return local
        }
        if !bypassPreload, !track.source.isLocalFile {
            if let file = await PreloadStore.fileURLInBackground(for: track.id) {
                Self.log.debug("Preload disk hit for \(track.title, privacy: .private)")
                return file
            }
            if let hit = freshPreload(track.id) {
                Self.log.debug("Preload used resolved link for \(track.title, privacy: .private)")
                return hit.url
            }
        }
        switch track.source {
        case .localFile(let url):
            return url
        case .moduleTrack:
            guard let resolver = streamResolver else {
                throw PlaybackError(reason: "No music source is set up for this song.")
            }
            return try await resolver(track)
        case .createTrack(let trackID):
            return try await CreateService.shared.playURL(trackID: trackID)
        case .catalogTrack(let provider, _, let streamURL):
            if track.isMusicVideo { return streamURL }
            // Same for Tracker: the tracker row was resolved to a
            // full-length direct audio URL (pillows/R2/…) at tap time.
            // The mainstream catalog providers (Apple/Deezer) only license a
            // 30-second preview, and a preview is not playback — those rows go
            // through the resolver to be matched to a full-length source.
            if MediaItem.isTrackerProvider(provider) { return streamURL }
            guard let resolver = streamResolver else {
                throw PlaybackError(reason: "No music source is set up to play the full song.")
            }
            return try await resolver(track)
        }
    }

    private func makePlayerItem(for url: URL) -> AVPlayerItem {
        if let asset = preloaded.values.first(where: { $0.url == url })?.asset {
            Self.log.debug("Preload used loaded asset \(url.lastPathComponent, privacy: .private)")
            return AVPlayerItem(asset: asset)
        }
        guard let local = StreamAssetLoader.localURL(for: url) else {
            return AVPlayerItem(url: url)
        }
        let asset = AVURLAsset(url: local)
        asset.resourceLoader.setDelegate(StreamAssetLoader.shared,
                                         queue: StreamAssetLoader.queue)
        return AVPlayerItem(asset: asset)
    }


    private func freshPreload(_ id: String) -> Preloaded? {
        guard let hit = preloaded[id] else { return nil }
        if hit.url.isFileURL { return FileManager.default.fileExists(atPath: hit.url.path) ? hit : nil }
        return Date().timeIntervalSince(hit.at) < Self.resolvedLinkLifetime ? hit : nil
    }

    private func windowTracks() -> (ahead: [MediaItem], behind: [MediaItem]) {
        guard queue.indices.contains(queuePosition) else { return ([], []) }
        let size = ModSettings.shared.preloadWindow
        guard size > 0 else { return ([], []) }
        let n = queue.count
        let wrap = repeatMode == .all
        var seen: Set<String> = [queue[queuePosition].id]
        func take(_ track: MediaItem, into list: inout [MediaItem]) {
            if seen.insert(track.id).inserted { list.append(track) }
        }
        var ahead: [MediaItem] = []
        if repeatMode != .one {
            for k in 1...size {
                let i = queuePosition + k
                if i < n { take(queue[i], into: &ahead) }
                else if wrap { take(queue[i % n], into: &ahead) }
                else { break }
            }
        }
        var behind: [MediaItem] = []
        for k in 1...size {
            let i = queuePosition - k
            if i >= 0 { take(queue[i], into: &behind) }
            else if wrap { take(queue[((i % n) + n) % n], into: &behind) }
            else { break }
        }
        return (ahead, behind)
    }

    private func updateKept(windowIDs: [String]) {
        let window = Set(windowIDs)
        keptThisSession = Array((windowIDs + keptThisSession.filter { !window.contains($0) })
            .prefix(Self.sessionCap))
    }

    private func isCacheable(_ track: MediaItem) -> Bool {
        guard !track.source.isLocalFile, !track.isMusicVideo, !isTrackMissing(track),
              OfflineDownloadManager.localURL(forRemoteID: track.id) == nil else { return false }
        if let job = OfflineDownloadManager.shared.state(for: track.id), !job.isCompleted, job.error == nil {
            return false
        }
        return true
    }

    func warmPreloads() {
        diskPreloadEnabled = true
        schedulePreload()
    }

    private func schedulePreload() {
        guard let current = currentTrack else { return }
        let (ahead, behind) = windowTracks()
        let neighbours = [ahead.first, behind.first].compactMap { $0 }
        let ids = neighbours.map(\.id)
        updateKept(windowIDs: [current.id] + (ahead + behind).map(\.id))
        if diskPreloadEnabled { syncDiskSlots(active: current, ahead: ahead, behind: behind) }
        if avPlayer == nil, envelopeWarmedID != current.id {
            envelopeWarmedID = current.id
            Task { await warmEnvelope(for: current) }
        }
        if preloadTask != nil, ids == preloadIDs { return }
        preloadTask?.cancel()
        preloadIDs = ids
        let keep = Set(keptThisSession)
        preloaded = preloaded.filter { keep.contains($0.key) }
        preloadTask = Task { [weak self] in
            for track in neighbours {
                guard let self, !Task.isCancelled else { return }
                await self.preload(track)
            }
            if let self, !Task.isCancelled { self.preloadTask = nil }
        }
    }

    private func preload(_ track: MediaItem) async {
        let t0 = Date()
        let name = "\"\(track.title)\""
        let art = await ArtworkLoader.uiImage(from: track.artworkURL)
        let cover = await NowPlayingArtworkStore.shared.prepare(for: track)
        Self.log.debug("Preload \(name, privacy: .private) art=\(art != nil ? "ok" : "none") lockCover=\(cover ? "fetched" : "cached/none") +\(Int(Date().timeIntervalSince(t0) * 1000))ms")
        guard !Task.isCancelled, !isTrackMissing(track), avPlayer != nil else { return }
        await warmEnvelope(for: track)
    }

    private func warmEnvelope(for track: MediaItem) async {
        guard !NativeBackdrop.available else { return }
        let url: URL?
        if case .localFile(let local) = track.source { url = local } else { url = await PreloadStore.fileURLInBackground(for: track.id) }
        guard let url else { return }
        let t0 = Date()
        let env = await AudioEnvelope.load(url: url)
        Self.log.debug("Preload \(track.title, privacy: .private) envelope \(env != nil ? "ready" : "failed") +\(Int(Date().timeIntervalSince(t0) * 1000))ms")
    }


    private func syncDiskSlots(active: MediaItem, ahead: [MediaItem], behind: [MediaItem]) {
        var ordered: [MediaItem] = []
        for k in 0..<max(ahead.count, behind.count) {
            if k < ahead.count { ordered.append(ahead[k]) }
            if k < behind.count { ordered.append(behind[k]) }
        }
        ordered = isPlaying ? ordered + [active] : [active] + ordered
        if ModSettings.shared.preloadWindow == 0 { ordered = []; keptThisSession = [] }
        cacheWanted = ordered.filter(isCacheable)
        let keepIDs = Set(cacheWanted.map(\.id)).union(keptThisSession)
            .filter { OfflineDownloadManager.localURL(forRemoteID: $0) == nil }
        let wanted = Set(cacheWanted.map(\.id))
        for (id, task) in cacheTasks where !wanted.contains(id) {
            task.cancel()
            cacheTasks[id] = nil
            cacheTokens[id] = nil
        }
        let inUse = filesInUse()
        Task { [weak self] in
            let removed = await Work.background(.utility) {
                PreloadStore.prune(keeping: keepIDs, protecting: inUse)
            }
            if removed > 0 { Self.log.debug("Preload evicted \(removed) cached file(s) outside the window") }
            self?.pumpCache()
        }
    }

    private func filesInUse() -> Set<String> {
        var paths = Set<String>()
        for item in [currentPlayerItem, overlap?.incomingItem] {
            if let url = (item?.asset as? AVURLAsset)?.url, url.isFileURL { paths.insert(url.path) }
        }
        return paths
    }

    private func pumpCache() {
        guard NetworkPath.mayPreload(wifiOnly: ModSettings.shared.preloadWifiOnly) else {
            stopCacheDownloads()
            return
        }
        let ids = cacheWanted.map(\.id)
        Task { [weak self] in
            let have = await PreloadStore.idsWithFiles(among: ids)
            self?.startCacheDownloads(checked: Set(ids), have: have)
        }
    }

    private func stopCacheDownloads() {
        for task in cacheTasks.values { task.cancel() }
        cacheTasks.removeAll()
        cacheTokens.removeAll()
    }

    private func startCacheDownloads(checked: Set<String>, have: Set<String>) {
        guard NetworkPath.mayPreload(wifiOnly: ModSettings.shared.preloadWifiOnly) else { return }
        while cacheTasks.count < Self.cacheConcurrency,
              let next = cacheWanted.first(where: {
                  cacheTasks[$0.id] == nil && !cacheSkip.contains($0.id)
                      && checked.contains($0.id) && !have.contains($0.id)
              }) {
            let id = next.id
            let token = UUID()
            cacheTokens[id] = token
            cacheTasks[id] = Task { [weak self] in
                guard let self else { return }
                switch await self.cacheAudio(next) {
                case .done:
                    self.cacheAttempts[id] = nil
                case .skip:
                    self.cacheSkip.insert(id)
                case .retry:
                    let n = self.cacheAttempts[id, default: 0] + 1
                    self.cacheAttempts[id] = n
                    if n >= 3 { self.cacheSkip.insert(id) }
                    else { try? await Task.sleep(nanoseconds: UInt64(n) * 2_000_000_000) }
                case .cancelled:
                    break
                }
                if self.cacheTokens[id] == token {
                    self.cacheTasks[id] = nil
                    self.cacheTokens[id] = nil
                }
                if !Task.isCancelled { self.pumpCache() }
            }
        }
    }

    private enum CacheOutcome { case done, skip, retry, cancelled }

    private func cacheAudio(_ track: MediaItem) async -> CacheOutcome {
        let name = track.title
        let t0 = Date()
        do {
            let url = try await playbackURL(for: track, bypassPreload: true)
            guard !Task.isCancelled else { return .cancelled }
            if url.isFileURL { return .skip }
            preloaded[track.id] = Preloaded(url: url, asset: nil, at: Date())
            let dest = PreloadStore.destination(for: track.id, ext: SongDownload.fileExtension(for: url))
            let saved = try await SongDownload.file(from: url, to: dest)
            guard cacheWanted.contains(where: { $0.id == track.id }) else {
                PreloadStore.remove(saved)
                return .cancelled
            }
            let asset = AVURLAsset(url: saved)
            let playable = (try? await asset.load(.isPlayable)) ?? false
            let seconds = (try? await asset.load(.duration).seconds) ?? 0
            guard playable, seconds.isFinite, seconds > 0 else {
                Self.log.error("Preload of \(name, privacy: .private) is not playable; discarded")
                PreloadStore.remove(saved)
                return .skip
            }
            preloaded[track.id] = Preloaded(url: saved, asset: asset, at: Date())
            let bytes = (try? saved.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
            Self.log.debug("Preload \(name, privacy: .private) cached to disk (\(Double(bytes) / 1_000_000) MB) +\(Int(Date().timeIntervalSince(t0) * 1000))ms")
            await warmEnvelope(for: track)
            return .done
        } catch {
            if Task.isCancelled || error is CancellationError || (error as? URLError)?.code == .cancelled {
                return .cancelled
            }
            Self.log.error("Preload of \(name, privacy: .private) failed: \(String(describing: error), privacy: .public)")
            return .retry
        }
    }

    private func startEngine(for track: MediaItem, url: URL,
                             startAt: TimeInterval = 0) async throws {
        try configureAudioSession()
        let previous = currentTrack
        pauseEngineOnly()
        pausedByUser = false
        if let previous { recordListen(of: previous) }
        currentTrack = track
        revalidateCurrentTrack()
        duration = track.duration ?? 0
        let start = max(0, startAt)
        clock.time = start
        listen = ListenClock(at: start)

        let (player, item) = attachEngine(url: url)
        watchLink(item, track: track, url: url)
        await startAttached(player, at: start)
    }

    private func attachEngine(url: URL) -> (AVPlayer, AVPlayerItem) {
        let item = makePlayerItem(for: url)
        item.audioTimePitchAlgorithm = .varispeed
        let player = AVPlayer(playerItem: item)
        // FIX(airplay): audio-only route. External playback (allowed by
        // default) makes picking a Mac open QuickTime with an audio
        // placeholder instead of streaming plain AirPlay audio.
        player.allowsExternalPlayback = false
        player.automaticallyWaitsToMinimizeStalling = false
        avPlayer = player
        currentPlayerItem = item
        overlapExhaustedTrackID = nil
        syncVolumeFromSystem()
        player.volume = SystemVolume.playerVolume(for: volume)
        avEndObserver = NotificationCenter.default
            .publisher(for: AVPlayerItem.didPlayToEndTimeNotification, object: item)
            .sink { [weak self, item] _ in
                // didPlayToEndTime is posted from AVFoundation's internal queue,
                // not the main thread. The sink closure only *infers* main-actor
                // isolation from its non-Sendable parameter type — Combine makes
                // no delivery-thread promise — so hop to the actor explicitly
                // instead of trusting whichever thread the notification rode in on.
                Task { @MainActor in self?.trackDidFinish(item: item) }
            }
        Task {
            let seconds = (try? await item.asset.load(.duration).seconds) ?? 0
            if seconds.isFinite, seconds > 0, item === self.currentPlayerItem { self.duration = seconds }
        }
        return (player, item)
    }

    private func startAttached(_ player: AVPlayer, at start: TimeInterval) async {
        if start > 0 {
            _ = await player.seek(to: CMTime(seconds: start, preferredTimescale: 600),
                                  toleranceBefore: CMTime(seconds: 0.5, preferredTimescale: 600),
                                  toleranceAfter: CMTime(seconds: 0.5, preferredTimescale: 600))
        }
        guard player === avPlayer else { return }
        guard !pausedByUser else {
            isPlaying = false
            updateNowPlayingInfo(rate: 0)
            return
        }
        player.playImmediately(atRate: playbackRate)
        isPlaying = true
        updateNowPlayingInfo(rate: playbackRate)
    }

    private func watchLink(_ item: AVPlayerItem, track: MediaItem, url: URL) {
        guard !url.isFileURL else { return deadLinks.stop() }
        var link = url
        var generation = playGeneration
        deadLinks.follow(item,
                         freshLink: { [weak self] in
                             guard let self else { return nil }
                             generation = self.playGeneration
                             self.preloaded = self.preloaded.filter { $0.value.url != url }
                             let fresh = try await self.renewedLink(for: track, replacing: url)
                             link = fresh ?? url
                             return fresh
                         },
                         play: { [weak self] fresh in
                             guard let self else { return nil }
                             guard generation == self.playGeneration else {
                                 self.dropEngine()
                                 return nil
                             }
                             return try self.replaceEngine(url: fresh)
                         },
                         giveUp: { [weak self] error in
                             guard let self else { return }
                             Self.log.error("Stream of \"\(track.title, privacy: .private)\" died: \(String(describing: error), privacy: .public)")
                             ModuleRegistry.shared.streamLinkFailed(link)
                             self.streamGaveUp?(track)
                             self.preloaded = self.preloaded.filter { $0.value.url != link }
                             let superseded = generation != self.playGeneration
                             self.dropEngine()
                             if !superseded { self.reportPlayFailure(error, for: track) }
                         })
    }

    private func renewedLink(for track: MediaItem, replacing dead: URL) async throws -> URL? {
        if case .createTrack(let trackID) = track.source {
            return try await CreateService.shared.playURL(trackID: trackID)
        }
        return try await ModuleRegistry.shared.freshStreamURL(replacing: dead)
    }

    private func replaceEngine(url: URL) throws -> AVPlayerItem {
        if !pausedByUser { try configureAudioSession() }
        let resumeAt = clock.time
        cancelOverlap()
        pendingSeekTarget = nil
        avEndObserver?.cancel()
        avPlayer?.pause()
        let (player, item) = attachEngine(url: url)
        Task { await startAttached(player, at: resumeAt) }
        return item
    }

    private func dropEngine() {
        cancelOverlap()
        pendingSeekTarget = nil
        avEndObserver?.cancel()
        avEndObserver = nil
        avPlayer?.pause()
        avPlayer = nil
        currentPlayerItem = nil
        isPlaying = false
        updateNowPlayingInfo(rate: 0)
        persistSession()
    }


    func togglePlayPause() {
        guard !currentTrackMissing else { return }
        guard let player = avPlayer else {
            resumeRestoredTrack()
            return
        }
        if player.timeControlStatus != .paused {
            pausedByUser = true
            player.pause()
            overlap?.incoming.pause()
            isPlaying = false
            updateNowPlayingInfo(rate: 0)
        } else {
            pausedByUser = false
            player.playImmediately(atRate: playbackRate)
            overlap?.incoming.playImmediately(atRate: playbackRate)
            isPlaying = true
            updateNowPlayingInfo(rate: playbackRate)
        }
    }

    func pause() {
        pausedByUser = true
        guard isPlaying, let player = avPlayer else { return }
        player.pause()
        overlap?.incoming.pause()
        isPlaying = false
        updateNowPlayingInfo(rate: 0)
        persistSession()
    }

    func seek(to time: TimeInterval) {
        let ceiling = duration > 0 ? duration : time
        guard let player = avPlayer else {
            clock.time = max(0, min(time, ceiling))
            persistSession()
            return
        }
        cancelOverlap()
        let clamped = max(0, min(time, ceiling))
        player.seek(to: CMTime(seconds: clamped, preferredTimescale: 600))
        clock.time = clamped
        listen.jumped(to: clamped)
        pendingSeekTarget = clamped
        seekIssuedAt = Date()
        updateNowPlayingInfo(rate: player.rate)
    }

    func setVolume(_ newValue: Float) {
        let value = min(max(newValue, 0), 1)
        lastUserVolumeAt = Date()
        volume = value
        avPlayer?.volume = SystemVolume.playerVolume(for: value)
        SystemVolume.set(value)
    }

    private func syncVolumeFromSystem(reported: Float? = nil) {
        guard SystemVolume.isAvailable else { return }
        guard let current = reported ?? SystemVolume.current else { return }
        guard abs(current - volume) > 0.005,
              Date().timeIntervalSince(lastUserVolumeAt) > 0.5 else { return }
        Self.log.debug("Volume bar \(self.volume) -> device \(current)")
        withAnimation(.easeOut(duration: 0.3)) { volume = current }
    }
    private var lastUserVolumeAt = Date.distantPast

    private var volumeWatch: NSKeyValueObservation?
    private func startVolumeWatch() {
        guard volumeWatch == nil else { return }
        volumeWatch = AVAudioSession.sharedInstance().observe(\.outputVolume, options: [.new]) { [weak self] _, change in
            Task { @MainActor [weak self] in self?.syncVolumeFromSystem(reported: change.newValue) }
        }
    }
    private func stopVolumeWatch() {
        volumeWatch = nil
    }

    func skipToNext() {
        guard !currentTrackMissing else { return }
        scrobbles.playbackEnded(completed: false)
        guard !queue.isEmpty else { return }
        let isLast = repeatMode == .off && queuePosition >= queue.count - 1
        if isLast {
            stopAtQueueEnd()
            return
        }
        advance()
    }

    func skipToPrevious() {
        guard !currentTrackMissing else { return }
        guard !queue.isEmpty else { return }
        if currentTime > Self.restartThreshold && queuePosition < queue.count {
            restartCurrent()
            return
        }
        scrobbles.playbackEnded(completed: false)
        let oldPosition = queuePosition
        let target: Int
        if queuePosition > 0 {
            target = queuePosition - 1
        } else if repeatMode == .all, !queue.isEmpty {
            target = queue.count - 1
        } else {
            target = 0
        }
        playQueueEntry(at: target, rollbackTo: oldPosition)
    }

    func playAtQueueIndex(_ index: Int) {
        guard queue.indices.contains(index) else {
            Self.log.error("Queue jump to \(index) ignored: queue holds \(self.queue.count) entries")
            return
        }
        scrobbles.playbackEnded(completed: false)
        playQueueEntry(at: index, rollbackTo: queuePosition)
    }

    private static let log = Logger(subsystem: "backroom", category: "Playback")
    private static let resolvedLinkLifetime: TimeInterval = 300
    private static let restartThreshold: TimeInterval = 3

    private func playQueueEntry(at index: Int, rollbackTo oldPosition: Int) {
        let item = queue[index]
        queuePosition = index
        Task {
            do {
                try await play(item)
            } catch {
                Self.log.error("Queue entry \(index) \"\(item.title, privacy: .public)\" failed to play: \(String(describing: error), privacy: .public)")
                reportPlayFailure(error, for: item)
                if queuePosition == index {
                    let near = min(oldPosition, queue.count - 1)
                    let currentID = currentTrack?.id
                    queuePosition = stride(from: near, through: 0, by: -1).first { queue[$0].id == currentID } ?? max(near, 0)
                }
            }
        }
    }

    private func startIfIdle(_ items: [MediaItem]) -> Bool {
        guard currentTrack == nil || queue.isEmpty else { return false }
        Task {
            do { try await play(items[0], queue: items) } catch { reportPlayFailure(error, for: items[0]) }
        }
        return true
    }

    func playNext(_ items: [MediaItem]) {
        let items = AlbumFactsStore.resolved(items)
        guard !items.isEmpty else { return }
        if startIfIdle(items) { return }
        let at = min(queuePosition + 1, queue.count)
        queue.insert(contentsOf: items, at: at)
        cancelOverlap()
        schedulePreload()
        persistSession()
    }

    func playAfter(_ items: [MediaItem]) {
        let items = AlbumFactsStore.resolved(items)
        guard !items.isEmpty else { return }
        if startIfIdle(items) { return }
        queue.append(contentsOf: items)
        cancelOverlap()
        schedulePreload()
        persistSession()
    }

    func moveUpNext(from sourceIndex: Int, to destIndex: Int) {
        let nextStart = queuePosition + 1
        let a = nextStart + sourceIndex
        let b = nextStart + destIndex
        guard a != b, queue.indices.contains(a), queue.indices.contains(b) else { return }
        let item = queue.remove(at: a)
        queue.insert(item, at: b)
        cancelOverlap()
        schedulePreload()
        persistSession()
    }

    func removeFromUpNext(at upNextOffset: Int) {
        let idx = queuePosition + 1 + upNextOffset
        guard queue.indices.contains(idx) else { return }
        queue.remove(at: idx)
        cancelOverlap()
        schedulePreload()
        persistSession()
    }


    func setPlaybackRate(_ newRate: Float) {
        let clamped = min(max((newRate * 20).rounded() / 20, 0.5), 2.0)
        playbackRate = clamped
        if isPlaying {
            avPlayer?.rate = clamped
            overlap?.incoming.rate = clamped
        }
        updateNowPlayingInfo(rate: isPlaying ? clamped : 0)
    }

    func setSleepTimer(minutes: Int?) {
        endSleepTimer()
        guard let minutes, minutes > 0 else { return }
        sleepTimerMode = .untilDate(Date().addingTimeInterval(TimeInterval(minutes * 60)))
        sleepTimerRemainingSeconds = TimeInterval(minutes * 60)
    }

    private func endSleepTimer() {
        sleepTimerMode = .off
        sleepTimerRemainingSeconds = nil
        sleepFadeStartedAt = nil
        if overlap == nil {
            avPlayer?.volume = SystemVolume.playerVolume(for: volume)
        }
    }

    private func sleepTimeIsUp() {
        guard isPlaying else { endSleepTimer(); return }
        cancelOverlap()
        let songRemaining: TimeInterval? = duration > 0 ? max(0, duration - currentTime) : nil
        switch PlaybackRules.sleepEnding(songRemaining: songRemaining) {
        case .stopAtSongEnd:
            sleepTimerMode = .endOfCurrentTrack
            sleepTimerRemainingSeconds = songRemaining
        case .fadeNow:
            sleepFadeStartedAt = Date()
        }
    }

    private func continueSleepFade(since start: Date) {
        let progress = Date().timeIntervalSince(start) / Self.sleepFadeLength
        guard progress < 1 else {
            pause()
            endSleepTimer()
            return
        }
        avPlayer?.volume = SystemVolume.playerVolume(for: volume) * Float(1 - progress)
    }

    private func upcomingIndex() -> Int? {
        PlaybackRules.upcomingIndex(position: queuePosition, count: queue.count, repeatMode: repeatMode)
    }

    func previewNext() -> MediaItem? {
        guard let idx = upcomingIndex(), queue.indices.contains(idx) else { return nil }
        return queue[idx]
    }

    func previewPrevious() -> MediaItem? {
        guard !queue.isEmpty else { return nil }
        if queuePosition > 0 { return queue[queuePosition - 1] }
        return repeatMode == .all ? queue.last : nil
    }

    func canSkipNext() -> Bool {
        guard !queue.isEmpty else { return false }
        if repeatMode == .one { return true }
        return upcomingIndex() != nil
    }

    func canSkipPrevious() -> Bool {
        !queue.isEmpty
    }

    func setQueue(_ tracks: [MediaItem], position: Int) {
        queue = tracks
        queuePosition = min(max(position, 0), max(tracks.count - 1, 0))
        cancelOverlap()
        schedulePreload()
    }

    func toggleShuffle() {
        isShuffled.toggle()
        if isShuffled {
            listOrder = queue
            queue = PlaybackRules.shuffleUpNext(queue, after: queuePosition, order: shuffleOrder)
        } else {
            (queue, queuePosition) = PlaybackRules.unshuffled(queue, original: listOrder, position: queuePosition)
        }
        cancelOverlap()
        schedulePreload()
    }

    func setPlaying(_ playing: Bool) {
        if playing != isPlaying { togglePlayPause() }
    }

    func toggleCrossfade() {
        isCrossfadeEnabled.toggle()
        FileDefaults.shared.set(isCrossfadeEnabled, forKey: Self.crossfadeKey)
    }

    func setRepeatMode(_ mode: RepeatMode) {
        repeatMode = mode
        cancelOverlap()
        schedulePreload()
    }

    private func trackDidFinish(item: AVPlayerItem? = nil) {
        if let st = overlap {
            if let item, item === st.incomingItem {
                completeOverlap()
                scrobbles.playbackEnded(completed: true)
                advance()
                return
            }
            completeOverlap()
            return
        }
        if let item, let current = currentPlayerItem, item !== current { return }
        if resolvingPlayGeneration != nil {
            Self.log.info("Track end held: a new song is still loading")
            endHeldDuringResolve = currentPlayerItem
            return
        }
        if let track = currentTrack { recordListen(of: track) }
        scrobbles.playbackEnded(completed: true)
        if sleepTimerMode == .endOfCurrentTrack {
            pause()
            endSleepTimer()
            return
        }
        advance()
    }

    private func advance() {
        guard !queue.isEmpty else { return }
        let pruned = Self.pruningMissingFiles(queue)
        var startOver = false
        if pruned.count != queue.count {
            let currentID = currentTrack?.id
            let keptThrough = Self.pruningMissingFiles(Array(queue.prefix(queuePosition + 1))).count
            queue = pruned
            guard !queue.isEmpty else { currentTrack = nil; currentTrackMissing = false; pause(); return }
            if let id = currentID, let i = queue.firstIndex(where: { $0.id == id }) {
                queuePosition = i
            } else {
                queuePosition = max(keptThrough - 1, 0)
                startOver = keptThrough == 0
            }
        }
        if repeatMode == .one, let track = currentTrack {
            Task {
                do { try await play(track) } catch { reportPlayFailure(error, for: track) }
            }
            return
        }
        guard let nextIndex = startOver ? 0 : upcomingIndex() else {
            stopAtQueueEnd()
            return
        }
        playQueueEntry(at: nextIndex, rollbackTo: queuePosition)
    }


    private func startTicker() {
        tickTimer?.invalidate()
        tickTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
    }

    private var timingTapAt: CFAbsoluteTime?

    private func tick() {
        guard currentTrack != nil else { return }
        guard let player = avPlayer else { return }
        let playing: Bool
        switch player.timeControlStatus {
        case .playing, .waitingToPlayAtSpecifiedRate:
            playing = true
        case .paused:
            playing = false
        @unknown default:
            playing = player.timeControlStatus == .playing
        }
        if playing != isPlaying { isPlaying = playing }
        if let tapAt = timingTapAt, player.timeControlStatus != .playing {
            amrTimingLog("tick \(Int((CFAbsoluteTimeGetCurrent() - tapAt) * 1000))ms waiting: \(player.reasonForWaitingToPlay?.rawValue ?? "paused")")
        }
        if let tapAt = timingTapAt, player.timeControlStatus == .playing {
            timingTapAt = nil
            amrTimingLog("audible at \(Int((CFAbsoluteTimeGetCurrent() - tapAt) * 1000))ms")
        }

        syncVolumeFromSystem()

        if isPlaying {
            if volume <= 0.001 {
                silentElapsed += 0.2
                if silentElapsed >= 15 {
                    silentElapsed = 0
                    pause()
                }
            } else {
                silentElapsed = 0
            }
        } else {
            silentElapsed = 0
        }

        if let target = pendingSeekTarget {
            let real = player.currentTime().seconds
            let stalled = Date().timeIntervalSince(seekIssuedAt ?? .distantPast) > 1.0
            if real >= target - 0.2 || stalled {
                pendingSeekTarget = nil
                seekIssuedAt = nil
            } else {
                return
            }
        }

        guard player.currentItem?.status != .failed else { return }
        clock.time = player.currentTime().seconds
        if isPlaying {
            updateNowPlayingInfo(rate: player.rate)
        }

        if isPlaying {
            let before = listen.heard
            listen.played(to: currentTime)
            if listen.heard > before { scrobbles.playbackProgress(secondsPlayed: listen.heard - before) }
        } else {
            listen.jumped(to: currentTime)
        }

        switch sleepTimerMode {
        case .off:
            break
        case .endOfCurrentTrack:
            sleepTimerRemainingSeconds = max(0, duration - currentTime)
        case .untilDate(let target):
            let rem = target.timeIntervalSinceNow
            sleepTimerRemainingSeconds = max(0, rem)
            if let started = sleepFadeStartedAt {
                continueSleepFade(since: started)
            } else if rem <= 0 {
                sleepTimeIsUp()
            }
        }

        if isPlaying {
            let fingerprint = "\(queue.count):\(queue.first?.id ?? "-"):\(queue.last?.id ?? "-"):\(queuePosition):\(currentTrack?.id ?? "-")"
            let now = Date()
            if fingerprint != lastSessionFingerprint || now.timeIntervalSince(lastSessionSaveAt) >= 60 {
                lastSessionSaveAt = now
                lastSessionFingerprint = fingerprint
                persistSession()
            }
        }

        if isCrossfadeEnabled {
            crossfadeTick()
        }
    }


    private func configureAudioSession() throws {
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.playback, mode: .default)
        try audioSession.setActive(true)
    }

    private func pauseEngineOnly() {
        deadLinks.stop()
        pause()
        avEndObserver?.cancel()
        avEndObserver = nil
    }


    private var lastCoNote = ""
    private func noteLockScreen(_ msg: String) {
        guard msg != lastCoNote else { return }
        lastCoNote = msg
        ArtworkDiary.note(msg)
    }

    func republishNowPlaying() {
        guard currentTrack != nil else { return }
        updateNowPlayingInfo(rate: avPlayer?.rate ?? 0, force: true)
    }

    private var lastNPushSecond = -1
    private var lastNPushTrackID: String?
    private var lastNPushRate: Float = -1

    private func updateNowPlayingInfo(rate: Float, force: Bool = false) {
        guard let track = currentTrack else { return }
        let second = Int(currentTime)
        if !force, track.id == lastNPushTrackID, second == lastNPushSecond, rate == lastNPushRate { return }
        lastNPushSecond = second
        lastNPushTrackID = track.id
        lastNPushRate = rate
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: track.title,
            MPMediaItemPropertyArtist: track.artistName,
            MPMediaItemPropertyPlaybackDuration: duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentTime,
            MPNowPlayingInfoPropertyPlaybackRate: rate,
        ]
        if let album = track.albumTitle { info[MPMediaItemPropertyAlbumTitle] = album }
        let syncedLyrics = LyricLockScreenService.shared.syncedLyrics(for: track)
        let still = LyricVideoStore.shared.stillArtwork(for: track,
                                                        at: currentTime,
                                                        lyrics: syncedLyrics)
        if let still {
            info[MPMediaItemPropertyArtwork] = still
        } else if let artwork = NowPlayingArtworkStore.shared.artwork(for: track) {
            info[MPMediaItemPropertyArtwork] = artwork
        }
        noteLockScreen("static \(still != nil ? "still" : "store") \(track.id)")
        // iOS 26 animated artwork: the key is written on EVERY push with the
        // same memoized object per id — omitting it is what made the video
        // flash and vanish, because setting nowPlayingInfo WITHOUT the key
        // drops the artwork instead of keeping it. (The old resets came from
        // building a FRESH object per push; re-writing the same instance is
        // a no-op to the system. The provider still runs each push so the
        // drift anchor stays fresh.)
        if let provider = animatedArtworkProvider,
           let animated = provider(self, track),
           let key = Self.preferredAnimatedArtworkKey {
            info[key] = animated
            noteLockScreen("animated yes \(track.id)")
        } else {
            noteLockScreen("animated nil \(track.id)")
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }

    static let animated3x4Key = MPNowPlayingInfoProperty3x4AnimatedArtwork
    static let animated1x1Key = MPNowPlayingInfoProperty1x1AnimatedArtwork

    static var preferredAnimatedArtworkKey: String? {
        let keys = MPNowPlayingInfoCenter.supportedAnimatedArtworkKeys
        if keys.contains(animated3x4Key) { return animated3x4Key }
        if keys.contains(animated1x1Key) { return animated1x1Key }
        return keys.first
    }

    private func wireRemoteCommandsIfNeeded() {
        guard !remoteCommandsWired else { return }
        remoteCommandsWired = true
        let center = MPRemoteCommandCenter.shared()

        // MPRemoteCommand handlers are invoked on the main thread, so
        // assumeIsolated is safe here.
        center.playCommand.addTarget { [weak self] _ in
            guard let self else { return .commandFailed }
            MainActor.assumeIsolated { self.setPlaying(true) }
            return .success
        }
        center.pauseCommand.addTarget { [weak self] _ in
            guard let self else { return .commandFailed }
            MainActor.assumeIsolated { self.pause() }
            return .success
        }
        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            guard let self else { return .commandFailed }
            MainActor.assumeIsolated { self.togglePlayPause() }
            return .success
        }
        center.nextTrackCommand.addTarget { [weak self] _ in
            guard let self else { return .commandFailed }
            MainActor.assumeIsolated { self.skipToNext() }
            return .success
        }
        center.previousTrackCommand.addTarget { [weak self] _ in
            guard let self else { return .commandFailed }
            MainActor.assumeIsolated { self.skipToPrevious() }
            return .success
        }
        center.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let self,
                  let event = event as? MPChangePlaybackPositionCommandEvent else {
                return .commandFailed
            }
            MainActor.assumeIsolated { self.seek(to: event.positionTime) }
            return .success
        }
    }
}
