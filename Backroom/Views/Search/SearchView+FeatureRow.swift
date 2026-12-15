import LNPopupController
import SwiftUI
import TipKit

extension SearchView {
    /// The explicit badge: a 12 × 12 pt rounded square, radius 2 pt, filled
    /// #8E8E8E with the E knocked out to the background.
    ///
    /// Measured off the trace (36 × 36 px, rx=6, fill 142), then measured again in
    /// our own capture, which is where the offsets come from: our badge was 5 px
    /// right of the trace's with a 25 px gap where the trace has 20, so it came
    /// back 5 px, and its centre sat 0.5 px below the title's ink centre where the
    /// trace's sits 3 px above, so it rose 3.5 px. That landed the gap and the top
    /// edge exactly, and then off by 4 px in absolute x — our "MUSIC" renders 4 px
    /// wider than the trace's, and the badge follows the text, so it takes the 4 px
    /// itself to sit where the trace draws it — plus 1 px up of centre.
    ///
    /// Thirds of a point throughout: the trace is a 3× capture, so at 3× these land
    /// on whole pixels.

    /// The subtitle a search-list album row carries: **the store's own wording for
    /// this list**, `Album · Artist`. That is what its ranked payload sends for
    /// an album — and what the trace draws, "Album · Playboi Carti".
    ///
    /// Deliberately not `OnlineAlbum.subtitle`, whose "Artist · Year · N songs"
    /// is the album *screen's* summary: borrowed into the list it read
    /// "Playboi Carti · 30 songs", 424 px of ink against the trace's 362. The
    /// model keeps its summary; only the list stops using it.
    func albumRowSubtitle(_ album: OnlineAlbum) -> String {
        album.artistName.isEmpty ? "Album" : "Album · \(album.artistName)"
    }

    private static func shownByID(_ songs: [MediaItem]) -> [String: SongShown] {
        Dictionary(LibraryState.shared.shown(songs).map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }

    func chevron() -> some View {
        Image(icon: "chevron.right")
            .font(.system(size: Design.Search.chevronSize, weight: .medium))
            .foregroundStyle(Color(white: 0.50))
            .scaleEffect(y: 39.0 / 37.0)
            .offset(x: 2.0 / 3, y: 0)
    }

    /// The text half of a feature row — 15.0 title + E badge, 12.6 subtitle.
    /// Shared by featureRow and the song row so the two can never drift.
    /// (15.5 → 15.2 → 15.0: trace "MUSIC" 135 px wide, 32 px cap; 13 → 12.6:
    /// 13 × 362/373 = 12.62 against the trace's "Album · Playboi Carti".)
    func featureTexts(title: String, subtitle: String, isExplicit: Bool = false, shown: SongShown? = nil) -> some View {
        VStack(alignment: .leading, spacing: Design.Space.xxs) {
            HStack(spacing: Design.Search.featureTitleGap) {
                Text(title).font(.system(size: Design.TextSize.subheadline)).foregroundStyle(.white).lineLimit(1)
                if let shown {
                    if shown.rating != .plain { ExplicitBadge.list(shown: shown) }
                } else if isExplicit {
                    ExplicitBadge.list()
                }
            }
            Text(subtitle).font(.system(size: Design.Search.featureSubtitleSize)).foregroundStyle(.secondary).lineLimit(1)
        }
    }

    /// A 56 pt feature row — albums, songs, singles, playlists, artists and
    /// music videos all share one row: 168 px artwork on a 76 pt pitch.
    /// Albums keep exactly this (correct, untouched); songs were on a smaller
    /// row before and now match the artist size. `isArtist` gives
    /// artist rows the reference app's circle crop.
    func featureRow<Trailing: View>(artworkURL: URL?,
                                            title: String,
                                            subtitle: String,
                                            isExplicit: Bool = false,
                                            songID: String? = nil,
                                            shown: SongShown? = nil,
                                            isArtist: Bool = false,
                                            zoomID: String? = nil,
                                            @ViewBuilder trailing: () -> Trailing) -> some View {
        HStack(spacing: Design.Space.l) {
            if isArtist {
                ArtistPhotoView(name: title, size: 56, known: artworkURL)
            } else {
                ArtworkView(url: artworkURL, size: 56)
                    .albumZoomAnchor(id: zoomID ?? "", in: zoomID == nil ? nil : zoomGrid, side: 56)
                    .songLoading(songID)
            }
            featureTexts(title: title, subtitle: subtitle, isExplicit: isExplicit, shown: shown)
            Spacer(minLength: 8)
            trailing()
        }
        // The trace's rows are 228 px apart with 168 px artwork: 56 pt of art on
        // a 76 pt pitch, i.e. 20 pt of clear space between rows. Without this
        // the rows sat edge to edge on the rows' own 56 pt.
        // The trace's row dividers span the full width from the 20 pt inset,
        // not the text-inset default a plain list uses.
        .padding(.vertical, Design.Space.ml)
        .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
        .contentShape(Rectangle())
    }
}
