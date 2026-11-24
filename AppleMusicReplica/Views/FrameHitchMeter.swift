#if DEBUG
import QuartzCore
import UIKit

@MainActor
final class FrameHitchMeter: NSObject {
    static let shared = FrameHitchMeter()

    private static let giveUpSeconds: CFTimeInterval = 5

    private var link: CADisplayLink?
    private var firstStamp: CFTimeInterval = 0
    private var lastStamp: CFTimeInterval = 0
    private var frames = 0
    private var worst: CFTimeInterval = 0
    private var over33 = 0
    private var over50 = 0

    func start() {
        link?.invalidate()
        firstStamp = 0
        lastStamp = 0
        frames = 0
        worst = 0
        over33 = 0
        over50 = 0
        let link = CADisplayLink(target: self, selector: #selector(tick(_:)))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func finish() {
        report(suffix: "")
    }

    @objc private func tick(_ link: CADisplayLink) {
        let stamp = link.timestamp
        if lastStamp > 0 {
            let gap = (stamp - lastStamp) * 1000
            frames += 1
            worst = max(worst, gap)
            if gap > 33.4 { over33 += 1 }
            if gap > 50 { over50 += 1 }
        } else {
            firstStamp = stamp
        }
        lastStamp = stamp
        if stamp - firstStamp > Self.giveUpSeconds {
            report(suffix: " unfinished")
        }
    }

    private func report(suffix: String) {
        guard let link else { return }
        link.invalidate()
        self.link = nil
        TouchLog.log(String(format: "album zoom frames %d worst %.1f over33 %d over50 %d%@",
                            frames, worst, over33, over50, suffix))
    }
}
#endif
