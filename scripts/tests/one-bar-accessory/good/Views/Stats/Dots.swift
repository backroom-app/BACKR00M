import SwiftUI

struct Dots: View {
    @ObservedObject private var bar = MiniBarFrame.shared

    var body: some View {
        Color.clear
            .barAccessory {
                Capsule().frame(width: 40, height: 20)
            }
    }
}
