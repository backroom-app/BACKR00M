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
    @State private var loaded = false

    private struct Redraw: Equatable {
        let span: MapSpan
        let scrub: MapScrub
        let colorBy: MapColorBy
        let count: Int
    }

    private struct Stroke: Identifiable {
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

    var body: some View {
        MapReader { proxy in
            Map(position: $position) {
                ForEach(strokes) { stroke in
                    MapPolyline(coordinates: stroke.coordinates)
                        .stroke(stroke.color, style: StrokeStyle(lineWidth: Design.Map.lineWidth, lineCap: .round, lineJoin: .round))
                }
            }
            .mapStyle(.standard(elevation: .flat, pointsOfInterest: .excludingAll))
            .onMapCameraChange(frequency: .continuous) { camera.tick &+= 1 }
            .overlay {
                HistoryMapBubbles(days: days, proxy: proxy, camera: camera)
                    .allowsHitTesting(false)
            }
        }
        .ignoresSafeArea()
        .safeAreaInset(edge: .bottom) {
            HistoryMapBar(span: $span, scrub: $scrub, marks: marks, range: range)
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
        .task {
            TrailRecorder.shared.askIfNeeded()
            points = await TrailStore.shared.all()
            loaded = true
        }
        .task(id: Redraw(span: span, scrub: scrub, colorBy: mod.mapColorBy, count: points.count)) {
            await redraw()
        }
    }

    private func redraw() async {
        let whole = span.interval(now: Date(), earliest: points.map(\.at).min(), calendar: .current)
        range = whole
        marks = MapDays.marks(points, in: whole)
        let drawn = await PlayHistory.shared.mapDays(points, in: scrub.cut(whole), by: mod.mapColorBy)
        guard !Task.isCancelled else { return }
        days = drawn
        strokes = stroked(drawn)
        for top in Set(drawn.compactMap { $0.top?.name }) where paints[top] == nil {
            guard let day = drawn.first(where: { $0.top?.name == top }), let found = day.top else { continue }
            let color = await TrailPaint.color(for: found)
            guard !Task.isCancelled else { return }
            paints[top] = color
            strokes = stroked(drawn)
        }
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
