import SwiftUI
import UIKit

struct PushedPage: ViewModifier {
    func body(content: Content) -> some View {
        content.toolbar(.hidden, for: .tabBar)
    }

    @MainActor static func prepare(_ host: UIViewController) {
        host.hidesBottomBarWhenPushed = true
    }
}

struct PageLink<Destination: View, Label: View>: View {
    private let destination: Destination
    private let label: Label

    init(@ViewBuilder destination: () -> Destination, @ViewBuilder label: () -> Label) {
        self.destination = destination()
        self.label = label()
    }

    var body: some View {
        NavigationLink {
            destination.modifier(PushedPage())
        } label: {
            label
        }
    }
}

extension PageLink where Label == Text {
    init(_ title: String, @ViewBuilder destination: () -> Destination) {
        self.init(destination: destination) { Text(title) }
    }
}

extension View {
    func steadyBottom(_ room: CGFloat) -> some View {
        contentMargins(.bottom, room, for: .scrollContent)
            .ignoresSafeArea(.container, edges: .bottom)
    }

    func pageDestination<Page: View>(isPresented: Binding<Bool>, @ViewBuilder destination: @escaping () -> Page) -> some View {
        navigationDestination(isPresented: isPresented) { destination().modifier(PushedPage()) }
    }

    func pageDestination<Item: Hashable, Page: View>(item: Binding<Item?>, @ViewBuilder destination: @escaping (Item) -> Page) -> some View {
        navigationDestination(item: item) { destination($0).modifier(PushedPage()) }
    }

    func pageDestination<Value: Hashable, Page: View>(for value: Value.Type, @ViewBuilder destination: @escaping (Value) -> Page) -> some View {
        navigationDestination(for: value) { destination($0).modifier(PushedPage()) }
    }
}
