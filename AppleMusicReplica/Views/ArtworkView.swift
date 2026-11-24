import ImageIO
import SwiftUI

// MARK: - Square cover artwork (file URL or remote catalog art)

struct ArtworkView: View {
    let url: URL?
    let size: CGFloat
    /// Corner-radius override. Defaults to the proportional `size * 0.04`
    /// (Apple's continuous-corner ratio); library grid tiles pass an explicit
    /// value because the trace measures ~1pt rounder than the ratio at 169pt.
    var cornerRadius: CGFloat? = nil
    /// Circle crop (artist rows) instead of the rounded rect.
    var circular: Bool = false
    var showsAnyCachedSizeFirst: Bool = false

    private var radius: CGFloat { cornerRadius ?? size * 0.04 }

    /// Cached UIImage per file path so a rendered cover isn't re-read from
    /// disk on every SwiftUI recompute (a fresh scan writes the file right
    /// after the row first renders — the cache keeps the first successful
    /// decode; `.task` below re-checks the file so the art pops in the moment
    /// it lands on disk).
    private static var fileCache: [String: UIImage] = [:]

    /// ROUND 51 (art desync): per-URL hold of the last art actually shown,
    /// STATIC so it survives the `.id(url)` remount (per-instance @State is
    /// wiped exactly when it is needed — mid-switch). On a URL switch the
    /// new identity's first pass finds the previous URL's image here and
    /// shows it until its own art resolves, so Now Playing never flashes
    /// the placeholder square while the bar still shows old art — both cut
    /// together. Written on every pass that shows real art (live images
    /// never bypass it); deleted entries are only the nil-URL/blank case.
    private static var holdLastShown: [URL: UIImage] = [:]

    /// What was under this url the last time a pass of ANY ArtworkView drew
    /// it — but only if it actually rendered (never a placeholder).
    private static func lastShownFor(_ u: URL?) -> UIImage? {
        guard let u else { return nil }
        return holdLastShown[u]
    }

    @State private var loadedImage: UIImage?
    /// Remote cover that landed via the retry task below (AsyncImage
    /// alone fails permanently on a transient blip). Written on a hit;
    /// cleared only by the onChange(url) transition, never by the task
    /// start (the clearing WAS the desync).
    @State private var remoteImage: UIImage?

    /// ROUND 54 (Pink Tape device trace): file-art failures log once per
    /// path so the diary says WHY a cover won't load (body re-runs would
    /// otherwise spam one line per frame).
    private static var loggedArtFailures: Set<String> = []

    /// Single file-art resolver shared by the views AND the music-bar loader
    /// (see ArtworkLoader.uiImage): container-proofed, existence-checked,
    /// cached — whatever the grid shows, the bar can load, so the two paths
    /// can no longer disagree (restored queues with dead-container URLs
    /// placeholdered the bar while every ArtworkView rebased fine).
    /// Decoded cover for a file URL, downsampled to `maxPixel`.
    ///
    /// The covers on this device run to 2.3 MB and several thousand pixels a
    /// side, and `UIImage(contentsOfFile:)` decodes ALL of that at draw time:
    /// the Library's first frame paid ~3.5s decoding a dozen tiles at full
    /// size (measured build 43). ImageIO's thumbnail decode produces only the
    /// pixels the tile can show, so the same frame costs a few ms per tile.
    /// The cache is keyed by path + size bucket, so a 78pt tile and the 254pt
    /// album header each keep their own right-sized copy of one file.
    static func resolvedFileImage(_ url: URL, maxPixel: CGFloat = 1400) async -> UIImage? {
        // Container-proofing: a persisted row may name a dead container
        // (see ArtworkStore.rebasedArtworkURL) — resolve before reading.
        let live = ArtworkStore.rebasedArtworkURL(url) ?? url
        let bucket = max(64, Int(maxPixel.rounded(.up)))
        let key = Self.fileCacheKey(path: live.path, bucket: bucket)
        // Recurring existence check: the cache holds a decoded image per
        // path, but a cover file deleted (or moved) after caching must read
        // as gone — albums, songs and managers fall back to the next cover
        // instead of showing a dead image.
        if FileManager.default.fileExists(atPath: live.path) {
            if let cached = Self.fileCache[key] { return cached }
        } else {
            Self.fileCache = Self.fileCache.filter { !$0.key.hasPrefix(live.path + "#") }
            Self.holdLastShown.removeValue(forKey: url)
            if Self.loggedArtFailures.insert(live.path).inserted {
                ArtworkDiary.note("ArtworkView file gone: \(live.lastPathComponent)")
            }
            return nil
        }
        guard let image = await Self.decodeFile(live, maxPixel: bucket) else {
            if Self.loggedArtFailures.insert(live.path).inserted {
                let fm = FileManager.default
                ArtworkDiary.note(
                    "ArtworkView file miss: \(live.lastPathComponent) " +
                    "stored=\(url.path) exists(stored)=\(fm.fileExists(atPath: url.path)) " +
                    "exists(live)=\(fm.fileExists(atPath: live.path))")
            }
            return nil
        }
        return image
    }

    nonisolated private static func fileCacheKey(path: String, bucket: Int) -> String {
        "\(path)#\(bucket)"
    }

    /// UIImage across an actor boundary. Decoded bitmaps are immutable once
    /// produced here, which is all the sendability checker needs to know.
    private struct SendableImage: @unchecked Sendable {
        let image: UIImage?
        init(_ image: UIImage?) { self.image = image }
    }

    /// ImageIO thumbnail decode: only `maxPixel`-sized pixels are ever
    /// produced, so a 4000px cover costs a tile's worth of memory and time.
    /// `ShouldCacheImmediately` forces the decode here (still a few ms at
    /// these sizes) instead of on the first draw, which is what made scrolling
    /// hitch when a new tile appeared.
    nonisolated private static func downsampledImage(atPath path: String, maxPixel: Int) -> UIImage? {
        let url = URL(fileURLWithPath: path) as CFURL
        guard let source = CGImageSourceCreateWithURL(url, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixel,
        ]
        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return nil
        }
        return UIImage(cgImage: cgImage)
    }

    /// Cache HIT only — never a decode. A cold cover decodes in the `.task`
    /// below, off the main thread; the tile shows its placeholder for one
    /// frame instead. That is the difference between a usable launch and a
    /// frozen one: a cold grid used to decode every cover synchronously inside
    /// layout (12 tiles, measured 394ms -> 1,476ms before the first one even
    /// finished, with the whole commit landing 2.3s later).
    private var image: UIImage? {
        guard let url, url.isFileURL else { return nil }
        let maxPixel = CGFloat(ArtworkCache.pixels(for: size))
        guard let resolved = Self.cachedFileImage(url, maxPixel: maxPixel)
                ?? (showsAnyCachedSizeFirst ? Self.largestCachedFileImage(url) : nil) else {
            Self.holdLastShown.removeValue(forKey: url)
            return nil
        }
        return resolved
    }

    /// Decoded cover already in the cache (no file I/O beyond the existence
    /// check the resolver does), or nil when it still has to be produced.
    static func cachedFileImage(_ url: URL, maxPixel: CGFloat) -> UIImage? {
        let live = ArtworkStore.rebasedArtworkURL(url) ?? url
        let bucket = max(64, Int(maxPixel.rounded(.up)))
        guard let cached = fileCache[fileCacheKey(path: live.path, bucket: bucket)],
              FileManager.default.fileExists(atPath: live.path) else { return nil }
        return cached
    }

    static func largestCachedFileImage(_ url: URL) -> UIImage? {
        let live = ArtworkStore.rebasedArtworkURL(url) ?? url
        let prefix = live.path + "#"
        guard FileManager.default.fileExists(atPath: live.path) else { return nil }
        return fileCache.filter { $0.key.hasPrefix(prefix) }.max { $0.value.size.width < $1.value.size.width }?.value
    }

    static func decodeFile(_ url: URL, maxPixel: Int) async -> UIImage? {
        let live = ArtworkStore.rebasedArtworkURL(url) ?? url
        let decoded: UIImage? = await Task.detached(priority: .userInitiated) { () -> SendableImage in
            guard FileManager.default.fileExists(atPath: live.path) else { return SendableImage(nil) }
            return SendableImage(Self.downsampledImage(atPath: live.path, maxPixel: maxPixel))
        }.value.image
        if let decoded {
            fileCache[fileCacheKey(path: live.path, bucket: maxPixel)] = decoded
        }
        return decoded
    }

    /// The effective image for this pass. Local: sync fast path. Remote:
    /// cache-first, then the retry-task image, then the STATIC hold while
    /// this url's own art still resolves.
    private var shownImage: UIImage? {
        guard let url else { return nil }
        if url.isFileURL { return loadedImage ?? image }
        if let cached = ArtworkCache.shared.image(for: url) { return cached }
        if let remoteImage { return remoteImage }
        // The hold: an image another pass/identity showed for a DIFFERENT
        // url (a skip), or for this url before an identity rebuild (never
        // a live miss for the same url — those arrive via remoteImage).
        if let held = Self.lastShownFor(url) { return held }
        return nil
    }

    var body: some View {
        Group {
            if let shown = shownImage {
                Image(uiImage: shown)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                // Remote misses load through the retry task below (shared,
                // de-duplicated cache). An AsyncImage here fetched every cover
                // a second time, per view.
                placeholder
            }
        }
        .frame(width: size, height: size)
        .clipShape(circular ? AnyShape(Circle()) : AnyShape(RoundedRectangle(cornerRadius: radius)))
        .overlay(artworkHairline)
        // HOLD WIRING: record what rendered THIS pass (under the CURRENT
        // url), so a future url switch holds it. Local file path included.
        .onChange(of: url) { oldURL, newURL in
            guard let newURL else {
                if let oldURL { Self.holdLastShown.removeValue(forKey: oldURL) }
                return
            }
            // Seed the hold for the incoming URL from whatever this
            // identity currently shows (old-identity @State is still alive
            // here; body switches next pass). Covers state, both caches,
            // and the previous hold — whichever actually rendered.
            if let img = loadedImage ?? remoteImage {
                Self.holdLastShown[newURL] = img
            } else if let oldURL,
                      let img = ArtworkCache.shared.image(for: oldURL)
                      ?? Self.cachedFileImage(oldURL, maxPixel: CGFloat(ArtworkCache.pixels(for: size)))
                      ?? Self.lastShownFor(oldURL) {
                Self.holdLastShown[newURL] = img
            }
        }
        .onChange(of: loadedImage) { _, img in
            if let img, let url { Self.holdLastShown[url] = img }
        }
        .onChange(of: remoteImage) { _, img in
            if let img, let url { Self.holdLastShown[url] = img }
        }
        // First-scan case: the cover file may be written a moment after this
        // row first renders (a growing scan). Re-check so the art appears as
        // soon as it exists rather than leaving the placeholder.
        // Keyed on the size bucket too: a tile that grows (grid 4 -> 2 columns,
        // rotation) re-decodes sharp instead of upscaling the small bitmap
        // (review PR #8).
        .task(id: "\(url?.absoluteString ?? "")|\(ArtworkCache.pixels(for: size))") {
            guard let url, url.isFileURL else { return }
            if let hit = Self.cachedFileImage(url, maxPixel: CGFloat(ArtworkCache.pixels(for: size))) {
                loadedImage = hit
                return
            }
            // Decode off the main thread, then publish. No polling loop: a
            // cover that lands late (a growing scan writes it moments after
            // the row appears) re-runs this task because the view is rebuilt
            // when the library publishes, and the retry below covers the
            // window in between.
            let maxPixel = max(64, ArtworkCache.pixels(for: size))
            let decoded = await Self.decodeFile(url, maxPixel: maxPixel)
            guard !Task.isCancelled else { return }
            if let decoded {
                loadedImage = decoded
                return
            }
            // Not on disk yet: retry briefly, exactly as the old poll did.
            for _ in 0..<30 {
                try? await Task.sleep(nanoseconds: 200_000_000)
                if Task.isCancelled { return }
                if let img = await Self.resolvedFileImage(url, maxPixel: CGFloat(maxPixel)) {
                    loadedImage = img
                    return
                }
            }
        }
        // Remote retry: AsyncImage never retries, so one failed fetch
        // meant a permanently empty frame (the "art sometimes doesn't
        // load" bug, everywhere incl. the bar). Four attempts with
        // backoff fill the shared cache; a hit sets state to redraw.
        // Size-aware: a smaller cached rendering does NOT stand the task
        // down — a 48 pt row's 144 px bitmap must not pin the 254 pt
        // header to an upscale (the "blurry until you move" bug: the move
        // only upgraded it via a later prefetch overwrite).
        .task(id: url) {
            guard let url, !url.isFileURL else { return }
            let need = ArtworkCache.pixels(for: size)
            // NO clearing of remoteImage/hold on URL change: body already
            // switched to hold the previous art; the clearing WAS the
            // desync. both are maintained by the onChange hooks above.
            if ArtworkCache.shared.isCached(url, minPixels: need) { return }
            for attempt in 0..<4 {
                if attempt > 0 {
                    try? await Task.sleep(nanoseconds: UInt64(500_000_000 * attempt))
                }
                await ArtworkCache.shared.remember(url, pixels: need)
                if let img = ArtworkCache.shared.image(for: url) {
                    remoteImage = img
                    return
                }
            }
        }
        // Remount per URL: `loadedImage` otherwise survives song switches and
        // takes precedence over the new cover (the "stale art on skip" bug).
        // The HOLD state is STATIC and survives exactly this remount.
        .id(url)
    }

    /// Inside 1 px hairline matching the Search genre grid: rounded-rect or
    /// circular to follow the clip.
    @ViewBuilder
    private var artworkHairline: some View {
        if circular {
            Circle()
                .stroke(.white.opacity(0.1), lineWidth: 1.0 / 3.0)
                .padding(1.0 / 6.0)
        } else {
            RoundedRectangle(cornerRadius: max(0, radius - 1.0 / 6.0))
                .stroke(.white.opacity(0.1), lineWidth: 1.0 / 3.0)
                .padding(1.0 / 6.0)
        }
    }

    private var placeholder: some View {
        Group {
            if circular {
                Circle().fill(Palette.controlBackground)
            } else {
                RoundedRectangle(cornerRadius: radius)
                    .fill(Palette.controlBackground)
            }
        }
        .overlay(Image(systemName: "music.note")
            .font(.system(size: size * 0.3))
            .foregroundStyle(.white.opacity(0.4)))
    }
}

/// Loads a track's cover art into a UIImage (for places that need one — the
/// popup bar item, the Now Playing palette background). File URLs load
/// synchronously; remote catalog URLs fetch over the network. Cached per URL.
@MainActor
enum ArtworkLoader {
    private static var cache: [String: UIImage] = [:]

    static func uiImage(from url: URL?) async -> UIImage? {
        guard let url else { return nil }
        let key = url.absoluteString
        if let cached = cache[key] { return cached }
        var image: UIImage?
        if url.isFileURL {
            // Same resolver the views use (container-proofed + cached) —
            // a raw contentsOfFile here disagreed with every ArtworkView
            // on restored (dead-container) rows.
            image = await ArtworkView.resolvedFileImage(url)
        } else {
            // Bar/palette art had the same one-shot disease as the grid:
            // a single failed fetch blanked the bar for the whole song.
            // Disk first: survives relaunch (shared with the lock-screen store).
            image = await Task.detached(priority: .userInitiated) { () -> UIImage? in
                NowPlayingArtworkStore.cachedCoverData(for: url).flatMap { NowPlayingArtwork.downsample($0, maxPixel: 1400) }
            }.value
            for attempt in 0..<3 where image == nil {
                if attempt > 0 {
                    try? await Task.sleep(nanoseconds: 400_000_000)
                }
                if let (data, _) = try? await URLSession.shared.data(from: url),
                   let decoded = await Task.detached(priority: .userInitiated, operation: {
                       NowPlayingArtwork.downsample(data, maxPixel: 1400)
                   }).value {
                    image = decoded
                    Task.detached(priority: .utility) {
                        NowPlayingArtworkStore.storeCoverData(data, for: url)
                    }
                    break
                }
            }
        }
        if let image { cache[key] = image }
        return image
    }

    /// Popup-bar art: the raw cover baked to a 90px square with the traced
    /// music-bar treatment, because the bar's image view is
    /// framework-rendered and can't take a SwiftUI overlay. Reference is the
    /// trace's 88-unit art (rx16, 1-unit centered white-5% stroke), scaled to
    /// px. If LNPopup's own clip radius eats the baked corners, shrink the
    /// baked radius — device check, one number.
    static func barImage(from url: URL?) async -> UIImage? {
        guard let src = await uiImage(from: url) else { return nil }
        return bakedBar(src: src, key: (url?.absoluteString ?? "") + ".bar90")
    }

    /// Sync bake of an already-decoded image (the fullscreen/grid cache's
    /// copy) into the 90px bar treatment. Lets the bar reuse whatever the
    /// other pipelines decoded when its own load failed.
    static func bakedBar(src: UIImage, key: String) -> UIImage {
        if let cached = cache[key] { return cached }
        let px: CGFloat = 90
        let radius = 16.0 / 88.0 * px
        let line = 1.0 / 88.0 * px
        var format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let baked = UIGraphicsImageRenderer(
            size: CGSize(width: px, height: px), format: format
        ).image { _ in
            let full = CGRect(x: 0, y: 0, width: px, height: px)
            let path = UIBezierPath(
                roundedRect: full.insetBy(dx: line / 2, dy: line / 2),
                cornerRadius: radius
            )
            path.addClip()
            let s = src.size
            guard s.width > 0, s.height > 0 else { return }
            let m = max(px / s.width, px / s.height)
            let w = s.width * m, h = s.height * m
            src.draw(in: CGRect(x: (px - w) / 2, y: (px - h) / 2, width: w, height: h))
            path.lineWidth = line
            UIColor.white.withAlphaComponent(0.05).setStroke()
            path.stroke()
        }
        cache[key] = baked
        return baked
    }

    /// Placeholder glyph used before artwork loads (SF Symbol as an image).
    static var notePlaceholder: UIImage {
        UIImage(systemName: "music.note")?.withTintColor(.white) ?? UIImage()
    }

    /// No-art tile for the popup bar: the same placeholder every other
    /// surface shows (controlBackground tile + 40%-white note), baked to
    /// the bar's 90px treatment — not the bare SF glyph.
    static var barPlaceholder: UIImage {
        let key = ".barPlaceholder90"
        if let cached = cache[key] { return cached }
        let px: CGFloat = 90
        let radius = 16.0 / 88.0 * px
        let line = 1.0 / 88.0 * px
        var format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let baked = UIGraphicsImageRenderer(
            size: CGSize(width: px, height: px), format: format
        ).image { _ in
            let full = CGRect(x: 0, y: 0, width: px, height: px)
            let path = UIBezierPath(
                roundedRect: full.insetBy(dx: line / 2, dy: line / 2),
                cornerRadius: radius
            )
            UIColor(red: CGFloat(0x1C) / 255, green: CGFloat(0x1C) / 255, blue: CGFloat(0x1E) / 255, alpha: 1).setFill()
            path.fill()
            if let glyph = UIImage(systemName: "music.note")?
                .withTintColor(UIColor.white.withAlphaComponent(0.4)) {
                let s = px * 0.3
                glyph.draw(in: CGRect(x: (px - s) / 2, y: (px - s) / 2, width: s, height: s))
            }
            path.lineWidth = line
            UIColor.white.withAlphaComponent(0.05).setStroke()
            path.stroke()
        }
        cache[key] = baked
        return baked
    }
}
