import SwiftUI

struct LoadingRingView: View {
    var side: CGFloat = Design.Shared.loadingRing
    @FileStorage(NoteMorph.settingKey) private var wholeNoteRaw = ""

    private var showsNote: Bool {
        #if DEBUG
        wholeNoteRaw == "on"
        #else
        false
        #endif
    }

    var body: some View {
        Group {
            if showsNote {
                WholeNoteRingView(side: side)
            } else {
                TimelineView(.animation) { timeline in
                    let shape = LoadingRing.transform(on: timeline.date, side: side)
                    GlassRing(band: side * Design.Shared.loadingRingBand)
                        .frame(width: side, height: side)
                        .transformEffect(CGAffineTransform(a: shape.a, b: shape.b, c: shape.c, d: shape.d, tx: shape.tx, ty: shape.ty))
                }
            }
        }
        .frame(width: side, height: side)
        .accessibilityLabel("Loading")
    }
}

struct WholeNoteRingView: View {
    let side: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let ring = NoteMorph.ring(band: Design.Shared.loadingRingBand * 2)
    private static let note = NoteMorph.wholeNote()

    var body: some View {
        TimelineView(.animation) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            let pose = LoadingRing.pose(at: time)
            let shape = reduceMotion
                ? LoadingRing.transform(LoadingRing.Pose(spin: pose.spin, tip: 0, turn: 0), side: side)
                : LoadingRing.transform(pose, side: side)
            let outline = reduceMotion ? Self.ring : NoteMorph.outline(at: time, from: Self.ring, to: Self.note)
            GlassOutline(outline: outline)
                .frame(width: side, height: side)
                .transformEffect(CGAffineTransform(a: shape.a, b: shape.b, c: shape.c, d: shape.d, tx: shape.tx, ty: shape.ty))
        }
    }
}

private struct GlassOutline: View {
    let outline: NoteMorph.Outline

    private var light: AngularGradient {
        AngularGradient(
            gradient: Gradient(stops: LoadingRing.glass.map { Gradient.Stop(color: .white.opacity($0.opacity), location: $0.at) }),
            center: .center,
            angle: .zero
        )
    }

    var body: some View {
        let band = OutlineBand(outline: outline)
        ZStack {
            Color.clear
                .glassEffect(.clear, in: band)
            band.fill(light)
            OutlineEdge(points: outline.outer)
                .stroke(.white.opacity(LoadingRing.outerRim), lineWidth: Design.Shared.loadingRingRim)
            OutlineEdge(points: outline.inner)
                .stroke(.white.opacity(LoadingRing.innerRim), lineWidth: Design.Shared.loadingRingRim)
        }
    }
}

private struct OutlineBand: Shape {
    let outline: NoteMorph.Outline

    func path(in rect: CGRect) -> Path {
        var path = OutlineEdge(points: outline.outer).path(in: rect)
        path.addPath(OutlineEdge(points: outline.inner.reversed()).path(in: rect))
        return path
    }
}

private struct OutlineEdge: Shape {
    let points: [NoteMorph.Point]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let placed = points.map { CGPoint(x: rect.midX + $0.x * rect.width / 2, y: rect.midY + $0.y * rect.height / 2) }
        guard let first = placed.first else { return path }
        path.move(to: first)
        for point in placed.dropFirst() { path.addLine(to: point) }
        path.closeSubpath()
        return path
    }
}

private struct GlassRing: View {
    let band: CGFloat

    private var light: AngularGradient {
        AngularGradient(
            gradient: Gradient(stops: LoadingRing.glass.map { Gradient.Stop(color: .white.opacity($0.opacity), location: $0.at) }),
            center: .center,
            angle: .zero
        )
    }

    var body: some View {
        ZStack {
            Color.clear
                .glassEffect(.clear, in: GlassBand(band: band))
            Circle()
                .inset(by: band / 2)
                .stroke(light, lineWidth: band)
            Circle()
                .strokeBorder(.white.opacity(LoadingRing.outerRim), lineWidth: Design.Shared.loadingRingRim)
            Circle()
                .inset(by: band)
                .stroke(.white.opacity(LoadingRing.innerRim), lineWidth: Design.Shared.loadingRingRim)
        }
    }
}

private struct GlassBand: Shape {
    let band: CGFloat

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outer = min(rect.width, rect.height) / 2
        var path = Path()
        path.addArc(center: center, radius: outer, startAngle: .zero, endAngle: .degrees(360), clockwise: false)
        path.closeSubpath()
        path.addArc(center: center, radius: max(0, outer - band), startAngle: .zero, endAngle: .degrees(360), clockwise: true)
        path.closeSubpath()
        return path
    }
}

private struct SongLoadingMark: ViewModifier {
    @ObservedObject private var loading = SongLoading.shared
    let match: SongLoading.Match

    init(_ match: SongLoading.Match) {
        self.match = match
    }

    func body(content: Content) -> some View {
        let shows = loading.shows(match)
        content
            .overlay {
                if shows {
                    GeometryReader { box in
                        let side = min(min(box.size.width, box.size.height) * Design.Shared.loadingRingShare, Design.Shared.loadingRingLargest)
                        LoadingRingView(side: side)
                            .countsAsLoadingRing(match == .anySong ? .bar : .row)
                            .frame(width: box.size.width, height: box.size.height)
                    }
                    .allowsHitTesting(false)
                    .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: shows)
    }
}

private struct SongLoadingInPlace: ViewModifier {
    @ObservedObject private var loading = SongLoading.shared
    let id: String
    let shows: Bool

    func body(content: Content) -> some View {
        if shows, loading.shows(.id(id)) {
            LoadingRingView()
                .countsAsLoadingRing()
        } else {
            content
        }
    }
}

private struct LoadingRingCount: ViewModifier {
    @ObservedObject private var loading = SongLoading.shared
    @State private var id = SongLoading.shared.nextClaim()
    let place: RingClaims.Place

    func body(content: Content) -> some View {
        Group {
            if loading.claims.shows(id) {
                content
            } else {
                Color.clear
            }
        }
        .onAppear { loading.claim(id, at: place) }
        .onDisappear { loading.release(id) }
    }
}

extension View {
    func countsAsLoadingRing(_ place: RingClaims.Place = .row) -> some View {
        modifier(LoadingRingCount(place: place))
    }

    func songLoadingInPlace(_ id: String, shows: Bool = true) -> some View {
        modifier(SongLoadingInPlace(id: id, shows: shows))
    }

    func songLoading(_ id: String?) -> some View {
        modifier(SongLoadingMark(.id(id)))
    }

    func songLoading(title: String, artist: String) -> some View {
        modifier(SongLoadingMark(.song(title: title, artist: artist)))
    }

    func songLoadingOfTappedSong() -> some View {
        modifier(SongLoadingMark(.anySong))
    }
}
