import SwiftUI

struct Center: View {
    let container: CGRect

    var body: some View {
        let center = PageDotsPlacement.center(container: container, lane: nil)
        Capsule().offset(x: center.x, y: center.y)
    }
}
