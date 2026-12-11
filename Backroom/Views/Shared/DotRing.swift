import Foundation

enum DotRing {
    struct Dot: Equatable {
        let x: Double
        let y: Double
        let size: Double
        let opacity: Double
    }

    static let count = 10
    static let spinPeriod = 1.5
    static let turnPeriod = 3.6
    static let tiltPeriod = 2.7
    static let tiltMiddle = 0.95
    static let tiltSwing = 0.45
    static let camera = 4.0
    static let smallest = 0.5
    static let faintest = 0.3

    static func dots(at time: Double) -> [Dot] {
        let spin = 2 * Double.pi * time / spinPeriod
        let turn = 2 * Double.pi * time / turnPeriod
        let tilt = tiltMiddle + tiltSwing * sin(2 * Double.pi * time / tiltPeriod)
        let deepest = sin(tiltMiddle + tiltSwing)
        return (0..<count).map { index in
            let angle = 2 * Double.pi * Double(index) / Double(count) + spin
            let flatX = cos(angle)
            let flatY = sin(angle) * cos(tilt)
            let depth = sin(angle) * sin(tilt)
            let near = (depth / deepest + 1) / 2
            let scale = (camera - deepest) / (camera - depth)
            return Dot(x: (flatX * cos(turn) - flatY * sin(turn)) * scale,
                       y: (flatX * sin(turn) + flatY * cos(turn)) * scale,
                       size: smallest + (1 - smallest) * near,
                       opacity: faintest + (1 - faintest) * near)
        }
    }
}

#if canImport(SwiftUI)
import SwiftUI

struct DotRingLoader: View {
    var side: CGFloat = Design.Shared.loadingRing

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let dot = Design.Shared.loadingDot * max(1, size.width / Design.Shared.loadingRing)
                let radius = (min(size.width, size.height) - dot) / 2
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let dots = DotRing.dots(at: timeline.date.timeIntervalSinceReferenceDate)
                for spot in dots.sorted(by: { $0.size < $1.size }) {
                    let side = dot * spot.size
                    let box = CGRect(x: center.x + spot.x * radius - side / 2,
                                     y: center.y - spot.y * radius - side / 2,
                                     width: side, height: side)
                    context.fill(Path(ellipseIn: box), with: .color(.white.opacity(spot.opacity)))
                }
            }
        }
        .frame(width: side, height: side)
        .accessibilityLabel("Loading")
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
                        let side = min(box.size.width, box.size.height, Design.Shared.loadingRingLargest)
                        ZStack {
                            Circle().fill(Palette.artShade)
                            DotRingLoader(side: side)
                        }
                        .frame(width: side, height: side)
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
#endif
