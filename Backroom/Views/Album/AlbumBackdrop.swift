import Accelerate
import SwiftUI
import UIKit

/// A later disc's blurred cover, shown from its header's screen `top` down to
/// the bottom of the page, fading in over a short band so the switch from the
/// disc above is seamless. Hidden until the header has been seen.
struct DiscBackdropLayer: View {
    let url: URL
    let disc: Int
    let tops: DiscBackdropTops
    private static let fade: CGFloat = 120

    var body: some View {
        let top = tops.tops[disc]
        AlbumBackdrop(url: url)
            .ignoresSafeArea()
            .mask {
                GeometryReader { geo in
                    let h = max(geo.size.height, 1)
                    let start = min(max((top ?? .infinity) - geo.frame(in: .global).minY - Self.fade / 2,
                                        -2 * Self.fade), h + Self.fade)
                    LinearGradient(colors: [.clear, .black],
                                   startPoint: UnitPoint(x: 0.5, y: start / h),
                                   endPoint: UnitPoint(x: 0.5, y: (start + Self.fade) / h))
                }
                .ignoresSafeArea()
            }
            .allowsHitTesting(false)
    }
}

@MainActor @Observable
final class DiscBackdropTops {
    var tops: [Int: CGFloat] = [:]
}

struct AlbumBackdrop: UIViewRepresentable {
    let url: URL?

    func makeUIView(context: Context) -> UIView {
        let container = UIView()
        container.isUserInteractionEnabled = false
        let hosted = configuration(context).makeContentView()
        hosted.frame = container.bounds
        hosted.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        container.addSubview(hosted)
        context.coordinator.url = url
        return container
    }

    func updateUIView(_ container: UIView, context: Context) {
        guard context.coordinator.url != url else { return }
        context.coordinator.url = url
        (container.subviews.first as? UIContentView)?.configuration = configuration(context)
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator {
        var url: URL?
    }

    private func configuration(_ context: Context) -> UIHostingConfiguration<some View, EmptyView> {
        UIHostingConfiguration {
            AlbumBackdropContent(url: url)
                .ignoresSafeArea()
                .environment(\.colorScheme, context.environment.colorScheme)
        }
        .margins(.all, 0)
    }
}

private struct AlbumBackdropContent: View {
    let url: URL?
    @State private var blurred: UIImage?

    init(url: URL?) {
        self.url = url
        _blurred = State(initialValue: AlbumBackdropBlur.cached(url))
    }

    var body: some View {
        ZStack {
            Color(hex: 0x323232)
            Color.clear
                .frame(width: Design.Album.backdropCanvasSide, height: Design.Album.backdropCanvasSide)
                .overlay {
                    if let blurred {
                        Image(uiImage: blurred)
                            .resizable()
                            .frame(width: 420 * AlbumBackdropBlur.canvasScale, height: 420 * AlbumBackdropBlur.canvasScale)
                            .transition(.opacity)
                    }
                }
                .saturation(2.2)
                .colorMultiply(Palette.albumArtworkMultiplier)
                .scaleEffect(2.6)
                .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                .clipped()
            LinearGradient(stops: [
                .init(color: .black.opacity(0.00), location: 0),
                .init(color: .black.opacity(0.10), location: 0.55),
                .init(color: .black.opacity(0.20), location: 1.0)
            ], startPoint: .top, endPoint: .bottom)
        }
        .task(id: url) {
            if let hit = AlbumBackdropBlur.cached(url) {
                blurred = hit
                noteAlbumDraw("backdrop at open")
                return
            }
            guard let url else {
                blurred = nil
                return
            }
            let image = await AlbumBackdropBlur.load(url)
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.25)) { blurred = image }
            noteAlbumDraw("backdrop ready")
        }
    }
}

@MainActor
enum AlbumBackdropBlur {
    nonisolated private static let content = 64
    nonisolated private static let margin = 32
    nonisolated private static let sigma = 70.0 * Double(content) / 420.0
    static let canvasScale = CGFloat(content + 2 * margin) / CGFloat(content)

    private struct Bitmap: @unchecked Sendable {
        let image: CGImage?
    }

    private static func key(_ url: URL) -> ImageKey {
        ImageKey(source: ImageSource(url), pixels: content + 2 * margin, variant: .blurredBackdrop)
    }

    private static func shownTile(_ url: URL) -> Bitmap {
        let shown = url.isFileURL ? ArtworkView.largestCachedFileImage(url) : ArtworkCache.shared.image(for: url)
        return Bitmap(image: shown?.cgImage)
    }

    static func cached(_ url: URL?) -> UIImage? {
        guard let url else { return nil }
        return ImageStore.shared.image(key(url))
    }

    static func prepare(_ url: URL?) {
        guard let url, cached(url) == nil, !ImageStore.shared.isLoading(key(url)) else { return }
        let tile = shownTile(url)
        ImageStore.shared.start(key(url)) { await render(url, tile: tile) }
    }

    static func load(_ url: URL) async -> UIImage? {
        if let hit = cached(url) { return hit }
        let tile = shownTile(url)
        return await ImageStore.shared.load(key(url)) { await render(url, tile: tile) }?.image
    }

    nonisolated private static func render(_ url: URL, tile: Bitmap) async -> ImageResult? {
        var source = tile.image
        if source == nil {
            if url.isFileURL {
                source = await ArtworkView.resolvedFileImage(url, maxPixel: CGFloat(content * 2))?.cgImage
            } else {
                await ArtworkCache.shared.remember(url, pixels: content * 2)
                source = await ArtworkCache.shared.image(for: url)?.cgImage
            }
        }
        guard let blurred = blur(source) else { return nil }
        return ImageResult(ImagePayload(UIImage(cgImage: blurred)), from: .decode)
    }

    nonisolated private static func blur(_ cgImage: CGImage?) -> CGImage? {
        guard let cgImage else { return nil }
        let side = content + 2 * margin
        let rowBytes = side * 4
        guard let context = CGContext(data: nil, width: side, height: side, bitsPerComponent: 8,
                                      bytesPerRow: rowBytes, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue
                                          | CGBitmapInfo.byteOrder32Little.rawValue),
              let pixels = context.data else { return nil }
        context.interpolationQuality = .medium
        context.draw(cgImage, in: CGRect(x: margin, y: margin, width: content, height: content))
        let passes = 4
        var box = Int((12 * sigma * sigma / Double(passes) + 1).squareRoot().rounded())
        if box.isMultiple(of: 2) { box += 1 }
        let scratch = UnsafeMutableRawPointer.allocate(byteCount: rowBytes * side, alignment: 16)
        defer { scratch.deallocate() }
        var front = vImage_Buffer(data: pixels, height: vImagePixelCount(side),
                                  width: vImagePixelCount(side), rowBytes: rowBytes)
        var back = vImage_Buffer(data: scratch, height: vImagePixelCount(side),
                                 width: vImagePixelCount(side), rowBytes: rowBytes)
        var clear: [UInt8] = [0, 0, 0, 0]
        for pass in 0..<passes {
            let error = pass.isMultiple(of: 2)
                ? vImageBoxConvolve_ARGB8888(&front, &back, nil, 0, 0, UInt32(box), UInt32(box),
                                             &clear, vImage_Flags(kvImageBackgroundColorFill))
                : vImageBoxConvolve_ARGB8888(&back, &front, nil, 0, 0, UInt32(box), UInt32(box),
                                             &clear, vImage_Flags(kvImageBackgroundColorFill))
            guard error == kvImageNoError else { return nil }
        }
        return context.makeImage()
    }
}
