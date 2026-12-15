import Foundation
import MediaPlayer
import UIKit

struct CoverPicture: @unchecked Sendable {
    let payload: ImagePayload

    init?(_ payload: ImagePayload?) {
        guard let payload else { return nil }
        self.payload = payload
    }

    init(made object: AnyObject, cost: Int) {
        payload = ImagePayload(object: object, cost: cost)
    }

    var made: AnyObject { payload.object }
}

@MainActor
enum Covers {
    static func shown(for song: MediaItem, audioGone: Bool? = nil) -> SongCover.Shown {
        let gone = audioGone ?? LibraryState.shared.audioGone(of: song)
        return SongCover.known(SongCover.latest(song, in: { LibraryState.shared.song($0) }).artworkURL, audioGone: gone)
    }

    static var colorsVersion: Int {
        CoverColors.shared.observed.value
    }

    static func sortColor(for album: LocalAlbum) -> CoverShade? {
        CoverColors.shared.shadeWarming(album.artworkURL)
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
        return AnimatedArtworkService.shared.motionAssetURL(for: song)
    }

    static func albumMotion(albumTitle: String, artist: String, type: String = "square", storeID: String? = nil,
                            disc: Int? = nil) async -> URL? {
        if discOwnsCover(albumTitle: albumTitle, artist: artist, disc: disc) { return nil }
        return await AnimatedArtworkService.shared.albumMotionVideo(albumTitle: albumTitle, artist: artist, type: type, storeID: storeID)
    }

    static func albumMotionNow(albumTitle: String, artist: String, type: String = "square", disc: Int? = nil) -> URL? {
        if discOwnsCover(albumTitle: albumTitle, artist: artist, disc: disc) { return nil }
        return AnimatedArtworkService.shared.cachedAlbumMotionVideo(albumTitle: albumTitle, artist: artist, type: type)
    }

    static func discOwnsCover(albumTitle: String, artist: String, disc: Int?) -> Bool {
        guard let disc, disc > 1 else { return false }
        let key = albumKey(title: albumTitle, artist: artist)
        guard let album = LibraryState.shared.albums.values.first(where: { album in
            album.tracks.first.flatMap { albumKey(for: $0) } == key
        }) else { return false }
        return DiscCover.ownsCover(disc: disc, tracks: album.tracks.map {
            DiscCover.Track(disc: $0.coverDisc, cover: $0.artworkURL?.absoluteString)
        })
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

extension Covers {
    typealias Shown = SongCover.Shown
    typealias AlbumChoices = ArtworkStore.AlbumArtworkOptions
    typealias DiscChoices = ArtworkStore.DiscArtworkOptions

    nonisolated static func keep(_ data: Data?, for song: MediaItem, filePath: String) -> URL? {
        guard let data = ImageStore.savableCover(data) else { return nil }
        if let key = ArtworkStore.albumKey(for: song) {
            return ArtworkStore.storeSlotArtwork(data: data, key: key, disc: song.discNumber ?? 1)
        }
        return ArtworkStore.storeFileArtwork(data: data, for: filePath)
    }

    nonisolated static func keep(from remote: URL, album: String, disc: Int, holding: Bool = false) async -> URL? {
        guard let data = await ArtworkStore.fetchRemoteArtwork(from: remote), !data.isEmpty else { return nil }
        return await Work.background(.utility) {
            ArtworkStore.storeSlotArtwork(data: data, key: album, disc: disc, holding: holding)
        }
    }

    nonisolated static func letGo(_ files: [URL]) {
        ArtworkStore.letGo(files)
    }

    nonisolated static func keepPicked(album title: String, disc: Int,
                                       _ pictures: @escaping @Sendable () async -> [Data]) async -> URL? {
        let key = title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let slot = key.isEmpty ? "custom.\(UUID().uuidString)" : key
        return await Work.background(.userInitiated) { () -> URL? in
            let picked = await pictures()
            guard let data = ImageStore.pickedCover(picked.first(where: ImageStore.canDecode)) else { return nil }
            return ArtworkStore.storeSlotArtwork(data: data, key: slot, disc: disc)
        }
    }

    nonisolated static func keptFile(_ url: URL?) -> URL? {
        guard let url else { return nil }
        if url.isFileURL { return liveFile(url) }
        guard url.scheme == nil else { return url }
        let name = url.lastPathComponent
        guard !name.isEmpty else { return nil }
        return savedCover(named: name)
    }

    nonisolated static func dropFileCovers() {
        ArtworkStore.wipeExtractedFiles()
    }

    nonisolated static func fetch(_ request: URLRequest) async -> Data? {
        guard let url = request.url else { return nil }
        return await ArtworkStore.fetchRemoteArtwork(from: url, request: request)
    }

    nonisolated static func rgba(_ picture: Data, side: Int) -> [UInt8]? {
        ImageStore.colors(of: picture, side: side)
    }

    nonisolated static func rgba(file path: String, side: Int, decodedAt pixels: Int) -> [UInt8]? {
        ImageStore.colors(ofFile: path, side: side, decodedAt: pixels)
    }

    @MainActor
    static func pastedCover() -> (@Sendable () async -> Data?)? {
        ImageStore.pastedCover()
    }

    nonisolated static func savedCover(named name: String) -> URL? {
        let file = ArtworkStore.artworkFolder.appendingPathComponent(name)
        return FileManager.default.fileExists(atPath: file.path) ? file : nil
    }

    nonisolated static func jpeg(_ data: Data?, side: Int, maxBytes: Int) -> Data? {
        guard let data, let image = ImageStore.decode(data, maxPixel: side) else { return nil }
        for quality in [0.85, 0.7, 0.5] as [CGFloat] {
            if let scaled = image.jpegData(compressionQuality: quality), scaled.count <= maxBytes { return scaled }
        }
        return nil
    }

    nonisolated static func albumKey(for song: MediaItem) -> String? {
        ArtworkStore.albumKey(for: song)
    }

    nonisolated static func albumKey(title: String, artist: String) -> String {
        ArtworkStore.albumKey(title: title, artist: artist)
    }

    nonisolated static func albumKey(title: String) -> String {
        ArtworkStore.albumKey(title: title)
    }

    nonisolated static func albumViewDiscs() -> [String: Int] {
        ArtworkStore.albumViewDiscs()
    }

    @discardableResult
    nonisolated static func chooseDiscCover(album: String, disc: Int, contentID: String?) -> Bool {
        ArtworkStore.chooseDiscArtwork(albumKey: album, disc: disc, contentID: contentID)
    }

    nonisolated static func setAlbumViewDisc(album: String, disc: Int) {
        ArtworkStore.setAlbumViewDisc(albumKey: album, disc: disc)
    }

    nonisolated static func albumChoices(key: String? = nil) -> [AlbumChoices] {
        let all = ArtworkStore.artworkChoicesModel()
        guard let key else { return all }
        return all.filter { $0.key == key }
    }

    nonisolated static func runBakeSelfTestIfFlagged() async {
        await BakeSelfTest.runIfFlagged()
    }
}

extension Covers {
    private static var lastMovingNote = ""
    private static var lastStillNote = ""

    static func lockScreenMoving(for song: MediaItem, lyrics: Lyrics?, lyricsPending: Bool,
                                 at time: TimeInterval, playing: Bool) -> MPMediaItemAnimatedArtwork? {
        let slot = LockScreenSlot.resolve(
            motionReady: AnimatedArtworkService.shared.motionAssetURL(for: song) != nil,
            lyricsOwn: LyricVideoStore.shared.ownsAnimatedSlot(lyrics: lyrics),
            lyricsPending: lyricsPending,
            lyricVideo: {
                LyricVideoStore.shared.slotArtwork(for: song, at: time, lyrics: lyrics, playing: playing)
            },
            cover: { AnimatedArtworkService.shared.cachedArtwork(for: song) })
        switch slot {
        case .lyricVideo(let video):
            noteMoving("video \(song.id)")
            return video
        case .cover(let cover):
            noteMoving("cover yes \(song.id)")
            return cover
        case .pendingLyrics:
            noteMoving("HOLD (lyrics intended) \(song.id)")
            return nil
        case .empty:
            noteMoving("none \(song.id)")
            return nil
        }
    }

    static func lockScreenStill(for song: MediaItem, cover: Shown, lyrics: Lyrics?, at time: TimeInterval) -> MPMediaItemArtwork? {
        let still = LyricVideoStore.shared.stillArtwork(for: song, at: time, lyrics: lyrics)
        let artwork = still ?? NowPlayingArtworkStore.shared.artwork(for: song, cover: cover)
        noteStill("static \(still != nil ? "still" : "store") \(song.id)")
        return artwork
    }

    @discardableResult
    static func prepareLockScreen(for song: MediaItem) async -> Bool {
        await NowPlayingArtworkStore.shared.prepare(for: song)
    }

    static func makeLyricVideo(for song: MediaItem, lyrics: Lyrics, duration: TimeInterval) {
        LyricVideoStore.shared.renderUnlessReady(track: song, lyrics: lyrics, duration: duration, motion: nil)
        if let motion = AnimatedArtworkService.shared.motionAssetURL(for: song) {
            LyricVideoStore.shared.renderUnlessReady(track: song, lyrics: lyrics, duration: duration, motion: motion)
        }
    }

    static func keepLyricVideos(playing: MediaItem, next: MediaItem?) {
        if let next {
            LyricVideoStore.shared.preloadNext(track: next)
        }
        LyricVideoStore.shared.cancel(exceptTrackIDs: Set([playing.id, next?.id].compactMap { $0 }))
    }

    private static func noteMoving(_ message: String) {
        guard message != lastMovingNote else { return }
        lastMovingNote = message
        ArtworkDiary.note("anim provider: " + message)
    }

    private static func noteStill(_ message: String) {
        guard message != lastStillNote else { return }
        lastStillNote = message
        ArtworkDiary.note(message)
    }
}
