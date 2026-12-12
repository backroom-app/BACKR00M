import SwiftUI

struct RawDescription: View {
    @State private var message: String?

    var body: some View {
        Text(message ?? "")
            .task {
                do { try await Task.sleep(for: .seconds(1)) } catch { message = error.localizedDescription }
            }
    }
}
