import SwiftUI

enum BoxRowPlace: Sendable {
    case first, middle, last, only

    static func of(_ index: Int, count: Int, more: Bool = false) -> BoxRowPlace {
        let first = index == 0
        let last = index == count - 1 && !more
        switch (first, last) {
        case (true, true): return .only
        case (true, false): return .first
        case (false, true): return .last
        case (false, false): return .middle
        }
    }
}

struct PictureBoxRow: ViewModifier {
    let look: PictureCardLook
    let place: BoxRowPlace
    let trailing: CGFloat

    func body(content: Content) -> some View {
        let card = look.nest
        let top = place == .first || place == .only ? card.container : 0
        let bottom = place == .last || place == .only ? card.container : 0
        content
            .listRowInsets(EdgeInsets(top: card.padding, leading: card.padding, bottom: card.padding, trailing: trailing))
            .listRowBackground(UnevenRoundedRectangle(topLeadingRadius: top, bottomLeadingRadius: bottom,
                                                      bottomTrailingRadius: bottom, topTrailingRadius: top, style: .continuous)
                .fill(Palette.controlBackground))
    }
}

struct PictureCardShape: Shape {
    var side: CGFloat?

    func path(in rect: CGRect) -> Path {
        let art = side ?? rect.width - 2 * Picture.columnPadding(rect.width)
        return RoundedRectangle(cornerRadius: Picture.card(art).container, style: .continuous).path(in: rect)
    }
}

enum PictureCardFill {
    case glass
    case tintedGlass(Color)
    case color(Color)
    case material
    case plain(Color)
}

struct PictureCardBackground: ViewModifier {
    let fill: PictureCardFill
    let shape: PictureCardShape

    func body(content: Content) -> some View {
        switch fill {
        case .glass: content.glassEffect(.regular.interactive(), in: shape)
        case .tintedGlass(let tint): content.glassEffect(.regular.tint(tint).interactive(), in: shape)
        case .color(let color): content.background(shape.fill(color)).clipShape(shape)
        case .material: content.background(.regularMaterial, in: shape)
        case .plain(let color): content.background(color, in: shape)
        }
    }
}

struct PictureCard<Art: View, Content: View>: View {
    let look: PictureCardLook
    var trailing: CGFloat?
    var fill: PictureCardFill = .glass
    @ViewBuilder let art: () -> Art
    @ViewBuilder let content: () -> Content

    var body: some View {
        let pad = look.nest.padding
        HStack(spacing: look.spacing) {
            art()
                .frame(width: look.side, height: look.side)
            content()
        }
        .padding(EdgeInsets(top: pad, leading: pad, bottom: pad, trailing: trailing ?? pad))
        .modifier(PictureCardBackground(fill: fill, shape: PictureCardShape(side: look.side)))
    }
}

struct PictureColumnCard<Content: View>: View {
    let look: PictureCardLook
    var fill: PictureCardFill = .material
    @ViewBuilder let content: () -> Content

    var body: some View {
        PictureColumnInset { content() }
            .modifier(PictureCardBackground(fill: fill, shape: PictureCardShape()))
    }
}

struct PictureColumnInset: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let child = subviews.first else { return .zero }
        let width = proposal.replacingUnspecifiedDimensions().width
        let pad = Picture.columnPadding(width)
        let inner = child.sizeThatFits(ProposedViewSize(width: width - 2 * pad, height: nil))
        return CGSize(width: width, height: inner.height + 2 * pad)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let pad = Picture.columnPadding(bounds.width)
        subviews.first?.place(at: CGPoint(x: bounds.minX + pad, y: bounds.minY + pad),
                              proposal: ProposedViewSize(width: bounds.width - 2 * pad, height: bounds.height - 2 * pad))
    }
}

extension View {
    func pictureBoxRow(_ look: PictureCardLook, _ place: BoxRowPlace, trailing: CGFloat = Design.List.side) -> some View {
        modifier(PictureBoxRow(look: look, place: place, trailing: trailing))
    }
}

struct PictureEdge: View {
    let side: CGFloat
    var fit: PictureFit = .alone

    var body: some View {
        // Every rim is its own live glass pass over whatever moves beneath
        // it; a list of covers sliding by in Low Power Mode is dozens of them
        // a frame on a slowed GPU, and the page stutters. The rim steps aside
        // there and comes back when Low Power Mode is turned off.
        if !LowPowerMode.shared.isOn {
            let corner = Picture.corner(side, fit)
            Color.clear
                .glassEffect(.clear, in: RoundedRectangle(cornerRadius: corner, style: .continuous))
                .mask { PictureRim(corner: corner, width: Design.Shared.pictureGlassRim).fill(style: FillStyle(eoFill: true)) }
                .allowsHitTesting(false)
        }
    }
}

struct PictureRim: Shape {
    let corner: CGFloat
    let width: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = RoundedRectangle(cornerRadius: corner, style: .continuous).path(in: rect)
        let inner = rect.insetBy(dx: width, dy: width)
        if inner.width > 0, inner.height > 0 {
            path.addPath(RoundedRectangle(cornerRadius: max(0, corner - width), style: .continuous).path(in: inner))
        }
        return path
    }
}

extension View {
    func picture(_ side: CGFloat, _ fit: PictureFit = .alone) -> some View {
        picture(width: side, height: side, fit)
    }

    func picture(width: CGFloat, height: CGFloat, _ fit: PictureFit = .alone) -> some View {
        let side = max(width, height)
        return frame(width: width, height: height)
            .clipShape(RoundedRectangle(cornerRadius: Picture.corner(side, fit), style: .continuous))
            .overlay { if fit != .cell { PictureEdge(side: side, fit: fit) } }
    }
}

struct ArtworkView: View {
    let url: URL?
    let size: CGFloat
    var fit: PictureFit = .alone
    var keepsOnDisk: Bool = false

    @State private var loadedImage: UIImage?
    @State private var remoteImage: UIImage?

    private static var loggedArtFailures: Set<String> = []

    nonisolated private static func fileKey(_ url: URL, bucket: Int) -> ImageKey {
        ImageKey(source: .file(url.path), pixels: bucket, variant: .plain)
    }

    nonisolated private static func liveFile(_ url: URL) -> URL? {
        let live = ArtworkStore.rebasedArtworkURL(url) ?? url
        return FileManager.default.fileExists(atPath: live.path) ? live : nil
    }

    private static func fileStillThere(_ url: URL) async -> Bool {
        await Work.background(.userInitiated) { liveFile(url) != nil }
    }

    private static func forgetFile(_ url: URL) {
        ImageStore.shared.remove(.file(url.path))
    }

    static func resolvedFileImage(_ url: URL, maxPixel: CGFloat = 1400) async -> UIImage? {
        let bucket = ArtworkLimits.decodeBucket(Int(maxPixel.rounded(.up)))
        guard await fileStillThere(url) else {
            forgetFile(url)
            if loggedArtFailures.insert(url.path).inserted {
                ArtworkDiary.note("ArtworkView file gone: \(url.lastPathComponent)")
            }
            return nil
        }
        guard !Task.isCancelled else { return nil }
        if let kept = ImageStore.shared.reusable(.file(url.path), .plain, atLeast: bucket)?.image { return kept }
        if let running = ImageStore.shared.running(.file(url.path), .plain, atLeast: bucket),
           let image = await running.value?.image {
            return image
        }
        let found = await ImageStore.shared.load(fileKey(url, bucket: bucket)) {
            guard let live = liveFile(url),
                  let image = ImageStore.decodeFile(atPath: live.path, maxPixel: bucket) else { return nil }
            return ImageResult(ImagePayload(image), from: .decode)
        }
        if let image = found?.image { return image }
        if loggedArtFailures.insert(url.path).inserted {
            let live = ArtworkStore.rebasedArtworkURL(url) ?? url
            ArtworkDiary.note("ArtworkView file miss: \(live.lastPathComponent) stored=\(url.path)")
        }
        return nil
    }

    private var image: UIImage? {
        guard let url, url.isFileURL else { return nil }
        let maxPixel = CGFloat(ArtworkCache.pixels(for: size))
        return Self.cachedFileImage(url, maxPixel: maxPixel)
            ?? Self.largestCachedFileImage(url)
    }

    static let albumHeaderSide: CGFloat = Design.Shared.albumHeaderArtSide

    static func warmFile(_ url: URL, size: CGFloat) {
        guard url.isFileURL else { return }
        let maxPixel = CGFloat(max(64, ArtworkCache.pixels(for: size)))
        guard cachedFileImage(url, maxPixel: maxPixel) == nil else { return }
        Task { _ = await resolvedFileImage(url, maxPixel: maxPixel) }
    }

    static func cachedFileImage(_ url: URL, maxPixel: CGFloat) -> UIImage? {
        ImageStore.shared.reusable(.file(url.path), .plain, atLeast: ArtworkLimits.decodeBucket(Int(maxPixel.rounded(.up))))?.image
    }

    static func largestCachedFileImage(_ url: URL) -> UIImage? {
        ImageStore.shared.largest(.file(url.path), .plain)?.payload.image
    }

    private var shownImage: UIImage? {
        guard let url else { return nil }
        if url.isFileURL { return loadedImage ?? image }
        if let cached = ArtworkCache.shared.image(for: url) { return cached }
        return remoteImage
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
        .picture(size, fit)
        // First-scan case: the cover file may be written a moment after this
        // row first renders (a growing scan). Re-check so the art appears as
        // soon as it exists rather than leaving the placeholder.
        // Keyed on the size bucket too: a tile that grows (grid 4 -> 2 columns,
        // rotation) re-decodes sharp instead of upscaling the small bitmap
        // (review PR #8).
        .task(id: "\(url?.absoluteString ?? "")|\(ArtworkCache.pixels(for: size))") {
            guard let url, url.isFileURL else { return }
            remoteImage = nil
            let maxPixel = max(64, ArtworkCache.pixels(for: size))
            if let hit = Self.cachedFileImage(url, maxPixel: CGFloat(maxPixel)) {
                loadedImage = hit
                guard !(await Self.fileStillThere(url)), !Task.isCancelled else { return }
                Self.forgetFile(url)
                loadedImage = nil
                return
            }
            let decoded = await Self.resolvedFileImage(url, maxPixel: CGFloat(maxPixel))
            guard !Task.isCancelled else { return }
            if let decoded {
                loadedImage = decoded
                return
            }
            loadedImage = nil
            // Not on disk yet: retry briefly, exactly as the old poll did.
            for _ in 0..<30 {
                try? await Task.sleep(nanoseconds: 200_000_000)
                if Task.isCancelled { return }
                let img = await Self.resolvedFileImage(url, maxPixel: CGFloat(maxPixel))
                if Task.isCancelled { return }
                if let img {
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
        .task(id: "\(url?.absoluteString ?? "")|\(ArtworkCache.pixels(for: size))") {
            guard let url, !url.isFileURL else { return }
            loadedImage = nil
            let need = ArtworkCache.pixels(for: size)
            if ArtworkCache.shared.isCached(url, minPixels: need) {
                if remoteImage != nil { remoteImage = ArtworkCache.shared.image(for: url) }
                return
            }
            for attempt in 0..<4 {
                if attempt > 0 {
                    try? await Task.sleep(nanoseconds: UInt64(500_000_000 * attempt))
                }
                await ArtworkCache.shared.remember(url, pixels: need, keepsOnDisk: keepsOnDisk)
                guard !Task.isCancelled else { return }
                if let img = ArtworkCache.shared.image(for: url) {
                    remoteImage = img
                    return
                }
                remoteImage = nil
            }
        }
        .id(url)
    }

    private var placeholder: some View {
        Palette.controlBackground
            .overlay(Image(icon: "music.note")
                .font(.system(size: size * Design.Shared.placeholderNoteShare))
                .foregroundStyle(.white.opacity(0.4)))
    }
}

/// Loads a track's cover art into a UIImage (for places that need one — the
/// popup bar item, the Now Playing palette background). File URLs load
/// synchronously; remote catalog URLs fetch over the network. Cached per URL.
@MainActor
enum ArtworkLoader {
    static func uiImage(from url: URL?) async -> UIImage? {
        guard let url else { return nil }
        if url.isFileURL { return await ArtworkView.resolvedFileImage(url) }
        let key = ArtworkCache.key(url, pixels: 1400)
        for attempt in 0..<3 {
            if attempt > 0 {
                try? await Task.sleep(nanoseconds: 400_000_000)
            }
            let found = await ImageStore.shared.load(key) {
                guard let fetched = await ImageStore.fetchRemote(url, maxPixel: 1400, keepOnDisk: true) else { return nil }
                return ImageResult(ImagePayload(fetched.image), from: fetched.origin)
            }
            if let image = found?.image { return image }
        }
        return nil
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
        let stored = ImageKey(source: .id(key), pixels: 90, variant: .bar)
        if let cached = ImageStore.shared.image(stored) { return cached }
        let px: CGFloat = Design.Shared.artworkBarPixels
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
        ImageStore.shared.put(ImagePayload(baked), for: stored)
        return baked
    }

    /// No-art tile for the popup bar: the same placeholder every other
    /// surface shows (controlBackground tile + 40%-white note), baked to
    /// the bar's 90px treatment — not the bare SF glyph.
    static var barPlaceholder: UIImage {
        let stored = ImageKey(source: .id(".barPlaceholder90"), pixels: 90, variant: .bar)
        if let cached = ImageStore.shared.image(stored) { return cached }
        let px: CGFloat = Design.Shared.artworkBarPixels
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
            if let glyph = UIImage.icon(systemName: "music.note")?
                .withTintColor(UIColor.white.withAlphaComponent(0.4)) {
                let s = px * 0.3
                glyph.draw(in: CGRect(x: (px - s) / 2, y: (px - s) / 2, width: s, height: s))
            }
            path.lineWidth = line
            UIColor.white.withAlphaComponent(0.05).setStroke()
            path.stroke()
        }
        ImageStore.shared.put(ImagePayload(baked), for: stored)
        return baked
    }
}
