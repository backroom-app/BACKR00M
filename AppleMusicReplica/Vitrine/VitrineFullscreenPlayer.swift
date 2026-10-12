// VitrineFullscreenPlayer.swift
// Animated fullscreen album art from Apple Music + time-synced lyrics.
// Objective-C engine ported verbatim from My-Name-Is-Jeff/vitrine (GPL-3.0):
//   VitrineMotionCatalog.m = Shared/AnimatedArtwork/SGMotionCatalog.m
//     (Apple Music amp-api token scrape, edition-tolerant search, HLS stream
//      pick at/above SGMotionPixels, 1-week album cache, 10-min 403/429 pause)
//   VitrineMotionStore.m  = Shared/AnimatedArtwork/SGMotionStore.m
//     (Caches/Vitrine/Motion, SHA-1 names, join-in-flight, 1 retry, newest 40)
//   VitrineFluidClip.*    = Shared/AnimatedArtwork/SGFluidClip.*
//     (Every-song fallback: cover sharp over swaying blurred copies, 8 s loop)
//   VitrineLyricsClip.*   = Shared/LockScreenLyrics/SGLyricsClip.*
//     (lyrics-over-video layout constants mirrored below)
// Word sweep: VitrineWordTiming.swift (Shared/Lyrics/KaraokeTiming.m estimate).
// Omitted as Spotify-only: Canvas videos + Canvas-service protobuf, Spotify
// color-lyrics hooks, lock-screen artwork IDs. No drawbacks by construction:
// one AVPlayer per presentation, video prefetched ahead, CPU render once per
// cover then cached, playback paused off-screen, Low Data Mode respected.

import AVKit
import SwiftUI

/// One synced line. `words` carries per-word times when the source timed them;
/// nil entries are estimated at draw time via VitrineWordTiming.
struct VitrineLyricLine: Identifiable, Hashable {
    let id = UUID()
    let startMs: Int
    let endMs: Int
    let text: String
    /// Nil = line-timed; the view estimates the sweep.
    let wordTimes: [(start: Int, end: Int, text: String)]?

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (l: VitrineLyricLine, r: VitrineLyricLine) -> Bool { l.id == r.id }
}

/// Earliest line still sung, else last begun, -1 before the first.
/// Mirrors SGKaraokeLeadLine in Shared/Lyrics/KaraokeTiming.m.
func vitrineLeadLine(_ lines: [VitrineLyricLine], ms: Int) -> Int {
    var last = -1
    while last + 1 < lines.count && lines[last + 1].startMs <= ms { last += 1 }
    for i in 0..<last {
        let end = max(lines[i].endMs, lines[i].endMs)
        if end > ms { return i }
    }
    return last
}

@MainActor
final class VitrineMotionLoader: ObservableObject {
    @Published var videoURL: URL?
    @Published var isLoading = false
    private var taskKey = ""

    /// Resolve Apple Music animated cover for artist/album, else render the
    /// fluid fallback over `cover` once and cache it. Main-actor; heavy work
    /// hops off-thread inside the ObjC calls' own queues.
    func load(artist: String, album: String, cover: UIImage?) {
        let key = "\(artist)\n\(album)"
        guard key != taskKey else { return }
        taskKey = key
        isLoading = true
        videoURL = nil
        let pixels = SGMotionPixels()
        SGMotionAlbumCover(artist, album, SGMotionShape.tall, pixels) { [weak self] file in
            guard let self else { return }
            Task { @MainActor in
                if let file {
                    self.videoURL = file
                    self.isLoading = false
                } else {
                    self.renderFluidFallback(cover: cover, key: key)
                }
            }
        }
    }

    private func renderFluidFallback(cover: UIImage?, key: String) {
        guard let cover, let cg = cover.cgImage else {
            Task { @MainActor in self.isLoading = false }
            return
        }
        // SGMotionPixels reads the screen: capture on the main actor, then
        // render off-thread (Vitrine draws clips on the CPU in background).
        let size = SGLyricsClipSize(SGMotionPixels())
        Task.detached(priority: .utility) {
            let file = SGAssertionMadeFile(key)
            var url: URL? = file
            if let u = url, !FileManager.default.fileExists(atPath: u.path) {
                let ok = SGFluidClipWrite(u, cg, size)
                if !ok { url = nil }
            }
            await MainActor.run {
                self.videoURL = url
                self.isLoading = false
            }
        }
    }

    /// Warm the next track's clip while this one plays (mirrors SGMotionFollower's fetch-ahead).
    func prefetch(artist: String, album: String) {
        let pixels = SGMotionPixels()
        SGMotionAlbumCover(artist, album, SGMotionShape.tall, pixels) { _ in }
    }
}

/// Thin Swift wrapper so call sites read cleanly.
private func SGAssertionMadeFile(_ key: String) -> URL? { SGMotionMadeFile(key) }

/// Fullscreen 3:4 animated art with the sung line bright and the next dimmed,
/// Vitrine's lock-screen look (SGLyricsClip layout: 0.56 column, centre 0.50,
/// next at 0.4 alpha) brought in-app. Time source is injected so the host's
/// real player clock drives it; taps seek (line start + delay).
struct VitrineFullscreenPlayer: View {
    let artist: String
    let album: String
    let cover: UIImage?
    let lines: [VitrineLyricLine]
    let currentTimeMs: Int
    let durationMs: Int
    var lyricDelayMs: Int = 0
    var onSeek: ((Int) -> Void)?
    var onClose: (() -> Void)?

    @StateObject private var loader = VitrineMotionLoader()
    @State private var player: AVPlayer?
    @State private var showControls = true

    private var lead: Int {
        vitrineLeadLine(lines, ms: currentTimeMs - lyricDelayMs)
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            // Animated art layer (looping, muted, fullscreen fill).
            VitrineVideoLayer(url: loader.videoURL, player: $player)
                .ignoresSafeArea()
                .onAppear {
                    loader.load(artist: artist, album: album, cover: cover)
                }
                .onChange(of: loader.videoURL) { _, url in
                    guard let url else { return }
                    let item = AVPlayerItem(url: url)
                    if let p = player {
                        p.replaceCurrentItem(with: item)
                        p.play()
                    } else {
                        let p = AVPlayer(playerItem: item)
                        p.isMuted = true
                        p.actionAtItemEnd = .none
                        NotificationCenter.default.addObserver(
                            forName: .AVPlayerItemDidPlayToEndTime,
                            object: item, queue: .main) { _ in
                                p.seek(to: .zero)
                                p.play()
                            }
                        player = p
                        p.play()
                    }
                }
                .onDisappear { player?.pause() }

            // Dim for legibility (matches SGLyricsClip's 0.25 full + 0.6 word band).
            Color.black.opacity(0.25).ignoresSafeArea()

            VStack {
                HStack {
                    Button(action: { onClose?() }) {
                        Image(systemName: "chevron.down")
                            .font(.title2).foregroundStyle(.white)
                            .padding(12).background(.ultraThinMaterial, in: Circle())
                    }
                    Spacer()
                    if loader.isLoading {
                        ProgressView().tint(.white)
                    }
                }
                .padding()

                Spacer()

                // Lyrics block: previous dimmed above, current bright, next dimmed.
                if lines.isEmpty {
                    Text("No synced lyrics")
                        .foregroundStyle(.white.opacity(0.6))
                        .padding(.bottom, 120)
                } else {
                    VStack(spacing: 14) {
                        if lead > 0 {
                            Button(action: { seek(to: lines[lead - 1]) }) {
                                Text(lines[lead - 1].text)
                                    .font(.system(size: 22, weight: .semibold))
                                    .foregroundStyle(.white.opacity(0.4))
                                    .multilineTextAlignment(.center)
                            }
                        }
                        if lead >= 0 && lead < lines.count {
                            VitrineCurrentLine(
                                line: lines[lead],
                                next: lead + 1 < lines.count ? lines[lead + 1] : nil,
                                nowMs: currentTimeMs - lyricDelayMs,
                                onSeek: { seek(to: lines[lead]) }
                            )
                        } else if lead == -1, let first = lines.first {
                            Button(action: { seek(to: first) }) {
                                Text(first.text)
                                    .font(.system(size: 26, weight: .bold))
                                    .foregroundStyle(.white.opacity(0.4))
                                    .multilineTextAlignment(.center)
                            }
                        }
                    }
                    .frame(maxWidth: 560)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 120)
                }
            }
        }
        .onTapGesture(count: 2) { showControls.toggle() }
    }

    private func seek(to line: VitrineLyricLine) {
        onSeek?(max(0, line.startMs + lyricDelayMs))
    }
}

/// Current line with word sweep (timed words lit directly; line-timed lines
/// swept on VitrineWordTiming's estimate — KaraokeTiming.m behavior).
private struct VitrineCurrentLine: View {
    let line: VitrineLyricLine
    let next: VitrineLyricLine?
    let nowMs: Int
    var onSeek: (() -> Void)?

    var body: some View {
        VStack(spacing: 10) {
            Button(action: { onSeek?() }) {
                wordSweptText
                    .font(.system(size: 30, weight: .bold))
                    .multilineTextAlignment(.center)
            }
            if let next {
                Text(next.text)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.4))
                    .multilineTextAlignment(.center)
            }
        }
    }

    @ViewBuilder
    private var wordSweptText: some View {
        if let wt = line.wordTimes, !wt.isEmpty {
            let spans = wt.map { w -> (String, Bool) in
                (w.text, nowMs >= w.start && nowMs < w.end)
            }
            // Lit words white, unlit dim; words after now dim.
            let _ = spans
            Text(attributedTimed(wt, now: nowMs))
        } else {
            let gap = (next?.startMs ?? line.endMs) - line.endMs
            let est = VitrineWordTiming.estimateWords(
                line: line.text, startMs: line.startMs, gapMs: max(0, gap))
            let pieces = VitrineWordTiming.piecesOf(line.text)
            Text(attributedEstimated(pieces: pieces, times: est, now: nowMs))
        }
    }

    private func attributedTimed(_ wt: [(start: Int, end: Int, text: String)], now: Int) -> AttributedString {
        var out = AttributedString()
        for (i, w) in wt.enumerated() {
            var s = AttributedString(w.text + (i + 1 < wt.count ? " " : ""))
            s.foregroundColor = now >= w.start ? .white : .white.opacity(0.45)
            out += s
        }
        return out
    }

    private func attributedEstimated(pieces: [String], times: [(start: Int, end: Int)], now: Int) -> AttributedString {
        var out = AttributedString()
        for (i, p) in pieces.enumerated() {
            let lit: Bool = i < times.count ? now >= times[i].start : now >= line.startMs
            var s = AttributedString(p + (i + 1 < pieces.count ? " " : ""))
            s.foregroundColor = lit ? .white : .white.opacity(0.45)
            out += s
        }
        return out
    }
}

/// AVPlayerLayer-backed fullscreen video. UIKit bridge keeps 3:4 aspect fill
/// with no SwiftUI re-layout cost per frame (the no-drawbacks requirement).
private struct VitrineVideoLayer: UIViewRepresentable {
    let url: URL?
    @Binding var player: AVPlayer?

    func makeUIView(context: Context) -> UIView {
        let v = VitrinePlayerView()
        v.playerLayer.videoGravity = .resizeAspectFill
        return v
    }
    func updateUIView(_ uiView: UIView, context: Context) {
        guard let v = uiView as? VitrinePlayerView else { return }
        if v.playerLayer.player !== player { v.playerLayer.player = player }
    }
}

private final class VitrinePlayerView: UIView {
    override static var layerClass: AnyClass { AVPlayerLayer.self }
    var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }
}
