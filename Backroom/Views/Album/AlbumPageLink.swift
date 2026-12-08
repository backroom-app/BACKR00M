import SwiftUI

struct AlbumPageCloser {
    let close: @MainActor () -> Void
    var follow: (@MainActor (CGSize) -> Void)?
    var release: (@MainActor (Bool) -> Void)?
}

extension EnvironmentValues {
    @Entry var albumPageNavigator: AlbumPageNavigator?
    @Entry var albumPageCloser: AlbumPageCloser?
    @Entry var albumPageActivity: AlbumPageActivity?
    @Entry var albumOpensWithZoom = false
    @Entry var albumBuiltBeforeOpen = false
}

@propertyWrapper
struct AlbumPageDismiss: DynamicProperty {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.albumPageCloser) private var closer

    var wrappedValue: AlbumPageDismissAction { AlbumPageDismissAction(dismiss: dismiss, closer: closer) }
}

struct AlbumPageDismissAction {
    let dismiss: DismissAction
    let closer: AlbumPageCloser?

    @MainActor func callAsFunction() {
        if let closer { closer.close() } else { dismiss() }
    }

    var follows: Bool { closer?.follow != nil }

    @MainActor func follow(_ moved: CGSize) { closer?.follow?(moved) }

    @MainActor func release(closes: Bool) { closer?.release?(closes) }
}

struct AlbumPageLink<Destination: View, Label: View>: View {
    @ViewBuilder let destination: () -> Destination
    @ViewBuilder let label: () -> Label
    @Environment(\.albumPageNavigator) private var navigator

    var body: some View {
        if let navigator {
            Button { navigator.push(destination()) } label: { label() }
        } else {
            NavigationLink(destination: destination, label: label)
        }
    }
}

struct AlbumPageDestination<Item: Hashable, Page: View>: ViewModifier {
    @Binding var item: Item?
    let page: (Item) -> Page
    @Environment(\.albumPageNavigator) private var navigator

    func body(content: Content) -> some View {
        if let navigator {
            content.onChange(of: item) { _, next in
                guard let next else { return }
                item = nil
                navigator.push(page(next))
            }
        } else {
            content.navigationDestination(item: $item, destination: page)
        }
    }
}
