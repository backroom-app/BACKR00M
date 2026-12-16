import SwiftUI

struct OtherCoversSheet: View {
    let album: String
    let artist: String
    let year: Int?
    let onPick: (CoverChoice) -> Void

    @State private var choices: [CoverChoice]?

    private var columns: [GridItem] {
        [GridItem(.adaptive(minimum: Design.Album.otherCoverSide), spacing: Design.Album.otherCoverGap)]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Design.Space.l) {
                Text("Other Covers")
                    .font(.title3.weight(.semibold))
                if let choices, choices.isEmpty {
                    note("No other covers found for \(album).")
                } else if let choices {
                    LazyVGrid(columns: columns, spacing: Design.Album.otherCoverGap) {
                        ForEach(choices) { choice in
                            Button { onPick(choice) } label: {
                                ArtworkView(url: choice.thumb, size: Design.Album.otherCoverSide)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(choice.label.isEmpty ? "Cover" : choice.label)
                        }
                    }
                    note("From your cover art module. Tap one to use it for this album.")
                } else {
                    note("Looking for covers…")
                }
            }
            .padding(.horizontal, Design.Space.xxxl)
            .padding(.vertical, Design.Space.xxxl)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .fittedSheetHeights()
        .task { choices = await OtherCovers.find(album: album, artist: artist, year: year) }
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(.subheadline)
            .foregroundStyle(.secondary)
    }
}
