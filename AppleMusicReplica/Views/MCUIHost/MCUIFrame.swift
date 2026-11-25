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

        var snapshot: MCUI.NPVM.DurationSnapshot {
            MCUI.NPVM.DurationSnapshot(
                elapsedDuration: elapsed,
                duration: duration,
                bufferedDuration: nil,
                snapshotTime: stampedAt.timeIntervalSinceReferenceDate,
                rate: rate,
                isLoading: false
            )
        }

        func next(rate newRate: Double, duration newDuration: TimeInterval, sample: Time, at now: Date) -> Time? {
            let drift = sample.elapsed - extrapolated(at: sample.stampedAt)
            let tolerance = rate == 0 ? Time.pausedTolerance : Time.playingTolerance
            if abs(drift) > tolerance {
                return Time(elapsed: sample.elapsed, duration: newDuration, rate: newRate, stampedAt: sample.stampedAt)
            }
            if newRate == rate && newDuration == duration { return nil }
            if sample.stampedAt == now {
                return Time(elapsed: sample.elapsed, duration: newDuration, rate: newRate, stampedAt: now)
            }
            return Time(elapsed: extrapolated(at: now), duration: newDuration, rate: newRate, stampedAt: now)
        }

        static let pausedTolerance: TimeInterval = 0.05
        static let playingTolerance: TimeInterval = 0.5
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
        let time = player.currentTrack.map { _ in
            Time(
                elapsed: elapsed,
                duration: player.duration,
                rate: player.isPlaying ? Double(player.playbackRate) : 0,
                stampedAt: now
            )
        }
        return project(player, time: time)
    }

    @MainActor static func project(_ player: PlaybackCoordinator, time: Time?) -> MCUIFrame {
        let track = track(from: player)
        return MCUIFrame(
            track: track,
            isPlaying: player.isPlaying,
            canSkipBack: player.canSkipPrevious(),
            canSkipForward: player.canSkipNext(),
            volume: player.volume,
            time: track == nil ? nil : time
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
