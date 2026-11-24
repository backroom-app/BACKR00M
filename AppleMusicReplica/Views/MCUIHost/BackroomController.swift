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
        let none: (EnvironmentValues) -> MCUI.NowPlayingLayoutBuilder.Component<MCUI.NowPlayingMiniPlayerAccessoryID> = { _ in .init(values: []) }
        return MCUI.NowPlayingMiniPlayerAccessoryLayout(
            standard: .init(trailing: none),
            large: .init(leading: none, metadata: .init(trailing: none, titleSuffix: none), trailing: none)
        )
    }

    func play() { player.setPlaying(true) }

    func stop() { player.setPlaying(false) }

    func performLeadingTransportAction(_ action: MCUI.NPVM.TransportButtonAction) {
        guard case .tap = action else { return }
        player.skipToPrevious()
    }

    func performTrailingTransportAction(_ action: MCUI.NPVM.TransportButtonAction) {
        guard case .tap = action else { return }
        player.skipToNext()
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
        guard case .external(let trackID) = id.id, let track = player.currentTrack, track.id == trackID else {
            return MCUIArtworkTile(url: nil)
        }
        return MCUIArtworkTile(url: player.displayArtworkURL(for: track))
    }
}

struct MCUIArtworkTile: View {
    let url: URL?

    var body: some View {
        GeometryReader { proxy in
            ArtworkView(url: url, size: min(proxy.size.width, proxy.size.height))
        }
    }
}
#endif
