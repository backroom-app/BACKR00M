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
    func freshPreload(_ id: String) -> Preloaded? {
        guard let hit = preloaded[id] else { return nil }
        if hit.url.isFileURL { return FileManager.default.fileExists(atPath: hit.url.path) ? hit : nil }
        return Date().timeIntervalSince(hit.at) < Self.resolvedLinkLifetime ? hit : nil
    }

    private func updateKept(windowIDs: [String]) {
        let window = Set(windowIDs)
        keptThisSession = Array((windowIDs + keptThisSession.filter { !window.contains($0) })
            .prefix(Self.sessionCap))
    }

    private func isCacheable(_ track: MediaItem) -> Bool {
        guard !track.source.isLocalFile, !track.isMusicVideo, !isTrackMissing(track),
              !AlbumDownloads.isSaved(track) else { return false }
        return !AlbumDownloads.status(id: track.id, isLocal: false).isDownloading
    }

    func warmPreloads() {
        diskPreloadEnabled = true
        schedulePreload()
    }

    func schedulePreload() {
        guard let current = currentTrack else { return }
        let (ahead, behind) = windowTracks()
        let neighbours = [ahead.first, behind.first].compactMap { $0 }
        let ids = neighbours.map(\.id)
        updateKept(windowIDs: [current.id] + (ahead + behind).map(\.id))
        CleanJobs.shared.cleanAhead(ahead.first)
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
        let art = await ArtworkLoader.uiImage(from: displayCover(for: track).url)
        let cover = await Covers.prepareLockScreen(for: track)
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
        var ordered = PlaybackRules.cacheOrder(active: active, ahead: ahead, behind: behind, playing: isPlaying)
        if ModSettings.shared.preloadWindow == 0 { ordered = []; keptThisSession = [] }
        cacheWanted = ordered.filter(isCacheable)
        let keepIDs = Set(cacheWanted.map(\.id)).union(keptThisSession)
            .filter { !AlbumDownloads.saved($0) }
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

    func pumpCache() {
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

    private var waitingForStreamBuffer: Bool {
        guard !pausedByUser, let item = bufferingItem, item === currentPlayerItem else { return false }
        return item.status != .failed
    }

    func holdPreloadsUntilBuffered(_ item: AVPlayerItem, url: URL) {
        bufferWatch = nil
        bufferingItem = url.isFileURL ? nil : item
        guard !url.isFileURL else { return }
        bufferWatch = item.publisher(for: \.isPlaybackLikelyToKeepUp)
            .combineLatest(item.publisher(for: \.status))
            .receive(on: Work.main)
            .first { keepsUp, status in keepsUp || status == .failed }
            .sink { [weak self, weak item] _ in
                guard let self, let item, self.bufferingItem === item else { return }
                self.bufferingItem = nil
                self.bufferWatch = nil
                self.pumpCache()
            }
    }

    private func startCacheDownloads(checked: Set<String>, have: Set<String>) {
        guard NetworkPath.mayPreload(wifiOnly: ModSettings.shared.preloadWifiOnly) else { return }
        guard !waitingForStreamBuffer else { return }
        let now = Date()
        while cacheTasks.count < Self.cacheConcurrency,
              let next = cacheWanted.first(where: {
                  cacheTasks[$0.id] == nil
                      && cacheTries.mayTry($0.id, now: now) && cacheRefused.mayTry($0.id, now: now)
                      && checked.contains($0.id) && !have.contains($0.id)
              }) {
            let id = next.id
            let token = UUID()
            cacheTokens[id] = token
            cacheTasks[id] = Task { [weak self] in
                guard let self else { return }
                switch await self.cacheAudio(next) {
                case .done:
                    self.cacheTries.found(id)
                case .skip:
                    self.cacheRefused.missed(id, now: Date())
                case .retry:
                    self.cacheTries.missed(id, now: Date())
                    let n = self.cacheTries.count(id)
                    if n >= 3 { break }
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
            SongLoudness.shared.saved(track.id, at: saved)
            let bytes = (try? saved.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
            Self.log.debug("Preload \(name, privacy: .private) cached to disk (\(Double(bytes) / 1_000_000) MB) +\(Int(Date().timeIntervalSince(t0) * 1000))ms")
            await warmEnvelope(for: track)
            return .done
        } catch {
            if Task.isCancelled || error is CancellationError || (error as? URLError)?.code == .cancelled {
                return .cancelled
            }
            Self.log.error("Preload of \(name, privacy: .private) failed: \(SafeLog.error(error), privacy: .public) \(error.localizedDescription, privacy: .private)")
            return .retry
        }
    }
}
