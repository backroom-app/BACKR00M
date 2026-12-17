import Observation
import QuartzCore
import UIKit

extension MusicNPPlayerTimeControl {
    // 0x10030893c
    var timeObserver: MusicNPPlaybackTimeObserver {
        if let observer = lazyStorageTimeObserver { return observer }
        let observer = MusicNPPlaybackTimeObserver(name: "Now Playing Scrubber", view: self)
        lazyStorageTimeObserver = observer
        return observer
    }

    // 0x10030655c
    func fun_10030655c(_ value: CGFloat, _ tracking: Bool) {
        let duration = timeObserver.durationSnapshot?.duration ?? 0.0
        let seconds = Double(value) * duration
        timeDidChangeHandler?(seconds, tracking)
        fun_1003080bc(seconds, duration - seconds)
        if tracking != _tracking {
            _tracking = tracking
            fun_100307f9c()
            layoutIfNeeded()
            transform = tracking ? MusicNPSliderView.Specs.expandedTransform : .identity
            scrubbingDidChangeHandler?(tracking)
        }
        if !tracking || !UIAccessibility.isVoiceOverRunning {
            lastScrubbedSecond = nil
        } else {
            guard seconds.isFinite, seconds > -9.223372036854778e+18, seconds < 9.223372036854776e+18 else { return }
            let second = Int(seconds)
            if lastScrubbedSecond != second {
                lastScrubbedSecond = second
                scrubAnnouncementContinuation?.yield(accessibilityValue ?? "")
            }
        }
    }

    // 0x100306a40
    func fun_100306a40() {
        _tracking = false
        fun_100307f9c()
        layoutIfNeeded()
        lastScrubbedSecond = nil
        transform = .identity
        fun_100308238(timeObserver.durationSnapshot)
        scrubbingDidChangeHandler?(false)
    }

    // 0x100308238
    func fun_100308238(_ snapshot: MusicNPPlaybackTimeObserver.DurationSnapshot?) {
        let observer = timeObserver
        let wasLive = observer.durationSnapshot?.isLiveContent ?? false
        observer.durationSnapshot = snapshot
        let isLive = snapshot?.isLiveContent ?? false
        guard isLive != wasLive else { return }
        let liveViews: [UIView] = [liveLabel, liveTrack]
        let timeViews: [UIView] = [slider, elapsedTimeLabel, remainingTimeLabel]
        // 0x10030a0ec
        UIView._animateUsingSpring(withDuration: 1.0, delay: 0.0, options: [], mass: 1.0, stiffness: 300.0, damping: 24.0, initialVelocity: 0.0, animations: {
            MusicNPPlayerTimeControl.fun_100308478(liveViews, isLive, timeViews)
        }, completion: nil)
    }

    // 0x100308478
    static func fun_100308478(_ liveViews: [UIView], _ isLive: Bool, _ timeViews: [UIView]) {
        for view in liveViews {
            view.isHidden = !isLive
        }
        for view in timeViews {
            view.isHidden = isLive
        }
    }

    // 0x1003085c4
    func fun_1003085c4() {
        let observer = timeObserver
        let fraction = _tracking ? Double(slider.value) : (observer.effectiveElapsedTime ?? 0.0)
        let duration = observer.durationSnapshot?.duration ?? 0.0
        let elapsed = Double(Int(fraction * duration))
        let remaining = max(duration - elapsed, 0.0)
        if !_tracking {
            slider.setValue(fraction, animated: false)
        }
        fun_1003080bc(elapsed, remaining)
        updateTimeObserverAutomaticallyUpdates()
    }

    // 0x100308a28
    func fun_100308a28() {
        // 0x1003089dc
        _ = withObservationTracking {
            timeObserver.effectiveElapsedTime
        } onChange: { [weak self] in
            guard self != nil else { return }
            Task { @MainActor [weak self] in
                // 0x100308d38
                self?.fun_100308a28()
                self?.fun_1003085c4()
            }
        }
    }

    // 0x1003080bc
    func fun_1003080bc(_ elapsed: Double, _ remaining: Double) {
        let elapsedFormatter = elapsedTimeFormatter as AnyObject
        let remainingFormatter = remainingTimeFormatter as AnyObject
        if elapsed > 0.0 || remaining > 0.0 {
            elapsedTimeLabel.text = elapsedFormatter.stringFromSeconds?(elapsed) ?? ""
            remainingTimeLabel.text = remainingFormatter.stringFromSeconds?(remaining) ?? ""
        } else {
            elapsedTimeLabel.text = elapsedFormatter.stringFromSeconds?(.nan) ?? ""
            remainingTimeLabel.text = elapsedFormatter.stringFromSeconds?(.nan) ?? ""
        }
    }

    // 0x100306e54
    static func fun_100306e54(_ stream: AsyncStream<String>) async {
        for await announcement in fun_100e0193c(stream, for: .milliseconds(500)) {
            UIAccessibility.post(notification: .announcement, argument: announcement)
        }
    }

    // 0x100e0193c
    static func fun_100e0193c(_ base: AsyncStream<String>, for interval: Duration) -> AsyncStream<String> {
        // guess
        AsyncStream(String.self, bufferingPolicy: .unbounded) { continuation in
            // guess
            let state = ThrottleState()
            // guess
            let task = Task { @MainActor in
                // guess
                for await element in base {
                    // guess
                    let now = ContinuousClock.now
                    // guess
                    if let last = state.lastEmit, now - last < interval {
                        // guess
                        state.pending = element
                        // guess
                        if state.flush == nil {
                            // guess
                            state.flush = Task { @MainActor in
                                // guess
                                try? await Task.sleep(until: last + interval, clock: .continuous)
                                // guess
                                if let pending = state.pending {
                                    // guess
                                    state.pending = nil
                                    // guess
                                    state.lastEmit = ContinuousClock.now
                                    // guess
                                    continuation.yield(pending)
                                }
                                // guess
                                state.flush = nil
                            }
                        }
                    } else {
                        // guess
                        state.lastEmit = now
                        // guess
                        continuation.yield(element)
                    }
                }
                // guess
                continuation.finish()
            }
            // guess
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    // guess
    @MainActor
    final class ThrottleState {
        var lastEmit: ContinuousClock.Instant? = nil
        var pending: String? = nil
        var flush: Task<Void, Never>? = nil
    }

    // 0x100308df8
    @objc func accessibilityTotalDuration() -> Double {
        timeObserver.durationSnapshot?.duration ?? 0.0
    }

    // 0x100308e68
    @objc func accessibilityElapsedDuration() -> Double {
        fun_100308ea4()
    }

    // 0x100308ea4
    func fun_100308ea4() -> Double {
        let observer = timeObserver
        if _tracking {
            return (observer.durationSnapshot?.duration ?? 0.0) * Double(slider.value)
        }
        guard let snapshot = observer.durationSnapshot else { return 0.0 }
        // guess
        let now = CACurrentMediaTime()
        let elapsed = snapshot.elapsedTime + Double(snapshot.rate) * (now - snapshot.snapshotTime)
        return max(min(elapsed, snapshot.duration), 0.0)
    }

    // 0x100308fe4
    @objc func accessibilityUpdate(withElapsedDuration elapsed: Double) {
        timeDidChangeHandler?(elapsed, _tracking)
    }

    // 0x10030908c
    @objc func accessibilityIsLiveContent() -> Bool {
        timeObserver.isLiveContent
    }
}
