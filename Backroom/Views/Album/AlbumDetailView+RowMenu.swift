import Accelerate
import AVFoundation
import Combine
import SwiftUI
import TipKit
import UIKit

extension AlbumDetailView {
    // MARK: - song row actions (long-press)

    /// Favorite toggle always; "Add to Playlist…" when an owner wired it up;
    /// duplicate-song entries ("Also in: …" + per-album "Move to Archive")
    /// when the owner supplied the copy map. Sample/preview songs (no
    /// backend id) get a disabled stub.
    @ViewBuilder
    func rowActions(for song: Song) -> some View {
        if let sourceID = song.sourceID {
            let item = FavoritesStore.shared.item(forSourceID: sourceID)
            let isFavorite = item.map { LibraryState.shared.shown($0).isFavorite } ?? false
            Button {
                if let item { LibraryState.shared.apply(.favoriteToggled(item)) }
            } label: {
                Label(FavoriteSymbol.actionTitle(isFavorite),
                      icon: FavoriteSymbol.action(isFavorite))
            }
            .disabled(item == nil)
            if onAddSongToPlaylist != nil {
                Button {
                    onAddSongToPlaylist?(song)
                } label: {
                    Label("Add to Playlist…", icon: "text.badge.plus")
                }
            }
            if onMoveSongToPlaylist != nil {
                Button {
                    onMoveSongToPlaylist?(song)
                } label: {
                    Label("Move to Playlist…", icon: "arrow.right.circle")
                }
            }
            if onDownloadSong != nil {
                Button {
                    onDownloadSong?(song)
                } label: {
                    Label("Download Offline", icon: DownloadMenuSymbol.name)
                }
            }
            if onReportSong != nil {
                Button(role: .destructive) {
                    onReportSong?(song)
                } label: {
                    Label("Report…", icon: "flag")
                }
            }
            if onShowSongInfo != nil {
                Button {
                    onShowSongInfo?(song)
                } label: {
                    Label("Track Info…", icon: "info.circle")
                }
            }
            if let editCart, editCart.reordering, !editCart.moveTargets.isEmpty {
                Menu {
                    ForEach(editCart.moveTargets) { target in
                        Button(target.title, icon: "square.stack") { editCart.onMoveSong(song, target.id) }
                    }
                } label: {
                    Label("Move to Album", icon: "arrow.right.circle")
                }
            }
            let duplicates = duplicateCopies?(song) ?? []
            if !duplicates.isEmpty {
                // Joined once here: an interpolation split across source
                // lines is a syntax error in Swift (the predecessor's kill
                // point — string literals cannot wrap mid-literal).
                let alsoIn = duplicates.map(\.albumTitle)
                    .joined(separator: ", ")
                Section {
                    // Disabled info line: where else this song lives.
                    Button("Also in: \(alsoIn)", icon: "square.on.square") {}
                        .disabled(true)
                    // This row's own copy — same path the swipe confirm uses.
                    Button(role: .destructive) {
                        archiveRow(song)
                    } label: {
                        Label("Move to Archive (from this album)",
                              icon: "archivebox")
                            .foregroundStyle(.red)
                    }
                    // One action per OTHER album's copy: the user picks
                    // which album's file moves to Archive.
                    ForEach(duplicates) { duplicate in
                        Button(role: .destructive) {
                            onArchiveDuplicate?(duplicate.sourceID)
                        } label: {
                            Label("Move to Archive (from \(duplicate.albumTitle))",
                                  icon: "archivebox")
                                .foregroundStyle(.red)
                        }
                    }
                }
            }
        } else {
            // Preview/sample songs have no backend id to favorite.
            Button {} label: { Label(FavoriteSymbol.actionTitle(false), icon: FavoriteSymbol.action(false)) }.disabled(true)
        }
    }

    @ViewBuilder
    func rowMenuHost<Items: View, Glyph: View>(live: Bool,
                                                       @ViewBuilder items: @escaping () -> Items,
                                                       @ViewBuilder label: () -> Glyph) -> some View {
        if live {
            label()
                .overlay {
                    Menu {
                        LazyMenuItems { items() }
                    } label: {
                        Color.clear.contentShape(Rectangle())
                    }
                }
        } else {
            label()
        }
    }

    @ViewBuilder
    func dotsMenu(for song: Song, live: Bool = true) -> some View {
        if !song.pending {
            rowMenuHost(live: live) {
                rowActions(for: song)
            } label: {
                Image(icon: "ellipsis")
                    .font(.system(size: Design.TextSize.callout, weight: .medium))
                    .seeThrough(Palette.rowDots)
                    .frame(width: Design.Control.tap, height: Design.Control.tap)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("More actions for \(song.title)")
            // Reference dots ink ends at 363.00. The row was narrowed by the
            // 15pt section inset, so the inset that lands them there is 12.0
            // (27 put our dots at 348.33, i.e. 14.67 short).
            .padding(.trailing, Design.Space.l)
        }
    }
}
