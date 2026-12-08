import SwiftUI

struct AlbumArtistsPopover: View {
    let names: [String]
    let onPick: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(names, id: \.self) { name in
                    Button { onPick(name) } label: {
                        HStack(spacing: 12) {
                            ArtistPhotoView(name: name, size: 44)
                            VStack(alignment: .leading, spacing: 2) {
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
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(width: 300)
        .frame(maxHeight: 360)
        .foregroundStyle(.white)
        .tracking(0)
        .arrowPopoverStyle(padding: 0)
    }
}
