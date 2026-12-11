import SwiftUI

struct BlankSheet: View {
    var body: some View {
        Text("Modules")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {} label: {
                        Image(icon: "questionmark.circle")
                    }
                }
            }
    }
}
