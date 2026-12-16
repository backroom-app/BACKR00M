import Accelerate
import AVFoundation
import Combine
import SwiftUI
import TipKit
import UIKit

extension AlbumDetailView {
    // Word-wraps onto new lines (never "..." truncation) — the block
    // grows and the metadata/pills below flow down with it.
    /// The artist line under the title. 19pt, not 13: against today's
    /// reference the SAME string ("Playboi Carti") inks 107.67pt wide there
    /// and 74pt here — 13 x 107.67/74 = 18.9 — and the crop makes it obvious
    /// (our red line sits visibly smaller and 4.3pt lower than the reference's blue).
    /// The frame height is the ink height so the gaps below stay box-exact.
    @ViewBuilder
    func artistsText(light: Bool) -> some View {
        if opensArtistPage && !light {
            artistsLine
                .onTapGesture { tapArtists() }
                .popover(isPresented: $showArtists) {
                    AlbumArtistsPopover(names: ArtistCredits.names(album.artists)) { name in
                        showArtists = false
                        openArtist(name)
                    }
                    .presentationCompactAdaptation(.popover)
                }
                .albumPageDestination(item: $artistPage) { name in
                    switch resolvedTarget(name) {
                    case .online(let id, let name):
                        OnlineArtistView(artist: OnlineArtist(provider: .itunes, artistID: id, name: name,
                                                              artworkURL: nil, subtitle: "Artist"))
                    case .library(let name):
                        ArtistPageView(name: name)
                    case .none:
                        EmptyView()
                    }
                }
        } else {
            artistsLine
        }
    }

    private var artistsLine: some View {
        Text(album.artists)
            // Same string 1:1 ("Playboi Carti"): the reference inks 107.67
            // wide and 18.00 tall, ours measured 104.00 x 17.33 at 19pt ->
            // 19.67, and the frame grows to the reference's own ink height.
            // 19.9 + 0.05 tracking: "Playboi" inked 59.67 where the reference
            // has 60.66 and "Carti" 39.00 where it has 40.33 — the same word
            // in the same font ends 1.33 (4px) short, which reads as drift
            // inside "Carti" because its start already lands on 209.00.
            .font(.system(size: Design.Album.headerArtistFont))
            .tracking(0.05)
            .seeThrough(Palette.rowDots)
            .lineLimit(1)
            .frame(height: Design.Album.headerArtistHeight, alignment: .top)
            .contentShape(Rectangle())
            // Reference: title cap bottom 411.67 -> artist ink top 425.33 =
            // 13.67pt of air. Ours measured 8.67 (owner: "no gap … its
            // missing the 13.33 gap"). +6.34 hands back the title's own
            // upward move, -1.34 lifts the artist ink onto the reference's 425.33.
            .padding(.top, Design.Album.headerArtistTop)
    }

    private func tapArtists() {
        guard !isPlaylist else { return }
        let names = ArtistCredits.names(album.artists)
        if names.count > 1 {
            showArtists = true
        } else if let name = names.first {
            openArtist(name)
        }
    }

    private func resolvedTarget(_ name: String) -> AlbumArtistTarget {
        artistTarget?(name) ?? .library(name)
    }

    private func openArtist(_ name: String) {
        if case .none = resolvedTarget(name) { return }
        artistPage = name
    }
}
