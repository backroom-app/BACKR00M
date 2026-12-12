import SwiftUI

extension View {
    func screenMark(_ mark: ScreenMark) -> some View {
        #if DEBUG
        modifier(ScreenMarkReport(mark: mark))
        #else
        self
        #endif
    }
}

#if DEBUG
private struct ScreenMarkReport: ViewModifier {
    let mark: ScreenMark

    func body(content: Content) -> some View {
        content
            .onAppear { ScreenLaunch.appeared(mark) }
            .onDisappear { ScreenLaunch.disappeared(mark) }
            .onGeometryChange(for: CGRect.self) { proxy in
                proxy.frame(in: .global)
            } action: { frame in
                ScreenLaunch.moved(mark, to: frame)
            }
    }
}
#endif
