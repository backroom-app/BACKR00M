#if MCUI_LIVE
import SwiftUI
import UIKit

@MainActor final class BackroomController: MCUI.NowPlayingController {
    typealias Lookup = BackroomLookup
    typealias HostedContent = BackroomHostedView

    let player: PlaybackCoordinator
    private let feed: MCUIFeed
    private let miniPlayerMenu: MiniBarMenu

    init(player: PlaybackCoordinator, feed: MCUIFeed) {
        self.player = player
        self.feed = feed
        self.miniPlayerMenu = MiniBarMenu(player: player)
        feed.viewModel.primaryMetadata.showsAccessories = true
        feed.viewModel.contextMenu.isVisible = true
    }

    var viewModel: MCUI.NPVM.NowPlayingViewModel { feed.viewModel }

    var viewProvider: MCUI.ViewProvider<MCUI.NowPlayingLookupID, BackroomLookup> {
        let track = MCUIFrame.track(from: player)
        let artwork = track == nil ? [MCUIFrame.artworkID(for: nil)] : [MCUIFrame.artworkID(for: nil), MCUIFrame.artworkID(for: track)]
        let ids = artwork + [BackroomItem.favorite, BackroomItem.contextMenu, BackroomItem.lyricsButton, BackroomItem.queueButton]
        return MCUI.ViewProvider(ids: ids, lookup: BackroomLookup(player: player, hostedContent: viewModel.hostedContent, ids: ids))
    }

    var hostedContent: MCUI.ContentLookup<MCUI.NPVM.NowPlayingHostedContentID, BackroomHostedView> {
        let player = player
        let hosted = viewModel.hostedContent
        return MCUI.ContentLookup(firstItemID: nil, lookup: { content in
            #if DEBUG
            TouchLog.log("mcui hosted lookup content=\(content.id) displayed=\(hosted.displayedContent?.id ?? "nil")")
            #endif
            return BackroomHostedView(player: player, hostedContent: hosted, content: content)
        })
    }

    var miniPlayerContextInteractionDelegate: UIContextMenuInteractionDelegate? { miniPlayerMenu }

    var footerButtonLayout: MCUI.NowPlayingFooterLayout {
        MCUI.NowPlayingFooterLayout(layout: .single { _ in
            MCUI.NowPlayingLayoutBuilder.Component(values: [
                .group([.lookup(BackroomItem.lyricsButton), .route, .lookup(BackroomItem.queueButton)])
            ])
        })
    }

    var metadataAccessoryLayout: MCUI.NowPlayingMetadataAccessoryLayout {
        typealias ID = MCUI.NowPlayingMetadataAccessoryID
        let square = ID.SizingBehavior(value: .square)
        return MCUI.NowPlayingMetadataAccessoryLayout { _ in
            MCUI.NowPlayingLayoutBuilder.Component(values: [
                .single(ID(lookupID: BackroomItem.favorite, sizingBehavior: square)),
                .single(ID(lookupID: BackroomItem.contextMenu, sizingBehavior: square))
            ])
        }
    }

    var miniPlayerAccessoryLayout: MCUI.NowPlayingMiniPlayerAccessoryLayout {
        typealias ID = MCUI.NowPlayingMiniPlayerAccessoryID
        let none: (EnvironmentValues) -> MCUI.NowPlayingLayoutBuilder.Component<ID> = { _ in .init(values: []) }
        let standard: (EnvironmentValues) -> MCUI.NowPlayingLayoutBuilder.Component<ID> = { _ in
            .init(values: [.group([ID(value: .standard("Center")), ID(value: .standard("Forwards"))])])
        }
        let large: (EnvironmentValues) -> MCUI.NowPlayingLayoutBuilder.Component<ID> = { _ in
            .init(values: [.group([ID(value: .standard("Backwards")), ID(value: .standard("Center")), ID(value: .standard("Forwards"))])])
        }
        return MCUI.NowPlayingMiniPlayerAccessoryLayout(
            standard: .init(trailing: standard),
            large: .init(leading: none, metadata: .init(trailing: none, titleSuffix: none), trailing: large)
        )
    }

    func play() {
        player.setPlaying(true)
        feed.refresh()
    }

    func stop() {
        player.setPlaying(false)
        feed.refresh()
    }

    func performLeadingTransportAction(_ action: MCUI.NPVM.TransportButtonAction) {
        guard case .tap = action else { return }
        #if DEBUG
        TouchLog.log("mcui transport previous enabled=\(player.canSkipPrevious())")
        #endif
        player.skipToPrevious()
        feed.refresh()
    }

    func performTrailingTransportAction(_ action: MCUI.NPVM.TransportButtonAction) {
        guard case .tap = action else { return }
        #if DEBUG
        TouchLog.log("mcui transport next enabled=\(player.canSkipNext())")
        #endif
        player.skipToNext()
        feed.refresh()
    }

    func performTimeControlAction(_ action: MCUI.NPVM.TimeControlAction) {
        switch action {
        case .seekTo(let time): player.seek(to: time)
        }
    }

    func performVolumeControlAction(_ action: MCUI.NPVM.VolumeControlAction) {
        switch action {
        case .valueChanged(let value): player.setVolume(value._value)
        case .editingBegan, .editingEnded: break
        }
    }
}

struct MCUIArtworkTile: View {
    @ObservedObject var player: PlaybackCoordinator
    let trackID: MediaItem.ID?

    private var cover: SongCover.Shown {
        guard let trackID, let track = player.currentTrack, track.id == trackID else { return .none }
        return player.displayCover(for: track)
    }

    var body: some View {
        GeometryReader { proxy in
            ArtworkView(cover: cover, size: min(proxy.size.width, proxy.size.height))
                .background(MCUIArtworkSwipeArea())
                #if DEBUG
                .onAppear {
                    TouchLog.log("mcui art tile appear id=\(String(describing: trackID)) url=\(cover.url != nil) size=\(proxy.size)")
                }
                .onChange(of: cover.url) { _, newURL in
                    TouchLog.log("mcui art tile url changed id=\(String(describing: trackID)) url=\(newURL != nil)")
                }
                #endif
        }
    }
}
#endif
