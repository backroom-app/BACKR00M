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
        LyricsOffsetTip()
        LyricsAttachTip()
    }
    let clock: PlaybackClock
    let onSeek: (TimeInterval) -> Void
    /// Reports scroll edges so the parent's fade mask matches this pane's list.
    let onEdges: (Bool, Bool) -> Void

    @State private var held: Lyrics?
    @State private var heldFor: String?
    @State private var loading = false
    @State private var unreachable = false
    @State private var reload = LyricReload.ready
    @State private var turns = Newest()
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
    @State private var paneFrame: CGRect = .zero
    @State private var meaningAnchor: CGPoint = .zero

    @State private var attachFor: MediaItem?
    @State private var showOffsetPopover = false
    @State private var timingOffset: TimeInterval = 0
    @State private var lyricNow: TimeInterval = 0
    @State private var lyricStamp = Date()
    @State private var playing = false
    @State private var jumped = false
    @State private var glide = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ObservedObject private var lyricsAvailability = LyricsService.availability
    @ObservedObject private var mod = ModSettings.shared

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
        let now = lyricNow
        var best: (index: Int, time: TimeInterval)?
        for (index, line) in lyrics.lines.enumerated() {
            guard let time = line.time, time <= now else { continue }
            if best == nil || time >= best!.time { best = (index, time) }
        }
        return best?.index
    }

    private var lyrics: Lyrics? {
        get { LyricReload.shows(held, heldFor: heldFor, current: track?.id) }
        nonmutating set {
            held = newValue
            heldFor = track?.id
        }
    }

    private func hold(_ sheet: Lyrics?, for owner: MediaItem) {
        held = sheet
        heldFor = owner.id
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // FIX(lyrics-badge): the "Synced"/"Word-synced" badge is gone —
            // nothing else in the overlay advertises its data source, and the
            // word-fill effect speaks for itself.
            subheadRow(title: lyricsTitle) {
                HStack(spacing: Design.Space.l) {
                    // Offset, attach and favorite only make sense for a file
                    // on disk: a streaming track's lyrics can't be edited or pinned.
                    if isOfflineTrack {
                        offsetButton
                        attachButton
                    }
                    refreshButton
                }
            }
            .padding(.top, Design.Lyrics.lyricsSubheadTop)

            content
        }
        .sheet(item: $attachFor) { owner in
            AttachLyricsSheet(track: owner,
                              shown: LyricReload.shows(held, heldFor: heldFor, current: owner.id),
                              onAttached: { attached in hold(attached, for: owner) },
                              onUnpinned: { reloadAfterUnpin(owner) })
        }
        .popover(isPresented: $showOffsetPopover) {
            if let track {
                LyricOffsetPopoverView(trackID: track.id, offset: $timingOffset)
            }
        }
        .task(id: track?.id) { await load() }
        .onReceive(clock.$time) { followClock(at: $0) }
        .onReceive(MusicBackend.shared.player.$isPlaying) { playing = $0 }
        .onChange(of: playing) { lyricStamp = Date() }
        .onChange(of: timingOffset) { followClock(at: clock.time) }
        .onChange(of: lyrics?.isSynced, initial: true) { followClock(at: clock.time) }
    }

    private func followClock(at time: TimeInterval) {
        guard lyrics?.isSynced == true else { return }
        let now = time + timingOffset
        let jump = LyricLook.jumped(from: lyricNow, to: now, after: clock.stampedAt.timeIntervalSince(lyricStamp), playing: playing)
        lyricStamp = clock.stampedAt
        jumped = jump && !glide
        glide = false
        guard lyricNow != now else { return }
        guard jumped else { lyricNow = now; return }
        var scrub = Transaction(animation: reduceMotion ? nil : .easeOut(duration: LyricLook.scrubGlide))
        scrub.disablesAnimations = true
        withTransaction(scrub) { lyricNow = now }
    }

    /// Refresh: re-resolve every provider and show the next genuinely
    /// DIFFERENT version (near-identical sheets were merged by the service,
    /// so each tap is a new text, not the same words from another source).
    /// The pick sticks for the session; star persists it across launches.
    private var refreshButton: some View {
        TopBarButton(systemName: reload.symbol, label: "Try different lyrics", look: .plain) {
            guard let track, reload != .looking else { return }
            reload = .looking
            Task {
                let ticket = turns.latest
                let answer = await LyricsService.candidates(for: track)
                guard turns.holds(ticket) else { return }
                let looked = answer
                let fresh = looked.sheets
                unreachable = looked.unreachable
                if let current = lyrics,
                   let i = fresh.firstIndex(where: {
                       LyricsService.lyricSimilarity($0, current) >= 0.9
                   }) {
                    let next = fresh[(i + 1) % fresh.count]
                    hold(next, for: track)
                    LyricsService.adoptCandidate(next, for: track)
                    annotate(next, for: track)
                } else if let first = fresh.first {
                    hold(first, for: track)
                    LyricsService.adoptCandidate(first, for: track)
                    annotate(first, for: track)
                }
                settle(LyricReload.after(sheets: fresh.count, unreachable: looked.unreachable))
            }
        }
        .accessibilityLabel(reload.label)
        .id(reload.symbol)
        .transition(.opacity)
        .disabled(track == nil)
        .anchoredTip(lyricTips.currentTip as? LyricsReloadTip, works: track != nil && reload != .looking)
    }

    private func settle(_ mark: LyricReload) {
        withAnimation(.easeInOut(duration: 0.25)) {
            reload = mark
        } completion: {
            guard reload == mark, mark.settles else { return }
            withAnimation(.easeInOut(duration: 0.35).delay(1.2)) {
                reload = .ready
            }
        }
    }

    private func reloadAfterUnpin(_ track: MediaItem) {
        Task {
            let ticket = turns.latest
            let found = await LyricsService.outcome(for: track)
            if turns.holds(ticket), track.id == self.track?.id { show(found) }
        }
    }

    private var isOfflineTrack: Bool { track?.localFileURL != nil }

    /// Attach custom lyrics (.lrc / .ttml file, clipboard paste, or manual query).
    private var attachButton: some View {
        TopBarButton(systemName: "paperclip", label: "Attach lyrics to this song", look: .plain) {
            attachFor = track
        }
        .disabled(track == nil)
        .anchoredTip(lyricTips.currentTip as? LyricsAttachTip, works: track != nil)
    }

    /// Per-track lyric timing offset button (`±s`).
    private var offsetButton: some View {
        Button {
            showOffsetPopover = true
        } label: {
            HStack(spacing: Design.Space.xxs) {
                Image(icon: "timer")
                    .font(.system(size: Design.TextSize.footnote, weight: .semibold))
                if abs(timingOffset) >= 0.05 {
                    Text(String(format: "%+.1fs", timingOffset))
                        .font(.system(size: Design.TextSize.caption2, weight: .bold))
                        .monospacedDigit()
                }
            }
            .foregroundStyle(.white)
            .frame(height: Design.Lyrics.lyricsOffsetButtonHeight, alignment: .trailing)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(track == nil || lyrics == nil)
        .accessibilityLabel("Adjust lyric timing offset")
        .anchoredTip(lyricTips.currentTip as? LyricsOffsetTip, works: track != nil && lyrics != nil)
    }

    private func openMeaning(at index: Int) {
        guard let lyrics, lyrics.lines.indices.contains(index),
              let meaning = lyrics.lines[index].meaning else { return }
        LyricMeaningTip().invalidate(reason: .actionPerformed)
        meaningAnchor = clampedToPane(LastTouch.global)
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
        LastTouch.global.y < UIScreen.main.bounds.height / 2 ? .top : .bottom
    }

    private func sheetIndices(_ lyrics: Lyrics) -> [Int] {
        MeaningPages.lines(sheetMeanings(lyrics))
    }

    private func sheetMeanings(_ lyrics: Lyrics) -> [String?] {
        lyrics.lines.map { line in line.meaning.flatMap { isPopoverMeaning($0) ? nil : $0 } }
    }

    private func sheetPage(_ lyrics: Lyrics) -> Binding<Int> {
        Binding(
            get: { MeaningPages.page(of: selectedMeaning?.lineIndex ?? -1, in: sheetMeanings(lyrics)) ?? 0 },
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
                let active = activeIndex
                let breaks = LyricLook.breaks(in: lyrics.lines)
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        let firstMeaning = lyrics.lines.firstIndex { $0.meaning != nil }
                        ForEach(Array(lyrics.lines.enumerated()), id: \.element.id) { index, line in
                            if let gap = breaks.first(where: { $0.before == index }) {
                                let progress = LyricLook.progress(of: gap, now: lyricNow)
                                breakDots(progress)
                            }
                            lyricLine(line, index: index, isActive: index == active,
                                      look: LyricLook.line(at: index, active: active, synced: lyrics.isSynced,
                                                           scrolling: userScrolling, reduceMotion: reduceMotion))
                                .overlay(alignment: .bottom) { meaningTipAnchor(index == firstMeaning) }
                                .id(index)
                        }
                    }
                    .padding(.top, Design.Lyrics.lyricsLinesTop)
                    .padding(.bottom, Design.Lyrics.lyricsLinesBottom)
                    .padding(.leading, Design.Lyrics.lyricsSideInset)
                    .padding(.trailing, Design.Lyrics.lyricsSideInset)
                }
                .frame(maxHeight: .infinity, alignment: .top)
                .onScrollPhaseChange { old, phase in
                    TouchLog.log("lyrics scroll phase \(old) -> \(phase)")
                    userScrolling = phase == .tracking || phase == .interacting || phase == .decelerating
                }
                .scrollEdgeTracker(onEdgeChange: { top, bottom in
                    atTop = top
                    atBottom = bottom
                    onEdges(top, bottom)
                })
                .mask(ListFadeMask(atTop: atTop, atBottom: atBottom))
                .background(LastTouch.Probe())
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
                    TouchLog.log("lyrics pane frame \($0)")
                    paneFrame = $0
                }
                .overlay(alignment: .topLeading) {
                    Color.clear
                        .frame(width: Design.Lyrics.lyricsAnchorSide, height: Design.Lyrics.lyricsAnchorSide)
                        .allowsHitTesting(false)
                        .popover(isPresented: popoverMeaningOpen, attachmentAnchor: .rect(.bounds), arrowEdge: meaningArrowEdge) {
                            VStack(alignment: .leading, spacing: Design.Space.l) {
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
                .onChange(of: active, initial: true) { _, index in
                    TouchLog.log("lyrics active line=\(index ?? -1) userScrolling=\(userScrolling)")
                    guard let index, !userScrolling else { return }
                    guard !jumped else {
                        withAnimation(reduceMotion ? nil : .easeOut(duration: LyricLook.scrubGlide)) { proxy.scrollTo(index, anchor: .center) }
                        return
                    }
                    withAnimation(.easeInOut(duration: 0.35)) {
                        proxy.scrollTo(index, anchor: .center)
                    }
                }
            }
        } else if loading {
            placeholder("Looking for lyrics…")
        } else {
            VStack(spacing: Design.Lyrics.lyricsEmptyGap) {
                placeholder(unreachable ? "Couldn't load lyrics." : "No lyrics for this song.")
                if track != nil {
                    Button {
                        attachFor = track
                    } label: {
                        Label("Attach Lyrics…", icon: "paperclip")
                            .font(.system(size: Design.Lyrics.lyricsAttachLabelSize, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, Design.Space.xl)
                            .padding(.vertical, Design.Lyrics.lyricsAttachPadY)
                            .background(Capsule().fill(.white.opacity(0.16)))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func lyricLine(_ line: LyricLine, index: Int, isActive: Bool, look: LyricLook.Line) -> some View {
        let isBackdrop = Self.isBackdropVocal(line.text)
        let shown = LyricShown.lines(text: line.text, romanized: line.romanized, hasWords: !line.words.isEmpty, romanizedMain: mod.romanizedMain)
        let sweeps = isActive && shown.wordSynced
        return VStack(alignment: isBackdrop ? .trailing : .leading, spacing: Design.Space.xxs) {
            TimelineView(.animation(paused: !sweeps || !playing)) { timeline in
                lineText(Self.bigLine(line, shown), isActive: isActive,
                         now: LyricLook.now(clock: lyricNow, stampedAt: lyricStamp, at: timeline.date, playing: playing))
                    .foregroundColor(.white)
                    .textRenderer(LyricFillRenderer(dim: LyricLook.dim, glow: CGFloat(look.glow), resting: !playing))
                    .font(.system(size: Design.Lyrics.lyricsLineFontSize, weight: .bold))
                    .multilineTextAlignment(isBackdrop ? .trailing : .leading)
            }
            if let small = shown.small {
                secondLine(small, isBackdrop: isBackdrop)
            }
            if let translation = line.translation, !translation.isEmpty {
                secondLine(translation, isBackdrop: isBackdrop)
            }
        }
        .frame(maxWidth: .infinity, alignment: isBackdrop ? .trailing : .leading)
        .padding(.vertical, Design.Space.xxs)
        .contentShape(Rectangle())
        .onTapGesture {
            TouchLog.log("lyrics tap line=\(index) time=\(line.time ?? -1) now=\(lyricNow)")
            if let time = line.time {
                glide = true
                onSeek(max(0, time - timingOffset))
            }
        }
        .onLongPressGesture(minimumDuration: 0.35) {
            TouchLog.log("lyrics hold line=\(index)")
            openMeaning(at: index)
        } onPressingChanged: { pressing in
            TouchLog.log("lyrics press line=\(index) pressing=\(pressing)")
        }
        .blur(radius: CGFloat(look.blur))
        .animation(.easeInOut(duration: LyricLook.blurChange), value: look.blur)
        .scaleEffect(CGFloat(look.scale), anchor: isBackdrop ? .trailing : .leading)
        .opacity(look.alpha)
        .offset(y: -CGFloat(look.lift))
        .animation(.spring(response: LyricLook.lineChange, dampingFraction: LyricLook.springDamping).delay(look.delay), value: look)
        .accessibilityAddTraits(line.time != nil ? .isButton : [])
        .accessibilityAction(named: "Show meaning") { openMeaning(at: index) }
    }

    private static let secondLineSize = CGFloat(LyricLook.secondSize(forLine: Double(Design.Lyrics.lyricsLineFontSize)))

    private func secondLine(_ text: String, isBackdrop: Bool) -> some View {
        Text(text)
            .font(.system(size: Self.secondLineSize, weight: .semibold))
            .foregroundStyle(.white.opacity(0.75))
            .multilineTextAlignment(isBackdrop ? .trailing : .leading)
    }

    private func breakDots(_ progress: Double?) -> some View {
        HStack(spacing: Design.Space.s) {
            ForEach(0..<LyricLook.breakDots, id: \.self) { place in
                Circle()
                    .fill(.white.opacity(LyricLook.dot(place, progress: progress ?? 0)))
                    .frame(width: Design.Lyrics.lyricsBreakDot, height: Design.Lyrics.lyricsBreakDot)
            }
        }
        .opacity(progress == nil ? 0 : 1)
        .animation(.linear(duration: LyricLook.tickReach), value: progress)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, Design.Space.m)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func meaningTipAnchor(_ shows: Bool) -> some View {
        if shows {
            Color.clear
                .frame(height: Design.Lyrics.lyricsTipAnchorHeight)
                .anchoredTip(LyricMeaningTip()).allowsHitTesting(false)
        }
    }

    /// The line as styled text: word-synced fill-in plus the Genius dotted
    /// underline when the line carries a meaning.
    private static func bigLine(_ line: LyricLine, _ shown: LyricShown.Lines) -> LyricLine {
        guard shown.big != line.text else { return line }
        var big = LyricLine(time: line.time, text: shown.big)
        big.meaning = line.meaning
        return big
    }

    private func lineText(_ line: LyricLine, isActive: Bool, now: TimeInterval) -> Text {
        let base = lineBody(line, isActive: isActive, now: now)
        guard line.meaning != nil else { return base }
        // Genius annotation: a dotted underline straight from Text.LineStyle
        // (iOS 16+) — no custom shape needed. It hugs the glyphs and wraps with
        // them, exactly like the reference app's own annotation affordance, so it
        // cannot shift layout. It composes through the per-word spans below
        // untouched: those override color only. `underlineStyle` is a View
        // modifier, not a Text one — `underline(_:pattern:)` keeps the
        // function's `Text` return type intact.
        return base.underline(true, pattern: .dot)
    }

    private func lineBody(_ line: LyricLine, isActive: Bool, now: TimeInterval) -> Text {
        guard isActive else { return Text(line.text) }
        guard !line.words.isEmpty else {
            return Text(line.text).customAttribute(SungWord(fill: 1))
        }
        var composed = Text("")
        for word in line.words {
            composed = composed + Text(word.text)
                .customAttribute(SungWord(fill: LyricLook.fill(start: word.start, end: word.end, now: now)))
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

    private func subheadRow(title: String, @ViewBuilder trailing: () -> some View) -> some View {
        HStack(spacing: Design.Space.m) {
            Text(title)
                .font(.system(size: Design.TextSize.body, weight: .semibold))
                .foregroundStyle(.white)
                .frame(height: Design.Lyrics.lyricsSubheadHeight, alignment: .top)
            Spacer(minLength: 8)
            trailing()
        }
        .padding(.horizontal, Design.Lyrics.lyricsSideInset)
        .frame(height: Design.Lyrics.lyricsSubheadHeight, alignment: .top)
    }

    private func placeholder(_ text: String) -> some View {
        Text(text)
            .font(.system(size: Design.TextSize.body))
            .foregroundStyle(.white.opacity(0.65))
            .frame(maxWidth: .infinity)
            .padding(.top, Design.Lyrics.lyricsEmptyTop) // same geometry as the other empty states
    }

    private func show(_ outcome: LyricOutcome) {
        lyrics = outcome.sheet
        unreachable = outcome == .unreachable
        if let sheet = outcome.sheet, let track { annotate(sheet, for: track) }
    }

    private func annotate(_ sheet: Lyrics, for track: MediaItem) {
        Task {
            var shown = sheet
            if let marked = await LyricsService.GeniusMeanings.annotated(shown, for: track) {
                guard self.lyrics?.lines.first?.id == sheet.lines.first?.id else { return }
                TouchLog.log("lyrics sheet marked meanings=\(marked.lines.filter { $0.meaning != nil }.count)")
                shown = marked
                self.lyrics = marked
            }
            guard let worded = await LyricTranslation.annotated(shown, for: track),
                  self.lyrics?.lines.first?.id == sheet.lines.first?.id else { return }
            TouchLog.log("lyrics sheet translated=\(worded.lines.filter { $0.translation != nil }.count) romanized=\(worded.lines.filter { $0.romanized != nil }.count)")
            self.lyrics = worded
        }
    }

    /// Resolve lyrics for the current track. `LyricsService` caches per track,
    /// so reopening the pane is instant.
    private func load() async {
        turns.next()
        guard let track else {
            lyrics = nil
            loading = false
            return
        }
        lyrics = nil
        selectedMeaning = nil
        reload = .ready
        timingOffset = LyricsService.timingOffset(for: track.id)
        loading = true
        unreachable = false
        let outcome = await LyricsService.outcome(for: track)
        guard !Task.isCancelled else { return }
        show(outcome)
        loading = false
        guard let resolved = outcome.sheet else { return }
        TouchLog.log("lyrics sheet lines=\(resolved.lines.count) timed=\(resolved.lines.filter { $0.time != nil }.count) meanings=\(resolved.lines.filter { $0.meaning != nil }.count)")
    }
}

private struct SungWord: TextAttribute {
    let fill: Double
}

private struct LyricFillRenderer: TextRenderer {
    let dim: Double
    let glow: CGFloat
    let resting: Bool

    private var halo: CGFloat { glow * 2 }

    var displayPadding: EdgeInsets {
        let lift = CGFloat(LyricLook.wordLift)
        return EdgeInsets(top: halo + lift, leading: halo, bottom: halo, trailing: halo)
    }

    func draw(layout: Text.Layout, in context: inout GraphicsContext) {
        for line in layout {
            for run in line {
                guard let fill = run[SungWord.self]?.fill else {
                    context.draw(run)
                    continue
                }
                let box = run.typographicBounds.rect
                let shown = resting ? LyricLook.restingFill(fill, edges: Self.edges(of: run, in: box)) : fill
                var lifted = context
                lifted.translateBy(x: 0, y: -CGFloat(LyricLook.wordLift * shown))
                if shown < 1 {
                    var under = lifted
                    under.opacity = dim
                    under.draw(run)
                }
                guard shown > 0 else { continue }
                var lit = lifted
                let reach = box.width * CGFloat(shown) + (shown >= 1 ? halo * 2 : halo)
                lit.clip(to: Path(CGRect(x: box.minX - halo, y: box.minY - halo, width: reach, height: box.height + halo * 2)))
                if glow > 0 {
                    var halo = lit
                    halo.addFilter(.shadow(color: .white.opacity(0.5), radius: glow, options: .shadowOnly))
                    halo.draw(run)
                }
                lit.draw(run)
            }
        }
    }

    private static func edges(of run: Text.Layout.Run, in box: CGRect) -> [Double] {
        guard box.width > 0 else { return [] }
        return run.indices.map { Double((run[$0].typographicBounds.rect.maxX - box.minX) / box.width) }
    }
}
