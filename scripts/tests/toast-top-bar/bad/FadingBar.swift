import SwiftUI

struct FadingBar: View {
    @State private var hidden = false

    var body: some View {
        ScrollView { Text("Rows") }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Text("Title").opacity(hidden ? 0 : 1)
                }
            }
    }
}
