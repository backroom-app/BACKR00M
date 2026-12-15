import MapKit
import SwiftUI

struct HistoryMapBubbles: View {
    let days: [MapDay]
    let proxy: MapProxy
    let camera: MapCameraClock

    private static let sampled = 80

    private struct Shown: Identifiable {
        let id: Date
        let top: MapTop
        let place: MapBubblePlace
    }

    private var shown: [Shown] {
        _ = camera.tick
        let ranked = days.filter { $0.top != nil }.sorted { ($0.top?.seconds ?? 0) > ($1.top?.seconds ?? 0) }
        let places = ranked.map { day -> MapBubblePlace? in
            let all = day.runs.flatMap { $0 }
            let step = max(1, all.count / Self.sampled)
            let path = stride(from: 0, to: all.count, by: step).compactMap { index -> MapXY? in
                proxy.convert(all[index].coordinate, to: .local).map { MapXY(x: Double($0.x), y: Double($0.y)) }
            }
            return MapBubble.place(path)
        }
        return zip(ranked, MapBubble.declutter(places)).compactMap { day, place in
            guard let place, let top = day.top else { return nil }
            return Shown(id: day.id, top: top, place: place)
        }
    }

    var body: some View {
        ZStack {
            ForEach(shown) { bubble in
                HistoryMapBubble(top: bubble.top, place: bubble.place)
            }
        }
        .animation(.easeOut(duration: 0.2), value: shown.map(\.id))
    }
}

private struct HistoryMapBubble: View {
    let top: MapTop
    let place: MapBubblePlace

    private var box: CGFloat {
        let look = PictureCardLook.mapBubble
        return look.side + 2 * look.nest.padding
    }

    private var card: some View {
        PictureCard(look: .mapBubble) {
            ArtworkView(url: top.item.artworkURL, size: PictureCardLook.mapBubble.side, fit: .card)
        } content: {
            EmptyView()
        }
        .scaleEffect(CGFloat(place.side) / box)
        .frame(width: CGFloat(place.side), height: CGFloat(place.side))
    }

    private var arrow: some View {
        Color.clear
            .frame(width: Design.Map.bubbleArrow * 2, height: Design.Map.bubbleArrow)
            .glassEffect(.regular, in: MapBubbleArrow())
    }

    var body: some View {
        Group {
            switch place.arrow {
            case .down:
                VStack(spacing: 0) {
                    card
                    arrow
                }
                .position(x: CGFloat(place.center.x), y: CGFloat(place.center.y + MapBubble.arrowLength / 2))
            case .left:
                HStack(spacing: 0) {
                    arrow
                        .rotationEffect(.degrees(90))
                        .frame(width: Design.Map.bubbleArrow, height: Design.Map.bubbleArrow * 2)
                    card
                }
                .position(x: CGFloat(place.center.x - MapBubble.arrowLength / 2), y: CGFloat(place.center.y))
            }
        }
        .opacity(place.opacity)
        .transition(.opacity)
        .accessibilityLabel(top.name)
    }
}

private struct MapBubbleArrow: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct HistoryMapBar: View {
    @Binding var span: MapSpan
    @Binding var scrub: MapScrub
    @Binding var speeding: Bool
    let marks: [ClosedRange<Double>]
    let speedingAt: [Double]
    let range: DateInterval
    let downloading: (done: Int, of: Int)?

    private static let spanIcons: [MapSpan: String] = [.month: "calendar", .year: "calendar.badge.clock", .all: "clock"]

    var body: some View {
        VStack(spacing: Design.Space.m) {
            HStack {
                rangeMenu
                Spacer()
                Toggle("Speeding", isOn: $speeding)
                    .font(.footnote)
                    .tint(Palette.success)
                    .fixedSize()
            }
            GeometryReader { geometry in
                track(width: geometry.size.width, height: geometry.size.height)
            }
            .frame(height: Design.Map.barHandle)
            HStack {
                Text(range.start, format: .dateTime.month(.abbreviated).day().year())
                Spacer()
                Text("Now")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            if let downloading {
                Text("Downloading speed limits, \(downloading.done) of \(downloading.of)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else if speeding {
                Text(RoadPacks.credit)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(Design.Space.xl)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: Design.Map.barCorner, style: .continuous))
    }

    private var rangeMenu: some View {
        Group {
            Menu {
                ForEach(MapSpan.allCases, id: \.self) { choice in
                    Button(LocalizedStringKey(choice.title), icon: Self.spanIcons[choice] ?? "calendar") {
                        span = choice
                        scrub = MapScrub()
                    }
                }
            } label: {
                Label(LocalizedStringKey(span.title), icon: "chevron.up")
                    .labelStyle(.titleAndIcon)
                    .font(.subheadline.weight(.semibold))
            }
            .tint(.white)
        }
    }

    private func track(width: CGFloat, height: CGFloat) -> some View {
        let middle = height / 2
        return ZStack {
            Capsule()
                .fill(.white.opacity(0.2))
                .frame(width: width, height: Design.Map.barTrackHeight)
                .position(x: width / 2, y: middle)
            ForEach(Array(marks.enumerated()), id: \.offset) { _, mark in
                let inside = mark.upperBound >= scrub.start && mark.lowerBound <= scrub.end
                Capsule()
                    .fill(.white.opacity(inside ? 1 : 0.35))
                    .frame(width: max(width * CGFloat(mark.upperBound - mark.lowerBound), Design.Map.barMarkHeight),
                           height: Design.Map.barMarkHeight)
                    .position(x: width * CGFloat((mark.lowerBound + mark.upperBound) / 2), y: middle)
            }
            if speeding {
                ForEach(Array(speedingAt.enumerated()), id: \.offset) { _, at in
                    Capsule()
                        .fill(Palette.destructive)
                        .frame(width: Design.Map.speedingTickWidth, height: Design.Map.speedingTickHeight)
                        .position(x: width * CGFloat(min(max(at, 0), 1)), y: middle - Design.Map.barTrackHeight - Design.Map.speedingTickHeight / 2)
                }
            }
            handle(.start, at: scrub.start, width: width, middle: middle)
            handle(.end, at: scrub.end, width: width, middle: middle)
        }
        .coordinateSpace(.named(Self.space))
    }

    private static let space = "map-bar"

    private func handle(_ which: MapScrub.Handle, at fraction: Double, width: CGFloat, middle: CGFloat) -> some View {
        Circle()
            .fill(.white)
            .frame(width: Design.Map.barHandleGrip, height: Design.Map.barHandleGrip)
            .frame(width: Design.Map.barHandle, height: Design.Map.barHandle)
            .contentShape(Rectangle())
            .position(x: width * CGFloat(fraction), y: middle)
            .gesture(DragGesture(coordinateSpace: .named(Self.space)).onChanged { drag in
                guard width > 0 else { return }
                scrub.drag(which, to: Double(drag.location.x / width))
            })
            .accessibilityLabel(which == .start ? "Start" : "End")
    }
}

struct HistoryMapSpeedingCallout: View {
    let mark: SpeedingMark
    let miles: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Design.Space.xxs) {
            Text(Speeding.text(mark, miles: miles))
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Palette.destructive)
            if let song = mark.song {
                Text("during \(song)")
                    .font(.caption)
                    .foregroundStyle(.white)
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, Design.Space.l)
        .padding(.vertical, Design.Space.m)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: Design.Corner.card, style: .continuous))
        .padding(.bottom, Design.Space.m)
        .accessibilityElement(children: .combine)
    }
}

struct NetworkActivityView: View {
    private let activity = NetworkActivity.shared

    var body: some View {
        let hosts = NetworkLedger.month(activity.visits, now: Date(), calendar: .current)
        List {
            Section {
                Text("Your route and listening never leave your phone. This is everything the map sent, and where.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .listRowBackground(Color.clear)
            }
            Section {
                ForEach(hosts, id: \.host) { host in
                    HStack {
                        VStack(alignment: .leading, spacing: Design.Space.xxs) {
                            Text(host.host)
                            Text(host.purpose)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: Design.Space.xxs) {
                            Text("\(host.requests)")
                                .font(.title3.weight(.bold))
                            if host.bytes > 0 {
                                Text(NetworkLedger.size(host.bytes))
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            } header: {
                Text("This Month")
            }
            Section {
                ForEach(Array(activity.visits.prefix(NetworkActivityView.recent).enumerated()), id: \.offset) { _, visit in
                    VStack(alignment: .leading, spacing: Design.Space.xxs) {
                        Text(NetworkLedger.title(visit))
                        Text(NetworkLedger.line(visit) + " · " + visit.at.formatted(.dateTime.month(.abbreviated).day()))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            } header: {
                Text("Recent")
            } footer: {
                Text(RoadPacks.credit)
            }
        }
        .listBoxGap()
        .navigationTitle("Network Activity")
        .navigationBarTitleDisplayMode(.inline)
    }

    static let recent = 30
}

struct SpeedTick {
    let mark: SpeedingMark
    let at: CLLocationCoordinate2D
    let toward: CLLocationCoordinate2D
}

struct HistoryMapSpeedTicks: View {
    let ticks: [SpeedTick]
    let proxy: MapProxy
    let camera: MapCameraClock

    var body: some View {
        _ = camera.tick
        let lines = ticks.compactMap { tick -> (CGPoint, CGPoint)? in
            guard let at = proxy.convert(tick.at, to: .local), let toward = proxy.convert(tick.toward, to: .local) else { return nil }
            let dx = toward.x - at.x
            let dy = toward.y - at.y
            let length = (dx * dx + dy * dy).squareRoot()
            guard length > 0 else { return nil }
            let side = CGPoint(x: -dy / length, y: dx / length)
            let gap = Design.Map.speedingTickGap
            let end = gap + Design.Map.speedingTickLength
            return (CGPoint(x: at.x + side.x * gap, y: at.y + side.y * gap), CGPoint(x: at.x + side.x * end, y: at.y + side.y * end))
        }
        return Canvas { context, _ in
            var path = Path()
            for (from, to) in lines {
                path.move(to: from)
                path.addLine(to: to)
            }
            context.stroke(path, with: .color(Palette.destructive),
                           style: StrokeStyle(lineWidth: Design.Map.speedingTickWidth, lineCap: .round))
        }
    }
}
