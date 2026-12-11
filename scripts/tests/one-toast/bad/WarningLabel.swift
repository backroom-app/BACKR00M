import SwiftUI

struct WarningLabel: View {
    let lastError: String?
    let failed: Bool

    var body: some View {
        Section {
            if let message = lastError ?? (failed ? "Failed" : nil), !failed {
                Label(message, icon: "exclamationmark.triangle")
                    .foregroundStyle(Color.orange)
            }
        }
    }
}
