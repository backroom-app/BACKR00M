import Accelerate
import AVFoundation
import Combine
import SwiftUI
import TipKit
import UIKit

extension AlbumDetailView {
    // MARK: - sections

    /// One block of the song list (see AlbumSection.groups(of:)): headerless
    /// when flat, "Disc N" / "Unsorted" otherwise. Row dividers stop at the
    /// song-name edge; only the LAST divider of the LAST section stretches
    /// all the way to the left (trace note). Each SongRow carries its own
    /// bottom divider so the 19.67/19.33 gaps are exact.
    func songSection(_ section: AlbumSection, isFirstSection: Bool = false, isLastSection: Bool) -> some View {
        Section {
            if let header = section.header {
                sectionHeader(header)
                    .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { y in
                        guard !isPlaylist, section.id.hasPrefix("disc-"), let disc = Int(section.id.dropFirst(5)), disc > 1,
                              let url = section.songs.first?.artworkURL, url != album.artworkURL else { return }
                        discBackdropTops.tops[disc] = y
                    }
                    .onDisappear {
                        // The list recycles the row once it leaves the screen;
                        // park the edge fully above or below so a fast fling
                        // never leaves it stuck mid-screen.
                        guard let disc = Int(section.id.dropFirst(5)), let y = discBackdropTops.tops[disc] else { return }
                        discBackdropTops.tops[disc] = y < UIScreen.main.bounds.midY ? -.infinity : .infinity
                    }
            }
            // The header's bottom pad delivers the traced gap header box
            // bottom(586.33) -> first song box top(622.67) = 36.33; row
            // cells stay one uniform height (see sectionHeader).
            let shown = shownByID(section.songs)
            ForEach(Array(section.songs.enumerated()), id: \.element.id) { index, song in
                row(for: song,
                    shown: song.sourceID.flatMap { shown[$0] },
                    // Reference separators are inset to the TITLE column,
                    // not full-bleed: measured 51.00-369.67 on device
                    // (ours ran 0.00-389.67). Only the final row of the
                    // final section stretches to the left edge.
                    dividerStyle: isLastSection && index == section.songs.count - 1
                        ? .full : .indented,
                    isActive: song.sourceID != nil && song.sourceID == activeSourceID,
                    showSwipeTip: arrived && isFirstSection && index == 0 && rowsSwipe,
                    recordsFirstRow: isFirstSection && index == 0)
                .albumDrawMark("tracklist", generation: drawGeneration)
            }
            .onMove(perform: onReorderSongs != nil || editCart?.reordering == true
                ? { from, to in performMove(section: section, fromOffsets: from, toOffset: to) }
                : nil)
        }
        // -8.67, not 0: with 0 the plain list still left a 5.67 band between
        // the header's rule (which inks on the reference's 597.50) and the first song
        // row, and the rows' separators want 3.00 more than the old content
        // offset could give them (an offset does not move the cell a list
        // separator is drawn in — see `row(for:)`). Zero does not mean zero
        // here; the negative value hands both bands back and moves cells and
        // content together, so the text stays where build 49 had it.
        .listSectionSpacing(-Design.Album.genreLineMetricsSpacing)
        // Same transparent-row treatment as every other Section here.
        // Without it this one section painted the plain list's own opaque
        // background, so the blurred cover backdrop stopped dead at the
        // first song row and came back below the last one (owner: "the
        // background blur stops when list starts and resumes when list
        // ends"). The header Section had these three all along.
        .albumListRow()
        // A section separator is drawn at the boundary between the album
        // header and this section even though every row here specifies its
        // own: on build 48 it inked a second rule 3.67 under the header's
        // (owner: "the top divider has 2"), carrying this section's row
        // separator geometry. Only the top edge is suppressed; the row
        // separators inside are the traced ones.
        .listSectionSeparator(.hidden, edges: .top)
        .listSectionSeparator(isLastSection ? .hidden : .automatic, edges: .bottom)
    }
    func sectionHeader(_ title: String) -> some View {
        // gap divider(551) -> "Disc 1" box top(574) = 23
        HStack(spacing: Design.Space.m) {
            Text(title)
                .font(.system(size: Design.TextSize.callout, weight: .semibold))
                .frame(height: Design.Album.discHeaderHeight, alignment: .top)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, Design.Page.side)
            // 23 to the trace's Disc ink box, minus the 4.46 line-box slack
            // (asc-cap at 17pt) so the GLYPH ink, not the line box, lands
            // at y=574. The 4/3 the ink reads inside its own box is folded
            // in here and handed back by the bottom pad below.
            .padding(.top, Design.Album.discHeaderTop)
            // The extra gap before a disc's first song lives on the HEADER,
            // not inside the song cell: otherwise that cell is taller than
            // its siblings, so its swipe pill / row background stretches up
            // to just below "Disc N". Keeping every song cell the same
            // height keeps every swipe pill the same height.
            // 16.66 gap + the 4.46 ink slack the Disc glyph gave back above,
            // less the 4/3 folded into the top pad.
            .padding(.bottom, Design.Album.discHeaderBottom)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden) // must be here too, or the SYSTEM
                                       // separator shows under "Disc N"
    }

    /// One song row. The trailing dots Menu is a SIBLING of the row Button
    /// inside a ZStack — NOT an overlay/nest inside it. Nested inside the
    /// Button (the old arrangement), the enclosing Button's press gesture
    /// won every touch inside its full-row content shape and the Menu never
    /// opened; as the top-layer sibling, the Menu takes the taps that land
    /// in its own 44pt zone while the rest of the row keeps playing. On a
    /// duplicate row the yellow warning badge is a leading sibling of the
    /// Menu — itself a Menu (tap = per-copy archive choices) — and neither
    /// moves the dots from their traced 363.33pt edge; non-duplicate rows
    /// are untouched because the badge emits nothing.
    func shownByID(_ rows: [Song]) -> [String: SongShown] {
        let shown = LibraryState.shared.shown(rows.compactMap(\.item))
        return Dictionary(shown.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }

    private func performMove(section: AlbumSection, fromOffsets: IndexSet, toOffset: Int) {
        var block = section.songs
        block.move(fromOffsets: fromOffsets, toOffset: toOffset)
        let blockIDs = Set(section.songs.map(\.id))
        var rest = block.makeIterator()
        songs = songs.map { blockIDs.contains($0.id) ? (rest.next() ?? $0) : $0 }
        let ids = songs.compactMap(\.sourceID)
        if let onReorderSongs {
            onReorderSongs(ids)
        } else if let editCart, editCart.reordering {
            editCart.onReorder(ids)
        }
    }
}
