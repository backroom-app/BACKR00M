import Combine
import Observation
import QuartzCore
import UIKit

@MainActor
@Observable
final class MusicNPPlaybackTimeObserver: MusicNPBottomScrubberSource {
    struct DurationSnapshot: Equatable {
        var elapsedTime: Double
        var snapshotTime: Double
        var startTime: Double
        var duration: Double
        var endTime: Double
        var rate: Float
        var isLiveContent: Bool
    }

    @ObservationIgnored let name: String
    @ObservationIgnored var automaticallyUpdates: Bool = true {
        didSet { fun_100c2b378() }
    }
    var _effectiveElapsedTime: Double? = nil
    @ObservationIgnored var durationSnapshot: DurationSnapshot? = nil
    @ObservationIgnored var isBackgrounded: Bool = false
    @ObservationIgnored var displayLink: UIUpdateLink? = nil
    @ObservationIgnored var backgroundObserver: NSObjectProtocol? = nil
    @ObservationIgnored var foregroundObserver: NSObjectProtocol? = nil
    @ObservationIgnored var lastTargetTimestamp: Double = 0
    @ObservationIgnored weak var player: PlaybackCoordinator?
    @ObservationIgnored var playerSubscriptions: Set<AnyCancellable> = []

    // 0x100c2bf90
    var effectiveElapsedTime: Double? { _effectiveElapsedTime }

    var effectiveElapsedFraction: Double? { effectiveElapsedTime }

    var duration: Double {
        guard let durationSnapshot else { return 0.0 }
        return durationSnapshot.duration
    }

    var isLiveContent: Bool { durationSnapshot?.isLiveContent ?? false }

    // 0x100c2aad4
    init(name: String, view: UIView) {
        self.name = name
        let link = UIUpdateLink(view: view)
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 30.0, maximum: 30.0, preferred: 30.0)
        link.addAction { [weak self] link, _ in
            self?.displayLinkFired(link)
        }
        link.isEnabled = false
        displayLink = link
        backgroundObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.isBackgrounded = true
                self?.fun_100c2b378()
            }
        }
        foregroundObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.willEnterForegroundNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.isBackgrounded = false
                self?.attachPlayerIfNeeded()
                self?.fun_100c2b378()
            }
        }
        attachPlayerIfNeeded()
    }

    isolated deinit {
        displayLink?.isEnabled = false
        if let backgroundObserver { NotificationCenter.default.removeObserver(backgroundObserver) }
        if let foregroundObserver { NotificationCenter.default.removeObserver(foregroundObserver) }
    }

    func attachPlayerIfNeeded() {
        guard player == nil, let coordinator = MusicNPSession.shared.player else { return }
        player = coordinator
        coordinator.clock.$time
            .combineLatest(coordinator.$duration, coordinator.$isPlaying)
            .sink { [weak self] time, duration, isPlaying in
                MainActor.assumeIsolated {
                    self?.takeSnapshot(elapsedTime: time, duration: duration, isPlaying: isPlaying)
                }
            }
            .store(in: &playerSubscriptions)
    }

    func takeSnapshot(elapsedTime: Double, duration: Double, isPlaying: Bool) {
        let snapshot = DurationSnapshot(
            elapsedTime: elapsedTime,
            snapshotTime: CACurrentMediaTime(),
            startTime: 0.0,
            duration: duration,
            endTime: duration,
            rate: isPlaying ? 1.0 : 0.0,
            isLiveContent: false
        )
        if snapshot != durationSnapshot {
            durationSnapshot = snapshot
            updateEffectiveElapsedTime(at: snapshot.snapshotTime)
            fun_100c2b378()
        }
    }

    func displayLinkFired(_ link: UIUpdateLink) {
        lastTargetTimestamp = CACurrentMediaTime()
        updateEffectiveElapsedTime(at: lastTargetTimestamp)
    }

    func updateEffectiveElapsedTime(at timestamp: Double) {
        guard let snapshot = durationSnapshot, snapshot.duration > 0.0 else {
            if _effectiveElapsedTime != nil { _effectiveElapsedTime = nil }
            return
        }
        let elapsed = snapshot.elapsedTime + (timestamp - snapshot.snapshotTime) * Double(snapshot.rate)
        let fraction = min(max(elapsed / snapshot.duration, 0.0), 1.0)
        if _effectiveElapsedTime != fraction { _effectiveElapsedTime = fraction }
    }

    func seek(to seconds: Double) {
        attachPlayerIfNeeded()
        player?.seek(to: seconds)
    }

    // 0x100c2b378
    func fun_100c2b378() {
        var shouldPause = true
        if automaticallyUpdates && !isBackgrounded, let snapshot = durationSnapshot {
            shouldPause = snapshot.isLiveContent || snapshot.rate == 0.0
        }
        if let displayLink {
            displayLink.isEnabled = !shouldPause
        }
    }
}
