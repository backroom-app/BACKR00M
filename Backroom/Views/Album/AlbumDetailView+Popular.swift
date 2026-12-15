import Accelerate
import AVFoundation
import Combine
import SwiftUI
import TipKit
import UIKit

extension AlbumDetailView {
    /// Catalog popular block (trace 0175): dots on BOTH sides, no
    /// numbers, single-line titles on a 52pt pitch. Real rows when the
    /// owner passes songs; NOTHING when there are none — the three gray
    /// shell rows used to sit on top of the real tracklist and read as a
    /// broken list (the album's own first rows must start the list).
    @ViewBuilder
    var popularBlock: some View {
        if let songs = popularSongs, !songs.isEmpty {
            let shown = shownByID(songs)
            VStack(spacing: 0) {
                ForEach(songs, id: \.id) { song in
                    popularRow(for: song, shown: song.sourceID.flatMap { shown[$0] })
                }
            }
        }
    }

    private func popularRow(for song: Song, shown: SongShown?) -> some View {
        VStack(spacing: 0) {
            ZStack(alignment: .trailing) {
                Button {
                    if let backendIndex = song.backendIndex {
                        onSelectSong?(backendIndex)
                    }
                } label: {
                    HStack(spacing: 0) {
                        Image(icon: "ellipsis")
                            .font(.system(size: Design.TextSize.callout, weight: .medium))
                            .seeThrough(Palette.rowDots)
                            .frame(width: Design.Control.tap, height: Design.Control.tap)
                        HStack(spacing: Design.Space.s) {
                            Text(song.pending ? "" : song.title)
                                .font(.system(size: Design.TextSize.callout))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                            if let shown, shown.rating != .plain { ExplicitBadge.song(shown: shown) }
                        }
                        Spacer(minLength: 8)
                    }
                    .padding(.leading, Design.Space.m)
                    .padding(.top, Design.Album.relatedRowTop)
                    .padding(.bottom, Design.Space.xl)
                }
                .buttonStyle(.plain)
                .contentShape(Rectangle())
                .contextMenu {
                    if !song.pending {
                        LazyMenuItems { rowActions(for: song) }
                    }
                }
                HStack(spacing: 0) {
                    RowDownloadAccessory(song: song, shown: shown, tracked: tracksDownload(song), marksFavorite: marksFavorites)
                    dotsMenu(for: song)
                }
            }
            Rectangle()
                .fill(AlbumRowRule.color)
                .frame(height: Design.Line.hairline)
        }
    }
}
