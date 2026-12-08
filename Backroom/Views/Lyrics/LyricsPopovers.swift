import SwiftUI

struct MeaningSheet: View {
    let texts: [String]
    let geniusURL: URL?
    @Binding var page: Int
    @State private var pageHeights: [Int: CGFloat] = [:]
    @State private var progress = PagerProgress()
    @State private var atTop = true
    @State private var atBottom = false
    @State private var buttonHeight: CGFloat = 0
    private static let textInset: CGFloat = 20
    private static let scrollEndMargin: CGFloat = 12

    private func sheetHeight(for index: Int) -> CGFloat? {
        guard let contentHeight = pageHeights[index], contentHeight > 0 else { return nil }
        return min(contentHeight + Self.scrollEndMargin + buttonHeight, UIScreen.main.bounds.height / 2)
    }

    private var detent: PresentationDetent {
        guard let current = sheetHeight(for: page) else { return .medium }
        guard let neighbor = progress.neighbor, let next = sheetHeight(for: neighbor) else {
            return .height(current)
        }
        return .height(current + (next - current) * progress.fraction)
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
        .mask(ListFadeMask(atTop: atTop, atBottom: atBottom))
        .contentMargins(.bottom, Self.scrollEndMargin, for: .scrollContent)
    }

    var body: some View {
        SheetBottomStack(onFooterHeight: { buttonHeight = $0 }) {
            SwipePager(count: texts.count, page: $page, onProgress: { progress = $0 }) { index in
                pageView(index)
            }
        } footer: {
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
        }
        .onChange(of: page) { _, _ in
            atTop = true
            atBottom = false
        }
        .sheetHeights([detent])
        .preferredColorScheme(.dark)
        .glassPresentationBackground()
    }
}

struct MeaningContent: View {
    let meaning: String

    var body: some View {
        Text(meaning)
            .font(.subheadline)
            .lineSpacing(3)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct GeniusButton: View {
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
struct LyricOffsetPopoverView: View {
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
                    }
                    .buttonStyle(PopoverStepButtonStyle())
                }
            }
        }
        .arrowPopoverStyle(width: 290)
    }
}
