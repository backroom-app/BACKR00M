import Combine
import MediaPlayer
import UIKit

/// "Lyrics on the lock screen" (the spoti.pw feature): the current lyric
/// line takes the artwork's place on the lock screen, with the next line
/// underneath, updating as the song plays.
///
/// Implementation rides the app's existing lock-screen artwork slot: each
/// line change renders a still (current line large, next line dim) and the
/// next `updateNowPlayingInfo` heartbeat (0.2 s) publishes it as
/// `MPMediaItemPropertyArtwork`. The system swaps the lock-screen art
/// live — no unlock, no Live Activity needed. The upgrade path (true
/// word-level motion via `MPMediaItemAnimatedArtwork` clips or an ActivityKit
/// widget) is documented in GOAL.md as phase 2; this build ships the still.
///
/// Enabled by the Mod Settings switch; disabled = the regular artwork path
/// (byte-identical to today).
@MainActor
final class LyricLockScreenService {
    static let shared = LyricLockScreenService()

    private var trackID: String?
    private var lyrics: Lyrics?
    private var activeIndex: Int?
    private var loadTask: Task<Void, Never>?
    private var clockCancellable: AnyCancellable?
    /// Bounded render cache — one bitmap per (track, line) shown, ~200 KB each.
    private var renderCache: [String: MPMediaItemArtwork] = [:]
    private let renderCacheLimit = 24

    private init() {}

    /// Wire to the playing track: fetch lyrics, watch the playback clock,
    /// render on line changes. Cheap to call repeatedly (track change guard).
    func startMonitoring(player: PlaybackCoordinator, track: MediaItem?) {
        guard ModSettings.shared.lockScreenLyrics else { return }
        guard track?.id != trackID else { return }
        stopMonitoring()
        guard let track else { return }
        trackID = track.id
        loadTask = Task { [weak self] in
            let resolved = await LyricsService.lyrics(for: track)
            guard let self, self.trackID == track.id else { return }
            self.lyrics = (resolved?.isSynced ?? false) ? resolved : nil
            self.activeIndex = nil
            // The clock drives line changes; the subscription lives until the
            // next track swap (pauses just stop the index from moving).
            self.clockCancellable = player.clock.$time
                .removeDuplicates { abs($0 - $1) < 0.15 }
                .sink { [weak self] time in self?.update(at: time) }
        }
    }

    func stopMonitoring() {
        loadTask?.cancel()
        loadTask = nil
        clockCancellable?.cancel()
        clockCancellable = nil
        trackID = nil
        lyrics = nil
        activeIndex = nil
    }

    /// The lyric artwork for the playing track, or nil when the feature is
    /// off / no synced lyrics / not this track (the caller falls back to the
    /// regular artwork — the priority chain lives in updateNowPlayingInfo).
    func artwork(for track: MediaItem) -> MPMediaItemArtwork? {
        guard ModSettings.shared.lockScreenLyrics,
              track.id == trackID,
              let lyrics, lyrics.isSynced,
              let index = activeIndex,
              lyrics.lines.indices.contains(index) else {
            return nil
        }
        let key = "\(track.id)#\(index)"
        if let cached = renderCache[key] { return cached }
        let current = lyrics.lines[index]
        let next = index + 1 < lyrics.lines.count ? lyrics.lines[index + 1] : nil
        let image = Self.render(current: current.text, next: next?.text)
        let artwork = Self.makeArtwork(image)
        if renderCache.count >= renderCacheLimit {
            renderCache.removeAll(keepingCapacity: true)
        }
        renderCache[key] = artwork
        return artwork
    }

    /// Builds the artwork OFF the main actor. This is mandatory, not style:
    /// MediaPlayer invokes the request handler on a BACKGROUND queue, and a
    /// closure formed inside a @MainActor context inherits that isolation —
    /// calling it off-main traps in `dispatch_assert_queue` (crash-proven:
    /// SIGTRAP, frame in `LyricLockScreenService.artwork(for:)` →
    /// dispatch_assert_queue via libswift_Concurrency). A `nonisolated`
    /// enclosing context makes the closure nonisolated too.
    private nonisolated static func makeArtwork(_ image: UIImage) -> MPMediaItemArtwork {
        MPMediaItemArtwork(boundsSize: image.size) { _ in image }
    }

    /// Clock tick → active line (the LyricsPane rule: the LAST line whose
    /// timestamp has passed, tolerant of interleaved/overlapping lines).
    private func update(at time: TimeInterval) {
        guard let lyrics, lyrics.isSynced else { return }
        let newIndex = Self.activeLineIndex(in: lyrics, at: time)
        if newIndex != activeIndex {
            activeIndex = newIndex
            // Heartbeat republish picks the new render up within 0.2 s.
            MusicBackend.shared.player.republishNowPlaying()
        }
    }

    /// Pure active-line selection (extracted for unit tests): the last line
    /// whose timestamp has passed at `time + 0.08`, scanning the whole list
    /// rather than stopping at the first future line — multilingual and
    /// duet tracks interleave overlapping or out-of-order lines.
    nonisolated static func activeLineIndex(in lyrics: Lyrics, at time: TimeInterval) -> Int? {
        guard lyrics.isSynced else { return nil }
        let now = time + 0.08
        var best: (index: Int, time: TimeInterval)?
        for (index, line) in lyrics.lines.enumerated() {
            guard let lineTime = line.time, lineTime <= now else { continue }
            if best == nil || lineTime >= best!.time { best = (index, lineTime) }
        }
        return best?.index
    }

    // MARK: Rendering

    nonisolated private static let canvasSize = CGSize(width: 900, height: 1200) // 3:4, the preferred slot

    nonisolated private static func render(current: String, next: String?) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: canvasSize)
        return renderer.image { context in
            let bg = UIColor.black
            bg.setFill()
            context.fill(CGRect(origin: .zero, size: canvasSize))

            let inset: CGFloat = 64
            let maxWidth = canvasSize.width - inset * 2

            func drawLine(_ text: String, size: CGFloat, weight: UIFont.Weight,
                          color: UIColor, top: CGFloat, maxLines: Int) -> CGFloat {
                let paragraph = NSMutableParagraphStyle()
                paragraph.lineBreakMode = .byWordWrapping
                let attributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: size, weight: weight),
                    .foregroundColor: color,
                    .paragraphStyle: paragraph,
                ]
                let bounds = (text as NSString).boundingRect(
                    with: CGSize(width: maxWidth, height: .greatestFiniteMagnitude),
                    options: [.usesLineFragmentOrigin, .usesFontLeading],
                    attributes: attributes, context: nil)
                let drawRect = CGRect(x: inset, y: top,
                                      width: maxWidth,
                                      height: min(bounds.height, CGFloat(maxLines) * size * 1.22))
                (text as NSString).draw(in: drawRect, withAttributes: attributes)
                return drawRect.height
            }

            // Current line: large, bold, dominant; next line dim beneath —
            // the spec's "current line takes the place of the artwork … with
            // the next line underneath".
            let currentHeight = drawLine(current, size: 72, weight: .bold,
                                         color: .white, top: canvasSize.height * 0.42,
                                         maxLines: 4)
            if let next, !next.isEmpty {
                drawLine(next, size: 44, weight: .semibold,
                         color: UIColor.white.withAlphaComponent(0.45),
                         top: canvasSize.height * 0.42 + currentHeight + 36,
                         maxLines: 2)
            }
        }
    }
}
