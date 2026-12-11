import SwiftUI

/// Which Stats page is showing: Liquid Glass dots resting just above the music
/// bar (owner), following it down into the tab bar and back up.
struct StatsPageDots: View {
    let count: Int
    let index: Int
    let swipe: PageSwipeState
    @ObservedObject private var bar = MiniBarFrame.shared
    @ObservedObject private var transition = PopupTransitionProgress.shared
    @ObservedObject private var router = AppRouter.shared
    @State private var held: BottomStack.Lane?

    private var shade: CGFloat {
        PageDotsPlacement.shade(openProgress: transition.progress, popupOpen: router.isPopupOpen)
    }

    var body: some View {
        let shade = shade
        GeometryReader { geo in
            let origin = geo.frame(in: .global).origin
            let lane = PageDotsPlacement.lane(live: bar.lane, held: held, shade: shade)
            let center = PageDotsPlacement.center(container: geo.frame(in: .global), lane: lane)
            let pill = PageDotsPlacement.pillSize(count: count)
            let active = PageDotsPlacement.activeDot(page: index, dragX: swipe.drag.dragX,
                                                     pageWidth: swipe.drag.pageWidth, count: count)
            dotRow(.white.opacity(0.35))
                .overlay(alignment: .leading) {
                    Circle()
                        .fill(.white.opacity(0.95))
                        .frame(width: Design.Stats.pageDotSize, height: Design.Stats.pageDotSize)
                        .offset(x: active * (Design.Stats.pageDotSize + Design.Stats.pageDotGap))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .mask { dotRow(.black) }
                }
            .frame(width: pill.width, height: pill.height)
            .glassEffect(.regular, in: Capsule())
            .position(center)
            #if DEBUG
            .task(id: center.y) {
                TouchLog.log("stats dots anchorY=\(Int(center.y)) bar=\(bar.frame) originY=\(Int(origin.y)) h=\(Int(geo.size.height)) barView=\(bar.bar.map { "win=\($0.window != nil) hidden=\($0.isHidden) alpha=\($0.alpha)" } ?? "nil")")
            }
            #endif
        }
        .ignoresSafeArea()
        .opacity(shade)
        .animation(.easeOut(duration: 0.2), value: router.isPopupOpen)
        .allowsHitTesting(false)
        .onChange(of: bar.lane, initial: true) { _, lane in
            if self.shade == 1 { held = lane }
        }
        .accessibilityElement()
        .accessibilityLabel("Page \(index + 1) of \(count)")
    }

    private func dotRow(_ fill: Color) -> some View {
        HStack(spacing: Design.Stats.pageDotGap) {
            ForEach(0..<count, id: \.self) { _ in
                Circle()
                    .fill(fill)
                    .frame(width: Design.Stats.pageDotSize, height: Design.Stats.pageDotSize)
            }
        }
    }
}
