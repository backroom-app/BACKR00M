import SwiftUI

struct Width: View {
    var body: some View {
        let lane = MiniBarFrame.shared.lane
        Button("New Drop") {}
            .frame(width: (lane?.maxX ?? 0) - (lane?.minX ?? 0))
    }
}
