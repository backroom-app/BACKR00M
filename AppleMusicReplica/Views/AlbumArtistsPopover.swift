import SwiftUI

enum AlbumArtistNames {
    static func split(_ credit: String) -> [String] {
        var names: [String] = []
        var rest = credit.trimmingCharacters(in: .whitespacesAndNewlines)
        while !rest.isEmpty {
            let head = ArtistCredits.primary(rest)
            names.append(head)
            if head == rest { break }
            rest = String(rest.dropFirst(head.count + 2))
        }
        return names
    }
}

struct AlbumArtistsPopover: View {
    let names: [String]
    let onPick: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(names, id: \.self) { name in
                    Button { onPick(name) } label: {
                        HStack(spacing: 12) {
                            ArtworkView(url: artwork(for: name), size: 44, circular: true)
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

    private func artwork(for artist: String) -> URL? {
        LocalSearchIndex.shared.songs.first { $0.libraryArtist == artist }?.artworkURL
    }
}
