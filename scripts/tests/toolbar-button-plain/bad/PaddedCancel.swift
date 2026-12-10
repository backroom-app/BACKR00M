import SwiftUI

struct PaddedCancel: View {
    var body: some View {
        NavigationStack {
            Text("Hi")
                .toolbar {
                    ToolbarItemGroup(placement: .cancellationAction) {
                        Button("Cancel") {}
                            .padding(.horizontal, 6)
                    }
                }
        }
        .tint(nil)
    }
}
