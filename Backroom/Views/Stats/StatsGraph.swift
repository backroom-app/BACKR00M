import SwiftUI

nonisolated struct StatsRanked: Sendable, Equatable {
    let name: String
    let plays: Int
    let artworkURL: URL?
}

nonisolated struct StatsDay: Identifiable, Sendable, Equatable {
    let id: Int
    let start: Date
    let end: Date
    let seconds: Double
    let artists: [StatsRanked]
    let albums: [StatsRanked]
    let songs: [StatsRanked]

    var range: DateInterval {
        DateInterval(start: start, end: Calendar.current.date(byAdding: .day, value: 1, to: end) ?? end)
    }
}

nonisolated enum StatsDaily {
    static let maxBars = 90

    private typealias Counts = [String: (name: String, plays: Int, artwork: URL?)]

    private static func bump(_ counts: inout Counts, _ name: String, _ artwork: URL?) {
        let key = name.lowercased()
        counts[key] = (counts[key]?.name ?? name, (counts[key]?.plays ?? 0) + 1, counts[key]?.artwork ?? artwork)
    }

    private static func top(_ counts: Counts) -> [StatsRanked] {
        let ranked = counts.values
            .map { StatsRanked(name: $0.name, plays: $0.plays, artworkURL: $0.artwork) }
            .sorted { $0.plays != $1.plays ? $0.plays > $1.plays : $0.name < $1.name }
        return Array(ranked.prefix(3))
    }

    static func days(entries: [PlayHistoryEntry],
                     window: PlayHistoryStore.StatsWindow,
                     now: Date = Date()) -> [StatsDay] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: now)
        let first: Date
        if let cutoff = window.cutoff(from: now) {
            first = cal.startOfDay(for: cutoff)
        } else if let oldest = entries.map(\.playedAt).min() {
            first = cal.startOfDay(for: oldest)
        } else {
            return []
        }
        let span = max(1, (cal.dateComponents([.day], from: first, to: today).day ?? 0) + 1)
        let step = (span + maxBars - 1) / maxBars
        let count = (span + step - 1) / step

        var seconds = [Double](repeating: 0, count: count)
        var artists = [Counts](repeating: [:], count: count)
        var albums = [Counts](repeating: [:], count: count)
        var songs = [Counts](repeating: [:], count: count)

        for entry in entries where entry.playedAt >= first {
            let offset = cal.dateComponents([.day], from: first, to: entry.playedAt).day ?? 0
            let index = offset / step
            guard offset >= 0, index < count else { continue }
            seconds[index] += entry.heardSeconds
            let artist = entry.item.libraryArtist
            if !artist.isEmpty { bump(&artists[index], artist, entry.item.artworkURL) }
            if let album = entry.item.albumTitle?.trimmingCharacters(in: .whitespacesAndNewlines), !album.isEmpty {
                bump(&albums[index], album, entry.item.artworkURL)
            }
            bump(&songs[index], entry.item.title, entry.item.artworkURL)
        }

        return (0..<count).map { index in
            let start = cal.date(byAdding: .day, value: index * step, to: first) ?? first
            let last = cal.date(byAdding: .day, value: step - 1, to: start) ?? start
            return StatsDay(id: index, start: start, end: min(last, today), seconds: seconds[index],
                            artists: top(artists[index]), albums: top(albums[index]), songs: top(songs[index]))
        }
    }
}

enum StatsGraphKind {
    case overview, artists, albums, songs
}

struct StatsGraphView: View {
    let days: [StatsDay]
    let kind: StatsGraphKind
    let window: PlayHistoryStore.StatsWindow
    var onHold: ((StatsDay) -> Void)?

    @State private var held: Int?
    @State private var barsTop: CGFloat = 0
    @State private var cardHeight: CGFloat = 100

    private static let barsHeight: CGFloat = Design.Stats.graphBarsHeight
    private static let barGap: CGFloat = Design.Stats.graphBarGap
    private static let cardWidth: CGFloat = Design.Stats.graphCardWidth
    private static let cardCoverSize: CGFloat = Design.Stats.graphCardCoverSize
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

    private static func dateText(_ day: StatsDay) -> String {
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

    private func rows(for day: StatsDay) -> [CardRow] {
        let lists: [(list: [StatsRanked], kind: String)]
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

    private func card(for day: StatsDay, width: CGFloat) -> some View {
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

    private func cardBody(for day: StatsDay) -> some View {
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
                HStack(spacing: Design.Stats.cardRowGap) {
                    cover(row)
                    Text(row.name)
                        .font(.system(size: Design.TextSize.caption))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(row.note)
                        .font(.system(size: Design.Stats.cardNoteFont))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(Picture.card(Self.cardCoverSize).padding)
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
