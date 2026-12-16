import Accelerate
import AVFoundation
import Combine
import SwiftUI
import TipKit
import UIKit

extension AlbumDetailView {
    /// Later discs whose cover differs from the album's: each paints its own
    /// blurred backdrop from its "Disc N" header down. Album view only.
    var discBackdrops: [(disc: Int, url: URL)] {
        guard !isPlaylist else { return [] }
        return AlbumSection.groups(of: songs).dropFirst().compactMap { section in
            guard section.id.hasPrefix("disc-"), let disc = Int(section.id.dropFirst(5)),
                  let url = section.songs.first?.artworkURL, url != album.artworkURL
            else { return nil }
            return (disc, url)
        }
    }

    var songList: some View {
        let sections = AlbumSection.groups(of: songs)
        return List {
            Section {
                header(light: !landed)
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
                        lightMatch.recordList(header: $0)
                    }
                    .onAppear { showListReady() }
            }
                .albumListRow()
                // Every section in this list spaces 0: the default inter-
                // section gap was pushing the first song row ~6.3pt below
                // the reference's divider-to-title-ink distance.
                // -1.67: the song block still measured 1.33-2.00 low against
                // a fresh reference capture (titles 619.33/669.67/732.33 against
                // 618.00/668.00/730.67), and the section's own spacing and the
                // header's negative pad both clamp before they reach it. This
                // is the header section's spacing, a different knob.
                .listSectionSpacing(-Design.Album.songDuplicateSpacing)

            // Catalog popular block (trace 0175: dots both sides, no
            // numbers): real rows when the owner passes them, and no
            // section at all when there are none. Album mode only —
            // playlists differ.
            if !isPlaylist, let popular = popularSongs, !popular.isEmpty {
                Section {
                    popularBlock
                }
                .albumListRow()
            }

            // Song sections per the reference app's rules (see AlbumSection.groups(of:)):
            // one headerless list when the files carry at most "Disc 1",
            // "Disc N" headers only for 2+ distinct real disc tags, and an
            // "Unsorted" section always LAST when unnumbered songs exist
            // (an all-unnumbered album stays one flat list). Rows render
            // from the `songs` state, so a confirmed delete re-sections the
            // remaining rows immediately.
            ForEach(sections) { section in
                songSection(section, isFirstSection: section.id == sections.first?.id, isLastSection: section.id == sections.last?.id)
            }

            // Catalog-style bottom rails (trace 0177-0179): Other Versions
            // then More By. Backed by the library for local albums;
            // hidden when the owner supplies no destination.
            if landed, relatedDestination != nil, !otherVersions.isEmpty {
                Section {
                    relatedRail(title: "Other Versions", albums: otherVersions)
                }
                .albumListRow()
            }
            if landed, let title = moreByTitle, relatedDestination != nil, !moreByAlbums.isEmpty {
                Section {
                    relatedRail(title: title, albums: moreByAlbums)
                }
                .albumListRow()
            }

            Section {
                SongFooter(text: album.footerText)
                .albumListRow()
            }
            .listSectionSpacing(0)
            if let wikiNote {
                Section {
                    AlbumDescription(text: wikiNote)
                        .padding(.horizontal, Design.Page.side)
                        .padding(.top, Design.Album.descriptionTop)
                }
                .albumListRow()
            }
            }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        // Fill the page even when the album has no cover. An art-less album
        // used to lay out narrower than a covered one: its header rule
        // measured 35.00-354.67 against the normal 20.00-369.67 and every
        // row sat 15pt right (004KT). Nothing in the ZStack demanded the
        // full width once the 420pt backdrop art was absent, so the list
        // settled at its content width and centred. The page must never
        // depend on whether a cover exists.
        .frame(maxWidth: .infinity)
        // Art top lands at trace y=115pt (345px). Overlay against the real
        // screenshot: with 24pt the art edge sat at 375px vs the reference's
        // 348px (9pt low, pushing the whole header down), so the gap is 15pt.
        // 8.33 now: the full-page overlay put the art's first lit row on
        // 121.67 against the reference's 115.00 — 6.67 (20 device px) low,
        // with the cover's left/right edges already exact at 68.00/321.67.
        // The title's top pad hands the 6.67 back so nothing below moves.
        .contentMargins(.top, Design.Album.albumScrollContentTop, for: .scrollContent)
        .contentMargins(.bottom, Design.Album.listBottomRoom, for: .scrollContent)
        .ignoresSafeArea(.container, edges: .bottom)
        .task(id: "\(album.title)|\(album.artists)|\(modSettings.animatedCovers)|\(isPlaylist)") { await loadTallCover() }
        .task(id: "\(album.title)|\(album.artists)|\(isPlaylist)") {
            wikiNote = isPlaylist ? nil : await DescriptionLookup.album(title: album.title, artist: album.artists)
        }
        .scrollBounceBehavior(.always, axes: .vertical)
        .scrollEdgeEffectStyle(.soft, for: .top)
    }

    private var ruleRectangle: some View {
        Rectangle()
            .fill(AlbumRowRule.color)
    }

    var fullDivider: some View {
        ruleRectangle
            .frame(height: Design.Line.hairline)
            .padding(.horizontal, Design.Page.side)
    }
}
