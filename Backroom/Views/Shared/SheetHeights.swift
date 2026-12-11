import SwiftUI

enum SheetFit {
    enum Heights: Equatable {
        case measuring
        case fits(CGFloat)
        case grows

        var showsDragBar: Bool { self == .grows }
    }

    static func need(own: CGFloat, room: CGFloat, overflow: CGFloat?) -> CGFloat? {
        if let overflow { return own + overflow }
        return abs(own - room) > 1 ? own : nil
    }

    static func overflow(content: CGSize, insets: CGFloat, container: CGSize) -> CGFloat? {
        guard content.height > 0, content.width <= container.width + 1 else { return nil }
        return content.height + insets - container.height
    }

    static func heights(after old: Heights, need: CGFloat?, full: CGFloat) -> Heights {
        guard let need, need > 0, full > 0 else { return old }
        if need > full + 1 { return .grows }
        if case .fits(let shown) = old, abs(shown - need) < 1 { return old }
        return .fits(min(need.rounded(.up), full))
    }
}

extension View {
    func fittedSheetHeights(_ fitted: Bool = true) -> some View {
        modifier(FittedSheetHeights(fitted: fitted, measured: nil))
    }

    func fittedSheetHeights(content: CGFloat?) -> some View {
        modifier(FittedSheetHeights(fitted: true, measured: content))
    }

    func panelSheetHeights() -> some View {
        presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
            .presentationBackgroundInteraction(.enabled(upThrough: .medium))
            .presentationContentInteraction(.resizes)
    }
}

private struct FittedSheetHeights: ViewModifier {
    let fitted: Bool
    let measured: CGFloat?
    @State private var own: CGFloat = 0
    @State private var room: CGFloat = 0
    @State private var overflow: CGFloat?
    @State private var heights = SheetFit.Heights.measuring

    func body(content: Content) -> some View {
        if fitted {
            content
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { own = $0; refit() }
                .onScrollGeometryChange(for: CGFloat?.self) { geometry in
                    SheetFit.overflow(content: geometry.contentSize,
                                      insets: geometry.contentInsets.top + geometry.contentInsets.bottom,
                                      container: geometry.containerSize)
                } action: { _, over in
                    guard let over else { return }
                    overflow = over
                    refit()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { room = $0; refit() }
                .onChange(of: measured) { refit() }
                .presentationDetents(detents)
                .presentationDragIndicator(heights.showsDragBar ? .visible : .hidden)
                .presentationContentInteraction(.resizes)
        } else {
            content
        }
    }

    private var detents: Set<PresentationDetent> {
        switch heights {
        case .measuring: [.medium, .large]
        case .fits(let height): [.height(height)]
        case .grows: [.medium, .large]
        }
    }

    private func refit() {
        let need = measured ?? SheetFit.need(own: own, room: room, overflow: overflow)
        heights = SheetFit.heights(after: heights, need: need, full: Self.full)
    }

    private static var full: CGFloat {
        guard let window = UIApplication.shared.appKeyWindow else { return 0 }
        return window.bounds.height - window.safeAreaInsets.top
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
