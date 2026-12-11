import SwiftUI

struct HiddenRow: View {
    let hidden: Bool

    var body: some View {
        Text("Not in a top bar").opacity(hidden ? 0 : 1)
    }
}
