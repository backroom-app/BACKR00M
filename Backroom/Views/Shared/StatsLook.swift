import SwiftUI

struct StatNumber: View {
    let value: String
    let label: String
    var big = false

    var body: some View {
        VStack(alignment: .leading, spacing: Design.Space.xxs) {
            Text(value)
                .font(big ? .title.weight(.bold) : .title2.weight(.bold))
                .fontDesign(.rounded)
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }
}

struct StatNumberRow: View {
    let numbers: [(value: String, label: String)]
    var big = false

    var body: some View {
        HStack(spacing: Design.Space.l) {
            ForEach(numbers.indices, id: \.self) { index in
                StatNumber(value: numbers[index].value, label: numbers[index].label, big: big)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

struct NotCountedMark: View {
    var body: some View {
        Image(icon: "forward.fill")
            .font(.caption2)
            .imageScale(.small)
            .foregroundStyle(Palette.secondaryText)
            .accessibilityLabel("Not counted: played under \(Int(PlayCount.shortest)) seconds")
    }
}

struct StatsSectionTitle: View {
    let title: String

    init(_ title: String) {
        self.title = title
    }

    var body: some View {
        Text(title)
            .font(.title3.weight(.bold))
            .foregroundStyle(.white)
            .padding(.horizontal, StatsLook.gutter)
    }
}

struct StatsRow<Trailing: View>: View {
    var icon: String?
    let title: String
    var detail: String?
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: Design.Space.l) {
            if let icon {
                Image(icon: icon)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .frame(width: Design.Shared.statsIconWidth)
            }
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                if let detail {
                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 8)
            trailing
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, StatsLook.rowPadding)
        .padding(.horizontal, StatsLook.gutter)
        .contentShape(Rectangle())
    }
}

extension StatsRow where Trailing == EmptyView {
    init(icon: String? = nil, title: String, detail: String? = nil) {
        self.init(icon: icon, title: title, detail: detail) { EmptyView() }
    }
}

struct StatsShareBar: View {
    let share: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(.white.opacity(0.12))
                Capsule()
                    .fill(.white.opacity(0.85))
                    .frame(width: max(share > 0 ? 4 : 0, geo.size.width * min(1, max(0, share))))
            }
        }
        .frame(height: Design.Shared.statsShareBarMinWidth)
        .accessibilityHidden(true)
    }
}

enum StatsLook {
    static let gutter: CGFloat = Design.Page.side
    static let rowPadding: CGFloat = Design.Space.ml
    static let sectionSpacing: CGFloat = Design.Shared.statsSectionSpacing
}

enum TileGrid {
    static let inset: CGFloat = Design.Page.side
    static let columnGap: CGFloat = Design.Space.l
    static let rowGap: CGFloat = Design.Space.xl

    static func side(columns: Int = 3) -> CGFloat {
        (UIScreen.main.bounds.width - inset * 2 - columnGap * CGFloat(columns - 1)) / CGFloat(columns)
    }

    static func columns(_ count: Int = 3) -> [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: columnGap, alignment: .topLeading), count: count)
    }

}

struct TileGridView<Content: View>: View {
    var columns = 3
    var labels = true
    @ViewBuilder let content: () -> Content

    var body: some View {
        LazyVGrid(columns: TileGrid.columns(columns), spacing: labels ? TileGrid.rowGap : TileGrid.columnGap, content: content)
            .padding(.horizontal, TileGrid.inset)
    }
}

struct GridTile<Art: View, Badge: View>: View {
    let title: String
    let subtitle: String?
    let side: CGFloat
    var centered = false
    var nowPlaying: Bool?
    @ViewBuilder let art: () -> Art
    @ViewBuilder var badge: () -> Badge

    var body: some View {
        if centered {
            VStack(spacing: Design.Space.s) {
                art()
                HStack(spacing: Design.Space.xs) {
                    if let nowPlaying { EqualizerBars(playing: nowPlaying) }
                    TileLabel(text: title, font: .caption.weight(.semibold), color: .white, alignment: .center)
                }
                if let subtitle {
                    TileLabel(text: subtitle, font: .caption2, color: .secondary, alignment: .center)
                }
            }
            .frame(width: side)
            .contentShape(Rectangle())
        } else {
            VStack(alignment: .leading, spacing: 0) {
                art()
                HStack(alignment: .top, spacing: 0) {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(spacing: Design.Space.xs) {
                            if let nowPlaying { EqualizerBars(playing: nowPlaying) }
                            TileLabel(text: title, font: .caption.weight(.medium), color: .white)
                        }
                        if let subtitle {
                            TileLabel(text: subtitle, font: .caption2, color: .secondary)
                        }
                    }
                    badge()
                }
                .frame(width: side, alignment: .leading)
                .padding(.top, Design.Space.s)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
    }
}

struct TileLabel: View {
    let text: String
    let font: Font
    let color: Color
    var alignment: Alignment = .leading
    var tapMenu: (() -> [UIMenuElement])? = nil
    @State private var room: CGFloat = 0
    @State private var natural: CGFloat = 0

    private var overflows: Bool { natural > room + 0.5 }

    var body: some View {
        Text(text)
            .font(font)
            .foregroundStyle(color)
            .lineLimit(1)
            .fixedSize()
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { natural = $0 }
            .frame(minWidth: 0, maxWidth: .infinity, alignment: overflows ? .leading : alignment)
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { room = $0 }
            .mask { TrailingFade(width: overflows ? 16 : 0) }
            .overlay(alignment: overflows ? .leading : alignment) {
                if let tapMenu {
                    TapMenuButton(children: tapMenu)
                        .frame(width: min(natural, room))
                }
            }
    }
}

extension GridTile where Badge == EmptyView {
    init(title: String, subtitle: String?, side: CGFloat, centered: Bool = false, nowPlaying: Bool? = nil, @ViewBuilder art: @escaping () -> Art) {
        self.init(title: title, subtitle: subtitle, side: side, centered: centered, nowPlaying: nowPlaying, art: art) { EmptyView() }
    }
}

struct ArtworkGridTile: View {
    let url: URL?
    let title: String
    let subtitle: String?
    let side: CGFloat
    var artist = false
    var nowPlaying: Bool?
    var loadingID: String?

    var body: some View {
        GridTile(title: title, subtitle: subtitle, side: side, centered: artist, nowPlaying: nowPlaying) {
            if artist {
                ArtistPhotoView(name: title, size: side, fallback: url)
            } else {
                ArtworkView(url: url, size: side)
                    .songLoading(loadingID)
            }
        }
    }
}
