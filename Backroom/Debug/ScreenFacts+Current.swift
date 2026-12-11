#if DEBUG
import UIKit

extension ScreenFacts {
    @MainActor
    static func current() -> ScreenFacts {
        let router = AppRouter.shared
        let root = UIApplication.shared.appKeyWindow?.rootViewController
        var chain: [UIViewController] = []
        var controller = root
        while let current = controller {
            chain.append(current)
            controller = current.presentedViewController
        }
        let top = chain.last.map(frontmost(in:))
        let title = top?.navigationItem.title ?? ""
        return ScreenFacts(
            tab: "\(router.tab)",
            nowPlayingOpen: router.isPopupOpen,
            shown: chain.map(name(of:)),
            pages: stacks(in: root).compactMap { stack in
                stack.topViewController.map { "\(stack.viewControllers.count) deep, top \(name(of: $0))" }
            },
            top: top.map(className(of:)) ?? "none",
            title: title.isEmpty ? nil : title,
            presentedOnTop: chain.count > 1)
    }

    @MainActor
    private static func frontmost(in controller: UIViewController) -> UIViewController {
        if let stack = controller as? UINavigationController, let top = stack.topViewController { return top }
        return stacks(in: controller).last?.topViewController ?? controller
    }

    @MainActor
    private static func stacks(in controller: UIViewController?) -> [UINavigationController] {
        guard let controller, controller.viewIfLoaded?.window != nil else { return [] }
        var found: [UINavigationController] = []
        if let stack = controller as? UINavigationController, stack.topViewController != nil { found.append(stack) }
        for child in controller.children { found += stacks(in: child) }
        found += stacks(in: controller.presentedViewController)
        return found
    }

    @MainActor
    private static func name(of controller: UIViewController) -> String {
        let top = (controller as? UINavigationController)?.topViewController ?? controller
        if let title = top.navigationItem.title, !title.isEmpty { return title }
        return className(of: top)
    }

    @MainActor
    private static func className(of controller: UIViewController) -> String {
        String(String(describing: type(of: controller)).prefix { $0 != "<" })
    }
}
#endif
