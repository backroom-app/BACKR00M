import SwiftUI

extension View {
    @ViewBuilder
    func logsTileLifecycle(_ title: String) -> some View {
        #if DEBUG
        onAppear { TouchLog.log("album tile APPEAR \(title)") }
            .onDisappear { TouchLog.log("album tile DISAPPEAR \(title)") }
        #else
        self
        #endif
    }
}
