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
            guard let path, let url = CreateService.shared.avatarURL(path) else {
                image = nil
                return
            }
            let pixels = ArtworkCache.pixels(for: side)
            if !ArtworkCache.shared.isCached(url, minPixels: pixels) {
                await ArtworkCache.shared.remember(url, pixels: pixels, keepsOnDisk: true)
            }
            guard !Task.isCancelled else { return }
            image = ArtworkCache.shared.image(for: url)
        }
    }
}
