import SwiftUI
import UIKit

@MainActor
final class PageNavigator {
    fileprivate weak var controller: UINavigationController?
    private var sources: [String: WeakSource] = [:]

    private final class WeakSource {
        weak var view: UIView?
        init(_ view: UIView) { self.view = view }
    }

    func push<Page: View>(_ page: Page) {
        push(page, zoomSource: nil)
    }

    func openAlbum(_ album: LocalAlbum, from source: String) {
        TouchLog.log("album push during transition=\(controller?.transitionCoordinator != nil)")
        let title = album.title
        let page = LocalAlbumView(album: album)
            .onAppear { LaunchProbe.signposter.emitEvent("album push started") }
            .onAppear { TouchLog.log("album page APPEAR \(title)") }
            .onDisappear { TouchLog.log("album page DISAPPEAR \(title)") }
        push(page, zoomSource: source)
    }

    fileprivate func register(_ view: UIView, as source: String) {
        if sources[source]?.view !== view { sources[source] = WeakSource(view) }
    }

    fileprivate func context<Content: View>(_ content: Content, closer: PageCloser?) -> AnyView {
        AnyView(content
            .tint(nil)
            .environment(\.pageNavigator, self)
            .environment(\.pageCloser, closer))
    }

    private func push<Page: View>(_ page: Page, zoomSource: String?) {
        guard let controller else { return }
        let host = UIHostingController<AnyView>(rootView: AnyView(EmptyView()))
        host.rootView = context(page, closer: PageCloser { [weak self, weak host] in
            guard let self, let host else { return }
            self.close(host)
        })
        if let zoomSource {
            host.preferredTransition = .zoom { [weak self] _ in self?.sources[zoomSource]?.view }
        }
        controller.pushViewController(host, animated: true)
    }

    private func close(_ page: UIViewController) {
        guard let controller, let index = controller.viewControllers.firstIndex(of: page), index > 0 else { return }
        controller.popToViewController(controller.viewControllers[index - 1], animated: true)
    }
}

struct PageCloser {
    let close: @MainActor () -> Void
}

extension EnvironmentValues {
    @Entry var pageNavigator: PageNavigator?
    @Entry var pageCloser: PageCloser?
}

struct PageStack<Root: View>: UIViewControllerRepresentable {
    let root: Root

    init(@ViewBuilder root: () -> Root) {
        self.root = root()
    }

    func makeCoordinator() -> PageNavigator { PageNavigator() }

    func makeUIViewController(context: Context) -> UINavigationController {
        let host = UIHostingController<AnyView>(rootView: context.coordinator.context(root, closer: nil))
        let nav = UINavigationController(rootViewController: host)
        nav.navigationBar.prefersLargeTitles = true
        context.coordinator.controller = nav
        return nav
    }

    func updateUIViewController(_ nav: UINavigationController, context: Context) {
        (nav.viewControllers.first as? UIHostingController<AnyView>)?.rootView = context.coordinator.context(root, closer: nil)
    }
}

@propertyWrapper
struct PageDismiss: DynamicProperty {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.pageCloser) private var closer

    var wrappedValue: PageDismissAction { PageDismissAction(dismiss: dismiss, closer: closer) }
}

struct PageDismissAction {
    let dismiss: DismissAction
    let closer: PageCloser?

    @MainActor func callAsFunction() {
        if let closer { closer.close() } else { dismiss() }
    }
}

struct PushLink<Destination: View, Label: View>: View {
    private let destination: () -> Destination
    private let label: () -> Label
    private let listRow: Bool
    @Environment(\.pageNavigator) private var navigator

    init(listRow: Bool = false,
         @ViewBuilder destination: @escaping () -> Destination,
         @ViewBuilder label: @escaping () -> Label) {
        self.listRow = listRow
        self.destination = destination
        self.label = label
    }

    var body: some View {
        if let navigator {
            Button { navigator.push(destination()) } label: {
                if listRow {
                    HStack(spacing: 8) {
                        label()
                        RowChevron()
                    }
                } else {
                    label()
                }
            }
        } else {
            NavigationLink(destination: destination, label: label)
        }
    }
}

struct AlbumZoomLink<Label: View>: View {
    let album: LocalAlbum
    let grid: String
    @ViewBuilder let label: () -> Label
    @Environment(\.pageNavigator) private var navigator

    var body: some View {
        let source = "\(grid):\(album.id)"
        if let navigator {
            Button { navigator.openAlbum(album, from: source) } label: {
                label().background(PageZoomSource(source: source, navigator: navigator))
            }
            .buttonStyle(.plain)
        } else {
            NavigationLink { LocalAlbumView(album: album) } label: { label() }
                .buttonStyle(.plain)
        }
    }
}

private struct PageZoomSource: UIViewRepresentable {
    let source: String
    let navigator: PageNavigator

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        return view
    }

    func updateUIView(_ view: UIView, context: Context) {
        navigator.register(view, as: source)
    }
}

extension View {
    func pushDestination<Item: Hashable, Page: View>(
        item: Binding<Item?>,
        @ViewBuilder page: @escaping (Item) -> Page
    ) -> some View {
        modifier(PushDestination(item: item, page: page))
    }
}

private struct PushDestination<Item: Hashable, Page: View>: ViewModifier {
    @Binding var item: Item?
    let page: (Item) -> Page
    @Environment(\.pageNavigator) private var navigator

    func body(content: Content) -> some View {
        if let navigator {
            content.onChange(of: item, initial: true) { _, next in
                guard let next else { return }
                item = nil
                navigator.push(page(next))
            }
        } else {
            content.navigationDestination(item: $item, destination: page)
        }
    }
}
