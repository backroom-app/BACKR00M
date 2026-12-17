import Accelerate
import AVFoundation
import Combine
import SwiftUI
import TipKit
import UIKit

extension AlbumDetailView {
    /// Header … button: nothing when the menu is empty (albums have no
    /// header menu yet), so there is never a dead ellipsis. A helper, not
    /// inline: this pushed the body past the solver limit (same lesson as
    /// the delete alert below).
    @ToolbarContentBuilder
    var headerTrailingMenu: some ToolbarContent {
        // The reference album header pairs share with the ... in ONE pill
        // (traces 0231/0232). Both buttons ride one capsule of glass;
        // each keeps its own 44pt tap zone.
        if wheelDocked {
            dockedWheelItems
        }
        if onShareAlbum != nil || !menuActions.isEmpty
            || (wheelDocked && (deleteAlbumAction != nil || onDownloadAlbum != nil)) {
            ToolbarItemGroup(placement: .topBarTrailing) {
                if let share = onShareAlbum {
                    TopBarButton(systemName: "square.and.arrow.up", label: "Share", action: share)
                }
                if !menuActions.isEmpty || deleteAlbumAction != nil || onDownloadAlbum != nil {
                    TopBarMenu(systemName: "ellipsis", label: "More") {
                        LazyMenuItems { albumMenuContent }
                    }
                    .plainMenuTint()
                }
            }
        }
    }

    // MARK: - album 3-dot menu

    /// The reference app's album menu. The trick for the top row inside a REGULAR
    /// (system) context menu is `ControlGroup`: it lays its buttons out in a
    /// horizontal strip of icon-over-label buttons, which is exactly the
    /// Download / Favorite / Share row. Everything under the divider is a
    /// plain vertical list, and each `Divider()` is one of the reference's four
    /// rules (above Pin Album, above Play Next, above Suggest Less, above
    /// Delete from Library).
    @ViewBuilder
    private var albumMenuContent: some View {
        ControlGroup {
            if onDownloadAlbum != nil, AlbumDownloadSummary.shown(started: downloadPhase, downloadStatuses) == .idle {
                Button {
                    beginAlbumDownload()
                } label: {
                    Label("Download", menuIcon: DownloadMenuSymbol.name)
                }
            }
            let favoriteItems = songs.compactMap(\.sourceID).compactMap { FavoritesStore.shared.item(forSourceID: $0) }
            if !favoriteItems.isEmpty {
                let allFavorite = LibraryState.shared.shown(favoriteItems).allSatisfy(\.isFavorite)
                Button {
                    // One tap marks (or clears) the whole album — the reference
                    // album favorite is the album, not a single row.
                    let target = !allFavorite
                    for item in favoriteItems where LibraryState.shared.shown(item).isFavorite != target {
                        LibraryState.shared.apply(.favorite(item, target), reported: false)
                    }
                } label: {
                    Label(FavoriteSymbol.actionTitle(allFavorite), menuIcon: FavoriteSymbol.action(allFavorite))
                }
            }
            if let share = onShareAlbum {
                Button {
                    share()
                } label: {
                    Label("Share", menuIcon: "square.and.arrow.up")
                }
            }
        }

        Divider()

        if let libraryPin {
            PinMenuItem(pin: libraryPin, spot: .pin)
        }

        // Add to Playlist (and this app's own album actions) from the
        // owner's menu entries; Play Next and Share are placed below/top.
        ForEach(menuActions.filter {
            $0.title != "Play Next"
                && !(($0.title == "Share Album" || $0.title == "Share") && onShareAlbum != nil)
                && !($0.title == "Download Offline" && onDownloadAlbum != nil)
        }) { action in
            Button(role: action.role) {
                action.action()
            } label: {
                if action.role == .destructive {
                    DestructiveMenuLabel(action.title.replacingOccurrences(of: "…", with: ""), menuIcon: action.icon)
                } else {
                    Label(action.title.replacingOccurrences(of: "…", with: ""),
                          menuIcon: action.icon)
                }
            }
        }

        Divider()

        if let next = menuActions.first(where: { $0.title == "Play Next" }) {
            Button {
                next.action()
            } label: {
                Label("Play Next", menuIcon: "text.line.first.and.arrowtriangle.forward")
            }
        }
        if let playAfter = onPlayAfter {
            Button {
                playAfter()
            } label: {
                Label("Play After", menuIcon: "text.line.last.and.arrowtriangle.forward")
            }
        }

        Divider()

        // The reference app's feedback entry: there is no recommendation backend to feed,
        // so it only closes the menu.
        Button {} label: {
            Label("Suggest Less", menuIcon: "hand.thumbsdown")
        }

        if let del = deleteAlbumAction {
            Divider()
            Button(role: .destructive) {
                del.action()
            } label: {
                DeleteFromLibraryLabel()
            }
        }

        if let libraryPin {
            PinMenuItem(pin: libraryPin, spot: .unpin)
        }
    }
}
