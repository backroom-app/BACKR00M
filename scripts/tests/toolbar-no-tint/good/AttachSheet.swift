import SwiftUI

struct AttachSheet: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            Form {
                Button("Paste from Clipboard") {}
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .tint(.white)
    }
}

struct OffsetButton: View {
    var body: some View {
        Button {
        } label: {
            Image(systemName: "timer").foregroundStyle(.white)
        }
    }
}

struct OffsetPopoverView: View {
    var body: some View {
        Text("0.0").foregroundStyle(.white)
    }
}
