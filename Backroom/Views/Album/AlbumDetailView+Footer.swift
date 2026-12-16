import Accelerate
import AVFoundation
import Combine
import SwiftUI
import TipKit
import UIKit

extension AlbumDetailView {
    // MARK: - dividers (3px @3x = 1pt, #2A2A2C 100%)

    /// Editorial description under the action row (catalog pages):
    /// left-aligned paragraph with a MORE toggle past 3 lines. Nil
    /// description = no block at all (local library albums).
    @ViewBuilder
    var descriptionBlock: some View {
        if let description = album.description, !description.isEmpty {
            AlbumDescription(text: description)
                .padding(.top, Design.Album.descriptionTop)
                .padding(.horizontal, Design.Page.side)
        }
    }

    /// One related-album card target: the owner maps it back to a full
    /// album screen (local library lookup).
    struct RelatedAlbum: Identifiable, Hashable {
        let id: String
        let title: String
        let artists: String
        var artworkURL: URL? = nil
    }

    /// Horizontal album rail (art + title + artist cards) with push
    /// navigation supplied by the owner.
    func relatedRail(title: String, albums: [RelatedAlbum]) -> some View {
        VStack(alignment: .leading, spacing: Design.Space.ml) {
            Text(title)
                .font(.system(size: Design.TextSize.title3, weight: .bold))
                .foregroundStyle(.white)
                .padding(.horizontal, Design.Page.side)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: Design.Space.l) {
                    ForEach(albums) { related in
                        AlbumPageLink {
                            relatedDestination?(related)
                        } label: {
                            VStack(alignment: .leading, spacing: Design.Space.xs) {
                                ArtworkView(url: related.artworkURL, size: Design.Album.relatedRailArtSide)
                                    .animatedCover(album: related.title, artist: related.artists, side: Design.Album.relatedRailArtSide)
                                TileLabel(text: related.title, font: .caption, color: .white)
                                    .frame(width: Design.Album.relatedRailArtSide)
                                TileLabel(text: related.artists, font: .caption, color: Palette.secondaryText)
                                    .frame(width: Design.Album.relatedRailArtSide)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, Design.Page.side)
            }
            .padding(.bottom, Design.Space.m)
        }
        .padding(.top, Design.Album.relatedRailTop)
    }
}
