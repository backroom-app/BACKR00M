import SwiftUI

struct AvatarImage<Fallback: View>: View {
    let path: String?
    let side: CGFloat
    @ViewBuilder let fallback: () -> Fallback
    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: side, height: side)
                    .clipShape(Circle())
                    .circleArtworkOutline()
            } else {
                fallback()
            }
        }
        .task(id: path) {
            let loaded = await AvatarPicture.load(path, side: side)
            guard !Task.isCancelled else { return }
            image = loaded
        }
    }
}

struct InitialCircle<Fill: ShapeStyle>: View {
    let name: String
    let fill: Fill
    let side: CGFloat

    var body: some View {
        Circle()
            .fill(fill)
            .frame(width: side, height: side)
            .overlay {
                Text(InitialLetter.of(name))
                    .font(.largeTitle.weight(.semibold))
                    .dynamicTypeSize(.large)
                    .foregroundStyle(.white)
                    .fixedSize()
                    .scaleEffect(InitialLetter.size(for: side) / Design.TextSize.largeTitle)
            }
    }
}

@MainActor
enum AvatarPicture {
    static func load(_ path: String?, side: CGFloat) async -> UIImage? {
        guard let path, let url = CreateService.shared.avatarURL(path) else { return nil }
        let pixels = ArtworkCache.pixels(for: side)
        if !ArtworkCache.shared.isCached(url, minPixels: pixels) {
            await ArtworkCache.shared.remember(url, pixels: pixels, keepsOnDisk: true)
        }
        return ArtworkCache.shared.image(for: url)
    }
}
