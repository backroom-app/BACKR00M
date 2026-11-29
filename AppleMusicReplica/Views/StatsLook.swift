import SwiftUI

struct StatNumber: View {
    let value: String
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.title2.weight(.bold))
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
        HStack(spacing: 12) {
            if let icon {
                Image(systemName: icon)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .frame(width: 28)
            }
            VStack(alignment: .leading, spacing: 2) {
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
        .frame(height: 4)
        .accessibilityHidden(true)
    }
}

enum StatsLook {
    static let gutter: CGFloat = 20
    static let rowPadding: CGFloat = 10
    static let sectionSpacing: CGFloat = 22
}

enum TileGrid {
    static let inset: CGFloat = 20
    static let columnGap: CGFloat = 12
    static let rowGap: CGFloat = 16

    static func side(columns: Int = 3) -> CGFloat {
        (UIScreen.main.bounds.width - inset * 2 - columnGap * CGFloat(columns - 1)) / CGFloat(columns)
    }

    static func columns(_ count: Int = 3) -> [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: columnGap, alignment: .topLeading), count: count)
    }

    static func corner(_ side: CGFloat) -> CGFloat { side * 0.04 + 1 }
}

struct TileGridView<Content: View>: View {
    var columns = 3
    @ViewBuilder let content: () -> Content

    var body: some View {
        LazyVGrid(columns: TileGrid.columns(columns), spacing: TileGrid.rowGap, content: content)
            .padding(.horizontal, TileGrid.inset)
    }
}

struct GridTile<Art: View, Badge: View>: View {
    let title: String
    let subtitle: String?
    let side: CGFloat
    var round = false
    var badgeWidth: CGFloat = 0
    @ViewBuilder let art: () -> Art
    @ViewBuilder var badge: () -> Badge

    private static var titleSize: CGFloat { UIFont.preferredFont(forTextStyle: .caption1).pointSize }
    private static var subtitleSize: CGFloat { UIFont.preferredFont(forTextStyle: .caption2).pointSize }

    var body: some View {
        if round {
            VStack(spacing: 6) {
                art()
                label(title, size: Self.titleSize, weight: .semibold, color: .white, centered: .semibold)
                if let subtitle {
                    label(subtitle, size: Self.subtitleSize, weight: .regular, color: .secondary, centered: .regular)
                }
            }
            .contentShape(Rectangle())
        } else {
            VStack(alignment: .leading, spacing: 0) {
                art()
                HStack(alignment: .top, spacing: 0) {
                    VStack(alignment: .leading, spacing: 0) {
                        label(title, size: Self.titleSize, weight: .medium, color: .white, centered: nil)
                        if let subtitle {
                            label(subtitle, size: Self.subtitleSize, weight: .regular, color: .secondary, centered: nil)
                        }
                    }
                    badge()
                }
                .padding(.top, 6)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
    }

    private func label(_ text: String, size: CGFloat, weight: Font.Weight, color: Color, centered: UIFont.Weight?) -> some View {
        let natural = (text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: centered ?? .regular)]).width
        let room = side - badgeWidth
        let visible = centered != nil && natural <= room ? ceil(natural) : room
        return MarqueeText(text: text, size: size, weight: weight, color: color, visibleWidth: visible, repeatDelay: 40, edgeFade: 12)
            .clipped()
            .frame(width: room, alignment: centered == nil ? .leading : .center)
    }
}

extension GridTile where Badge == EmptyView {
    init(title: String, subtitle: String?, side: CGFloat, round: Bool = false, @ViewBuilder art: @escaping () -> Art) {
        self.init(title: title, subtitle: subtitle, side: side, round: round, art: art) { EmptyView() }
    }
}

struct ArtworkGridTile: View {
    let url: URL?
    let title: String
    let subtitle: String?
    let side: CGFloat
    var round = false

    var body: some View {
        GridTile(title: title, subtitle: subtitle, side: side, round: round) {
            if round {
                ArtistPhotoView(name: title, size: side, fallback: url)
            } else {
                ArtworkView(url: url, size: side, cornerRadius: TileGrid.corner(side))
            }
        }
    }
}
