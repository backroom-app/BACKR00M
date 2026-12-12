import SwiftUI

struct HandCancel: View {
    @State private var failed = false

    var body: some View {
        Text(failed ? "Failed" : "")
            .task {
                do { try await Task.sleep(for: .seconds(1)) } catch {
                    if error is CancellationError { return }
                    failed = true
                }
            }
    }
}
