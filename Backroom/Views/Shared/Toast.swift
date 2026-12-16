import SwiftUI
import UIKit

@MainActor
final class Toast: ObservableObject {
    static let shared = Toast()
    nonisolated static let warning = "exclamationmark.triangle.fill"
    static let shownFor: TimeInterval = 4
    static let withActionShownFor: TimeInterval = 8
    static let motion = Animation.snappy

    struct Action {
        let title: String
        let run: @MainActor () -> Void
    }

    struct Item: Identifiable {
        let id = UUID()
        let text: String
        let icon: String
        let action: Action?
        let shown: Date
        let ends: Date
    }

    @Published private(set) var item: Item?
    @Published private(set) var top: CGFloat = 0
    private(set) var statusBarHidden = false
    private var window: ToastWindow?

    static func show(_ notice: Notice, icon: String = warning, action: Action? = nil) {
        shared.show(notice, icon: icon, action: action)
    }

    func show(_ notice: Notice, icon: String = Toast.warning, action: Action? = nil) {
        let text = notice.text
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, let window = prepareWindow() else { return }
        top = ToastPlacement.barBottom()
        if window.isHidden {
            statusBarHidden = window.windowScene?.statusBarManager?.isStatusBarHidden ?? false
            window.rootViewController?.setNeedsStatusBarAppearanceUpdate()
            window.isHidden = false
        }
        let now = Date()
        let length = action == nil ? Self.shownFor : Self.withActionShownFor
        withAnimation(Self.motion) {
            item = Item(text: text, icon: icon, action: action, shown: now, ends: now.addingTimeInterval(length))
        }
        UIAccessibility.post(notification: .announcement, argument: text)
    }

    func dismiss(_ id: UUID) {
        guard item?.id == id else { return }
        withAnimation(Self.motion) {
            item = nil
        } completion: {
            guard self.item == nil else { return }
            self.window?.touchArea = .null
            self.window?.isHidden = true
        }
    }

    func place(_ frame: CGRect) {
        window?.touchArea = frame
    }

    func follow() {
        guard item != nil else { return }
        let next = ToastPlacement.barBottom()
        guard next != top else { return }
        withAnimation(Self.motion) { top = next }
    }

    private func prepareWindow() -> ToastWindow? {
        if let window { return window }
        guard let scene = UIApplication.shared.appKeyWindow?.windowScene else { return nil }
        let window = ToastWindow(windowScene: scene)
        let host = ToastHost(rootView: ToastLayer())
        host.view.backgroundColor = .clear
        window.rootViewController = host
        window.backgroundColor = .clear
        window.windowLevel = .alert
        window.isHidden = true
        self.window = window
        return window
    }
}

final class ToastWindow: UIWindow {
    var touchArea: CGRect = .null

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard touchArea.contains(point) else { return nil }
        return super.hitTest(point, with: event)
    }
}

private final class ToastHost: UIHostingController<ToastLayer> {
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }
    override var prefersStatusBarHidden: Bool { Toast.shared.statusBarHidden }
}

struct ToastLayer: View {
    @ObservedObject private var toast = Toast.shared

    var body: some View {
        ZStack(alignment: .top) {
            Color.clear
            if let item = toast.item {
                TimelineView(.explicit([item.shown, item.ends])) { context in
                    ToastCard(item: item)
                        .onChange(of: context.date >= item.ends) { _, over in
                            if over { toast.dismiss(item.id) }
                        }
                }
                .padding(.top, toast.top + Design.Shared.toastGap)
                .padding(.horizontal, Design.Page.side)
                .transition(.move(edge: .top).combined(with: .opacity))
                .id(item.id)
            }
        }
        .ignoresSafeArea()
    }
}

private struct ToastCard: View {
    let item: Toast.Item

    var body: some View {
        HStack(spacing: Design.Space.l) {
            Image(icon: item.icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .accessibilityHidden(true)
            Text(item.text)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            if let action = item.action {
                Spacer(minLength: Design.Space.m)
                Button(action.title) {
                    action.run()
                    Toast.shared.dismiss(item.id)
                }
                .buttonStyle(.universalCompact)
            }
        }
        .padding(.leading, Design.Shared.toastPadX)
        .padding(.trailing, item.action == nil ? Design.Shared.toastPadX : Design.Shared.toastButtonInset)
        .padding(.vertical, item.action == nil ? Design.Shared.toastPadY : Design.Shared.toastButtonInset)
        .glassEffect(.regular.interactive(), in: .capsule)
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { Toast.shared.place($0) }
        .gesture(DragGesture().onEnded { if $0.translation.height < 0 { Toast.shared.dismiss(item.id) } })
        .accessibilityElement(children: .contain)
    }
}

@MainActor
enum ToastPlacement {
    private static let marks = NSHashTable<UIView>.weakObjects()
    private static let hidingBars = NSHashTable<ToastTopBarHiding.MarkView>.weakObjects()

    static func mark(_ view: UIView) {
        marks.add(view)
    }

    static func mark(hiding view: ToastTopBarHiding.MarkView) {
        hidingBars.add(view)
    }

    static func barBottom() -> CGFloat {
        guard let window = UIApplication.shared.appKeyWindow, let root = window.rootViewController else { return 0 }
        let safeTop = window.safeAreaInsets.top
        var top = root
        while let next = top.presentedViewController, !next.isBeingDismissed { top = next }
        let screen = top.viewIfLoaded
        let onScreen: (UIView) -> Bool = { view in
            view.window === window && screen.map { view.isDescendant(of: $0) } ?? false
        }
        let custom = marks.allObjects.filter { onScreen($0) && shows($0) }.map { $0.convert($0.bounds, to: nil).maxY }
        let bar = navigationBar(in: top).map { $0.convert($0.bounds, to: nil).maxY }
        let hidden = hidingBars.allObjects.contains { onScreen($0) && $0.barHidden }
        return ToastTop.y(safeTop: safeTop, nowPlayingOpen: top === root && AppRouter.shared.isPopupOpen,
                          sheetOnTop: top !== root && !coversScreen(top),
                          customBars: custom, barBottom: bar, barHidden: hidden)
    }

    private static func coversScreen(_ controller: UIViewController) -> Bool {
        switch controller.modalPresentationStyle {
        case .fullScreen, .overFullScreen: true
        default: false
        }
    }

    private static func shows(_ view: UIView) -> Bool {
        var current: UIView? = view
        while let each = current {
            if each.isHidden || each.alpha < 0.01 { return false }
            current = each.superview
        }
        return true
    }

    private static func navigationBar(in controller: UIViewController) -> UINavigationBar? {
        if let tabs = controller as? UITabBarController {
            return tabs.selectedViewController.flatMap { navigationBar(in: $0) }
        }
        for child in controller.children.reversed() where child.viewIfLoaded?.window != nil {
            if let bar = navigationBar(in: child) { return bar }
        }
        guard let stack = controller as? UINavigationController, !stack.isNavigationBarHidden else { return nil }
        let bar = stack.navigationBar
        return bar.window != nil && shows(bar) ? bar : nil
    }
}

private struct ToastTopBarMark: TouchlessRepresentable {
    func makeUIView(context: Context) -> MarkView { MarkView() }

    func updateUIView(_ view: MarkView, context: Context) {}

    final class MarkView: TouchlessView {
        override func didMoveToWindow() {
            super.didMoveToWindow()
            if window != nil { ToastPlacement.mark(self) }
        }
    }
}

struct ToastTopBarHiding: TouchlessRepresentable {
    let hidden: Bool

    func makeUIView(context: Context) -> MarkView {
        let view = MarkView()
        view.barHidden = hidden
        return view
    }

    func updateUIView(_ view: MarkView, context: Context) {
        guard view.barHidden != hidden else { return }
        view.barHidden = hidden
        MarkView.follow()
    }

    final class MarkView: TouchlessView {
        var barHidden = false

        override func didMoveToWindow() {
            super.didMoveToWindow()
            if window != nil { ToastPlacement.mark(hiding: self) }
            Self.follow()
        }

        static func follow() {
            Work.onMain { Toast.shared.follow() }
        }
    }
}

extension View {
    func toastTopBar() -> some View {
        background(ToastTopBarMark())
    }

    func toastTopBarHidden(_ hidden: Bool) -> some View {
        background(ToastTopBarHiding(hidden: hidden))
    }

    func toast(_ message: Binding<Notice?>, icon: String = Toast.warning) -> some View {
        onChange(of: message.wrappedValue, initial: true) { _, notice in
            guard let notice else { return }
            Toast.show(notice, icon: icon)
            message.wrappedValue = nil
        }
    }
}
