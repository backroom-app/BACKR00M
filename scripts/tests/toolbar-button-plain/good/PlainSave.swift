import SwiftUI

struct PlainSave: View {
    var body: some View {
        NavigationStack {
            Text("Hi")
                .font(.title)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {}
                            .disabled(true)
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        TopBarButton(icon: "ellipsis") {}
                    }
                }
        }
        .tint(nil)
    }
}
