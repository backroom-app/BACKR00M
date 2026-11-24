import SwiftUI
import UIKit

extension View {
    func tracksPageClosing(_ closing: Binding<Bool>) -> some View {
        background(PageClosingProbe(closing: closing))
    }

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

private struct PageClosingProbe: UIViewRepresentable {
    @Binding var closing: Bool

    func makeUIView(context: Context) -> ProbeView { ProbeView() }

    func updateUIView(_ uiView: ProbeView, context: Context) {
        let binding = $closing
        uiView.watcher.onChange = { value in
            guard binding.wrappedValue != value else { return }
            TouchLog.log("album page closing=\(value)")
            binding.wrappedValue = value
        }
    }

    static func dismantleUIView(_ uiView: ProbeView, coordinator: ()) {
        uiView.watcher.detach()
    }

    final class ProbeView: UIView {
        let watcher = ClosingWatcher()

        init() {
            super.init(frame: .zero)
            isUserInteractionEnabled = false
        }
        required init?(coder: NSCoder) { fatalError() }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard window != nil, watcher.parent == nil else { return }
            DispatchQueue.main.async { [weak self] in
                guard let self, self.watcher.parent == nil, let page = self.pageController() else { return }
                page.addChild(self.watcher)
                page.view.addSubview(self.watcher.view)
                self.watcher.didMove(toParent: page)
            }
        }

        private func pageController() -> UIViewController? {
            var responder: UIResponder? = self
            while let r = responder, !(r is UIViewController) { responder = r.next }
            var vc = responder as? UIViewController
            while let current = vc, !(current.parent is UINavigationController) { vc = current.parent }
            return vc
        }
    }

    final class ClosingWatcher: UIViewController {
        var onChange: (Bool) -> Void = { _ in }

        override func loadView() {
            let v = UIView(frame: .zero)
            v.isUserInteractionEnabled = false
            view = v
        }

        override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
            onChange(false)
        }

        override func viewWillDisappear(_ animated: Bool) {
            super.viewWillDisappear(animated)
            guard parent?.isMovingFromParent == true else { return }
            onChange(true)
            transitionCoordinator?.animate(alongsideTransition: nil) { [weak self] context in
                if context.isCancelled { self?.onChange(false) }
            }
        }

        func detach() {
            guard parent != nil else { return }
            willMove(toParent: nil)
            view.removeFromSuperview()
            removeFromParent()
        }
    }
}
