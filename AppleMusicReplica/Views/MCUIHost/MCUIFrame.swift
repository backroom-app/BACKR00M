#if MCUI_LIVE
import Foundation

struct MCUIFrame: Equatable {
    struct Track: Equatable {
        let id: MediaItem.ID
        let title: String
        let subtitle: String?
        let artworkURL: URL?
    }

    struct Time: Equatable {
        let elapsed: TimeInterval
        let duration: TimeInterval
        let rate: Double
        let stampedAt: Date

        func extrapolated(at now: Date) -> TimeInterval {
            let moved = rate * now.timeIntervalSince(stampedAt)
            return min(max(elapsed + moved, 0), duration)
        }
    }

    let track: Track?
    let isPlaying: Bool
    let canSkipBack: Bool
    let canSkipForward: Bool
    let volume: Float
    let time: Time?

    @MainActor static func track(from player: PlaybackCoordinator) -> Track? {
        guard let item = player.currentTrack else { return nil }
        let artist = player.displayArtist(for: item)
        return Track(
            id: item.id,
            title: player.displayTitle(for: item),
            subtitle: artist.isEmpty ? nil : artist,
            artworkURL: player.displayArtworkURL(for: item)
        )
    }

    @MainActor static func project(_ player: PlaybackCoordinator, elapsed: TimeInterval, at now: Date = Date()) -> MCUIFrame {
        let track = track(from: player)
        let time = track.map { _ in
            Time(
                elapsed: elapsed,
                duration: player.duration,
                rate: player.isPlaying ? Double(player.playbackRate) : 0,
                stampedAt: now
            )
        }
        return MCUIFrame(
            track: track,
            isPlaying: player.isPlaying,
            canSkipBack: player.canSkipPrevious(),
            canSkipForward: player.canSkipNext(),
            volume: player.volume,
            time: time
        )
    }
}

extension MCUIFrame {
    static let placeholderArtworkID = MCUI.NowPlayingLookupID(id: .internal("PlaceholderArtwork"))

    static func artworkID(for track: Track?) -> MCUI.NowPlayingLookupID {
        guard let track else { return placeholderArtworkID }
        return MCUI.NowPlayingLookupID(id: .external(track.id))
    }

    static func centerButton(isPlaying: Bool) -> MCUI.NPVM.CenterTransportButtonState {
        isPlaying ? .pause : .play
    }

    static func miniContentState(_ track: Track?) -> MCUI.NPVM.MiniPlayerMetadataContentState {
        track == nil ? .empty : .populated
    }
}
#endif
