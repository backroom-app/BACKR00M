import SwiftUI
import UIKit

#if DEBUG
@MainActor
enum AlbumDrawClock {
    private static var tapped: CFAbsoluteTime?
    private static var logged: Set<String> = []
    private static var modelBuilds = 0
    private(set) static var generation = 0
    private static var lastGeneration = 0
    private static var rows = 0
    private static var rowSeconds: CFAbsoluteTime = 0
    private static var titles = 0
    private static var titleSeconds: CFAbsoluteTime = 0

    static func tileTapped(generation page: Int? = nil) {
        tapped = CFAbsoluteTimeGetCurrent()
        logged = []
        modelBuilds = 0
        lastGeneration += 1
        generation = page ?? lastGeneration
        rows = 0
        rowSeconds = 0
        titles = 0
        titleSeconds = 0
        FrameHitchMeter.shared.start()
    }

    static func cancel() {
        tapped = nil
        FrameHitchMeter.shared.cancel()
    }

    static func listReady(generation page: Int) {
        guard page == generation, let tapped, logged.insert("list ready").inserted else { return }
        TouchLog.log("album list ready +\(Int(((CFAbsoluteTimeGetCurrent() - tapped) * 1000).rounded()))")
        FrameHitchMeter.shared.note("list ready")
    }

    static func mark(_ part: String, generation page: Int) {
        guard page == generation else { return }
        mark(part)
        if part == "tracklist" || part == "arrived" { logRows(part) }
        if part == "arrived" { FrameHitchMeter.shared.finish() }
    }

    static func addRow(since started: CFAbsoluteTime, counted: Bool = true) {
        guard tapped != nil else { return }
        if counted { rows += 1 }
        rowSeconds += CFAbsoluteTimeGetCurrent() - started
    }

    static func addTitleMeasure(since started: CFAbsoluteTime) {
        guard tapped != nil else { return }
        titles += 1
        titleSeconds += CFAbsoluteTimeGetCurrent() - started
    }

    private static func logRows(_ part: String) {
        let ms = rowSeconds * 1000
        let perRow = rows > 0 ? ms / Double(rows) : 0
        TouchLog.log(String(format: "album row build %d rows %.2f ms (%.3f per row) title measure %d %.2f ms at %@",
                            rows, ms, perRow, titles, titleSeconds * 1000, part))
    }

    static func measureLanding(generation page: Int) {
        guard page == generation, tapped != nil else { return }
        AlbumLandingMeter.shared.start()
    }

    static func countModelBuild() -> Int {
        modelBuilds += 1
        return modelBuilds
    }

    static func mark(_ part: String) {
        guard let tapped, logged.insert(part).inserted else { return }
        TouchLog.log("album draw \(part) \(Int(((CFAbsoluteTimeGetCurrent() - tapped) * 1000).rounded()))")
        FrameHitchMeter.shared.note(part)
    }

    static func watchCover(_ url: URL?, side: CGFloat, generation page: Int) {
        guard page == generation, let url, url.isFileURL, logged.insert("cover watch").inserted else { return }
        let pixels = CGFloat(ArtworkCache.pixels(for: side))
        if ArtworkView.cachedFileImage(url, maxPixel: pixels) != nil {
            mark("cover cached at open")
        } else {
            FrameHitchMeter.shared.watch("cover ready") { ArtworkView.cachedFileImage(url, maxPixel: pixels) != nil }
        }
    }
}

@MainActor
final class AlbumLandingMeter: NSObject {
    static let shared = AlbumLandingMeter()
    private static let frameCount = 20

    private var link: CADisplayLink?
    private var lastAt: CFTimeInterval = 0
    private var frames = 0
    private var excess: CFTimeInterval = 0
    private var worst: CFTimeInterval = 0

    func start() {
        link?.invalidate()
        lastAt = CACurrentMediaTime()
        frames = 0
        excess = 0
        worst = 0
        let link = CADisplayLink(target: self, selector: #selector(tick(_:)))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    @objc private func tick(_ link: CADisplayLink) {
        let now = CACurrentMediaTime()
        let gap = now - lastAt
        let budget = max(link.targetTimestamp - link.timestamp, 1.0 / 120)
        excess += max(0, gap - budget)
        worst = max(worst, gap)
        lastAt = now
        frames += 1
        guard frames >= Self.frameCount else { return }
        link.invalidate()
        self.link = nil
        TouchLog.log(String(format: "album landing work %.0f ms worst frame %.1f over %d frames",
                            excess * 1000, worst * 1000, frames))
    }
}
#endif

@MainActor
func noteAlbumDraw(_ part: String) {
    #if DEBUG
    AlbumDrawClock.mark(part)
    #endif
}

@MainActor
func noteAlbumArrived(generation: Int) {
    #if DEBUG
    AlbumDrawClock.mark("arrived", generation: generation)
    AlbumDrawClock.measureLanding(generation: generation)
    #endif
}

extension View {
    @ViewBuilder
    func albumDrawMark(_ part: String, generation: Int) -> some View {
        #if DEBUG
        onAppear { AlbumDrawClock.mark(part, generation: generation) }
        #else
        self
        #endif
    }

    @ViewBuilder
    func albumDrawGeometryMark(generation: Int) -> some View {
        #if DEBUG
        onGeometryChange(for: CGSize.self) { $0.size } action: { _ in
            AlbumDrawClock.mark("geometry", generation: generation)
        }
        #else
        self
        #endif
    }
}
