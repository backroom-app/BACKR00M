import SwiftUI

final class MiniBarFrame: ObservableObject {
    static let shared = MiniBarFrame()
    @Published private(set) var lane: BottomStack.Lane?

    func place(_ view: UIView) {
        view.frame = CGRect(x: lane?.minX ?? 0, y: 0, width: 10, height: 10)
        _ = MiniBarFrame.shared.lane.map { $0.maxX }
    }
}
