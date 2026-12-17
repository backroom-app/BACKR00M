import SwiftUI

extension View {
    func swipeDeckCard(onDecide: @escaping (Bool) -> Void) -> some View {
        modifier(SwipeDeckCard(onDecide: onDecide))
    }
}

struct SwipeDeckCard: ViewModifier {
    let onDecide: (Bool) -> Void
    @State private var drag = PageSwipeDrag()
    @State private var offset: CGSize = .zero
    @State private var fall: CGFloat = 0
    @State private var leaving = false
    private let tilt: Double = 12

    func body(content: Content) -> some View {
        GeometryReader { geo in
            content
                .overlay(alignment: .topLeading) { badge }
                .rotationEffect(.degrees(Double(offset.width / max(geo.size.width, 1)) * tilt), anchor: .bottom)
                .offset(offset)
                .pageSwipe(pageCount: 3, onVertical: { dy, vy in
                    guard !leaving else { return }
                    offset.height = dy
                    fall = vy
                }, onChanged: { dx in
                    guard !leaving else { return }
                    if !drag.dragging { PageSwipeHaptic.prepare() }
                    offset.width = dx
                    drag.pageWidth = geo.size.width
                    if drag.changed(CardSwipe.sideways(dx, offset.height), index: 1, count: 3) { PageSwipeHaptic.tick() }
                }, onEnded: { velocity in
                    guard !leaving else { return }
                    let landing = drag.ended(velocity: CardSwipe.sideways(velocity, fall), index: 1, count: 3)
                    fall = 0
                    if landing.haptic { PageSwipeHaptic.tick() }
                    land(target: landing.target, width: geo.size.width)
                })
        }
        .aspectRatio(0.72, contentMode: .fit)
    }

    @ViewBuilder private var badge: some View {
        let lean = leaving ? offset.width : drag.dragX
        if lean != 0 {
            Text(lean > 0 ? "Keep" : "Archive")
                .font(.title3.weight(.bold))
                .padding(.horizontal, Design.Space.l)
                .padding(.vertical, Design.Space.xs)
                .overlay(Capsule().stroke(.white, lineWidth: 2.5))
                .rotationEffect(.degrees(lean > 0 ? -12 : 12))
                .padding(Design.Space.xxxl)
                .frame(maxWidth: .infinity, alignment: lean > 0 ? .leading : .trailing)
                .opacity(min(1, abs(lean) / (drag.pageWidth * PageSwipeLanding.armShare)))
        }
    }

    private func land(target: Int, width: CGFloat) {
        guard target != 1 else {
            withAnimation(.spring(PageSwipeLanding.settleSpring)) { offset = .zero }
            drag = PageSwipeDrag()
            return
        }
        let keep = target == 0
        leaving = true
        withAnimation(.spring(PageSwipeLanding.slideSpring)) {
            offset.width = (keep ? 1 : -1) * width * 1.6
        } completion: {
            onDecide(keep)
        }
    }
}
