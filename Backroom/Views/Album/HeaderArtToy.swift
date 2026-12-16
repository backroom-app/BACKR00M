import SwiftUI

struct HeaderArtToy: ViewModifier {
    let enabled: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var toy = ArtToy()
    @State private var size: CGSize = .zero
    @GestureState private var touching = false

    private var center: CGPoint { CGPoint(x: size.width / 2, y: size.height / 2) }

    func body(content: Content) -> some View {
        TimelineView(.animation(paused: toy.resting)) { timeline in
            content
                .rotationEffect(.radians(toy.angle))
                .offset(x: toy.x, y: toy.y)
                .onChange(of: timeline.date) { old, new in
                    toy.advance(new.timeIntervalSince(old))
                }
        }
        .zIndex(toy.resting ? 0 : 1)
        .contentShape(Rectangle())
        .onGeometryChange(for: CGSize.self) { $0.size } action: { size = $0 }
        .gesture(toyGesture, including: enabled && !reduceMotion ? .all : .subviews)
        .onChange(of: touching) { _, now in
            if !now, toy.held {
                toy.release(at: center, velocity: .zero, center: center, reduceMotion: reduceMotion)
            }
        }
    }

    private var toyGesture: some Gesture {
        LongPressGesture(minimumDuration: 0.15)
            .sequenced(before: DragGesture(minimumDistance: 0))
            .updating($touching) { _, state, _ in state = true }
            .onChanged { value in
                guard case .second(true, let drag?) = value else { return }
                if !toy.held { toy.hold(at: drag.startLocation, center: center) }
                toy.move(to: drag.location, center: center, reduceMotion: reduceMotion)
            }
            .onEnded { value in
                guard case .second(true, let drag?) = value else { return }
                toy.release(at: drag.location, velocity: drag.velocity, center: center, reduceMotion: reduceMotion)
            }
    }
}
