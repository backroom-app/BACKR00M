import SwiftUI

extension View {
    @ViewBuilder
    func logsTileTap(_ title: String) -> some View {
        #if DEBUG
        simultaneousGesture(TapGesture().onEnded { AlbumDrawClock.tileTapped(); TouchLog.log("album tile tapped \(title)") })
        #else
        self
        #endif
    }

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
