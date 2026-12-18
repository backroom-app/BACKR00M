import UIKit

protocol MusicNPSyncedLyricsLine: AnyObject {
    var startTime: Double { get }
    var endTime: Double { get }
    var index: Int { get }
}

protocol MusicNPSyncedLyricsTextLine: MusicNPSyncedLyricsLine {
    var text: String { get }
    var isFirstLineOfParagraph: Bool { get }
}

protocol MusicNPSyncedLyricsSongwritersLine: MusicNPSyncedLyricsLine {}

protocol MusicNPSyncedLyricsInstrumentalLine: MusicNPSyncedLyricsLine {}

enum MusicNPLyricsVocalistsType: UInt8 {
    case single = 0
    case duet = 1
    case group = 2
}

enum MusicNPLyricsType: UInt8 {
    case `static` = 0
    case timedLines = 1
    case timedWords = 2
}

protocol MusicNPSyncedLyricsSource: AnyObject {
    var type: MusicNPLyricsType { get }
    var lines: [any MusicNPSyncedLyricsLine] { get }
    var originalLines: [any MusicNPSyncedLyricsTextLine] { get }
    var vocalistsType: MusicNPLyricsVocalistsType { get }
    var spatialOffset: Double { get }
    func line(before time: Double, useOriginalLines: Bool) -> (any MusicNPSyncedLyricsLine)?
    func line(after line: any MusicNPSyncedLyricsLine) -> (any MusicNPSyncedLyricsLine)?
}

typealias MusicNPLyrics = MusicNPSyncedLyricsSource

protocol MusicNPSyncedLyricsTimingProvider: AnyObject {
    var elapsedTime: Double { get }
    var isPaused: Bool { get }
}

enum MusicNPSyncedLyricsMode: UInt8 {
    case regular = 0
    case scroll = 1
    case tracking = 2
}

@MainActor
protocol MusicNPSyncedLyricsViewControllerDelegate: AnyObject {
    func syncedLyricsViewControllerDidSendMetrics(_ controller: MusicNPSyncedLyricsViewController)
    func syncedLyricsViewControllerDidEnterScrollMode(_ controller: MusicNPSyncedLyricsViewController)
    func syncedLyricsViewControllerDidLeaveScrollMode(_ controller: MusicNPSyncedLyricsViewController)
    func syncedLyricsViewControllerDidScrollUp(_ controller: MusicNPSyncedLyricsViewController)
    func syncedLyricsViewControllerDidRequestControlsShown(_ controller: MusicNPSyncedLyricsViewController)
    func syncedLyricsViewControllerDidRequestBackdropShown(_ controller: MusicNPSyncedLyricsViewController)
}

@MainActor
protocol MusicNPSyncedLyricsManagerDelegate: AnyObject {
    func syncedLyricsManager(_ manager: MusicNPSyncedLyricsManager, didSetTo line: any MusicNPSyncedLyricsLine, at elapsedTime: Double, selected: Bool)
    func syncedLyricsManager(_ manager: MusicNPSyncedLyricsManager, didEnterInstrumentalLine line: any MusicNPSyncedLyricsInstrumentalLine, at elapsedTime: Double)
    func syncedLyricsManager(_ manager: MusicNPSyncedLyricsManager, didBegin line: any MusicNPSyncedLyricsLine, at elapsedTime: Double, delay: Double, immediate: Bool)
    func syncedLyricsManager(_ manager: MusicNPSyncedLyricsManager, didRemoveFirstSelectedLine line: any MusicNPSyncedLyricsLine)
    func syncedLyricsManagerDidFinishSelectedLine(_ manager: MusicNPSyncedLyricsManager)
    func syncedLyricsManagerDidClearSelectedLines(_ manager: MusicNPSyncedLyricsManager)
}

@MainActor
protocol MusicNPSyncedLyricsVisualExperienceManagerDelegate: MusicNPSyncedLyricsViewController {
    func didUpdateLayout(of lineView: MusicNPSyncedLyricsLineView)
}

struct MusicNPSyncedLyricsManagerConfiguration {
    var transitionDuration: (Double) -> Double
    var lookahead: Double
    var endTolerance: Double
}

@MainActor
final class MusicNPSyncedLyricsManager {
    var lyrics: (any MusicNPSyncedLyricsSource)?
    var configuration: MusicNPSyncedLyricsManagerConfiguration
    weak var delegate: MusicNPSyncedLyricsManagerDelegate?
    var selectedLines: [any MusicNPSyncedLyricsLine] = []
    var isPlayingSpatial: Bool = false
    var elapsedTimeProvider: (() -> Double)?
    var nextLine: (any MusicNPSyncedLyricsLine)?

    init(lyrics: (any MusicNPSyncedLyricsSource)?, configuration: MusicNPSyncedLyricsManagerConfiguration) {
        self.lyrics = lyrics
        self.configuration = configuration
    }

    // 0x100ecc1f4
    func setElapsedTimeProvider(_ provider: (() -> Double)?, needsUpdate: Bool) {
        elapsedTimeProvider = provider
        if !needsUpdate {
            return
        }
        guard let provider = elapsedTimeProvider else {
            update()
            return
        }
        let now = provider()
        let spatial = isPlayingSpatial ? (lyrics?.spatialOffset ?? 0) : 0
        let elapsed = now - spatial
        var candidate = lyrics?.line(before: elapsed + 0.1, useOriginalLines: false)
        if candidate == nil {
            candidate = lyrics?.lines.first
        }
        guard let line = candidate else {
            update()
            return
        }
        if line.startTime < elapsed || abs(elapsed - line.startTime) <= 0.1 {
            nextLine = lyrics?.line(after: line)
            selectedLines = [line]
            delegate?.syncedLyricsManager(self, didSetTo: line, at: elapsed, selected: true)
        } else {
            nextLine = line
            selectedLines = []
            delegate?.syncedLyricsManagerDidClearSelectedLines(self)
            delegate?.syncedLyricsManager(self, didSetTo: line, at: elapsed, selected: false)
        }
    }

    // 0x100ecc5e4
    func update() {
        guard let next = nextLine else {
            return
        }
        guard let provider = elapsedTimeProvider else {
            return
        }
        let spatial = isPlayingSpatial ? (lyrics?.spatialOffset ?? 0) : 0
        let elapsed = provider() - spatial
        var gap: Double
        if let last = selectedLines.last {
            gap = configuration.transitionDuration(next.startTime - last.endTime)
        } else {
            gap = configuration.transitionDuration(0)
        }
        if let last = selectedLines.last as? any MusicNPSyncedLyricsInstrumentalLine {
            delegate?.syncedLyricsManager(self, didEnterInstrumentalLine: last, at: elapsed)
        }
        let sorted = selectedLines.sorted { $0.endTime < $1.endTime }
        let allEnded = linesHaveEnded(at: elapsed + configuration.lookahead, gap: gap, next: next, sorted: sorted)
        if allEnded {
            for _ in selectedLines {
                delegate?.syncedLyricsManagerDidFinishSelectedLine(self)
            }
        } else if selectedLines.count > 1 {
            let first = selectedLines[0]
            if first.endTime < elapsed + gap {
                selectedLines.removeFirst()
                delegate?.syncedLyricsManager(self, didRemoveFirstSelectedLine: first)
            }
        }
        if elapsed + gap < next.startTime {
            return
        }
        guard let last = sorted.last else {
            beginLine(next, at: elapsed, delay: 0, immediate: true)
            return
        }
        let nextStart = next.startTime
        let lastEnd = last.endTime
        let tolerance = configuration.endTolerance
        if !(next is any MusicNPSyncedLyricsInstrumentalLine) && !(last is any MusicNPSyncedLyricsInstrumentalLine) {
            if next.index > last.index && elapsed > nextStart {
                selectNext(next)
                return
            }
        }
        if elapsed <= lastEnd - tolerance {
            if last is any MusicNPSyncedLyricsInstrumentalLine, lastEnd - tolerance < elapsed {
                beginLine(next, at: elapsed, delay: nextStart - lastEnd, immediate: false)
            }
        } else {
            beginLine(next, at: elapsed, delay: nextStart - lastEnd, immediate: false)
        }
    }

    func linesHaveEnded(at time: Double, gap: Double, next: any MusicNPSyncedLyricsLine, sorted: [any MusicNPSyncedLyricsLine]) -> Bool {
        guard let last = sorted.last else {
            return false
        }
        return time > last.endTime + gap && next.startTime <= time
    }

    func beginLine(_ line: any MusicNPSyncedLyricsLine, at elapsed: Double, delay: Double, immediate: Bool) {
        selectedLines = [line]
        nextLine = lyrics?.line(after: line)
        delegate?.syncedLyricsManager(self, didBegin: line, at: elapsed, delay: delay, immediate: immediate)
    }

    func selectNext(_ line: any MusicNPSyncedLyricsLine) {
        selectedLines.append(line)
        nextLine = lyrics?.line(after: line)
    }
}
