import Foundation
import MediaPlayer
import UIKit

struct CoverPicture: @unchecked Sendable {
    let payload: ImagePayload

    init?(_ payload: ImagePayload?) {
        guard let payload else { return nil }
        self.payload = payload
    }
}

@MainActor
enum Covers {
    static func shown(for song: MediaItem, audioGone: Bool? = nil) -> SongCover.Shown {
        let gone = audioGone ?? LibraryState.shared.audioGone(of: song)
        return SongCover.known(SongCover.latest(song, in: { LibraryState.shared.song($0) }).artworkURL, audioGone: gone)
    }

    nonisolated static func listCover(_ songs: [MediaItem]) -> URL? {
        SongCover.listCover(songs)
    }

    nonisolated static func pixels(points: CGFloat) -> Int {
        max(1, Int((points * UIScreen.main.scale).rounded()))
    }

    nonisolated static func image(_ url: URL?, pixels: Int) -> CoverPicture? {
        guard let url else { return nil }
        guard url.isFileURL else { return CoverPicture(ImageStore.shared.largest(ArtworkCache.source(url), .plain)?.payload) }
        let source = ImageSource.file(url.path)
        return CoverPicture(ImageStore.shared.reusable(source, .plain, atLeast: ArtworkLimits.decodeBucket(pixels))
            ?? ImageStore.shared.largest(source, .plain)?.payload)
    }

    nonisolated static func has(_ url: URL, pixels: Int) -> Bool {
        guard url.isFileURL else {
            return (ImageStore.shared.largestPixels(ArtworkCache.source(url), .plain) ?? 0) >= PictureAddress.pixels(pixels, for: url)
        }
        return ImageStore.shared.reusable(.file(url.path), .plain, atLeast: ArtworkLimits.decodeBucket(pixels)) != nil
    }

    static func load(_ url: URL?, pixels: Int, keepsOnDisk: Bool = false) async -> CoverPicture? {
        guard let url else { return nil }
        guard url.isFileURL else {
            await ArtworkCache.shared.remember(url, pixels: pixels, keepsOnDisk: keepsOnDisk)
            return image(url, pixels: pixels)
        }
        return CoverPicture(await fileImage(url, pixels: pixels))
    }

    static func prefetch(_ urls: [URL], pixels: Int, inOrder: Bool = false) async {
        var seen = Set<URL>()
        let files = urls.filter { $0.isFileURL && !has($0, pixels: pixels) && seen.insert($0).inserted }
        if !files.isEmpty {
            Task {
                for file in files where !Task.isCancelled { _ = await fileImage(file, pixels: pixels) }
            }
        }
        let remote = urls.filter { !$0.isFileURL }
        guard !remote.isEmpty else { return }
        if inOrder {
            ArtworkCache.shared.loadInOrder(remote, pixels: pixels)
        } else {
            await ArtworkCache.shared.prefetch(remote, pixels: pixels)
        }
    }

    nonisolated static func madeNow(_ key: String, pixels: Int) -> CoverPicture? {
        CoverPicture(ImageStore.shared.cached(madeKey(key, pixels)))
    }

    nonisolated static func made(_ key: String, pixels: Int,
                                 make: @escaping @Sendable () async -> CoverPicture?) async -> CoverPicture? {
        CoverPicture(await ImageStore.shared.load(madeKey(key, pixels)) {
            guard let made = await make() else { return nil }
            return ImageResult(made.payload, from: .decode)
        })
    }

    nonisolated private static func madeKey(_ key: String, _ pixels: Int) -> ImageKey {
        ImageKey(source: .id(key), pixels: pixels, variant: .made)
    }

    private static var loggedFailures: Set<String> = []

    nonisolated private static func liveFile(_ url: URL) -> URL? {
        let live = ArtworkStore.rebasedArtworkURL(url) ?? url
        return FileManager.default.fileExists(atPath: live.path) ? live : nil
    }

    private static func fileImage(_ url: URL, pixels: Int) async -> ImagePayload? {
        let bucket = ArtworkLimits.decodeBucket(pixels)
        let source = ImageSource.file(url.path)
        guard await Work.background(.userInitiated, { liveFile(url) != nil }) else {
            ImageStore.shared.remove(source)
            if loggedFailures.insert(url.path).inserted {
                ArtworkDiary.note("ArtworkView file gone: \(url.lastPathComponent)")
            }
            return nil
        }
        guard !Task.isCancelled else { return nil }
        if let kept = ImageStore.shared.reusable(source, .plain, atLeast: bucket), kept.image != nil { return kept }
        if let running = ImageStore.shared.running(source, .plain, atLeast: bucket),
           let payload = await running.value, payload.image != nil {
            return payload
        }
        let found = await ImageStore.shared.load(ImageKey(source: source, pixels: bucket, variant: .plain)) {
            guard let live = liveFile(url),
                  let image = ImageStore.decodeFile(atPath: live.path, maxPixel: bucket) else { return nil }
            return ImageResult(ImagePayload(image), from: .decode)
        }
        if let found, found.image != nil { return found }
        if loggedFailures.insert(url.path).inserted {
            let live = ArtworkStore.rebasedArtworkURL(url) ?? url
            ArtworkDiary.note("ArtworkView file miss: \(live.lastPathComponent) stored=\(url.path)")
        }
        return nil
    }
}

extension Covers {
    @discardableResult
    static func motion(for song: MediaItem) async -> URL? {
        await AnimatedArtworkService.shared.prepare(for: song)
        return motionNow(for: song)
    }

    static func motionNow(for song: MediaItem) -> URL? {
        AnimatedArtworkService.shared.motionAssetURL(for: song)
    }

    static func lockScreenMotion(for song: MediaItem) -> MPMediaItemAnimatedArtwork? {
        AnimatedArtworkService.shared.cachedArtwork(for: song)
    }

    static func albumMotion(albumTitle: String, artist: String, type: String = "square", storeID: String? = nil) async -> URL? {
        await AnimatedArtworkService.shared.albumMotionVideo(albumTitle: albumTitle, artist: artist, type: type, storeID: storeID)
    }

    static func albumMotionNow(albumTitle: String, artist: String, type: String = "square") -> URL? {
        AnimatedArtworkService.shared.cachedAlbumMotionVideo(albumTitle: albumTitle, artist: artist, type: type)
    }

    static func forgetMotion(moduleID: String, servedMotion: Bool?) {
        AnimatedArtworkService.shared.forget(moduleID: moduleID, servedMotion: servedMotion)
    }

    static func forgetMotionMisses() {
        AnimatedArtworkService.shared.forgetMisses()
    }

    nonisolated static func sweepMotionFiles() async {
        await AnimatedArtworkService.sweepMotionFiles()
    }
}
