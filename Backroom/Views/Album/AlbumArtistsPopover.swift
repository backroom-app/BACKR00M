import SwiftUI

struct AlbumArtistsPopover: View {
    let names: [String]
    let onPick: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Design.Album.artistsPopoverRowGap) {
                ForEach(names, id: \.self) { name in
                    Button { onPick(name) } label: {
                        HStack(spacing: Design.Space.l) {
                            ArtistPhotoView(name: name, size: 44)
                            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                                Text(name).font(.subheadline.weight(.semibold)).lineLimit(1)
                                Text("Artist").font(.footnote).foregroundStyle(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(Design.Space.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(width: Design.Album.popoverWidth)
        .frame(maxHeight: Design.Album.popoverMaxHeight)
        .foregroundStyle(.white)
        .tracking(0)
        .arrowPopoverStyle(padding: 0)
    }
}
