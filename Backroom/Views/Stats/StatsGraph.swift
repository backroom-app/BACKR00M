import SwiftUI

enum StatsGraphKind {
    case overview, artists, albums, songs
}

struct StatsGraphView: View {
    let days: [PlayHistory.Day]
    let kind: StatsGraphKind
    let window: StatsWindow
    var onHold: ((PlayHistory.Day) -> Void)?

    @State private var held: Int?
    @State private var barsTop: CGFloat = 0
    @State private var cardHeight: CGFloat = 100

    private static let barsHeight: CGFloat = Design.Stats.graphBarsHeight
    private static let barGap: CGFloat = Design.Stats.graphBarGap
    private static let cardWidth: CGFloat = Design.Stats.graphCardWidth
    private static let cardCoverSize: CGFloat = PictureCardLook.statsHold.side
    private static let cardGap: CGFloat = Design.Stats.graphCardGap
    private static let arrowSide: CGFloat = Design.Stats.graphArrowSide

    private var maxSeconds: Double { max(days.map(\.seconds).max() ?? 0, 1) }
    private var totalSeconds: Double { days.reduce(0) { $0 + $1.seconds } }
    private var daysPerBar: Int {
        guard let day = days.first else { return 1 }
        return (Calendar.current.dateComponents([.day], from: day.start, to: day.end).day ?? 0) + 1
    }

    private var caption: String {
        daysPerBar > 1 ? "Listening per \(daysPerBar) days, \(window.rawValue.lowercased())"
            : "Listening per day, \(window.rawValue.lowercased())"
    }

    private static func duration(_ seconds: Double) -> String {
        let minutes = Int((seconds / 60).rounded())
        return minutes >= 60 ? "\(minutes / 60) hr \(minutes % 60) min" : "\(minutes) min"
    }

    private static func dateText(_ day: PlayHistory.Day) -> String {
        let style = Date.FormatStyle().weekday(.abbreviated).month(.abbreviated).day()
        let short = Date.FormatStyle().month(.abbreviated).day()
        guard day.end > day.start else { return day.start.formatted(style) }
        return "\(day.start.formatted(short)) - \(day.end.formatted(short))"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Design.Space.s) {
            Text(caption)
                .font(.caption)
                .foregroundStyle(.secondary)
            if kind == .overview {
                Text(Self.duration(totalSeconds))
                    .font(.system(size: Design.TextSize.title, weight: .bold))
                    .foregroundStyle(.white)
            }
            bars
            if let first = days.first, let last = days.last {
                HStack {
                    Text(first.start.formatted(Date.FormatStyle().month(.abbreviated).day()))
                    Spacer()
                    Text(last.end.formatted(Date.FormatStyle().month(.abbreviated).day()))
                }
                .font(.caption2)
                .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, StatsLook.gutter)
        .onDisappear { release() }
    }

    private var bars: some View {
        GeometryReader { geo in
            HStack(alignment: .bottom, spacing: Self.barGap) {
                ForEach(days) { day in
                    UnevenRoundedRectangle(topLeadingRadius: 2, topTrailingRadius: 2, style: .continuous)
                        .fill(held == day.id ? Color.white : Color(uiColor: .systemGray4))
                        .frame(maxWidth: .infinity)
                        .frame(height: max(3, geo.size.height * CGFloat(day.seconds / maxSeconds)))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            .overlay { hold(width: geo.size.width) }
        }
        .frame(height: Self.barsHeight)
        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { barsTop = $0 }
    }

    private func hold(width: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            Color.clear
                .contentShape(Rectangle())
                .gesture(StatsBarHold { x in
                    guard let x else { return release() }
                    ReorderLock.held = true
                    let bar = StatsGraphHold.bar(at: x, width: width, count: days.count)
                    guard bar != held else { return }
                    held = bar
                    if let bar, days.indices.contains(bar) { onHold?(days[bar]) }
                })
            if let held, days.indices.contains(held) {
                card(for: days[held], width: width)
            }
        }
    }

    private func release() {
        held = nil
        ReorderLock.held = false
    }

    private struct CardRow: Identifiable {
        let id: Int
        let name: String
        let note: String
        let artworkURL: URL?
        let isArtist: Bool
    }

    private func rows(for day: PlayHistory.Day) -> [CardRow] {
        let lists: [(list: [PlayHistory.Ranked], kind: String)]
        switch kind {
        case .overview:
            let picks = [(day.artists, "artist"), (day.albums, "album"), (day.songs, "song")]
            return picks.enumerated().compactMap { index, pick in
                pick.0.first.map {
                    CardRow(id: index, name: $0.name, note: pick.1, artworkURL: $0.artworkURL, isArtist: index == 0)
                }
            }
        case .artists: lists = [(day.artists, "")]
        case .albums: lists = [(day.albums, "")]
        case .songs: lists = [(day.songs, "")]
        }
        return (lists.first?.list ?? []).enumerated().map { index, item in
            CardRow(id: index, name: item.name, note: item.plays == 1 ? "1 play" : "\(item.plays) plays",
                    artworkURL: item.artworkURL, isArtist: kind == .artists)
        }
    }

    private func card(for day: PlayHistory.Day, width: CGFloat) -> some View {
        let barX = StatsGraphHold.center(of: day.id, width: width, count: days.count)
        let left = StatsGraphHold.cardLeft(center: barX, width: width, card: Self.cardWidth, overhang: StatsLook.gutter / 2)
        let topLimit = (UIApplication.shared.appKeyWindow?.safeAreaInsets.top ?? 0) + TopBarSize.glass
        let above = barsTop - topLimit >= cardHeight + Self.cardGap
        let cardY = above ? -(cardHeight + Self.cardGap) : Self.barsHeight + Self.cardGap
        let arrowX = min(max(barX, left + 18), left + Self.cardWidth - 18)
        let arrowY = above ? -Self.cardGap : Self.barsHeight + Self.cardGap
        let fill = Color(uiColor: .systemGray5)
        return ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: Design.Stats.graphArrowCorner, style: .continuous)
                .fill(fill)
                .frame(width: Self.arrowSide, height: Self.arrowSide)
                .rotationEffect(.degrees(45))
                .position(x: arrowX, y: arrowY)
            cardBody(for: day)
                .frame(width: Self.cardWidth, alignment: .topLeading)
                .fixedSize(horizontal: false, vertical: true)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { cardHeight = $0 }
                .background(fill, in: PictureCardShape(side: Self.cardCoverSize))
                .position(x: left + Self.cardWidth / 2, y: cardY + cardHeight / 2)
        }
        .allowsHitTesting(false)
    }

    private func cardBody(for day: PlayHistory.Day) -> some View {
        VStack(alignment: .leading, spacing: Design.Stats.cardLineGap) {
            HStack(spacing: Design.Space.xs) {
                Text(Self.duration(day.seconds))
                    .font(.system(size: Design.TextSize.footnote, weight: .bold))
                    .foregroundStyle(.white)
                Text(Self.dateText(day))
                    .font(.system(size: Design.TextSize.caption2))
                    .foregroundStyle(.secondary)
            }
            .lineLimit(1)
            .padding(.bottom, Design.Space.xxs)
            ForEach(rows(for: day)) { row in
                HStack(spacing: PictureCardLook.statsHold.spacing) {
                    cover(row)
                    Text(row.name)
                        .font(PictureCardLook.statsHold.title)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(row.note)
                        .font(PictureCardLook.statsHold.subtitle)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(PictureCardLook.statsHold.nest.padding)
    }

    @ViewBuilder
    private func cover(_ row: CardRow) -> some View {
        if row.isArtist {
            ArtistPhotoView(name: row.name, size: Self.cardCoverSize, fallback: row.artworkURL)
        } else {
            ArtworkView(url: row.artworkURL, size: Self.cardCoverSize, fit: .card)
        }
    }
}

private struct StatsBarHold: UIGestureRecognizerRepresentable {
    let moved: @MainActor (CGFloat?) -> Void

    func makeUIGestureRecognizer(context: Context) -> UILongPressGestureRecognizer {
        let press = UILongPressGestureRecognizer()
        press.minimumPressDuration = StatsGraphHold.pressSeconds
        press.allowableMovement = StatsGraphHold.stillSlop
        return press
    }

    func handleUIGestureRecognizerAction(_ press: UILongPressGestureRecognizer, context: Context) {
        switch press.state {
        case .began, .changed: moved(context.converter.localLocation.x)
        default: moved(nil)
        }
    }
}
