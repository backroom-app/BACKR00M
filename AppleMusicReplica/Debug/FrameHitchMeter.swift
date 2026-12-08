#if DEBUG
import QuartzCore
import UIKit

@MainActor
final class FrameHitchMeter: NSObject {
    static let shared = FrameHitchMeter()

    private static let giveUpSeconds: CFTimeInterval = 5
    private static let hitchMs: CFTimeInterval = 33.4

    private struct Mark {
        let at: CFTimeInterval
        let name: String
    }

    private struct Watch {
        let name: String
        let ready: @MainActor () -> Bool
    }

    private var link: CADisplayLink?
    private var label = "album"
    private var tapAt: CFTimeInterval = 0
    private var firstStamp: CFTimeInterval = 0
    private var lastStamp: CFTimeInterval = 0
    private var lastTickAt: CFTimeInterval = 0
    private var frames = 0
    private var worst: CFTimeInterval = 0
    private var over33 = 0
    private var over50 = 0
    private var summarized = false
    private var stopAfterTick = false
    private var marks: [Mark] = []
    private var watches: [Watch] = []
    private var commitObserver: CFRunLoopObserver?
    private var commitsSeen = 0
    private var commitsWanted = 0

    func start(label: String = "album") {
        link?.invalidate()
        self.label = label
        tapAt = CACurrentMediaTime()
        firstStamp = 0
        lastStamp = 0
        lastTickAt = tapAt
        frames = 0
        worst = 0
        over33 = 0
        over50 = 0
        summarized = false
        stopAfterTick = false
        marks = [Mark(at: tapAt, name: "tap")]
        watches = []
        let link = CADisplayLink(target: self, selector: #selector(tick(_:)))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func note(_ name: String) {
        guard link != nil else { return }
        marks.append(Mark(at: CACurrentMediaTime(), name: name))
        if name == "list ready" { stopAfterTick = true }
    }

    func watch(_ name: String, until ready: @escaping @MainActor () -> Bool) {
        guard link != nil else { return }
        watches.append(Watch(name: name, ready: ready))
    }

    func markCommits(_ count: Int) {
        stopCommits()
        commitsSeen = 0
        commitsWanted = count
        let observer = CFRunLoopObserverCreateWithHandler(nil, CFRunLoopActivity.beforeWaiting.rawValue, true, CFIndex.max) { [weak self] _, _ in
            MainActor.assumeIsolated { self?.commitDone() }
        }
        CFRunLoopAddObserver(CFRunLoopGetMain(), observer, .commonModes)
        commitObserver = observer
    }

    private func commitDone() {
        commitsSeen += 1
        AlbumDrawClock.mark("frame commit \(commitsSeen)")
        if commitsSeen >= commitsWanted { stopCommits() }
    }

    private func stopCommits() {
        guard let commitObserver else { return }
        CFRunLoopObserverInvalidate(commitObserver)
        self.commitObserver = nil
    }

    func finish() {
        summarize(suffix: "")
    }

    func cancel() {
        stop()
    }

    @objc private func tick(_ link: CADisplayLink) {
        let now = CACurrentMediaTime()
        let stamp = link.timestamp
        if lastStamp > 0 {
            let gap = (stamp - lastStamp) * 1000
            if !summarized {
                frames += 1
                worst = max(worst, gap)
                if gap > Self.hitchMs { over33 += 1 }
                if gap > 50 { over50 += 1 }
            }
            if gap > Self.hitchMs { logHitch(gap, from: lastTickAt, to: now) }
        } else {
            firstStamp = stamp
        }
        lastStamp = stamp
        lastTickAt = now
        checkWatches()
        if stopAfterTick && summarized {
            stop()
        } else if stamp - firstStamp > Self.giveUpSeconds {
            summarize(suffix: " unfinished")
            stop()
        }
    }

    private func checkWatches() {
        guard !watches.isEmpty else { return }
        let ready = watches.filter { $0.ready() }
        guard !ready.isEmpty else { return }
        let names = Set(ready.map(\.name))
        watches.removeAll { names.contains($0.name) }
        for name in names.sorted() { AlbumDrawClock.mark(name) }
    }

    private func logHitch(_ gap: CFTimeInterval, from start: CFTimeInterval, to end: CFTimeInterval) {
        let before = marks.last { $0.at <= start }
        let inside = marks.filter { $0.at > start && $0.at <= end }
            .map { "\($0.name) +\(ms($0.at))" }
        let after = before.map { "\($0.name) +\(ms($0.at))" } ?? "none"
        TouchLog.log(String(format: "%@ hitch %.0f at +%@ after %@ during [%@]",
                            label, gap, ms(start), after, inside.joined(separator: ", ")))
    }

    private func ms(_ time: CFTimeInterval) -> String {
        String(Int(((time - tapAt) * 1000).rounded()))
    }

    private func summarize(suffix: String) {
        guard link != nil, !summarized else { return }
        summarized = true
        TouchLog.log(String(format: "%@ frames %d worst %.1f over33 %d over50 %d%@",
                            label == "album" ? "album zoom" : label, frames, worst, over33, over50, suffix))
    }

    private func stop() {
        link?.invalidate()
        link = nil
        watches = []
    }
}
#endif
