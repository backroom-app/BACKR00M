import SwiftUI

struct TintedView: View {
    var body: some View {
        Button("Remove Module") {}
            .buttonStyle(.glassPill)
            .tint(.red)
    }
}
