import LNPopupController
import SwiftUI
import TipKit

extension SearchView {
    struct LyricHit: Identifiable {
        let track: MediaItem
        let line: String
        var id: String { track.id }
    }

    struct LyricIndex: Sendable {
        let tracks: [MediaItem]
        let search: LyricSearchIndex
    }

    @ViewBuilder
    var lyricSection: some View {
        Section {
            ForEach(lyricHits) { hit in
                Button { press { playLocal(hit.track) } } label: {
                    HStack(spacing: Design.Space.l) {
                        ArtworkView(url: hit.track.artworkURL, size: 56)
                            .songLoading(hit.track.id)
                        VStack(alignment: .leading, spacing: Design.Space.xxs) {
                            Text(kindSubtitle(hit.track.title, artist: hit.track.artistName))
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                            highlighted(hit.line)
                                .lineLimit(2)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, Design.Space.ml)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }
}
