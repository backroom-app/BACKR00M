import Accelerate
import AVFoundation
import Combine
import SwiftUI
import TipKit
import UIKit

extension AlbumDetailView {
    func row(for song: Song, shown: SongShown?, dividerStyle: SongRow.DividerStyle, isActive: Bool = false,
                     showSwipeTip: Bool = false, recordsFirstRow: Bool = false) -> some View {
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        defer { AlbumDrawClock.addRow(since: started) }
        #endif
        return ZStack(alignment: Alignment(horizontal: .trailing, vertical: .center)) {
            Button {
                if let backendIndex = song.backendIndex {
                    onSelectSong?(backendIndex)
                }
            } label: {
                SongRow(song: song, shown: shown, dividerStyle: dividerStyle,
                        isActive: isActive, isPlaying: activeIsPlaying,
                        trailingReserve: trailingReserve(for: song, shown: shown),
                        showSwipeTip: showSwipeTip)
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: {
                    if recordsFirstRow { lightMatch.recordList(firstRow: $0) }
                }
                // Inside the label: a plain Button only hits what its label DRAWS.
                // The title is a UIKit label (not drawn by SwiftUI) and the gaps are
                // empty, so only the track number played (owner).
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .contentShape(Rectangle())
            // Per-row 3-dot Menu AND long-press carry the same actions
            // (owner: dots restored). The Menu is a top-layer sibling of
            // the row Button — never nested inside it — so the taps that
            // land in its own 44pt zone open the menu while the rest of
            // the row keeps playing.
            .contextMenu {
                if !song.pending {
                    LazyMenuItems { rowActions(for: song) }
                }
            }
            HStack(spacing: 0) {
                // The reference app's offline disc: filled circle, arrow knocked out of
                // it, 12.5pt, left of the dots on the title's line.
                SongVideoSwitchButton(song: song)
                RowDownloadAccessory(song: song, shown: shown, tracked: tracksDownload(song), marksFavorite: marksFavorites)
                // The badge is a TAPPABLE Menu (per-copy archive choices);
                // it still emits nothing on non-duplicate rows, so their
                // layout is untouched.
                duplicateBadge(for: song)
                // Trailing dots, same actions as long-press (shared
                // helper — popular rows use the same menu). The badge
                // (when present) sits leading of it and moves nothing.
                // 0.67 more than the traced 0 / 6.33: the dots measured
                // +1.00/+1.34/+1.33 against the reference's 622.33/672.33/735.00 while
                // the titles in the same rows were only +0.33/+0.67/+0.66 —
                // i.e. the dots sat 0.67 low inside their row, not the block.
                dotsMenu(for: song)
            }
        }
        // NO content offset here any more. It used to carry the last 3.00 of
        // the -5.67 band that `listSectionSpacing` would not give back, but an
        // offset moves the row's DRAWING and not its cell — and the rule is
        // now the list's own separator, drawn at the cell's bottom edge, so
        // the offset moved the text up 3 and left the rules behind (build 49:
        // text exact, rules 652.33/713.33/765.33 against 649.50/710.17/
        // 762.17). The 3.00 lives in the SECTION's spacing instead (see
        // `songSection`), where it moves cell and content together.
        .listRowInsets(EdgeInsets())
        // The rule is the LIST's separator, tinted to the trace's #575656 and
        // inset to the title column: the reference rule runs screen x=51.00-369.67.
        // BOTH guides resolve to a POSITION from the row's LEADING EDGE (which
        // here is the screen edge — the 15pt insets are inside it), not an
        // inset: returning 36 measured 36.00 on device, and `width - 5.33`
        // measured 384.67, i.e. 15pt wide of the reference rule on both sides.
        // So: 51.00 and 369.67 for the indented rule, 0 and 390 for the last
        // row's full bleed.
        .overlay(alignment: .bottom) {
            if dividerStyle == .full { fullDivider }
        }
        .listRowSeparator(dividerStyle == .full ? .hidden : .visible)
        .listRowSeparatorTint(AlbumRowRule.color)
        .alignmentGuide(.listRowSeparatorLeading) { _ in dividerStyle == .full ? 0 : 51 }
        .alignmentGuide(.listRowSeparatorTrailing) { d in
            dividerStyle == .full ? d.width : d.width - 20.33
        }
        .songSwipeActions(add: queueSwipe(for: song), delete: rowsSwipe ? {
            TrackSwipeTip().invalidate(reason: .actionPerformed)
            songPendingDeletion = song
        } : nil)
        // Monochrome row menus (setting-gated). Role-destructive entries
        // keep system red — role wins over tint.
        .plainMenuTint()
    }

    private func queueSwipe(for song: Song) -> SongSwipeAdd? {
        guard !song.pending,
              let item = song.item ?? song.sourceID.flatMap({ FavoritesStore.shared.item(forSourceID: $0) })
        else { return nil }
        return .playAfter { MusicBackend.shared.player.addFromSwipe(SongVideoChoice.shared.queue([item]).items) }
    }

    func trailingReserve(for song: Song, shown: SongShown?) -> CGFloat {
        guard !song.pending else { return 0 }
        var w: CGFloat = 28
        if shown.map({ RowDownloadMark.draws($0.download) }) == true || tracksDownload(song) { w += 26 }
        if shown?.isFavorite == true {
            w += Design.Album.downloadedDisc + Design.Space.s
        }
        if song.isDuplicate { w += 38 }
        if song.videoBackendIndex != nil { w += 40 }
        if song.coverInRow, SongLength.text(TimeInterval(song.durationSeconds)) != nil { w += 38 }
        return w
    }
}
