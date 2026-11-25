#if MCUI_LIVE
import Combine
import Foundation

@MainActor final class MCUIFeed {
    let viewModel: MCUI.NPVM.NowPlayingViewModel

    private let player: PlaybackCoordinator
    private var lastFrame: MCUIFrame?
    private var subscriptions = Set<AnyCancellable>()

    private static let jumpThreshold: TimeInterval = 1

    init(player: PlaybackCoordinator) {
        self.player = player
        self.viewModel = MCUI.NPVM.NowPlayingViewModel()

        let triggers: [AnyPublisher<Void, Never>] = [
            player.$currentTrack.map { _ in }.eraseToAnyPublisher(),
            player.$isPlaying.map { _ in }.eraseToAnyPublisher(),
            player.$volume.map { _ in }.eraseToAnyPublisher(),
            player.$queuePosition.map { _ in }.eraseToAnyPublisher(),
            player.$duration.map { _ in }.eraseToAnyPublisher(),
            player.$playbackRate.map { _ in }.eraseToAnyPublisher()
        ]
        Publishers.MergeMany(triggers)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in self?.refresh() }
            .store(in: &subscriptions)

        player.clock.$time
            .receive(on: DispatchQueue.main)
            .sink { [weak self] time in self?.refreshIfJumped(to: time) }
            .store(in: &subscriptions)

        refresh()
    }

    func refresh() {
        let frame = MCUIFrame.project(player, elapsed: player.currentTime)
        #if DEBUG
        if frame.track?.id != lastFrame?.track?.id {
            TouchLog.log("mcui feed current item set=\(frame.track != nil) id=\(String(describing: frame.track?.id))")
        }
        #endif
        lastFrame = frame
        Self.apply(frame, to: viewModel)
    }

    private func refreshIfJumped(to time: TimeInterval) {
        guard let expected = lastFrame?.time?.extrapolated(at: Date()) else { return }
        guard abs(time - expected) > Self.jumpThreshold else { return }
        refresh()
    }

    static func apply(_ frame: MCUIFrame, to viewModel: MCUI.NPVM.NowPlayingViewModel) {
        let track = frame.track

        write(viewModel.primaryMetadata, \.title, track?.title ?? MCUI.NPVM.notPlayingTitle)
        write(viewModel.primaryMetadata, \.subtitle, track?.subtitle)

        let miniSubtitle = track?.subtitle.map { MCUI.NPVM.MiniPlayerSubtitleValueResolved.text($0) }
        write(viewModel.miniPlayerMetadata, \.contentState, MCUIFrame.miniContentState(track))
        write(viewModel.miniPlayerMetadata, \.title, track?.title ?? MCUI.NPVM.notPlayingTitle)
        write(viewModel.miniPlayerMetadata, \.subtitle, miniSubtitle)

        write(viewModel.currentItem, \.id, track.map { AnyHashable($0.id) })

        let artworkID = MCUIFrame.artworkID(for: track)
        let treatment = MCUI.NPVM.NowPlayingStandardArtworkTreatment(
            primaryArtwork: artworkID,
            miniPlayerArtwork: artworkID,
            metadataArtwork: nil,
            primaryArtworkIdealAspectRatio: 1
        )
        if (viewModel.artwork.baseTreatment as? MCUI.NPVM.NowPlayingStandardArtworkTreatment) != treatment {
            viewModel.artwork.baseTreatment = treatment
        }

        write(viewModel, \.isPlaying, frame.isPlaying)
        write(viewModel.transportControls, \.center, MCUIFrame.centerButton(isPlaying: frame.isPlaying))
        write(viewModel.transportControls, \.hasCurrentItem, track != nil)
        let availability = MCUI.NPVM.TransportControls.Availability(
            leading: frame.canSkipBack,
            center: track != nil,
            trailing: frame.canSkipForward
        )
        write(viewModel.transportControls, \.availabilityOverride, availability)

        write(viewModel.volumeControl, \.volume, frame.volume)

        let snapshot = frame.time.map {
            MCUI.NPVM.DurationSnapshot(
                elapsedDuration: $0.elapsed,
                duration: $0.duration,
                bufferedDuration: nil,
                snapshotTime: $0.stampedAt.timeIntervalSinceReferenceDate,
                rate: $0.rate,
                isLoading: false
            )
        }
        write(viewModel.timeControl, \.snapshot, snapshot)
    }

    private static func write<Object: AnyObject, Value: Equatable>(
        _ object: Object,
        _ keyPath: ReferenceWritableKeyPath<Object, Value>,
        _ value: Value
    ) {
        if object[keyPath: keyPath] != value {
            object[keyPath: keyPath] = value
        }
    }
}
#endif
