import SwiftUI
import UIKit

enum TrackNavMenuRows {
    @MainActor static func rows(for track: MediaItem?, albumSymbol: String) -> [UIMenuElement] {
        guard let track else { return [] }
        var rows: [UIMenuElement] = []
        if let album = track.albumTitle, !album.isEmpty {
            rows.append(UIAction(title: "Go to Album", subtitle: album,
                                 image: UIImage(systemName: albumSymbol) ?? UIImage(systemName: "square.stack")) { _ in
                Task { LibraryJump.shared.open(await TrackDestination.album(for: track)) }
            })
        }
        rows.append(UIAction(title: "Go to Artist", subtitle: track.artistName,
                             image: UIImage(systemName: "microphone.dynamic.on.stand")
                                ?? UIImage(systemName: "music.mic")) { _ in
            Task { LibraryJump.shared.open(await TrackDestination.artist(for: track)) }
        })
        return rows
    }
}

#if MCUI_LIVE
enum BackroomItem {
    static let favorite = MCUI.NowPlayingLookupID(id: .external("favorite"))
    static let contextMenu = MCUI.NowPlayingLookupID(id: .internal("ContextMenuButton"))
    static let lyricsButton = MCUI.NowPlayingLookupID(id: .external("lyrics"))
    static let queueButton = MCUI.NowPlayingLookupID(id: .external("queue"))
    static let lyrics = MCUI.NPVM.NowPlayingHostedContentID(id: "lyrics")
    static let queue = MCUI.NPVM.NowPlayingHostedContentID.queue
}

struct BackroomLookup: MCUI.ViewLookup {
    let player: PlaybackCoordinator
    let hostedContent: MCUI.NPVM.HostedContent
    let ids: [MCUI.NowPlayingLookupID]

    var storage: EmptyView { EmptyView() }

    func view(atIndex index: Int) -> BackroomLookupView {
        BackroomLookupView(player: player, hostedContent: hostedContent, id: ids[index])
    }
}

struct BackroomLookupView: View {
    let player: PlaybackCoordinator
    let hostedContent: MCUI.NPVM.HostedContent
    let id: MCUI.NowPlayingLookupID

    var body: some View {
        switch id {
        case BackroomItem.favorite:
            BackroomFavoriteButton(player: player)
        case BackroomItem.contextMenu:
            BackroomContextMenuButton(player: player)
        case BackroomItem.lyricsButton:
            BackroomHostedToggle(hostedContent: hostedContent, content: BackroomItem.lyrics, title: "Lyrics", symbol: "quote.bubble")
        case BackroomItem.queueButton:
            BackroomHostedToggle(hostedContent: hostedContent, content: BackroomItem.queue, title: "Queue", symbol: "list.bullet")
        default:
            if case .external(let trackID) = id.id {
                MCUIArtworkTile(player: player, trackID: trackID)
            } else {
                MCUIArtworkTile(player: player, trackID: nil)
            }
        }
    }
}

struct BackroomFavoriteButton: View {
    @ObservedObject var player: PlaybackCoordinator
    @ObservedObject private var favorites = FavoritesStore.shared

    private var favorited: Bool {
        guard let track = player.currentTrack else { return false }
        return favorites.isFavorite(songID: track.id)
    }

    var body: some View {
        Button {
            if let track = player.currentTrack { favorites.toggle(track) }
        } label: {
            Label(FavoriteSymbol.actionTitle(favorited), systemImage: FavoriteSymbol.state(favorited))
        }
        .disabled(player.currentTrack == nil)
    }
}

struct BackroomContextMenuButton: View {
    @ObservedObject var player: PlaybackCoordinator
    @ObservedObject private var favorites = FavoritesStore.shared
    @State private var pendingAdd: PendingPlaylistAdd?

    var body: some View {
        let track = player.currentTrack
        PlayerDotMenuButton(
            track: track,
            favorited: track.map { favorites.isFavorite(songID: $0.id) } ?? false,
            onToggleFavorite: {
                if let track { favorites.toggle(track) }
            },
            onAddToPlaylist: { item in
                pendingAdd = PendingPlaylistAdd(items: [item])
            },
            navRows: { TrackNavMenuRows.rows(for: player.currentTrack, albumSymbol: "music.note.square") }
        )
        .sheet(item: $pendingAdd) { add in
            AddToPlaylistSheet(items: add.items)
        }
    }
}

struct BackroomHostedToggle: View {
    let hostedContent: MCUI.NPVM.HostedContent
    let content: MCUI.NPVM.NowPlayingHostedContentID
    let title: String
    let symbol: String

    private var isSelected: Bool { hostedContent.selectedContent == content }

    var body: some View {
        Button {
            hostedContent.select(content: isSelected ? nil : content, reason: .explicit, flag: true)
        } label: {
            Label(title, systemImage: isSelected ? symbol + ".circle.fill" : symbol)
        }
        .buttonStyle(.plain)
    }
}

@MainActor final class BackroomMiniPlayerMenu: NSObject, UIContextMenuInteractionDelegate {
    private let player: PlaybackCoordinator

    init(player: PlaybackCoordinator) {
        self.player = player
    }

    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configurationForMenuAtLocation location: CGPoint) -> UIContextMenuConfiguration? {
        guard let track = player.currentTrack else { return nil }
        let anchor = interaction.view
        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { _ in
            let favorites = FavoritesStore.shared
            let menu = DotMenuButton.Coordinator(
                favorited: favorites.isFavorite(songID: track.id),
                onToggleFavorite: { favorites.toggle(track) },
                onAddToPlaylist: { Self.present(UIHostingController(rootView: AddToPlaylistSheet(items: [track])), from: anchor) },
                onTrackInfo: {
                    let info = UIHostingController(rootView: TrackInfoPopoverView(track: track, in: LibraryState.shared.queueSongs))
                    info.modalPresentationStyle = .popover
                    info.popoverPresentationController?.sourceView = anchor
                    Self.present(info, from: anchor)
                }
            )
            menu.track = track
            menu.navRows = { TrackNavMenuRows.rows(for: track, albumSymbol: "music.note.square") }
            return UIMenu(children: menu.children())
        }
    }

    private static func present(_ controller: UIViewController, from view: UIView?) {
        guard var top = view?.window?.rootViewController else { return }
        while let presented = top.presentedViewController { top = presented }
        top.present(controller, animated: true)
    }
}

struct BackroomHostedView: View {
    @ObservedObject var player: PlaybackCoordinator
    let hostedContent: MCUI.NPVM.HostedContent
    let content: MCUI.NPVM.NowPlayingHostedContentID

    var body: some View {
        if content == BackroomItem.lyrics {
            LyricsPane(track: player.currentTrack,
                       clock: player.clock,
                       onSeek: { player.seek(to: $0) },
                       onEdges: { _, _ in },
                       onBack: { hostedContent.select(content: BackroomItem.queue, reason: .explicit, flag: true) })
        }
    }
}
#endif
