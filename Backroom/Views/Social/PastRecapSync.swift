import SwiftUI

struct PastRecapSync: View {
    @ObservedObject private var account = CreateService.shared

    var body: some View {
        Color.clear
            .accessibilityHidden(true)
            .task(id: account.socialUserID) { await WeeklyRecapNotifier.sync() }
    }
}
