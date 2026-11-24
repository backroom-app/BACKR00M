import SwiftUI
import TipKit
import UniformTypeIdentifiers

// MARK: - Lyrics

/// Synced lyrics in the queue/history slot.
///
/// The pane observes the playback clock itself (nothing else in the overlay
/// does) and walks the lyric list instead of running a per-line timer: the
/// active line is simply the last one whose timestamp has passed, which stays
/// correct through seeks, pauses and scrubs for free.
///
/// Lyrics come from `LyricsService`, which falls through LRCLIB's line-level
/// entries to Unison's word-level TTML where the community has them. Unsynced
/// results (plain text, no timestamps) render as a static, dimmed block with no
/// highlighting.
///
/// A second, non-blocking pass (`LyricsService.GeniusMeanings`) stamps Genius
/// annotations onto the resolved lines: annotated lines get a dotted underline
/// and tapping one opens the meaning in a bubble instead of seeking.
///
/// Unlike the queue and history lists, this pane never collapses the header:
/// the overlay is opened straight into lyrics and the artwork row is the only
/// context on screen, so it stays put instead of folding away on scroll.
struct LyricsPane: View {
    let track: MediaItem?
    @State private var lyricTips = TipGroup(.ordered) {
        LyricsReloadTip()
        LyricsStarTip()
        LyricsOffsetTip()
        LyricsAttachTip()
    }
    // FIX(lyrics-clock): must OBSERVE the clock, not just hold it. As a
    // plain `let` the pane never subscribed to the 0.2s tick, so activeIndex
    // (and the per-word fill) only recomputed when something else happened
    // to re-render the pane — the white highlight froze on stale lines
    // ("active lyrics don't always update"). Only the pane subscribes: the
    // header, pills and lists above must NOT re-render 5x a second (that's
    // the whole point of PlaybackClock being its own ObservableObject).
    // (Not `private`: the memberwise init must stay callable with `clock:`
    // from QueueHeaderOverlay — and the struct itself is file-private.)
    @ObservedObject var clock: PlaybackClock
    let onSeek: (TimeInterval) -> Void
    /// Reports scroll edges so the parent's fade mask matches this pane's list.
    let onEdges: (Bool, Bool) -> Void
    /// Switch the overlay back to the queue pane.
    let onBack: () -> Void

    @State private var lyrics: Lyrics?
    @State private var loading = false
    /// Distinct provider versions for the refresh button to cycle through
    /// (grouped by LyricsService — near-identical sheets merged).
    @State private var candidates: [Lyrics] = []
    /// True while a refresh is resolving all providers.
    @State private var refreshing = false
    @State private var atTop = true
    @State private var atBottom = false
    /// True while the finger is on the lyrics (or for a beat after it
    /// lifts): the autoplay follow stands down so the finger's pan is never
    /// hijacked by a programmatic scrollTo. FIX(lyrics-tap).
    @State private var userScrolling = false
    /// The currently open Genius annotation: which line it hangs under and the
    /// meaning text. A struct (not the obvious tuple) so it is `Equatable` and
    /// can drive `.animation(value:)` — only one is ever open, `nil` = closed.
    @State private var selectedMeaning: OpenMeaning?
    @State private var touchPoint = TouchPoint()
    @State private var paneFrame: CGRect = .zero
    @State private var meaningAnchor: CGPoint = .zero

    private final class TouchPoint {
        var global: CGPoint = .zero
    }
    @State private var showAttachLyrics = false
    @State private var showOffsetPopover = false
    @State private var timingOffset: TimeInterval = 0
    /// 20 Hz mirror of the playback clock for lyric flips (see onReceive).
    @State private var lyricNow: TimeInterval = 0
    private let lyricTimer = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()

    private struct OpenMeaning: Equatable, Identifiable {
        let lineIndex: Int
        let text: String
        var id: Int { 0 }
    }

    /// Index of the line that should read as "now" — the last line whose
    /// timestamp has passed. Multilingual and multi-artist tracks interleave
    /// lines that overlap or start slightly out of order, so this scans the
    /// whole list rather than stopping at the first line still in the future.
    private var activeIndex: Int? {
        guard let lyrics, lyrics.isSynced else { return nil }
        // Exact data timings (no lookahead): `lyricNow` ticks at 20 Hz, so
        // flips land within a frame or two of the providers' timestamps.
        let now = lyricNow
        var best: (index: Int, time: TimeInterval)?
        for (index, line) in lyrics.lines.enumerated() {
            guard let time = line.time, time <= now else { continue }
            if best == nil || time >= best!.time { best = (index, time) }
        }
        return best?.index
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // FIX(lyrics-badge): the "Synced"/"Word-synced" badge is gone —
            // nothing else in the overlay advertises its data source, and the
            // word-fill effect speaks for itself.
            subheadRow(title: lyricsTitle) {
                HStack(spacing: 12) {
                    // Offset, attach and favorite only make sense for a file
                    // on disk: a streaming track's lyrics can't be edited or pinned.
                    if isOfflineTrack {
                        offsetButton
                        attachButton
                    }
                    refreshButton
                    if isOfflineTrack { starButton }
                }
            }
            .padding(.top, 20.3)

            content
        }
        .sheet(isPresented: $showAttachLyrics) {
            if let track {
                AttachLyricsSheet(track: track) { attached in
                    lyrics = attached
                }
            }
        }
        .popover(isPresented: $showOffsetPopover) {
            if let track {
                LyricOffsetPopoverView(trackID: track.id, offset: $timingOffset)
            }
        }
        .task(id: track?.id) { await load() }
        // 20 Hz lyric clock: the shared playback clock ticks at 5 Hz, which
        // quantizes every line/word flip to ±0.2 s (the "late" feel). This
        // mirrors it at 50 ms so flips match the data's exact timings; same
        // value when paused (no churn), gated to synced sheets only.
        .onReceive(lyricTimer) { _ in
            guard lyrics?.isSynced == true else { return }
            lyricNow = clock.time + timingOffset
        }
    }

    /// Refresh: re-resolve every provider and show the next genuinely
    /// DIFFERENT version (near-identical sheets were merged by the service,
    /// so each tap is a new text, not the same words from another source).
    /// The pick sticks for the session; star persists it across launches.
    private var refreshButton: some View {
        HeaderTrailingIcon(systemName: "arrow.clockwise") {
            guard let track else { return }
            refreshing = true
            Task {
                let fresh = await LyricsService.candidates(for: track)
                candidates = fresh
                if let current = lyrics,
                   let i = fresh.firstIndex(where: {
                       LyricsService.lyricSimilarity($0, current) >= 0.9
                   }) {
                    let next = fresh[(i + 1) % fresh.count]
                    lyrics = next
                    LyricsService.adoptCandidate(next, for: track)
                } else if let first = fresh.first {
                    lyrics = first
                    LyricsService.adoptCandidate(first, for: track)
                }
                refreshing = false
            }
        }
        .opacity(refreshing ? 0.4 : 1.0)
        .disabled(track == nil || refreshing)
        .accessibilityLabel("Try different lyrics")
        .popoverTip(lyricTips.currentTip as? LyricsReloadTip, arrowEdge: .top)
    }

    /// Star: pin the on-screen sheet for this track forever (e.g. the
    /// unreleased version's words over the released version's). Tap again
    /// to unpin and let the provider chain decide.
    private var starButton: some View {
        HeaderTrailingIcon(systemName: isStarred ? "star.fill" : "star", tint: isStarred ? ModSettings.themePink : .white) {
            guard let track, let shown = lyrics else { return }
            if LyricsService.lyricOverride(for: track) != nil {
                LyricsService.setLyricOverride(nil, for: track)
                Task { lyrics = await LyricsService.lyrics(for: track) }
            } else {
                LyricsService.setLyricOverride(shown, for: track)
            }
        }
        .disabled(track == nil || lyrics == nil)
        .accessibilityLabel(isStarred ? "Unpin these lyrics" : "Always use these lyrics")
        .popoverTip(lyricTips.currentTip as? LyricsStarTip, arrowEdge: .top)
    }

    private var isOfflineTrack: Bool { track?.localFileURL != nil }

    private var isStarred: Bool {
        guard let track else { return false }
        return LyricsService.lyricOverride(for: track) != nil
    }

    /// Attach custom lyrics (.lrc / .ttml file, clipboard paste, or manual query).
    private var attachButton: some View {
        HeaderTrailingIcon(systemName: "paperclip") {
            showAttachLyrics = true
        }
        .disabled(track == nil)
        .accessibilityLabel("Attach lyrics to this song")
        .popoverTip(lyricTips.currentTip as? LyricsAttachTip, arrowEdge: .top)
    }

    /// Per-track lyric timing offset button (`±s`).
    private var offsetButton: some View {
        Button {
            showOffsetPopover = true
        } label: {
            HStack(spacing: 2) {
                Image(systemName: "timer")
                    .font(.system(size: 13, weight: .semibold))
                if abs(timingOffset) >= 0.05 {
                    Text(String(format: "%+.1fs", timingOffset))
                        .font(.system(size: 11, weight: .bold))
                        .monospacedDigit()
                }
            }
            .foregroundStyle(.white)
            .frame(height: 21, alignment: .trailing)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(track == nil || lyrics == nil)
        .accessibilityLabel("Adjust lyric timing offset")
        .popoverTip(lyricTips.currentTip as? LyricsOffsetTip, arrowEdge: .top)
    }

    private func meaningIndices(_ lyrics: Lyrics) -> [Int] {
        lyrics.lines.indices.filter { lyrics.lines[$0].meaning != nil }
    }

    private func openMeaning(at index: Int) {
        guard let lyrics, lyrics.lines.indices.contains(index),
              let meaning = lyrics.lines[index].meaning else { return }
        LyricMeaningTip().invalidate(reason: .actionPerformed)
        meaningAnchor = clampedToPane(touchPoint.global)
        selectedMeaning = OpenMeaning(lineIndex: index, text: meaning)
    }

    private func clampedToPane(_ global: CGPoint) -> CGPoint {
        CGPoint(
            x: min(max(global.x - paneFrame.minX, 0), paneFrame.width),
            y: min(max(global.y - paneFrame.minY, 0), paneFrame.height)
        )
    }

    private static let popoverMeaningLimit = 90

    private func isPopoverMeaning(_ text: String) -> Bool {
        text.count <= Self.popoverMeaningLimit
    }

    private var sheetMeaning: Binding<OpenMeaning?> {
        Binding(
            get: { selectedMeaning.flatMap { isPopoverMeaning($0.text) ? nil : $0 } },
            set: { selectedMeaning = $0 }
        )
    }

    private var popoverMeaningOpen: Binding<Bool> {
        Binding(
            get: { selectedMeaning.map { isPopoverMeaning($0.text) } ?? false },
            set: { shown in
                if !shown { selectedMeaning = nil }
            }
        )
    }

    private var meaningArrowEdge: Edge {
        touchPoint.global.y < UIScreen.main.bounds.height / 2 ? .top : .bottom
    }

    private func sheetIndices(_ lyrics: Lyrics) -> [Int] {
        meaningIndices(lyrics).filter { !isPopoverMeaning(lyrics.lines[$0].meaning ?? "") }
    }

    private func sheetPage(_ lyrics: Lyrics) -> Binding<Int> {
        Binding(
            get: { sheetIndices(lyrics).firstIndex(of: selectedMeaning?.lineIndex ?? -1) ?? 0 },
            set: { page in
                let all = sheetIndices(lyrics)
                guard all.indices.contains(page) else { return }
                let index = all[page]
                selectedMeaning = OpenMeaning(lineIndex: index, text: lyrics.lines[index].meaning ?? "")
            }
        )
    }

    private var geniusSearchURL: URL? {
        guard let track else { return nil }
        var c = URLComponents(string: "https://genius.com/search")
        c?.queryItems = [URLQueryItem(name: "q", value: "\(track.title) \(track.artistName)")]
        return c?.url
    }

    @ViewBuilder
    private var content: some View {
        if let lyrics, !lyrics.lines.isEmpty {
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        let firstMeaning = lyrics.lines.firstIndex { $0.meaning != nil }
                        ForEach(Array(lyrics.lines.enumerated()), id: \.element.id) { index, line in
                            lyricLine(line, index: index, isActive: index == activeIndex)
                                .popoverTip(index == firstMeaning ? LyricMeaningTip() : nil, arrowEdge: .top)
                                .id(index)
                        }
                    }
                    .padding(.top, 18.7)
                    .padding(.bottom, 80)
                    .padding(.leading, 33)
                    .padding(.trailing, 33)
                }
                // FIX(lyrics-cutoff): the pane fills the overlay's remaining
                // height, so its scroll ran UNDER the playback bar (bar glass
                // over lyric text, no fade — a clipped line rendered as a
                // translucent ghost over the bar). Give the lyrics the queue
                // list's EXACT bottom cutoff: 530 (just above the bar at ~541)
                // with the same ListFadeMask fade the queue uses. The lyrics
                // slot has NO pills row (pane sits straight under the header),
                // so its own top is 79+72+41.3 ≈ 192 → 338pt reaches 530.
                .frame(height: 338, alignment: .top)
                .onScrollPhaseChange { _, phase in
                    userScrolling = phase == .tracking || phase == .interacting || phase == .decelerating
                }
                .scrollEdgeTracker(onEdgeChange: { top, bottom in
                    atTop = top
                    atBottom = bottom
                    onEdges(top, bottom)
                })
                .mask(ListFadeMask(atTop: atTop, atBottom: atBottom))
                .simultaneousGesture(
                    DragGesture(minimumDistance: 0, coordinateSpace: .global)
                        .onChanged { touchPoint.global = $0.location }
                )
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { paneFrame = $0 }
                .overlay(alignment: .topLeading) {
                    Color.clear
                        .frame(width: 1, height: 1)
                        .allowsHitTesting(false)
                        .popover(isPresented: popoverMeaningOpen, attachmentAnchor: .rect(.bounds), arrowEdge: meaningArrowEdge) {
                            VStack(alignment: .leading, spacing: 12) {
                                MeaningContent(meaning: selectedMeaning?.text ?? "")
                                if let geniusSearchURL {
                                    GeniusButton(url: geniusSearchURL)
                                }
                            }
                            .arrowPopoverStyle(width: 290)
                            .presentationCompactAdaptation(.popover)
                        }
                        .position(meaningAnchor)
                }
                .sheet(item: sheetMeaning) { _ in
                    MeaningSheet(texts: sheetIndices(lyrics).compactMap { lyrics.lines[$0].meaning },
                                 geniusURL: geniusSearchURL,
                                 page: sheetPage(lyrics))
                }
                // FIX(lyrics-follow): the follow must be armed by a TAP, not
                // blocked by one. The old guard disabled all follow once the
                // user had EVER tapped a line, so after a jump the highlight
                // stayed gray and the view never re-centred. Now every tap
                // (re)arms: the tapped line renders white immediately (its
                // time is now), and the next line tick scrolls from it.
                .onChange(of: activeIndex, initial: true) { _, index in
                    guard let index, !userScrolling else { return }
                    withAnimation(.easeInOut(duration: 0.35)) {
                        proxy.scrollTo(index, anchor: .center)
                    }
                }
            }
        } else if loading {
            placeholder("Looking for lyrics…")
        } else {
            VStack(spacing: 14) {
                placeholder("No lyrics for this song.")
                if track != nil {
                    Button {
                        showAttachLyrics = true
                    } label: {
                        Label("Attach Lyrics…", systemImage: "paperclip")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(Capsule().fill(.white.opacity(0.16)))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func lyricLine(_ line: LyricLine, index: Int, isActive: Bool) -> some View {
        // Synced lines are tap targets (seek there); a line carrying a Genius
        // meaning taps to open the annotation bubble INSTEAD of seeking — the
        // annotation is that line's whole affordance, and "what does this mean"
        // beats "play from here" for a line someone took the trouble to
        // annotate. (A long-press alternative was considered and dropped: it is
        // undiscoverable next to these .plain buttons and duplicates the tap.)
        // Tapping the open line again closes its bubble. Unsynced text stays
        // inert unless it carries a meaning.
        // Tap seeks (every synced line, annotated or not); HOLD an underlined
        // line for its Genius meaning in a glass popover (owner).
        Group {
            // Background/accent vocals (a line that is entirely parenthesized
            // like "(808 Mafia)" or bracketed like "[hook]") sit on their
            // own line, right-aligned — Apple's own backing-vocal treatment.
            // The line still participates in the normal active/inactive flow;
            // only the alignment changes.
            let isBackdrop = Self.isBackdropVocal(line.text)
            VStack(alignment: isBackdrop ? .trailing : .leading, spacing: 2) {
                lineText(line, isActive: isActive)
                    .textRenderer(LiftRenderer())
                    // Word-landing smooth: the sung count ticks per word, so
                    // the newly-sung word's color + lift interpolate instead
                    // of snapping (other lines' counts never change, so only
                    // the active line animates).
                    .animation(.easeInOut(duration: 0.28), value: sungWordCount(line))
                    // FIX(lyrics-size): matched to the real app screenshot
                    // ("Lyrics UI iOS 18.png", 1170x2532): cap ink 66px → ~31pt
                    // bold, line pitch ~110px → 36.7pt. Every line the same size —
                    // contrast comes from the accent fill + opacity only.
                    .font(.system(size: 30, weight: .bold))
                    .multilineTextAlignment(isBackdrop ? .trailing : .leading)
                // Auto-translation (QQ `trans`, aligned 1:1): a quiet line
                // under the lyric, never tappable on its own.
                if let translation = line.translation, !translation.isEmpty {
                    Text(translation)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.white.opacity(isActive ? 0.75 : 0.4))
                        .multilineTextAlignment(isBackdrop ? .trailing : .leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: isBackdrop ? .trailing : .leading)
            .padding(.vertical, 2)
            .contentShape(Rectangle())
        }
        .onTapGesture { if let time = line.time { onSeek(time) } }
        .onLongPressGesture(minimumDuration: 0.35) { openMeaning(at: index) }
        .animation(.easeInOut(duration: 0.22), value: isActive)
        .accessibilityAddTraits(line.time != nil ? .isButton : [])
        .accessibilityAction(named: "Show meaning") { openMeaning(at: index) }
    }

    /// The line as styled text: word-synced fill-in plus the Genius dotted
    /// underline when the line carries a meaning.
    private func lineText(_ line: LyricLine, isActive: Bool) -> Text {
        let base = lineBody(line, isActive: isActive)
        guard line.meaning != nil else { return base }
        // Genius annotation: a dotted underline straight from Text.LineStyle
        // (iOS 16+) — no custom shape needed. It hugs the glyphs and wraps with
        // them, exactly like Apple Music's own annotation affordance, so it
        // cannot shift layout. It composes through the per-word spans below
        // untouched: those override color only. `underlineStyle` is a View
        // modifier, not a Text one — `underline(_:pattern:)` keeps the
        // function's `Text` return type intact.
        return base.underline(true, pattern: .dot)
    }

    /// The line as styled text. On a word-synced ACTIVE line, each token
    /// flips from bright white to the accent color and raises a touch as its
    /// time passes (verified against the real app's recording: sung words
    /// render in the album accent — pink on GIVĒON — upcoming words stay
    /// white, past lines sit gray). Non-word-synced active lines are plain
    /// white; inactive lines are the gray "already sung / not yet" tone.
    private func lineBody(_ line: LyricLine, isActive: Bool) -> Text {
        guard isActive, !line.words.isEmpty else {
            return Text(line.text).foregroundColor(.white.opacity(isActive ? 1 : 0.42))
        }
        let now = lyricNow
        var composed = Text("")
        for word in line.words {
            let sung = word.start <= now
            composed = composed + Text(word.text)
                // Sung tokens read full white; upcoming ones sit at the
                // unfocused line tone — the line fills left to right with
                // light, not color.
                .foregroundColor(.white.opacity(sung ? 1 : 0.42))
                // FIX(lyrics-raise): the subtle per-word lift Apple's lyrics
                // do as each word lands. Drawn by LiftRenderer, not
                // baselineOffset: an offset made the line taller, so every
                // line below it moved down and back (owner: "inactive lyrics
                // moving up and down").
                .customAttribute(LiftedWord(lifted: sung))
        }
        return composed
    }

    /// The pane header reads the winning provider ("QQ Music • LRCLIB"
    /// style via altSources) once lyrics arrive — "Lyrics" until then.
    private var lyricsTitle: String {
        guard let lyrics, !lyrics.source.isEmpty else { return "Lyrics" }
        let others = lyrics.altSources.filter { !$0.isEmpty && $0 != lyrics.source }
        return ([lyrics.source] + others).joined(separator: " • ")
    }

    /// True when the whole line is a stage direction / backing vocal: fully
    /// wrapped in parens or brackets after trimming ("(808 Mafia)",
    /// "[chorus]"). Inline asides ("whoa (yeah)") stay left-aligned.
    private static func isBackdropVocal(_ text: String) -> Bool {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard t.count >= 2 else { return false }
        guard let first = t.first, let last = t.last else { return false }
        return (first == "(" && last == ")") || (first == "[" && last == "]")
    }

    /// Words already sung in this line (drives the fill animation above).
    /// Same clock math as `lineBody` so the count ticks exactly when the
    /// word flips.
    private func sungWordCount(_ line: LyricLine) -> Int {
        line.words.filter { $0.start <= lyricNow }.count
    }

    private func subheadRow(title: String, @ViewBuilder trailing: () -> some View) -> some View {
        HStack(spacing: 8) {
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
                .frame(height: 21, alignment: .top)
            Spacer(minLength: 8)
            trailing()
        }
        .padding(.horizontal, 33)
        .frame(height: 21, alignment: .top)
    }

    private func backButton() -> some View {
        Button(action: onBack) {
            HStack(spacing: 3) {
                Text("Up Next").font(.system(size: 12, weight: .semibold))
                Image(systemName: "chevron.left").font(.system(size: 11, weight: .semibold))
            }
            .foregroundStyle(Palette.secondaryText)
            .frame(height: 16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Back to Continue Playing")
    }

    private func placeholder(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 17))
            .foregroundStyle(.white.opacity(0.65))
            .frame(maxWidth: .infinity)
            .padding(.top, 106) // same geometry as the other empty states
    }

    /// Resolve lyrics for the current track. `LyricsService` caches per track,
    /// so reopening the pane is instant.
    private func load() async {
        guard let track else {
            lyrics = nil
            return
        }
        lyrics = nil
        selectedMeaning = nil
        candidates = []
        refreshing = false
        timingOffset = LyricsService.timingOffset(for: track.id)
        loading = true
        defer { loading = false }
        lyrics = await LyricsService.lyrics(for: track)
        guard let resolved = lyrics else { return }
        // Meanings are a deliberate SECOND pass (Genius search + referents) and
        // never hold the lyrics hostage: they arrive when they arrive and
        // underline lines in place. The Task outlives the pane on purpose — if
        // the user closes it mid-fetch, the answer still warms GeniusMeanings'
        // per-track cache for next time. That also means a stale answer can
        // land after a track change, so it is checked against what's on screen
        // first: parsed lines get fresh UUIDs on every resolve, and a reset or
        // replaced `lyrics` means this answer arrived too late and is dropped.
        Task {
            guard let marked = await LyricsService.GeniusMeanings.annotated(resolved, for: track)
            else { return }
            guard self.lyrics?.lines.first?.id == resolved.lines.first?.id else { return }
            self.lyrics = marked
        }
    }
}

private struct MeaningSheet: View {
    let texts: [String]
    let geniusURL: URL?
    @Binding var page: Int
    @State private var pageHeights: [Int: CGFloat] = [:]
    @State private var heightProgress: CGFloat = 0
    @State private var heightDriver = FrameDriver()
    @State private var atTop = true
    @State private var atBottom = false
    @State private var buttonHeight: CGFloat = 0
    @State private var pageWidth: CGFloat = 390
    @State private var dragX: CGFloat = 0
    @State private var dragging = false
    @State private var armed = false
    @State private var hapticFired = false
    @State private var pendingPage: Int?
    @State private var heldNeighbor: Int?
    @State private var dragBase: CGFloat = 0
    @State private var slideStart = Date.distantPast
    @State private var slideDirection: CGFloat = 0
    @State private var caught = false
    @State private var rawDx: CGFloat = 0
    private static let armHaptic = UIImpactFeedbackGenerator(style: .soft)
    private static let textInset: CGFloat = 20
    private static let scrollEndMargin: CGFloat = 12

    private func sheetHeight(for index: Int) -> CGFloat? {
        guard let contentHeight = pageHeights[index], contentHeight > 0 else { return nil }
        return min(contentHeight + Self.scrollEndMargin + buttonHeight, UIScreen.main.bounds.height / 2)
    }

    private func canScroll(_ index: Int) -> Bool {
        guard let contentHeight = pageHeights[index] else { return false }
        return contentHeight + Self.scrollEndMargin + buttonHeight > UIScreen.main.bounds.height / 2 + 1
    }

    private var detent: PresentationDetent {
        guard let current = sheetHeight(for: page) else { return .medium }
        guard let neighbor = neighborIndex, let next = sheetHeight(for: neighbor), pageWidth > 0 else {
            return .height(current)
        }
        return .height(current + (next - current) * heightProgress)
    }

    private var neighborIndex: Int? {
        if let pendingPage { return pendingPage }
        guard dragX != 0 else { return heldNeighbor }
        let index = page + (dragX < 0 ? 1 : -1)
        return texts.indices.contains(index) ? index : nil
    }

    private func fireArmHaptic() {
        guard !hapticFired else { return }
        hapticFired = true
        Self.armHaptic.impactOccurred(intensity: 0.5)
        Self.armHaptic.prepare()
    }

    private func swipeChanged(_ dx: CGFloat) {
        if !dragging {
            dragging = true
            hapticFired = false
            Self.armHaptic.prepare()
            dragBase = 0
            caught = pendingPage != nil
            heldNeighbor = nil
            if pendingPage != nil {
                pendingPage = nil
                let travelled = 1 - exp(-Date().timeIntervalSince(slideStart) * 18)
                dragBase = slideDirection * pageWidth * CGFloat(min(1, travelled))
            }
        }
        rawDx = dx
        let total = dragBase + dx
        let canMove = total < 0 ? page < texts.count - 1 : page > 0
        dragX = canMove ? total : total / 4
        heightDriver.stop()
        heightProgress = pageWidth > 0 ? min(1, abs(dragX) / pageWidth) : 0
        let armAt = pageWidth * 0.15
        if canMove, !armed, abs(total) >= armAt {
            armed = true
            fireArmHaptic()
        } else if armed, abs(total) < armAt * 0.6 {
            armed = false
        }
    }

    private func swipeEnded() {
        defer { dragging = false; armed = false; caught = false; hapticFired = false }
        let index = page
        let target = caught
            ? (rawDx * slideDirection < -8 ? index : index + (slideDirection < 0 ? 1 : -1))
            : (armed ? index + (dragX < 0 ? 1 : -1) : index)
        guard target != index, texts.indices.contains(target) else {
            heldNeighbor = neighborIndex
            heightDriver.run(from: heightProgress, to: 0, duration: 0.3) { heightProgress = $0 }
            withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                dragX = 0
            } completion: {
                if dragX == 0 { heldNeighbor = nil }
            }
            return
        }
        fireArmHaptic()
        let direction: CGFloat = target > index ? -1 : 1
        pendingPage = target
        slideStart = Date()
        slideDirection = direction
        heightDriver.run(from: heightProgress, to: 1, duration: 0.2) { heightProgress = $0 }
        withAnimation(.spring(response: 0.2, dampingFraction: 0.9)) {
            dragX = direction * pageWidth
        } completion: {
            guard pendingPage == target else { return }
            pendingPage = nil
            var instant = Transaction()
            instant.disablesAnimations = true
            heightDriver.stop()
            withTransaction(instant) {
                page = target
                dragX = 0
                heightProgress = 0
            }
        }
    }

    private func pageView(_ index: Int) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Genius")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                MeaningContent(meaning: texts[index])
            }
            .padding(.horizontal, Self.textInset)
            .padding(.top, Self.textInset)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { pageHeights[index] = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollEdgeTracker { top, bottom in
            atTop = top
            atBottom = bottom
        }
        .mask(ListFadeMask(atTop: atTop, atBottom: !canScroll(index) || atBottom))
        .contentMargins(.bottom, Self.scrollEndMargin, for: .scrollContent)
    }

    var body: some View {
        ZStack {
            pageView(page)
                .offset(x: dragX)
            if let neighbor = neighborIndex {
                pageView(neighbor)
                    .allowsHitTesting(false)
                    .offset(x: dragX + (neighbor > page ? 1 : -1) * pageWidth)
            }
        }
        .clipped()
        .gesture(HorizontalPageSwipe(onChanged: swipeChanged, onEnded: swipeEnded))
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { pageWidth = $0 }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 12) {
                if texts.count > 1 {
                    Text("\(page + 1) of \(texts.count)")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
                if let geniusURL {
                    GeniusButton(url: geniusURL)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, Self.textInset / 2)
            .padding(.bottom, Self.textInset / 2)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { buttonHeight = $0 }
        }
        .ignoresSafeArea(.container, edges: .bottom)
        .onDisappear { heightDriver.stop() }
        .onChange(of: page) { _, _ in
            atTop = true
            atBottom = false
        }
        .presentationDetents([detent])
        .presentationDragIndicator(.hidden)
        .preferredColorScheme(.dark)
        .glassPresentationBackground()
    }
}

private struct MeaningContent: View {
    let meaning: String

    var body: some View {
        Text(meaning)
            .font(.subheadline)
            .lineSpacing(3)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct GeniusButton: View {
    let url: URL
    @Environment(\.openURL) private var openURL

    var body: some View {
        Button { openURL(url) } label: {
            Label("Open in Genius", systemImage: "arrow.up.right.square")
        }
        .buttonStyle(.universal)
    }
}

/// Compact popover for adjusting per-track lyric sync offset (`-5.0s ... +5.0s`).
private struct LyricOffsetPopoverView: View {
    let trackID: String
    @Binding var offset: TimeInterval

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Lyrics Timing Offset")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                Spacer()
                Text(String(format: "%+.2fs", offset))
                    .font(.system(size: 14, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(.white)
            }
            Text("Positive values show lyrics earlier; negative values delay them.")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                ForEach([-0.5, -0.1, 0.0, 0.1, 0.5], id: \.self) { step in
                    Button {
                        if step == 0 {
                            offset = 0
                        } else {
                            offset = min(max(offset + step, -5.0), 5.0)
                        }
                        LyricsService.setTimingOffset(offset, for: trackID)
                    } label: {
                        Text(step == 0 ? "Reset" : String(format: "%+.1fs", step))
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(.white.opacity(0.14)))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .arrowPopoverStyle(width: 290)
    }
}

/// Sheet allowing the user to attach lyrics to `track` via:
/// 1. Importing a `.lrc`, `.ttml`, or `.txt` file from Files
/// 2. Pasting LRC / TTML / Plain lyrics text
/// 3. Manually searching LRCLIB + QQ Music with custom Title / Artist fields
struct AttachLyricsSheet: View {
    let track: MediaItem
    let onAttached: (Lyrics) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var pastedText = ""
    @State private var searchTitle: String
    @State private var searchArtist: String
    @State private var searchResults: [Lyrics] = []
    @State private var isSearching = false
    @State private var showFileImporter = false
    @State private var errorMessage: String?

    init(track: MediaItem, onAttached: @escaping (Lyrics) -> Void) {
        self.track = track
        self.onAttached = onAttached
        _searchTitle = State(initialValue: track.title)
        _searchArtist = State(initialValue: track.artistName)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Button {
                        showFileImporter = true
                    } label: {
                        Label("Import .lrc / .ttml / .txt File…", systemImage: "doc.badge.plus")
                    }
                    .buttonStyle(.universal)
                    .universalButtonRow()
                } header: {
                    Text("From File")
                } footer: {
                    Text("Imports and pins the lyrics to “\(track.title)”, and saves an offline sidecar copy.")
                }

                Section {
                    TextField("Song Title", text: $searchTitle)
                    TextField("Artist", text: $searchArtist)
                    Button {
                        runManualSearch()
                    } label: {
                        HStack {
                            Text(isSearching ? "Searching…" : "Search Lyrics")
                            if isSearching {
                                Spacer()
                            }
                        }
                    }
                    .buttonStyle(.universal)
                    .universalButtonRow()
                    .disabled(isSearching || searchTitle.trimmingCharacters(in: .whitespaces).isEmpty)

                    ForEach(Array(searchResults.enumerated()), id: \.offset) { _, candidate in
                        Button {
                            attach(candidate)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(candidate.source.isEmpty ? "Match" : candidate.source)
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(.white)
                                    Text(candidate.isWordSynced ? "• Word-Synced" : (candidate.isSynced ? "• Time-Synced" : "• Plain"))
                                        .font(.system(size: 12))
                                        .foregroundStyle(.secondary)
                                    Spacer()
                                    Text("\(candidate.lines.count) lines")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                // Three preview lines, all visible: the first
                                // is usually a credits line, so clamping to
                                // fewer hides the actual lyrics behind it.
                                Text(candidate.lines.prefix(3).map(\.text).joined(separator: " / "))
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.8))
                                    .lineLimit(3)
                            }
                        }
                    }
                } header: {
                    Text("Manual Online Search")
                } footer: {
                    Text("Useful when an unreleased or renamed track needs lyrics from a different title/artist spelling.")
                }

                Section {
                    TextEditor(text: $pastedText)
                        .frame(minHeight: 130)
                        .font(.system(size: 13, design: .monospaced))
                    HStack {
                        Button("Paste from Clipboard") {
                            if let clip = UIPasteboard.general.string {
                                pastedText = clip
                            }
                        }
                        .buttonStyle(.universalCompact)
                        Spacer()
                        Button("Save Pasted Lyrics") {
                            if let parsed = LyricsService.parseUserAttachedText(pastedText, sourceLabel: "Attached") {
                                attach(parsed)
                            } else {
                                errorMessage = "Couldn't parse any lyric lines from the text."
                            }
                        }
                        .buttonStyle(.universalCompact)
                        .disabled(pastedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                } header: {
                    Text("Paste LRC / TTML / Plain Text")
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.orange)
                    }
                }
            }
            .scrollContentBackground(.hidden)   // let the sheet's glass show through
            .navigationTitle("Attach Lyrics")
            .navigationBarTitleDisplayMode(.inline)
            .usesToolbarBackgroundSetting()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .fileImporter(
                isPresented: $showFileImporter,
                allowedContentTypes: [
                    .plainText,
                    .xml,
                    UTType(filenameExtension: "lrc") ?? .plainText,
                    UTType(filenameExtension: "ttml") ?? .xml,
                ],
                allowsMultipleSelection: false
            ) { result in
                handleFileImport(result)
            }
        }
        .tint(.white)
        .preferredColorScheme(.dark)
        // Half the screen by default (drag up for full), Liquid Glass behind it.
        .presentationDetents([.medium, .large])
        .glassPresentationBackground()
    }

    private func runManualSearch() {
        isSearching = true
        errorMessage = nil
        Task {
            let hits = await LyricsService.manualSearch(
                title: searchTitle.trimmingCharacters(in: .whitespaces),
                artist: searchArtist.trimmingCharacters(in: .whitespaces),
                duration: track.duration
            )
            searchResults = hits
            if hits.isEmpty {
                errorMessage = "No lyrics found for “\(searchTitle)”."
            }
            isSearching = false
        }
    }

    private func handleFileImport(_ result: Result<[URL], any Error>) {
        guard case .success(let urls) = result, let url = urls.first else { return }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        guard let text = try? String(contentsOf: url, encoding: .utf8),
              let parsed = LyricsService.parseUserAttachedText(text, sourceLabel: "File") else {
            errorMessage = "Could not read or parse the selected lyrics file."
            return
        }
        attach(parsed)
    }

    private func attach(_ sheet: Lyrics) {
        LyricsService.setLyricOverride(sheet, for: track)
        onAttached(sheet)
        dismiss()
    }
}

/// Marks a sung word on the active lyric line (see `LiftRenderer`).
private struct LiftedWord: TextAttribute {
    let lifted: Bool
}

/// Draws sung words 2.5pt higher without touching layout, so the line's height
/// (and every line below it) never changes as words land.
private struct LiftRenderer: TextRenderer {
    func draw(layout: Text.Layout, in context: inout GraphicsContext) {
        for line in layout {
            for run in line {
                var c = context
                if run[LiftedWord.self]?.lifted == true { c.translateBy(x: 0, y: -2.5) }
                c.draw(run)
            }
        }
    }
}

private final class FrameDriver {
    private var link: CADisplayLink?
    private var from: CGFloat = 0
    private var to: CGFloat = 0
    private var start: CFTimeInterval = 0
    private var duration: CFTimeInterval = 1
    private var onFrame: ((CGFloat) -> Void)?

    func run(from: CGFloat, to: CGFloat, duration: CFTimeInterval, onFrame: @escaping (CGFloat) -> Void) {
        stop()
        self.from = from
        self.to = to
        self.duration = duration
        self.onFrame = onFrame
        start = CACurrentMediaTime()
        let link = CADisplayLink(target: self, selector: #selector(tick))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func stop() {
        link?.invalidate()
        link = nil
        onFrame = nil
    }

    @objc private func tick() {
        let t = min(1, (CACurrentMediaTime() - start) / duration)
        let eased = 1 - pow(1 - t, 3)
        onFrame?(from + (to - from) * CGFloat(eased))
        if t >= 1 { stop() }
    }
}
