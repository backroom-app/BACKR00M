import MapKit
import Observation
import SwiftUI

struct HistoryMapView: View {
    @ObservedObject private var mod = ModSettings.shared
    @State private var span = MapSpan.standard
    @State private var scrub = MapScrub()
    @State private var points: [TrailPoint] = []
    @State private var range = DateInterval()
    @State private var days: [MapDay] = []
    @State private var paints: [String: Color] = [:]
    @State private var position: MapCameraPosition = .automatic
    @State private var camera = MapCameraClock()
    @State private var strokes: [Stroke] = []
    @State private var marks: [ClosedRange<Double>] = []
    @State private var speeding = true
    @State private var speedings: [SpeedingMark] = []
    @State private var ticks: [SpeedTick] = []
    @State private var picked: SpeedingMark?
    @State private var shownArea: MKCoordinateRegion?
    @State private var showActivity = false
    @State private var loaded = false
    private let packs = RoadPacks.shared

    private struct Redraw: Equatable {
        let span: MapSpan
        let scrub: MapScrub
        let colorBy: MapColorBy
        let count: Int
        let roads: Int
    }

    struct Stroke: Identifiable {
        let id: String
        let coordinates: [CLLocationCoordinate2D]
        let color: Color
    }

    private func stroked(_ days: [MapDay]) -> [Stroke] {
        days.flatMap { day in
            day.runs.enumerated().compactMap { index, run -> Stroke? in
                guard run.count > 1 else { return nil }
                return Stroke(id: "\(day.id.timeIntervalSince1970)-\(index)", coordinates: run.map(\.coordinate),
                              color: paint(day))
            }
        }
    }

    private func paint(_ day: MapDay) -> Color {
        guard let top = day.top else { return Palette.trail(TrailColor.of(average: nil, key: "")) }
        return paints[top.name] ?? Palette.trail(TrailColor.of(average: nil, key: top.name))
    }

    private static var miles: Bool { Locale.current.measurementSystem != .metric }

    var body: some View {
        MapReader { proxy in
            Map(position: $position) {
                ForEach(strokes) { stroke in
                    MapPolyline(coordinates: stroke.coordinates)
                        .stroke(stroke.color, style: StrokeStyle(lineWidth: Design.Map.lineWidth, lineCap: .round, lineJoin: .round))
                }
                if speeding {
                    if let worst = picked ?? Speeding.worst(speedings) {
                        Annotation("", coordinate: CLLocationCoordinate2D(latitude: worst.latitude, longitude: worst.longitude),
                                   anchor: .bottom) {
                            HistoryMapSpeedingCallout(mark: worst, miles: Self.miles)
                        }
                    }
                }
            }
            .mapStyle(.standard(elevation: .flat, pointsOfInterest: .excludingAll))
            .onMapCameraChange(frequency: .continuous) { camera.tick &+= 1 }
            .onMapCameraChange(frequency: .onEnd) { context in shownArea = context.region }
            .onTapGesture { location in pick(near: location, proxy: proxy) }
            .overlay {
                ZStack {
                    if speeding {
                        HistoryMapSpeedTicks(ticks: ticks, proxy: proxy, camera: camera)
                    }
                    HistoryMapBubbles(days: days, proxy: proxy, camera: camera)
                }
                .allowsHitTesting(false)
            }
        }
        .ignoresSafeArea()
        .safeAreaInset(edge: .bottom) {
            HistoryMapBar(span: $span, scrub: $scrub, speeding: $speeding, marks: marks,
                          speedingAt: speedings.map { range.duration > 0 ? $0.at.timeIntervalSince(range.start) / range.duration : 0 },
                          range: range, downloading: packs.progress)
                .padding(.horizontal, Design.Space.xl)
                .padding(.bottom, Design.Space.m)
        }
        .overlay {
            if loaded && points.isEmpty {
                ContentUnavailableView {
                    Label("No Places Yet", icon: "location.fill")
                } description: {
                    Text("Your path draws here as you listen with Keep a Listening Map on.")
                }
            }
        }
        .navigationTitle("Map")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                TopBarMenu(systemName: "ellipsis", label: "Map Options") {
                    Button { downloadShownArea() } label: {
                        Label("Download Speed Limits Here", menuIcon: DownloadMenuSymbol.name)
                    }
                    Button { showActivity = true } label: {
                        Label {
                            Text("Network Activity")
                            Text("\(NetworkLedger.total(NetworkActivity.shared.visits, now: Date(), calendar: .current)) requests this month")
                        } icon: {
                            Image(menuIcon: "arrow.up.arrow.down")
                        }
                    }
                }
            }
        }
        .navigationDestination(isPresented: $showActivity) { NetworkActivityView() }
        .onChange(of: packs.problem) { _, problem in
            switch problem {
            case .busy?: Toast.show("The speed limit server is busy. Try again later.")
            case .offline?: Toast.show("You're offline.")
            case .failed?: Toast.show(packs.cause.flatMap(Notice.error) ?? "Couldn't download speed limits.")
            case nil: break
            }
        }
        .task {
            TrailRecorder.shared.askIfNeeded()
            points = await TrailStore.shared.all()
            loaded = true
            let month = MapSpan.month.interval(now: Date(), earliest: nil, calendar: .current)
            let recent = points.filter { month.contains($0.at) }
            let packs = packs
            Task { await packs.download(RoadTile.covering(recent), onCellular: false) }
        }
        .task(id: Redraw(span: span, scrub: scrub, colorBy: mod.mapColorBy, count: points.count, roads: packs.version)) {
            await redraw()
        }
    }

    private func downloadShownArea() {
        guard let area = shownArea else { return }
        let tiles = RoadTile.covering(south: area.center.latitude - area.span.latitudeDelta / 2,
                                      west: area.center.longitude - area.span.longitudeDelta / 2,
                                      north: area.center.latitude + area.span.latitudeDelta / 2,
                                      east: area.center.longitude + area.span.longitudeDelta / 2)
        Task { await packs.download(tiles, onCellular: true) }
    }

    private func redraw() async {
        let whole = span.interval(now: Date(), earliest: points.map(\.at).min(), calendar: .current)
        range = whole
        marks = MapDays.marks(points, in: whole)
        let cut = scrub.cut(whole)
        let drawn = await PlayHistory.shared.mapDays(points, in: cut, by: mod.mapColorBy)
        guard !Task.isCancelled else { return }
        days = drawn
        strokes = stroked(drawn)
        let shown = points.filter { cut.contains($0.at) }
        let limits = await packs.limits(for: RoadTile.covering(shown))
        let found = await PlayHistory.shared.speeding(shown, limits: limits)
        guard !Task.isCancelled else { return }
        speedings = found
        picked = nil
        ticks = Self.ticks(found, along: shown)
        for top in Set(drawn.compactMap { $0.top?.name }) where paints[top] == nil {
            guard let day = drawn.first(where: { $0.top?.name == top }), let found = day.top else { continue }
            let color = await TrailPaint.color(for: found)
            guard !Task.isCancelled else { return }
            paints[top] = color
            strokes = stroked(drawn)
        }
    }

    private static func ticks(_ marks: [SpeedingMark], along points: [TrailPoint]) -> [SpeedTick] {
        let ordered = points.sorted { $0.at < $1.at }
        return marks.compactMap { mark in
            guard let index = ordered.firstIndex(where: { $0.at >= mark.at }) else { return nil }
            let next = index + 1 < ordered.count ? ordered[index + 1] : (index > 0 ? ordered[index - 1] : nil)
            guard let next else { return nil }
            return SpeedTick(mark: mark, at: CLLocationCoordinate2D(latitude: mark.latitude, longitude: mark.longitude),
                             toward: next.coordinate)
        }
    }

    private func pick(near location: CGPoint, proxy: MapProxy) {
        guard speeding else { return }
        let reach = Design.Map.tapReach * Design.Map.tapReach
        let near = ticks.compactMap { tick -> (SpeedTick, CGFloat)? in
            guard let point = proxy.convert(tick.at, to: .local) else { return nil }
            let dx = point.x - location.x
            let dy = point.y - location.y
            return dx * dx + dy * dy <= reach ? (tick, dx * dx + dy * dy) : nil
        }.min { $0.1 < $1.1 }
        guard let tick = near?.0 else { return }
        let stretch = speedings.filter { abs($0.at.timeIntervalSince(tick.mark.at)) <= Speeding.joined * 5 }
        picked = Speeding.worst(stretch) ?? tick.mark
    }
}

@MainActor
@Observable
final class MapCameraClock {
    var tick = 0
}

@MainActor
enum TrailPaint {
    static func color(for top: MapTop) async -> Color {
        var average: TrailRGB?
        if let url = top.item.artworkURL, let blurred = await AlbumBackdropBlur.load(url), let image = blurred.cgImage {
            let pixels = Pixels(image)
            average = await Work.background(.utility) { Self.average(pixels.image) }
        }
        return Palette.trail(TrailColor.of(average: average, key: top.name))
    }

    private struct Pixels: @unchecked Sendable {
        let image: CGImage

        init(_ image: CGImage) {
            self.image = image
        }
    }

    nonisolated private static func average(_ image: CGImage) -> TrailRGB? {
        var pixel = [UInt8](repeating: 0, count: 4)
        let drawn = pixel.withUnsafeMutableBytes { bytes -> Bool in
            guard let context = CGContext(data: bytes.baseAddress, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                                          space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.interpolationQuality = .medium
            context.draw(image, in: CGRect(x: 0, y: 0, width: 1, height: 1))
            return true
        }
        guard drawn, pixel[3] > 0 else { return nil }
        let alpha = Double(pixel[3])
        return TrailRGB(red: Double(pixel[0]) / alpha, green: Double(pixel[1]) / alpha, blue: Double(pixel[2]) / alpha)
    }
}

extension TrailPoint {
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
