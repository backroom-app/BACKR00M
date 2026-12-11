import SwiftUI

struct Fading: View {
    @State private var toolbarScrolledDown = false
    var body: some View {
        NavigationStack {
            List { Text("Row") }
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        PageTitleText(text: "Stats").opacity(toolbarScrolledDown ? 0 : 1)
                    }
                }
        }
    }
}
