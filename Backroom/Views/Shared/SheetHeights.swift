import SwiftUI

extension View {
    func sheetHeights(_ detents: Set<PresentationDetent>) -> some View {
        let halfToFull = detents.count > 1 && detents.contains(.large)
        return presentationDetents(detents)
            .presentationDragIndicator(halfToFull ? .visible : .hidden)
    }
}

struct SheetBottomStack<Content: View, Footer: View>: View {
    var onFooterHeight: (CGFloat) -> Void = { _ in }
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer

    var body: some View {
        VStack(spacing: 0) {
            content
            footer
                .padding([.horizontal, .bottom], Design.Space.ml)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { onFooterHeight($0) }
        }
        .ignoresSafeArea(.container, edges: .bottom)
    }
}

@MainActor
enum FittedSheet {
    static func present<Content: View>(_ make: (@escaping () -> Void) -> Content) {
        guard let top = TopController.shown else { return }
        let host = FittedSheetHost(rootView: AnyView(EmptyView()))
        host.rootView = AnyView(make { [weak host] in host?.dismiss(animated: true) })
        host.sizingOptions = .preferredContentSize
        host.modalPresentationStyle = .pageSheet
        if let sheet = host.sheetPresentationController {
            sheet.prefersGrabberVisible = false
            sheet.detents = [.custom(identifier: FittedSheetHost.fitted) { [weak host] context in
                min(context.maximumDetentValue, max(1, host?.preferredContentSize.height ?? 0))
            }]
        }
        top.present(host, animated: true)
    }
}

@MainActor
enum HostedSheet {
    static func present<Content: View>(_ content: Content) {
        guard let top = TopController.shown else { return }
        let host = UIHostingController(rootView: AnyView(EmptyView()))
        host.rootView = AnyView(HostedSheetRoot(content: content) { [weak top, weak host] in
            guard let top, let host, top.presentedViewController === host else { return }
            top.dismiss(animated: false)
        })
        host.view.backgroundColor = .clear
        host.modalPresentationStyle = .overFullScreen
        top.present(host, animated: false)
    }
}

private struct HostedSheetRoot<Content: View>: View {
    let content: Content
    let close: () -> Void
    @State private var presented = true

    var body: some View {
        Color.clear
            .sheet(isPresented: $presented, onDismiss: close) { content }
    }
}

final class FittedSheetHost: UIHostingController<AnyView> {
    static let fitted = UISheetPresentationController.Detent.Identifier("fitted")

    override var preferredContentSize: CGSize {
        didSet {
            guard oldValue.height != preferredContentSize.height, let sheet = sheetPresentationController else { return }
            sheet.animateChanges { sheet.invalidateDetents() }
        }
    }
}

@MainActor
enum Haptics {
    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}
