import SwiftUI

extension View {
    func fittedSheetHeights(_ fitted: Bool = true, place: String = #fileID, line: Int = #line) -> some View {
        modifier(FittedSheetHeights(fitted: fitted, measured: nil, place: "\(place):\(line)"))
    }

    func fittedSheetHeights(content: CGFloat?, place: String = #fileID, line: Int = #line) -> some View {
        modifier(FittedSheetHeights(fitted: true, measured: content, place: "\(place):\(line)"))
    }

    func panelSheetHeights() -> some View {
        presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
            .presentationBackgroundInteraction(.enabled(upThrough: .medium))
            .presentationContentInteraction(.resizes)
            .coversBars()
    }
}

@MainActor
private enum SheetMemory {
    private static let key = "sheetHeights"
    private static let most = 200
    private static var saved: [String: Double] = (FileDefaults.shared.dictionary(forKey: key) ?? [:]).compactMapValues { ($0 as? NSNumber)?.doubleValue }

    static func settled(_ place: String) -> SheetFit.Heights? {
        guard let height = saved[place] else { return nil }
        return height < 0 ? .grows : .fits(CGFloat(height))
    }

    static func remember(_ heights: SheetFit.Heights, at place: String) {
        let height: Double
        switch heights {
        case .measuring: return
        case .grows: height = -1
        case .fits(let fits): height = Double(fits)
        }
        guard saved[place] != height else { return }
        if saved[place] == nil, saved.count >= most { saved.removeAll() }
        saved[place] = height
        FileDefaults.shared.set(saved, forKey: key)
    }
}

private struct FittedSheetHeights: ViewModifier {
    let fitted: Bool
    let measured: CGFloat?
    let place: String
    @State private var fitter: SheetFit.Fitter

    init(fitted: Bool, measured: CGFloat?, place: String) {
        self.fitted = fitted
        self.measured = measured
        self.place = place
        _fitter = State(initialValue: SheetFit.Fitter(starting: SheetFit.opening(remembered: SheetMemory.settled(place))))
    }

    func body(content: Content) -> some View {
        if fitted {
            content
                .coversBars()
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { fitter.own($0, screen: Self.screen) }
                .onPreferenceChange(SheetFooterHeight.self) { fitter.footer($0, screen: Self.screen) }
                .onScrollGeometryChange(for: CGFloat?.self) { geometry in
                    SheetFit.listNeed(content: geometry.contentSize, insetTop: geometry.contentInsets.top,
                                      container: geometry.containerSize)
                } action: { _, need in fitter.list(need, screen: Self.screen) }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { fitter.room($0, screen: Self.screen) }
                .presentationDetents(detents)
                .presentationDragIndicator(heights.showsDragBar ? .visible : .hidden)
                .presentationContentInteraction(.resizes)
                .onChange(of: heights) { _, settled in SheetMemory.remember(settled, at: place) }
        } else {
            content.coversBars()
        }
    }

    private var heights: SheetFit.Heights {
        guard let measured else { return fitter.heights }
        return SheetFit.heights(after: fitter.heights, need: measured, list: false, screen: Self.screen)
    }

    private var detents: Set<PresentationDetent> {
        switch heights {
        case .measuring: [.medium, .large]
        case .fits(let height): [.height(height)]
        case .grows: [.medium, .large]
        }
    }

    private static var screen: SheetFit.Screen {
        guard let window = UIApplication.shared.appKeyWindow else { return SheetFit.Screen(full: 0, medium: 0) }
        return SheetFit.Screen(full: window.bounds.height - window.safeAreaInsets.top, medium: window.bounds.height / 2)
    }
}

private struct SheetFooterHeight: PreferenceKey {
    static let defaultValue = SheetFit.Footer.none
    static func reduce(value: inout SheetFit.Footer, nextValue: () -> SheetFit.Footer) {
        value = SheetFit.Footer.combined(value, nextValue())
    }
}

struct SheetBottomStack<Content: View, Footer: View>: View {
    var onFooterHeight: (CGFloat) -> Void = { _ in }
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer
    @State private var buttons = SheetFit.BottomButtons()

    var body: some View {
        VStack(spacing: 0) {
            content
            VStack(spacing: 0) {
                footer
                    .padding([.horizontal, .bottom], Design.Space.ml)
            }
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: {
                buttons.measured($0)
                onFooterHeight($0)
            }
        }
        .ignoresSafeArea(.container, edges: .bottom)
        .preference(key: SheetFooterHeight.self, value: buttons.footer)
    }
}

@MainActor
enum FittedSheet {
    static func present<Content: View>(_ make: (@escaping () -> Void) -> Content) {
        guard let top = TopController.shown else { return }
        let host = FittedSheetHost(rootView: AnyView(EmptyView()))
        host.rootView = AnyView(make { [weak host] in host?.dismiss(animated: true) }.coversBars())
        host.sizingOptions = .preferredContentSize
        host.modalPresentationStyle = .pageSheet
        let width = top.view.window?.bounds.width ?? top.view.bounds.width
        let fitted = host.sizeThatFits(in: CGSize(width: width, height: .greatestFiniteMagnitude))
        if fitted.height > 0, fitted.height.isFinite { host.preferredContentSize = CGSize(width: width, height: fitted.height) }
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
        }.coversBars())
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
