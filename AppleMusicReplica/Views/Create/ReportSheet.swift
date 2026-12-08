import SwiftUI

/// Reason picker for reporting a Create track (App Store 1.2).
struct ReportSheet: View {
    let track: CreateService.Track
    @Environment(\.dismiss) private var dismiss
    @State private var category = "Copyright"
    @State private var details = ""
    @State private var sending = false
    @State private var error: String?

    private static let categories = ["Copyright", "Explicit", "Harassment", "Other"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Why are you reporting \"\(track.title)\"?") {
                    Picker("Reason", selection: $category) {
                        ForEach(Self.categories, id: \.self, content: Text.init)
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }
                Section("Details (optional)") {
                    TextField("Tell us more", text: $details, axis: .vertical).lineLimit(3...6)
                }
                if let error { Section { Text(error).foregroundStyle(.red) } }
            }
            .listBoxGap()
            .navigationTitle("Report")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Send") { Task { await send() } }.disabled(sending)
                }
            }
        }
        .tint(nil)
        .sheetHeights([.medium, .large])
    }

    private func send() async {
        sending = true
        defer { sending = false }
        let text = details.trimmingCharacters(in: .whitespacesAndNewlines)
        do {
            try await CreateService.shared.report(trackID: track.id,
                                                  reason: text.isEmpty ? category : "\(category): \(text)")
            dismiss()
        } catch { self.error = error.localizedDescription }
    }
}
