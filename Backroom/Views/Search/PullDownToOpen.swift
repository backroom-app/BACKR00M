import SwiftUI
import UIKit

extension View {
    func pullDownToOpen(distance: CGFloat, _ onPull: @escaping () -> Void) -> some View {
        background(PullDownProbe(distance: distance, onPull: onPull))
    }
}

private struct PullDownProbe: UIViewRepresentable {
    let distance: CGFloat
    let onPull: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> ProbeView {
        let view = ProbeView()
        view.isUserInteractionEnabled = false
        view.coordinator = context.coordinator
        return view
    }

    func updateUIView(_ view: ProbeView, context: Context) {
        context.coordinator.distance = distance
        context.coordinator.onPull = onPull
    }

    final class ProbeView: UIView {
        weak var coordinator: Coordinator?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            if let scroll = enclosingScrollView { coordinator?.attach(scroll) }
        }
    }

    @MainActor
    final class Coordinator: NSObject {
        enum Phase: String { case idle, tracking, peeking }

        var distance: CGFloat = 60
        var onPull: () -> Void = {}
        private weak var scroll: UIScrollView?
        private var offsetWatch: NSKeyValueObservation?
        private var sizeWatch: NSKeyValueObservation?
        private var phase = Phase.idle {
            didSet { if phase != oldValue { TouchLog.log("library pull phase \(oldValue.rawValue) -> \(phase.rawValue)") } }
        }

        func attach(_ scrollView: UIScrollView) {
            guard scroll !== scrollView else { return }
            scroll = scrollView
            scrollView.panGestureRecognizer.addTarget(self, action: #selector(pan(_:)))
            offsetWatch = scrollView.observe(\UIScrollView.contentOffset, options: [.new]) { [weak self] view, _ in
                MainActor.assumeIsolated { self?.holdTop(view) }
            }
            sizeWatch = scrollView.observe(\UIScrollView.contentSize, options: [.new]) { [weak self] view, _ in
                MainActor.assumeIsolated { self?.holdTop(view) }
            }
            holdTop(scrollView)
        }

        private func atTop(_ view: UIScrollView) -> Bool {
            view.contentOffset.y <= -view.adjustedContentInset.top + 0.5
        }

        private func canScroll(_ view: UIScrollView) -> Bool {
            let insets = view.adjustedContentInset
            return view.contentSize.height + insets.top + insets.bottom > view.bounds.height + 0.5
        }

        private func holdTop(_ view: UIScrollView) {
            let bounce = !atTop(view) || !canScroll(view)
            if view.bounces != bounce { view.bounces = bounce }
        }

        @objc private func pan(_ gesture: UIPanGestureRecognizer) {
            guard let view = scroll else { return }
            let pulled = gesture.translation(in: view).y
            switch gesture.state {
            case .began:
                phase = atTop(view) ? .tracking : .idle
            case .changed:
                switch phase {
                case .tracking where atTop(view) && pulled > distance:
                    phase = .peeking
                    KeyboardPeek.shared.peek(in: view) { [weak self] in
                        guard let self, phase == .peeking else { return }
                        phase = .idle
                        TouchLog.log("library pull to search (no keyboard peek)")
                        onPull()
                    }
                case .peeking where pulled < distance:
                    phase = .tracking
                    KeyboardPeek.shared.cancel()
                default:
                    break
                }
            case .ended:
                if phase == .peeking {
                    TouchLog.log("library pull released, opening search")
                    KeyboardPeek.shared.release()
                    onPull()
                    KeyboardPeek.shared.checkHandOff()
                }
                phase = .idle
            default:
                if phase == .peeking { KeyboardPeek.shared.cancel() }
                phase = .idle
            }
        }
    }
}

@MainActor
final class KeyboardPeek {
    static let shared = KeyboardPeek()

    var visibleHeight: CGFloat = 60
    private(set) var keyboardTop: CGFloat?
    private let field = PeekField(frame: CGRect(x: 0, y: 0, width: 1, height: 1))
    private weak var host: UIView?
    private var generation = 0
    private var frameWatch: NSObjectProtocol?
    private var editWatch: NSObjectProtocol?
    private var keyboardWatches: [NSObjectProtocol] = []
    private var waitingForHost = false
    private var onNoHost: () -> Void = {}

    private init() {
        field.textColor = .clear
        field.tintColor = .clear
        field.keyboardAppearance = .dark
        field.returnKeyType = .search
        field.autocapitalizationType = .none
        field.autocorrectionType = .no
        field.isAccessibilityElement = false
        frameWatch = NotificationCenter.default.addObserver(
            forName: UIResponder.keyboardWillChangeFrameNotification, object: nil, queue: .main
        ) { note in
            let frame = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect
            MainActor.assumeIsolated { KeyboardPeek.shared.keyboardTop = frame?.minY }
        }
        editWatch = NotificationCenter.default.addObserver(
            forName: UITextField.textDidBeginEditingNotification, object: nil, queue: .main
        ) { note in
            let other = (note.object as AnyObject?).map(ObjectIdentifier.init)
            MainActor.assumeIsolated { KeyboardPeek.shared.otherFieldFocused(other) }
        }
        let events: [(Notification.Name, String)] = [
            (UIResponder.keyboardWillShowNotification, "keyboard will show"),
            (UIResponder.keyboardWillChangeFrameNotification, "keyboard will change frame"),
            (UIWindow.didBecomeVisibleNotification, "window visible"),
            (UIResponder.keyboardDidShowNotification, "keyboard did show"),
        ]
        keyboardWatches = events.map { name, event in
            NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { _ in
                MainActor.assumeIsolated { KeyboardPeek.shared.keyboardEvent(event, last: name == UIResponder.keyboardDidShowNotification) }
            }
        }
    }

    private func keyboardEvent(_ event: String, last: Bool) {
        guard waitingForHost else { return }
        if placeHost(after: event) { return }
        guard last else { return }
        waitingForHost = false
        TouchLog.log("keyboard peek: no host after \(event) windows \(Self.windowNames()) tree \(Self.keyboardTree())")
        onNoHost()
    }

    private func otherFieldFocused(_ other: ObjectIdentifier?) {
        guard other != ObjectIdentifier(field), field.focusAllowed else { return }
        giveUpFocus()
    }

    private func giveUpFocus() {
        if field.isFirstResponder { Self.withoutKeyboardAnimations { _ = field.resignFirstResponder() } }
        if field.focusAllowed {
            field.focusAllowed = false
            TouchLog.log("keyboard peek field resigned")
        }
    }

    func peek(in view: UIView, onNoHost: @escaping () -> Void) {
        generation += 1
        host = nil
        self.onNoHost = onNoHost
        if field.superview !== view { view.addSubview(field) }
        field.focusAllowed = true
        waitingForHost = true
        Self.withoutKeyboardAnimations { _ = field.becomeFirstResponder() }
        guard waitingForHost else { return }
        guard field.isFirstResponder else {
            waitingForHost = false
            TouchLog.log("keyboard peek: field refused focus windows \(Self.windowNames())")
            onNoHost()
            return
        }
        if !placeHost(after: "focus") {
            TouchLog.log("keyboard peek waiting for the keyboard windows \(Self.windowNames())")
        }
    }

    private func placeHost(after event: String) -> Bool {
        guard let host = Self.findHost() else { return false }
        waitingForHost = false
        self.host = host
        TouchLog.log("keyboard peek host found after \(event): \(Self.chain(of: host))")
        let drop = max(0, host.bounds.height - visibleHeight)
        UIView.performWithoutAnimation {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            host.transform = CGAffineTransform(translationX: 0, y: drop)
            CATransaction.commit()
        }
        log("peek", host)
        return true
    }

    func release() {
        generation += 1
        waitingForHost = false
        guard let host else { return }
        log("release start", host)
        UIView.animate(withDuration: 0.35, delay: 0, usingSpringWithDamping: 1, initialSpringVelocity: 0, options: [.beginFromCurrentState, .allowUserInteraction]) {
            host.transform = .identity
        } completion: { [weak self] _ in
            self?.log("release end", host)
        }
    }

    func checkHandOff() {
        let token = generation
        DispatchQueue.main.async {
            DispatchQueue.main.async { [self] in
                guard token == generation else { return }
                TouchLog.log("keyboard peek hand-off \(field.isFirstResponder ? "missed: Library field still owns the keyboard" : "done")")
            }
        }
    }

    func cancel() {
        generation += 1
        waitingForHost = false
        let token = generation
        guard let host else {
            giveUpFocus()
            return
        }
        log("cancel", host)
        UIView.animate(withDuration: 0.2, delay: 0, options: [.beginFromCurrentState, .curveEaseIn]) {
            host.transform = CGAffineTransform(translationX: 0, y: host.bounds.height)
        } completion: { [weak self] _ in
            guard let self, token == generation else { return }
            self.giveUpFocus()
            host.transform = .identity
            self.host = nil
            TouchLog.log("keyboard peek cancel done")
        }
    }

    private func log(_ step: String, _ host: UIView) {
        let frame = host.convert(host.bounds, to: nil)
        TouchLog.log("keyboard peek \(step) host \(type(of: host)) frame \(frame.integral) transform ty \(Int(host.transform.ty)) window \(host.window.map { "\(type(of: $0))" } ?? "none")")
    }

    private static func keyboardWindows() -> [UIWindow] {
        var windows = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
        for window in internalWindows() where !windows.contains(where: { $0 === window }) { windows.append(window) }
        return windows
    }

    private static func internalWindows() -> [UIWindow] {
        let selector = NSSelectorFromString("allWindowsIncludingInternalWindows:onlyVisibleWindows:")
        guard let method = class_getClassMethod(UIWindow.self, selector) else { return [] }
        typealias Lister = @convention(c) (AnyClass, Selector, Bool, Bool) -> Unmanaged<NSArray>?
        let lister = unsafeBitCast(method_getImplementation(method), to: Lister.self)
        return (lister(UIWindow.self, selector, true, false)?.takeUnretainedValue() as? [UIWindow]) ?? []
    }

    private static func chain(of view: UIView) -> String {
        var names: [String] = []
        var current: UIView? = view
        while let node = current {
            names.append("\(type(of: node))(\(Int(node.bounds.height)))")
            current = node.superview
        }
        return names.joined(separator: " < ")
    }

    private static func keyboardTree() -> String {
        var lines: [String] = []
        func walk(_ view: UIView, depth: Int) {
            guard depth <= 5, lines.count < 60 else { return }
            lines.append(String(repeating: ".", count: depth) + "\(type(of: view))(\(Int(view.bounds.height)))")
            view.subviews.forEach { walk($0, depth: depth + 1) }
        }
        for window in keyboardWindows() {
            let name = NSStringFromClass(type(of: window))
            if name.contains("TextEffects") || name.contains("Keyboard") { walk(window, depth: 0) }
        }
        return lines.joined(separator: " ")
    }

    private static func windowNames() -> String {
        keyboardWindows().map { "\(type(of: $0))" }.joined(separator: ",")
    }

    private static func findHost() -> UIView? {
        let windows = keyboardWindows().sorted { lhs, rhs in
            NSStringFromClass(type(of: lhs)).contains("RemoteKeyboard") && !NSStringFromClass(type(of: rhs)).contains("RemoteKeyboard")
        }
        for window in windows {
            let name = NSStringFromClass(type(of: window))
            guard name.contains("TextEffects") || name.contains("Keyboard") else { continue }
            if let host = firstView(named: "UIInputSetHostView", in: window), host.bounds.height > 0 { return host }
        }
        return nil
    }

    private static func firstView(named name: String, in view: UIView) -> UIView? {
        if NSStringFromClass(type(of: view)) == name { return view }
        for child in view.subviews {
            if let found = firstView(named: name, in: child) { return found }
        }
        return nil
    }

    private static func withoutKeyboardAnimations(_ body: () -> Void) {
        let delegate = keyboardSceneDelegate()
        send(delegate, "_beginDisablingAnimations")
        UIView.performWithoutAnimation(body)
        send(delegate, "_endDisablingAnimations")
    }

    private static func keyboardSceneDelegate() -> AnyObject? {
        guard let type = NSClassFromString("UIKeyboardSceneDelegate") else { return nil }
        let selector = NSSelectorFromString("activeKeyboardSceneDelegate")
        guard let method = class_getClassMethod(type, selector) else { return nil }
        typealias Getter = @convention(c) (AnyClass, Selector) -> Unmanaged<AnyObject>?
        let getter = unsafeBitCast(method_getImplementation(method), to: Getter.self)
        return getter(type, selector)?.takeUnretainedValue()
    }

    private static func send(_ target: AnyObject?, _ name: String) {
        guard let target, let type = object_getClass(target) else { return }
        let selector = NSSelectorFromString(name)
        guard let method = class_getInstanceMethod(type, selector) else { return }
        typealias Call = @convention(c) (AnyObject, Selector) -> Void
        unsafeBitCast(method_getImplementation(method), to: Call.self)(target, selector)
    }
}

private final class PeekField: UITextField {
    var focusAllowed = false

    override var canBecomeFirstResponder: Bool { focusAllowed && super.canBecomeFirstResponder }

    override func resignFirstResponder() -> Bool {
        let resigned = super.resignFirstResponder()
        if resigned, focusAllowed {
            focusAllowed = false
            TouchLog.log("keyboard peek field resigned")
        }
        return resigned
    }
}

extension UIView {
    var enclosingScrollView: UIScrollView? {
        var candidate = superview
        while let view = candidate, !(view is UIScrollView) { candidate = view.superview }
        return candidate as? UIScrollView
    }
}
