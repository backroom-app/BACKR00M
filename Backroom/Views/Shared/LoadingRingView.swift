import SwiftUI

struct LoadingRingView: View {
    var side: CGFloat = Design.Shared.loadingRing

    var body: some View {
        TimelineView(.animation) { timeline in
            let shape = LoadingRing.transform(on: timeline.date, side: side)
            GlassRing(band: side * Design.Shared.loadingRingBand)
                .frame(width: side, height: side)
                .transformEffect(CGAffineTransform(a: shape.a, b: shape.b, c: shape.c, d: shape.d, tx: shape.tx, ty: shape.ty))
        }
        .frame(width: side, height: side)
        .accessibilityLabel("Loading")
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
                            .countsAsLoadingRing(match != .anySong)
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

    func body(content: Content) -> some View {
        if loading.shows(.id(id)) {
            LoadingRingView()
                .countsAsLoadingRing()
        } else {
            content
        }
    }
}

private struct LoadingRingCount: ViewModifier {
    let counts: Bool

    func body(content: Content) -> some View {
        content
            .onAppear { if counts { SongLoading.shared.rowRingShown() } }
            .onDisappear { if counts { SongLoading.shared.rowRingGone() } }
    }
}

extension View {
    func countsAsLoadingRing(_ counts: Bool = true) -> some View {
        modifier(LoadingRingCount(counts: counts))
    }

    func songLoadingInPlace(_ id: String) -> some View {
        modifier(SongLoadingInPlace(id: id))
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
