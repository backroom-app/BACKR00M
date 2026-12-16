import Accelerate
import AVFoundation
import Combine
import SwiftUI
import TipKit
import UIKit

extension AlbumDetailView {
    /// Small yellow warning at the row's trailing edge on rows whose song also
    /// exists in another album (see MediaLibrary's duplicate queries). It is
    /// a leading sibling of the 44pt dots zone in `row`'s trailing stack, so
    /// it never shifts the Menu — the dots keep their traced frame (glyph
    /// TAPPING the badge opens the per-copy archive choices directly — one
    /// destructive entry per other album, so the owner picks WHICH album's
    /// copy moves to Archive without going through the dots menu. Geometry
    /// unchanged: the glyph is the Menu's label, so non-duplicate rows still
    /// emit nothing and the dots keep their traced position.
    @ViewBuilder
    func duplicateBadge(for song: Song, live: Bool = true) -> some View {
        if song.isDuplicate {
            rowMenuHost(live: live) {
                if onArchiveSong != nil {
                    Button(role: .destructive) {
                        archiveRow(song)
                    } label: {
                        Label("Move to Archive from '\(album.title)'",
                              icon: "archivebox")
                            .foregroundStyle(.red)
                    }
                }
                ForEach(duplicateCopies?(song) ?? []) { duplicate in
                    Button(role: .destructive) {
                        onArchiveDuplicate?(duplicate.sourceID)
                    } label: {
                        Label("Move to Archive from '\(duplicate.albumTitle)'",
                              icon: "archivebox")
                            .foregroundStyle(.red)
                    }
                }
            } label: {
                Image(icon: "exclamationmark.triangle.fill")
                    // badge box 330,1206 30x28 -> 10x9.33pt at 12pt (symbolic)
                    .font(.system(size: Design.TextSize.caption))
                    .foregroundStyle(.yellow)
                    // Same 44pt tap zone as the row's dots, which is what the
                    // 12pt glyph alone was never giving: trailing alignment
                    // keeps the triangle's ink exactly where it was (the box
                    // grows leftwards, away from the dots).
                    .frame(width: Design.Control.tap, height: Design.Control.tap, alignment: .trailing)
                    .contentShape(Rectangle())
                    .accessibilityLabel("\(song.title) is also in another album — choose which copy to archive")
            }
        }
    }
}
