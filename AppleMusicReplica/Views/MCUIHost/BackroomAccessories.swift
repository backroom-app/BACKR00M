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

typealias BackroomToggle = MCUI.NowPlayingHostedContentToggleButton<MCUI._NowPlayingHostedContentToggleButtonTitleIconContent<Image>>

@MainActor enum BackroomToggles {
    static let lyrics = BackroomToggle(.lookup(BackroomItem.lyricsButton), presenting: BackroomItem.lyrics, title: "Lyrics") {
        Image(systemName: "quote.bubble")
    }
    static let queue = BackroomToggle(.lookup(BackroomItem.queueButton), presenting: BackroomItem.queue, title: "Queue") {
        Image(systemName: "list.bullet")
    }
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
            BackroomToggles.lyrics.content
                #if DEBUG
                .modifier(BackroomSelectLog(hostedContent: hostedContent, button: "lyrics"))
                #endif
        case BackroomItem.queueButton:
            BackroomToggles.queue.content
                #if DEBUG
                .modifier(BackroomSelectLog(hostedContent: hostedContent, button: "queue"))
                #endif
        default:
            if case .external(let trackID) = id.id {
                MCUIArtworkTile(player: player, trackID: trackID)
            } else {
                MCUIArtworkTile(player: player, trackID: nil)
            }
        }
    }
}

#if DEBUG
struct BackroomSelectLog: ViewModifier {
    let hostedContent: MCUI.NPVM.HostedContent
    let button: String

    func body(content: Content) -> some View {
        content
            .onChange(of: hostedContent.selectedContent) { old, new in
                TouchLog.log("mcui hosted select button=\(button) from=\(old?.id ?? "nil") to=\(new?.id ?? "nil") available=\(new.map { hostedContent.contentAvailability[$0] == true } ?? false)")
            }
            .onChange(of: hostedContent.displayedContent) { old, new in
                TouchLog.log("mcui hosted displayed button=\(button) from=\(old?.id ?? "nil") to=\(new?.id ?? "nil")")
            }
    }
}
#endif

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
                .labelStyle(.iconOnly)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .disabled(player.currentTrack == nil)
    }
}

struct BackroomContextMenuButton: View {
    @ObservedObject var player: PlaybackCoordinator
    @ObservedObject private var favorites = FavoritesStore.shared
    @State private var anchor = BackroomAnchor()

    var body: some View {
        let track = player.currentTrack
        DotMenuButton(
            favorited: track.map { favorites.isFavorite(songID: $0.id) } ?? false,
            enabled: track != nil,
            onToggleFavorite: {
                if let track { favorites.toggle(track) }
            },
            onAddToPlaylist: {
                if let track { BackroomPresenter.addToPlaylist(track, from: anchor.view) }
            },
            onTrackInfo: {
                if let track { BackroomPresenter.trackInfo(track, from: anchor.view) }
            },
            plain: true,
            track: track,
            navRows: { TrackNavMenuRows.rows(for: player.currentTrack, albumSymbol: "music.note.square") }
        )
        .frame(width: AccessoryCircle.diameter, height: AccessoryCircle.diameter)
        .background(BackroomAnchorView(anchor: anchor))
    }
}

@MainActor final class BackroomAnchor {
    weak var view: UIView?
}

struct BackroomAnchorView: UIViewRepresentable {
    let anchor: BackroomAnchor

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        anchor.view = view
        return view
    }

    func updateUIView(_ view: UIView, context: Context) {
        anchor.view = view
    }
}

struct BackroomSheetHost<Content: View>: View {
    let content: Content
    let close: () -> Void
    @State private var presented = true

    var body: some View {
        Color.clear
            .sheet(isPresented: $presented, onDismiss: close) { content }
    }
}

@MainActor enum BackroomPresenter {
    @MainActor private final class KeepPopover: NSObject, UIPopoverPresentationControllerDelegate {
        func adaptivePresentationStyle(for controller: UIPresentationController, traitCollection: UITraitCollection) -> UIModalPresentationStyle { .none }
    }
    private static let keepPopover = KeepPopover()

    static func addToPlaylist(_ track: MediaItem, from view: UIView?) {
        presentSheet(AddToPlaylistSheet(items: [track]), from: view)
    }

    static func presentSheet<Content: View>(_ content: Content, from view: UIView?) {
        guard var top = view?.window?.rootViewController else { return }
        while let presented = top.presentedViewController { top = presented }
        let presenter = top
        let host = UIHostingController(rootView: BackroomSheetHost(content: content, close: { [weak presenter] in presenter?.dismiss(animated: false) }))
        host.view.backgroundColor = .clear
        host.modalPresentationStyle = .overFullScreen
        presenter.present(host, animated: false)
    }

    static func trackInfo(_ track: MediaItem, from view: UIView?) {
        let info = UIHostingController(rootView: TrackInfoPopoverView(track: track, in: LibraryState.shared.queueSongs))
        info.sizingOptions = .preferredContentSize
        info.modalPresentationStyle = .popover
        info.popoverPresentationController?.sourceView = view
        info.popoverPresentationController?.delegate = keepPopover
        present(info, from: view)
    }

    static func present(_ controller: UIViewController, from view: UIView?) {
        guard var top = view?.window?.rootViewController else { return }
        while let presented = top.presentedViewController { top = presented }
        top.present(controller, animated: true)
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
                onAddToPlaylist: { BackroomPresenter.addToPlaylist(track, from: anchor) },
                onTrackInfo: { BackroomPresenter.trackInfo(track, from: anchor) }
            )
            menu.track = track
            menu.navRows = { TrackNavMenuRows.rows(for: track, albumSymbol: "music.note.square") }
            return UIMenu(children: menu.children())
        }
    }
}

struct BackroomHostedView: View {
    @ObservedObject var player: PlaybackCoordinator
    let hostedContent: MCUI.NPVM.HostedContent
    let content: MCUI.NPVM.NowPlayingHostedContentID

    var body: some View {
        Group {
            if content == BackroomItem.lyrics {
                LyricsPane(track: player.currentTrack,
                           clock: player.clock,
                           onSeek: { player.seek(to: $0) },
                           onEdges: { _, _ in },
                           onBack: { hostedContent.select(content: BackroomItem.queue, reason: .explicit, flag: true) })
            } else if content == BackroomItem.queue {
                UpNextList(onPlayUpNext: { player.playAtQueueIndex(player.queuePosition + 1 + $0) })
            }
        }
        #if DEBUG
        .onAppear { TouchLog.log("mcui hosted view appear content=\(content.id)") }
        #endif
    }
}
#endif
