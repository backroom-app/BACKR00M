import SwiftUI

// Reference-app-style carousel marquee: text scrolls left continuously until
// the end has passed and the beginning wraps back into place (two copies
// separated by a gap, offset travels exactly textWidth + gap, then snaps
// invisibly back to 0). Rests `delay` seconds at the start, repeats.
// Runs regardless of playback state; static when the text fits.
// The clip window spans from the SCREEN left edge to the layout right edge;
// the rest position is inset by `restInset`. While scrolling the text may
// travel left past its rest position out toward the screen edge (the reference
// app lets the text escape the inset). Keeps the baseline-anchored line box.
struct MarqueeText: View {
    let text: String
    let size: CGFloat
    let weight: Font.Weight
    let color: Color
    var restInset: CGFloat = 0   // distance from screen edge to rest position
    var visibleWidth: CGFloat    // width available at rest (to the right edge)
    var delay: TimeInterval = 4
    var repeatDelay: TimeInterval?
    /// The Music binary's `-[MarqueeView _applyMarqueeFade]`: a linear edge fade, only when the text doesn't
    /// fit. The binary gets the width from its caller; 18pt is measured from the reference screenshot.
    var edgeFade: CGFloat = 18
    var resetTrigger: Bool = false // bump to restart the rest delay (popup open)

    private static let gap: CGFloat = Design.NowPlaying.marqueeGap // space between end and wrapped start

    @State private var offset: CGFloat = 0
    @State private var textWidth: CGFloat = 0
    @State private var isOverflowing = false
    @State private var task: Task<Void, Never>?

    var body: some View {
        HStack(spacing: Self.gap) {
            Text(text)
                .font(.system(size: size, weight: weight))
                .foregroundStyle(color)
                .lineLimit(1)
                .fixedSize()
                // measure the FIRST copy only — measuring the whole HStack is
                // self-referential (before overflow is detected there's only one
                // copy, and the old (width - gap) / 2 math reported ~half the real
                // text width, so overflow was never detected and the marquee died)
                .background(
                    GeometryReader { tg in
                        Color.clear.preference(key: MarqueeWidthKey.self, value: tg.size.width)
                    }
                )
            // second carousel copy only exists when scrolling — otherwise a
            // short title would show its duplicate inside the visible area
            if isOverflowing {
                Text(text)
                    .font(.system(size: size, weight: weight))
                    .foregroundStyle(color)
                    .lineLimit(1)
                    .fixedSize()
            }
        }
        .offset(x: offset)
        .frame(width: visibleWidth, alignment: .leading)
        // clip window extends LEFT past the layout slot to the screen edge:
        // mask is wider than the frame, right-aligned so it reaches -restInset
        .mask(alignment: .trailing) {
            // +1: a title that only just fits still fades on the reference app's (measured).
            TrailingFade(width: textWidth + 1 > visibleWidth ? edgeFade : 0)
                .frame(width: visibleWidth + restInset)
        }
        .onAppear { restart() }
        .onChange(of: text) { _ in offset = 0; restart() }
        .onChange(of: resetTrigger) { _, _ in restart() }
        .onPreferenceChange(MarqueeWidthKey.self) { textWidth = $0; restart() }
        .onDisappear { task?.cancel() }
    }

    private func restart() {
        task?.cancel()
        offset = 0
        let overflow = textWidth - visibleWidth
        guard overflow > 1, visibleWidth > 0 else {
            isOverflowing = false
            return
        }
        isOverflowing = true
        let travel = textWidth + Self.gap // end passes, start wraps into place
        let duration = max(2, travel / 30) // ~30pt/s ticker speed
        task = Task { @MainActor in
            var delay = self.delay
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                guard !Task.isCancelled else { return }
                await withCheckedContinuation { landed in
                    withAnimation(.easeInOut(duration: duration), completionCriteria: .removed) {
                        offset = -travel
                    } completion: {
                        landed.resume()
                    }
                }
                guard !Task.isCancelled else { return }
                var t = Transaction()
                t.disablesAnimations = true
                withTransaction(t) { offset = 0 } // invisible: copy 2 == copy 1
                delay = repeatDelay ?? self.delay
            }
        }
    }
}

struct MarqueeWidthKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}
