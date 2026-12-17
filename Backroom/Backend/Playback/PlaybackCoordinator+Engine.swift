import TrackerKit
import AVFoundation
import Combine
import Foundation
import MediaPlayer
import Observation
import os
import SwiftUI
import UIKit

extension PlaybackCoordinator {
    func makePlayerItem(for url: URL) -> AVPlayerItem {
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

    func startEngine(for track: MediaItem, url: URL,
                             startAt: TimeInterval = 0) async throws {
        try configureAudioSession()
        let previous = currentTrack
        let wantsPause = pausedByUser
        pauseEngineOnly()
        forgetLiveScrub()
        pausedByUser = wantsPause
        if let previous { recordListen(of: previous) }
        currentTrack = track
        revalidateCurrentTrack()
        duration = track.duration ?? 0
        let start = max(0, startAt)
        clock.time = start
        listen = ListenClock(at: start)

        let (player, item) = attachEngine(url: url)
        SongLoudness.shared.follow(track.id, playing: url)
        watchLink(item, track: track, url: url)
        await startAttached(player, at: start)
    }

    private func attachEngine(url: URL) -> (AVPlayer, AVPlayerItem) {
        let item = Equalizer.shared.attach(makePlayerItem(for: url))
        item.audioTimePitchAlgorithm = .varispeed
        holdPreloadsUntilBuffered(item, url: url)
        let player = AVPlayer(playerItem: item)
        // FIX(airplay): audio-only route. External playback (allowed by
        // default) makes picking a Mac open QuickTime with an audio
        // placeholder instead of streaming plain AirPlay audio.
        player.allowsExternalPlayback = false
        player.automaticallyWaitsToMinimizeStalling = false
        avPlayer = player
        currentPlayerItem = item
        watchLoading(player, item, url: url)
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
        stall = StallWatch()
        Task {
            let seconds = (try? await item.asset.load(.duration).seconds) ?? 0
            if seconds.isFinite, seconds > 0, item === self.currentPlayerItem { self.duration = seconds }
        }
        lengthWatch = item.publisher(for: \.duration)
            .receive(on: Work.main)
            .sink { [weak self, weak item] length in
                guard let self, let item, item === self.currentPlayerItem else { return }
                let seconds = length.seconds
                guard seconds.isFinite, seconds > 0, abs(seconds - self.duration) > 0.5 else { return }
                self.duration = seconds
                self.updateNowPlayingInfo(force: true)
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
            endLoading()
            isPlaying = false
            updateNowPlayingInfo(force: true)
            return
        }
        player.playImmediately(atRate: playbackRate)
        isPlaying = true
        updateNowPlayingInfo(force: true)
    }

    private func watchLoading(_ player: AVPlayer, _ item: AVPlayerItem, url: URL) {
        loadingWatch = nil
        guard loadingTrackID != nil else { return }
        loadingWatch = player.publisher(for: \.timeControlStatus)
            .combineLatest(item.publisher(for: \.status))
            .receive(on: Work.main)
            .first { control, status in
                (control == .playing && status == .readyToPlay) || (status == .failed && url.isFileURL)
            }
            .sink { [weak self, weak player] _ in
                guard let self, let player, player === self.avPlayer else { return }
                self.endLoading()
            }
    }

    func endLoading() {
        loadingWatch = nil
        if loadingTrackID != nil { SongLoading.shared.set(nil) }
    }

    func lookUp(title: String, artist: String) -> LoadingSong {
        let song = LoadingSong(id: nil, key: CatalogMerge.matchKey(title: title, artist: artist))
        SongLoading.shared.set(song)
        return song
    }

    func endLookUp(_ song: LoadingSong) -> Bool {
        guard SongLoading.shared.song == song else { return false }
        SongLoading.shared.set(nil)
        return true
    }

    func endLoadingOfCurrentSong() {
        guard loadingTrackID != nil, loadingTrackID == currentTrack?.id else { return }
        endLoading()
    }

    func watchLink(_ item: AVPlayerItem, track: MediaItem, url: URL) {
        guard !url.isFileURL else { return deadLinks.stop() }
        var link = url
        var generation = plays.latest
        deadLinks.follow(item,
                         freshLink: { [weak self] in
                             guard let self else { return nil }
                             generation = self.plays.latest
                             self.preloaded = self.preloaded.filter { $0.value.url != url }
                             let fresh = try await self.renewedLink(for: track, replacing: url)
                             link = fresh ?? url
                             return fresh
                         },
                         play: { [weak self] fresh in
                             guard let self else { return nil }
                             guard self.plays.holds(generation) else {
                                 self.dropEngine()
                                 return nil
                             }
                             return try self.replaceEngine(url: fresh)
                         },
                         giveUp: { [weak self] error in
                             guard let self else { return }
                             Self.log.error("Stream of \"\(track.title, privacy: .private)\" died: \(SafeLog.error(error), privacy: .public) \(error.localizedDescription, privacy: .private)")
                             ModuleRegistry.shared.streamLinkFailed(link)
                             self.streamGaveUp?(track)
                             self.preloaded = self.preloaded.filter { $0.value.url != link }
                             let superseded = !self.plays.holds(generation)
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

    func dropEngine() {
        cancelOverlap()
        pendingSeekTarget = nil
        avEndObserver?.cancel()
        avEndObserver = nil
        avPlayer?.pause()
        avPlayer = nil
        currentPlayerItem = nil
        isPlaying = false
        endLoadingOfCurrentSong()
        updateNowPlayingInfo(force: true)
        persistSession()
    }

    func configureAudioSession() throws {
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
}
