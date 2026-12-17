import SwiftUI

struct AvatarImage<Fallback: View>: View {
    let path: String?
    let side: CGFloat
    var fit: PictureFit = .person
    @ViewBuilder let fallback: () -> Fallback
    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .picture(side, fit)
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
    var fit: PictureFit = .person

    var body: some View {
        Rectangle()
            .fill(fill)
            .overlay(Color.black.opacity(InitialLetter.darken))
            .overlay { mark }
            .picture(side, fit)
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
        return await Covers.load(url, pixels: Covers.pixels(points: side), keepsOnDisk: true)?.uiImage
    }
}
