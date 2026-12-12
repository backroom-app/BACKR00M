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
                    .picture(side, .person)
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

struct InitialPicture<Fill: ShapeStyle>: View {
    let name: String?
    let fill: Fill
    let side: CGFloat

    var body: some View {
        Rectangle()
            .fill(fill)
            .overlay { mark }
            .picture(side, .person)
    }

    @ViewBuilder private var mark: some View {
        let letter = InitialLetter.of(name ?? "")
        Group {
            if letter.isEmpty {
                Image(drawnIcon: "person.fill", pointSize: InitialLetter.size(for: side), weight: .semibold, color: .secondaryLabel)
                    .foregroundStyle(.secondary)
            } else {
                Text(letter).foregroundStyle(.white)
            }
        }
        .font(.system(size: InitialLetter.size(for: side), weight: .semibold))
        .fixedSize()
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
