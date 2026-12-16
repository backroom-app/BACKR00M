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
        .onChange(of: timingOffset) { followClock(at: clock.time) }
        .onChange(of: lyrics?.isSynced, initial: true) { followClock(at: clock.time) }
    }

    private func followClock(at time: TimeInterval) {
        guard lyrics?.isSynced == true else { return }
        let now = time + timingOffset
        if lyricNow != now { lyricNow = now }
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
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        let firstMeaning = lyrics.lines.firstIndex { $0.meaning != nil }
                        ForEach(Array(lyrics.lines.enumerated()), id: \.element.id) { index, line in
                            lyricLine(line, index: index, isActive: index == active)
                                .anchoredTip(index == firstMeaning ? LyricMeaningTip() : nil)
                                .id(index)
                        }
                    }
                    .padding(.top, Design.Lyrics.lyricsLinesTop)
                    .padding(.bottom, Design.Lyrics.lyricsLinesBottom)
                    .padding(.leading, Design.Lyrics.lyricsSideInset)
                    .padding(.trailing, Design.Lyrics.lyricsSideInset)
                }
                // FIX(lyrics-cutoff): the pane fills the overlay's remaining
                // height, so its scroll ran UNDER the playback bar (bar glass
                // over lyric text, no fade — a clipped line rendered as a
                // translucent ghost over the bar). Give the lyrics the queue
                // list's EXACT bottom cutoff: 530 (just above the bar at ~541)
                // with the same ListFadeMask fade the queue uses. The lyrics
                // slot has NO pills row (pane sits straight under the header),
                // so its own top is 79+72+41.3 ≈ 192 → 338pt reaches 530.
                .frame(maxHeight: Design.Lyrics.lyricsSlotHeight, alignment: .top)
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
            // own line, right-aligned — the reference app's own backing-vocal treatment.
            // The line still participates in the normal active/inactive flow;
            // only the alignment changes.
            let isBackdrop = Self.isBackdropVocal(line.text)
            let shown = LyricShown.lines(text: line.text, romanized: line.romanized, hasWords: !line.words.isEmpty, romanizedMain: mod.romanizedMain)
            VStack(alignment: isBackdrop ? .trailing : .leading, spacing: Design.Space.xxs) {
                lineText(Self.bigLine(line, shown), isActive: isActive)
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
                    .font(.system(size: Design.Lyrics.lyricsLineFontSize, weight: .bold))
                    .multilineTextAlignment(isBackdrop ? .trailing : .leading)
                if let small = shown.small {
                    Text(small)
                        .font(.system(size: Design.TextSize.subheadline, weight: .medium))
                        .foregroundStyle(.white.opacity(isActive ? 0.75 : 0.4))
                        .multilineTextAlignment(isBackdrop ? .trailing : .leading)
                }
                // Auto-translation (QQ `trans`, aligned 1:1): a quiet line
                // under the lyric, never tappable on its own.
                if let translation = line.translation, !translation.isEmpty {
                    Text(translation)
                        .font(.system(size: Design.TextSize.subheadline, weight: .medium))
                        .foregroundStyle(.white.opacity(isActive ? 0.75 : 0.4))
                        .multilineTextAlignment(isBackdrop ? .trailing : .leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: isBackdrop ? .trailing : .leading)
            .padding(.vertical, Design.Space.xxs)
            .contentShape(Rectangle())
        }
        .onTapGesture {
            TouchLog.log("lyrics tap line=\(index) time=\(line.time ?? -1) now=\(lyricNow)")
            if let time = line.time { onSeek(max(0, time - timingOffset)) }
        }
        .onLongPressGesture(minimumDuration: 0.35) {
            TouchLog.log("lyrics hold line=\(index)")
            openMeaning(at: index)
        } onPressingChanged: { pressing in
            TouchLog.log("lyrics press line=\(index) pressing=\(pressing)")
        }
        .animation(.easeInOut(duration: 0.22), value: isActive)
        .accessibilityAddTraits(line.time != nil ? .isButton : [])
        .accessibilityAction(named: "Show meaning") { openMeaning(at: index) }
    }

    /// The line as styled text: word-synced fill-in plus the Genius dotted
    /// underline when the line carries a meaning.
    private static func bigLine(_ line: LyricLine, _ shown: LyricShown.Lines) -> LyricLine {
        guard shown.big != line.text else { return line }
        var big = LyricLine(time: line.time, text: shown.big)
        big.meaning = line.meaning
        return big
    }

    private func lineText(_ line: LyricLine, isActive: Bool) -> Text {
        let base = lineBody(line, isActive: isActive)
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
                // FIX(lyrics-raise): the subtle per-word lift the reference lyrics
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
