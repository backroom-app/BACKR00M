import SwiftUI

struct BoldSave: View {
    var body: some View {
        NavigationStack {
            Text("Hi")
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {}
                            .fontWeight(.semibold)
                    }
                }
        }
        .tint(nil)
    }
}
