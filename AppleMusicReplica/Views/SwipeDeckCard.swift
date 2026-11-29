import SwiftUI

extension View {
    func swipeDeckCard(onDecide: @escaping (Bool) -> Void) -> some View {
        modifier(SwipeDeckCard(onDecide: onDecide))
    }
}

struct SwipeDeckCard: ViewModifier {
    let onDecide: (Bool) -> Void
    @State private var drag = PageSwipeDrag()
    @State private var offset: CGFloat = 0
    @State private var leaving = false
    private let tilt: Double = 12
    private let armImpact = UIImpactFeedbackGenerator(style: .rigid)

    func body(content: Content) -> some View {
        GeometryReader { geo in
            content
                .overlay(alignment: .topLeading) { badge }
                .rotationEffect(.degrees(Double(offset / max(geo.size.width, 1)) * tilt), anchor: .bottom)
                .offset(x: offset)
                .pageSwipe(pageCount: 3, onChanged: { dx in
                    guard !leaving else { return }
                    drag.pageWidth = geo.size.width
                    if drag.changed(dx, index: 1, count: 3) { armImpact.impactOccurred() }
                    offset = drag.dragX
                }, onEnded: { velocity in
                    guard !leaving else { return }
                    let landing = drag.ended(velocity: velocity, index: 1, count: 3)
                    if landing.haptic { armImpact.impactOccurred() }
                    land(target: landing.target, width: geo.size.width)
                })
        }
        .aspectRatio(0.72, contentMode: .fit)
    }

    @ViewBuilder private var badge: some View {
        if offset != 0 {
            Text(offset > 0 ? "Keep" : "Archive")
                .font(.title3.weight(.bold))
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .overlay(Capsule().stroke(.white, lineWidth: 2.5))
                .rotationEffect(.degrees(offset > 0 ? -12 : 12))
                .padding(24)
                .frame(maxWidth: .infinity, alignment: offset > 0 ? .leading : .trailing)
                .opacity(min(1, abs(offset) / (drag.pageWidth * PageSwipeLanding.armShare)))
        }
    }

    private func land(target: Int, width: CGFloat) {
        guard target != 1 else {
            withAnimation(.spring(PageSwipeLanding.settleSpring)) { offset = 0 }
            drag = PageSwipeDrag()
            return
        }
        let keep = target == 0
        leaving = true
        withAnimation(.spring(PageSwipeLanding.slideSpring)) {
            offset = (keep ? 1 : -1) * width * 1.6
        } completion: {
            onDecide(keep)
        }
    }
}
