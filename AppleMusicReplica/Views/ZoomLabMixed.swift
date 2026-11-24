import SwiftUI
import UIKit

struct ZoomLabMixedGrid: View {
    let colors: [Color]
    let close: () -> Void
    @State private var registry = ZoomLabMixedRegistry()

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: MediaGrid.gap, alignment: .leading),
        count: 2
    )

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: MediaGrid.gap) {
                    ForEach(colors.indices, id: \.self) { index in
                        Button { push(index) } label: {
                            ZoomLabSquare(number: index + 1, color: colors[index])
                                .background(ZoomLabMixedAnchor(index: index, registry: registry))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, 13.0)
                .padding(.horizontal, 20.0)
                .background(ZoomLabMixedProbe(registry: registry).frame(width: 0, height: 0))
            }
            .background(Color.black)
            .navigationTitle("Zoom Lab Mixed")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { close() } label: { Image(systemName: "xmark") }
                }
            }
        }
        .tint(nil)
    }

    private func push(_ index: Int) {
        TouchLog.log("mixed lab tile tapped \(index + 1)")
        guard let nav = registry.navigationController else {
            TouchLog.log("mixed lab nav found=false class=nil")
            return
        }
        TouchLog.log("mixed lab push during transition=\(nav.transitionCoordinator != nil)")
        let page = ZoomLabMixedPageController(number: index + 1, color: colors[index])
        page.preferredTransition = .zoom { [registry] _ in registry.view(for: index) }
        page.delegateProxy = registry.delegateProxy
        #if DEBUG
        ZoomLabMixedDelegateProxy.report("push", nav: nav, operation: .push, from: nav.topViewController, to: page)
        #endif
        registry.delegateProxy.install(on: nav)
        nav.pushViewController(page, animated: true)
    }
}

final class ZoomLabMixedDelegateProxy: NSObject, UINavigationControllerDelegate {
    private weak var original: UINavigationControllerDelegate?

    func install(on nav: UINavigationController) {
        guard nav.delegate !== self else { return }
        original = nav.delegate
        nav.delegate = self
        let name = original.map { String(describing: type(of: $0)) } ?? "nil"
        TouchLog.log("mixed lab delegate proxy installed original=\(name)")
    }

    override func responds(to aSelector: Selector!) -> Bool {
        super.responds(to: aSelector) || original?.responds(to: aSelector) == true
    }

    override func forwardingTarget(for aSelector: Selector!) -> Any? {
        original?.responds(to: aSelector) == true ? original : super.forwardingTarget(for: aSelector)
    }

    private static func isZoomPage(_ controller: UIViewController?) -> Bool {
        controller is ZoomLabMixedPageController
    }

    func navigationController(
        _ navigationController: UINavigationController,
        animationControllerFor operation: UINavigationController.Operation,
        from fromVC: UIViewController,
        to toVC: UIViewController
    ) -> UIViewControllerAnimatedTransitioning? {
        if Self.isZoomPage(fromVC) || Self.isZoomPage(toVC) { return nil }
        return original?.navigationController?(
            navigationController,
            animationControllerFor: operation,
            from: fromVC,
            to: toVC
        )
    }

    func navigationController(
        _ navigationController: UINavigationController,
        interactionControllerFor animationController: UIViewControllerAnimatedTransitioning
    ) -> UIViewControllerInteractiveTransitioning? {
        let involved = [navigationController.topViewController, navigationController.transitionCoordinator?.viewController(forKey: .from)]
            .contains { Self.isZoomPage($0) }
        if involved { return nil }
        return original?.navigationController?(navigationController, interactionControllerFor: animationController)
    }

    #if DEBUG
    static func report(
        _ label: String,
        nav: UINavigationController,
        operation: UINavigationController.Operation,
        from fromVC: UIViewController?,
        to toVC: UIViewController?
    ) {
        let delegate = nav.delegate
        let underlying = (delegate as? ZoomLabMixedDelegateProxy)?.original ?? delegate
        var animator = "nil"
        if let fromVC, let toVC,
           let made = underlying?.navigationController?(nav, animationControllerFor: operation, from: fromVC, to: toVC) {
            animator = String(describing: type(of: made))
        }
        let gesture = nav.interactivePopGestureRecognizer
        let gestureDelegate = gesture?.delegate.map { String(describing: type(of: $0)) } ?? "nil"
        let name = delegate.map { String(describing: type(of: $0)) } ?? "nil"
        let underlyingName = underlying.map { String(describing: type(of: $0)) } ?? "nil"
        TouchLog.log(
            "mixed lab \(label) nav.delegate=\(name) underlying=\(underlyingName) animator=\(animator) "
                + "preferredTransition=\((isZoomPage(fromVC) ? fromVC : toVC)?.preferredTransition != nil) "
                + "popGesture enabled=\(gesture?.isEnabled ?? false) delegate=\(gestureDelegate)"
        )
    }
    #endif
}

@MainActor
final class ZoomLabMixedRegistry {
    let delegateProxy = ZoomLabMixedDelegateProxy()
    private final class WeakView {
        weak var view: UIView?
        init(_ view: UIView) { self.view = view }
    }

    private var anchors: [Int: WeakView] = [:]
    weak var probe: UIViewController?

    var navigationController: UINavigationController? { probe?.navigationController }

    func register(_ view: UIView, for index: Int) {
        anchors[index] = WeakView(view)
    }

    func view(for index: Int) -> UIView? {
        anchors[index]?.view
    }
}

private struct ZoomLabMixedAnchor: UIViewRepresentable {
    let index: Int
    let registry: ZoomLabMixedRegistry

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        registry.register(view, for: index)
        return view
    }

    func updateUIView(_ view: UIView, context: Context) {
        registry.register(view, for: index)
    }
}

private struct ZoomLabMixedProbe: UIViewControllerRepresentable {
    let registry: ZoomLabMixedRegistry

    func makeUIViewController(context: Context) -> ProbeController {
        let probe = ProbeController()
        registry.probe = probe
        return probe
    }

    func updateUIViewController(_ probe: ProbeController, context: Context) {
        registry.probe = probe
    }

    final class ProbeController: UIViewController {
        override func loadView() {
            let view = UIView()
            view.isUserInteractionEnabled = false
            self.view = view
        }

        override func didMove(toParent parent: UIViewController?) {
            super.didMove(toParent: parent)
            report()
        }

        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            report()
        }

        private func report() {
            let name = navigationController.map { String(describing: type(of: $0)) } ?? "nil"
            TouchLog.log("mixed lab nav found=\(navigationController != nil) class=\(name)")
        }
    }
}

private final class ZoomLabMixedPageController: UIHostingController<ZoomLabMixedPage> {
    private let number: Int
    weak var delegateProxy: ZoomLabMixedDelegateProxy?

    init(number: Int, color: Color) {
        self.number = number
        super.init(rootView: ZoomLabMixedPage(number: number, color: color))
    }

    @available(*, unavailable)
    @MainActor required dynamic init?(coder aDecoder: NSCoder) { nil }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        TouchLog.log("mixed lab page APPEAR \(number)")
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard let nav = navigationController else { return }
        delegateProxy?.install(on: nav)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        #if DEBUG
        guard isMovingFromParent, let nav = navigationController else { return }
        let target = transitionCoordinator?.viewController(forKey: .to)
        ZoomLabMixedDelegateProxy.report("pop", nav: nav, operation: .pop, from: self, to: target)
        TouchLog.log("mixed lab pop interactive=\(transitionCoordinator?.isInteractive ?? false)")
        #endif
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        TouchLog.log("mixed lab page DISAPPEAR \(number)")
    }
}

private struct ZoomLabMixedPage: View {
    let number: Int
    let color: Color

    var body: some View {
        color
            .ignoresSafeArea()
            .overlay {
                Text("\(number)")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
            }
    }
}
