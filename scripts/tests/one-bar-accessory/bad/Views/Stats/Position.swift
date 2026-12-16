import SwiftUI

struct Position: View {
    @ObservedObject private var bar = MiniBarFrame.shared

    var body: some View {
        GeometryReader { geo in
            let lane = bar.lane
            Capsule()
                .position(x: ((lane?.minX ?? 0) + (lane?.maxX ?? 0)) / 2, y: lane?.maxY ?? 0)
        }
    }
}
