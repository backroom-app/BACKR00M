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
enum Backd00rItem {
    static let favorite = MCUI.NowPlayingLookupID(id: .external("favorite"))
    static let contextMenu = MCUI.NowPlayingLookupID(id: .internal("ContextMenuButton"))
    static let lyricsButton = MCUI.NowPlayingLookupID(id: .external("lyrics"))
    static let queueButton = MCUI.NowPlayingLookupID(id: .external("queue"))
    static let lyrics = MCUI.NPVM.NowPlayingHostedContentID(id: "lyrics")
    static let queue = MCUI.NPVM.NowPlayingHostedContentID.queue
}

typealias Backd00rToggle = MCUI.NowPlayingHostedContentToggleButton<MCUI._NowPlayingHostedContentToggleButtonTitleIconContent<Image>>

@MainActor enum Backd00rToggles {
    static let lyrics = Backd00rToggle(.lookup(Backd00rItem.lyricsButton), presenting: Backd00rItem.lyrics, title: "Lyrics") {
        Image(systemName: "quote.bubble")
    }
    static let queue = Backd00rToggle(.lookup(Backd00rItem.queueButton), presenting: Backd00rItem.queue, title: "Queue") {
        Image(systemName: "list.bullet")
    }
}

struct Backd00rLookup: MCUI.ViewLookup {
    let player: PlaybackCoordinator
    let hostedContent: MCUI.NPVM.HostedContent
    let ids: [MCUI.NowPlayingLookupID]

    var storage: EmptyView { EmptyView() }

    func view(atIndex index: Int) -> Backd00rLookupView {
        Backd00rLookupView(player: player, hostedContent: hostedContent, id: ids[index])
    }
}

struct Backd00rLookupView: View {
    let player: PlaybackCoordinator
    let hostedContent: MCUI.NPVM.HostedContent
    let id: MCUI.NowPlayingLookupID

    var body: some View {
        switch id {
        case Backd00rItem.favorite:
            Backd00rFavoriteButton(player: player)
        case Backd00rItem.contextMenu:
            Backd00rContextMenuButton(player: player)
        case Backd00rItem.lyricsButton:
            Backd00rToggles.lyrics.content
                #if DEBUG
                .modifier(Backd00rSelectLog(hostedContent: hostedContent, button: "lyrics"))
                #endif
        case Backd00rItem.queueButton:
            Backd00rToggles.queue.content
                #if DEBUG
                .modifier(Backd00rSelectLog(hostedContent: hostedContent, button: "queue"))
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
struct Backd00rSelectLog: ViewModifier {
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

struct Backd00rFavoriteButton: View {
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

struct Backd00rContextMenuButton: View {
    @ObservedObject var player: PlaybackCoordinator
    @ObservedObject private var favorites = FavoritesStore.shared
    @State private var anchor = Backd00rAnchor()

    var body: some View {
        let track = player.currentTrack
        DotMenuButton(
            favorited: track.map { favorites.isFavorite(songID: $0.id) } ?? false,
            enabled: track != nil,
            onToggleFavorite: {
                if let track { favorites.toggle(track) }
            },
            onAddToPlaylist: {
                if let track { Backd00rPresenter.addToPlaylist(track, from: anchor.view) }
            },
            onTrackInfo: {
                if let track { Backd00rPresenter.trackInfo(track, from: anchor.view) }
            },
            plain: true,
            track: track,
            navRows: { TrackNavMenuRows.rows(for: player.currentTrack, albumSymbol: "music.note.square") }
        )
        .frame(width: AccessoryCircle.diameter, height: AccessoryCircle.diameter)
        .background(Backd00rAnchorView(anchor: anchor))
    }
}

@MainActor final class Backd00rAnchor {
    weak var view: UIView?
}

struct Backd00rAnchorView: UIViewRepresentable {
    let anchor: Backd00rAnchor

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

struct Backd00rSheetHost<Content: View>: View {
    let content: Content
    let close: () -> Void
    @State private var presented = true

    var body: some View {
        Color.clear
            .sheet(isPresented: $presented, onDismiss: close) { content }
    }
}

@MainActor enum Backd00rPresenter {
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
        let host = UIHostingController(rootView: Backd00rSheetHost(content: content, close: { [weak presenter] in presenter?.dismiss(animated: false) }))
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

@MainActor final class Backd00rMiniPlayerMenu: NSObject, UIContextMenuInteractionDelegate {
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
                onAddToPlaylist: { Backd00rPresenter.addToPlaylist(track, from: anchor) },
                onTrackInfo: { Backd00rPresenter.trackInfo(track, from: anchor) }
            )
            menu.track = track
            menu.navRows = { TrackNavMenuRows.rows(for: track, albumSymbol: "music.note.square") }
            return UIMenu(children: menu.children())
        }
    }
}

struct Backd00rHostedView: View {
    @ObservedObject var player: PlaybackCoordinator
    let hostedContent: MCUI.NPVM.HostedContent
    let content: MCUI.NPVM.NowPlayingHostedContentID

    var body: some View {
        Group {
            if content == Backd00rItem.lyrics {
                LyricsPane(track: player.currentTrack,
                           clock: player.clock,
                           onSeek: { player.seek(to: $0) },
                           onEdges: { _, _ in },
                           onBack: { hostedContent.select(content: Backd00rItem.queue, reason: .explicit, flag: true) })
            } else if content == Backd00rItem.queue {
                UpNextList(onPlayUpNext: { player.playAtQueueIndex(player.queuePosition + 1 + $0) })
            }
        }
        #if DEBUG
        .onAppear { TouchLog.log("mcui hosted view appear content=\(content.id)") }
        #endif
    }
}
#endif
