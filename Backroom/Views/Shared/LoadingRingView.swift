import SwiftUI

struct LoadingRingView: View {
    var side: CGFloat = Design.Shared.loadingRing

    var body: some View {
        TimelineView(.animation) { timeline in
            let pose = LoadingRing.pose(at: timeline.date.timeIntervalSinceReferenceDate)
            GlassRing(band: side * Design.Shared.loadingRingBand)
                .rotationEffect(.radians(pose.spin))
                .rotation3DEffect(.radians(pose.tip), axis: (x: 1, y: 0, z: 0), perspective: 0)
                .rotationEffect(.radians(pose.turn))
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
                        .frame(width: box.size.width, height: box.size.height)
                    }
                    .allowsHitTesting(false)
                    .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: shows)
    }
}

extension View {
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
