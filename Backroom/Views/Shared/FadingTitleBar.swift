import SwiftUI

extension View {
    func fadingTitleBar(_ title: String) -> some View {
        modifier(FadingTitleBar(title: title, trailing: nil as ((Bool) -> EmptyView)?))
    }

    func fadingTitleBar<Trailing: View>(_ title: String, @ViewBuilder trailing: @escaping (Bool) -> Trailing) -> some View {
        modifier(FadingTitleBar(title: title, trailing: trailing))
    }
}

private struct FadingTitleBar<Trailing: View>: ViewModifier {
    let title: String
    let trailing: ((Bool) -> Trailing)?
    @State private var hidden = false

    func body(content: Content) -> some View {
        content
            .onScrollGeometryChange(for: Bool.self) {
                $0.contentOffset.y + $0.contentInsets.top > HomeScrollFade.trigger
            } action: { _, down in
                guard down != hidden else { return }
                withAnimation(.easeOut(duration: HomeScrollFade.seconds)) { hidden = down }
            }
            .toastTopBarHidden(hidden)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    PageTitleText(text: title)
                        .opacity(hidden ? 0 : 1)
                        .accessibilityAddTraits(.isHeader)
                }
                .sharedBackgroundVisibility(.hidden)
                if let trailing {
                    ToolbarItemGroup(placement: .topBarTrailing) {
                        trailing(hidden)
                            .opacity(hidden ? 0 : 1)
                    }
                    .sharedBackgroundVisibility(hidden ? .hidden : .visible)
                }
            }
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
    }
}
