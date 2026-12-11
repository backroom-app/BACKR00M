import SwiftUI

/// Which Stats page is showing: Liquid Glass dots resting just above the music
/// bar (owner), following it down into the tab bar and back up.
struct StatsPageDots: View {
    let count: Int
    let index: Int
    let swipe: PageSwipeState
    @ObservedObject private var bar = MiniBarFrame.shared
    @ObservedObject private var floating = FloatingButtonFrame.shared

    var body: some View {
        GeometryReader { geo in
            let origin = geo.frame(in: .global).origin
            let button = PageDotsPlacement.dotsButton(measured: floating.frame, morph: floating.morph, lane: bar.lane)
            let spot = PageDotsPlacement.spot(container: geo.frame(in: .global), lane: bar.lane, button: button)
            let anchorY = spot.center.y
            let pill = PageDotsPlacement.pillSize(count: count)
            let box = PageDotsPlacement.turnedBounds(pill, degrees: spot.degrees)
            let active = PageDotsPlacement.activeDot(page: index, dragX: swipe.drag.dragX,
                                                     pageWidth: swipe.drag.pageWidth, count: count)
            HStack(spacing: Design.Stats.pageDotGap) {
                ForEach(0..<count, id: \.self) { i in
                    Circle()
                        .fill(.white.opacity(0.35 * PageDotsPlacement.dotShade(i, active: active)))
                        .frame(width: Design.Stats.pageDotSize, height: Design.Stats.pageDotSize)
                }
            }
            .overlay(alignment: .leading) {
                Circle()
                    .fill(.white.opacity(0.95))
                    .frame(width: Design.Stats.pageDotSize, height: Design.Stats.pageDotSize)
                    .offset(x: active * (Design.Stats.pageDotSize + Design.Stats.pageDotGap))
            }
            .frame(width: pill.width, height: pill.height)
            .rotationEffect(.degrees(spot.degrees))
            .frame(width: box.width, height: box.height)
            .glassEffect(.regular, in: TurnedPill(pill: pill, degrees: spot.degrees))
            .position(spot.center)
            #if DEBUG
            .task(id: anchorY) {
                TouchLog.log("stats dots anchorY=\(Int(anchorY)) bar=\(bar.frame) originY=\(Int(origin.y)) h=\(Int(geo.size.height)) barView=\(bar.bar.map { "win=\($0.window != nil) hidden=\($0.isHidden) alpha=\($0.alpha)" } ?? "nil")")
            }
            #endif
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .onAppear { floating.setDotsCount(count) }
        .onChange(of: count) { floating.setDotsCount(count) }
        .onDisappear { floating.setDotsCount(nil) }
        .accessibilityElement()
        .accessibilityLabel("Page \(index + 1) of \(count)")
    }
}

private struct TurnedPill: Shape {
    let pill: CGSize
    let degrees: CGFloat

    func path(in rect: CGRect) -> Path {
        Path(PageDotsPlacement.glassPath(pill, degrees: degrees, in: rect))
    }
}
