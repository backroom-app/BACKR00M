#if MCUI_LIVE
import SwiftUI
import UIKit

@MainActor final class BackroomController: MCUI.NowPlayingController {
    typealias Lookup = MCUIArtworkLookup
    typealias HostedContent = EmptyView

    private let player: PlaybackCoordinator
    private let feed: MCUIFeed

    init(player: PlaybackCoordinator, feed: MCUIFeed) {
        self.player = player
        self.feed = feed
    }

    var viewModel: MCUI.NPVM.NowPlayingViewModel { feed.viewModel }

    var viewProvider: MCUI.ViewProvider<MCUI.NowPlayingLookupID, MCUIArtworkLookup> {
        let track = MCUIFrame.track(from: player)
        let ids = track == nil ? [MCUIFrame.artworkID(for: nil)] : [MCUIFrame.artworkID(for: nil), MCUIFrame.artworkID(for: track)]
        return MCUI.ViewProvider(ids: ids, lookup: MCUIArtworkLookup(player: player, ids: ids))
    }

    var hostedContent: MCUI.ContentLookup<MCUI.NPVM.NowPlayingHostedContentID, EmptyView> {
        MCUI.ContentLookup(firstItemID: nil, lookup: { _ in EmptyView() })
    }

    var miniPlayerContextInteractionDelegate: UIContextMenuInteractionDelegate? { nil }

    var footerButtonLayout: MCUI.NowPlayingFooterLayout {
        MCUI.NowPlayingFooterLayout(layout: .single { _ in MCUI.NowPlayingLayoutBuilder.Component(values: []) })
    }

    var metadataAccessoryLayout: MCUI.NowPlayingMetadataAccessoryLayout {
        MCUI.NowPlayingMetadataAccessoryLayout { _ in MCUI.NowPlayingLayoutBuilder.Component(values: []) }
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

struct MCUIArtworkLookup: MCUI.ViewLookup {
    let player: PlaybackCoordinator
    let ids: [MCUI.NowPlayingLookupID]

    var storage: EmptyView { EmptyView() }

    func view(atIndex index: Int) -> MCUIArtworkTile {
        let id = ids[index]
        guard case .external(let trackID) = id.id else {
            return MCUIArtworkTile(player: player, trackID: nil)
        }
        return MCUIArtworkTile(player: player, trackID: trackID)
    }
}

struct MCUIArtworkTile: View {
    @ObservedObject var player: PlaybackCoordinator
    let trackID: MediaItem.ID?

    private var url: URL? {
        guard let trackID, let track = player.currentTrack, track.id == trackID else { return nil }
        return player.displayArtworkURL(for: track)
    }

    var body: some View {
        GeometryReader { proxy in
            ArtworkView(url: url, size: min(proxy.size.width, proxy.size.height))
                #if DEBUG
                .onAppear {
                    TouchLog.log("mcui art tile appear id=\(String(describing: trackID)) url=\(url != nil) size=\(proxy.size)")
                }
                .onChange(of: url) { _, newURL in
                    TouchLog.log("mcui art tile url changed id=\(String(describing: trackID)) url=\(newURL != nil)")
                }
                #endif
        }
    }
}
#endif
