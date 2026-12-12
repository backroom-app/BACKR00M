import SwiftUI

struct NoticeText: View {
    @State private var message: String?

    var body: some View {
        Text(message ?? "")
            .task {
                do { try await Task.sleep(for: .seconds(1)) } catch {
                    if error.isCancellation { return }
                    message = ErrorNotice.text(error) { "Couldn't load: \($0)" }
                }
            }
    }
}
