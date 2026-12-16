import UIKit

@MainActor
enum PresentedSheets {
    static func close(then next: @escaping @MainActor () -> Void) {
        guard let root = UIApplication.shared.appKeyWindow?.rootViewController,
              let shown = root.presentedViewController, !shown.isBeingDismissed else {
            next()
            return
        }
        root.dismiss(animated: true) { next() }
    }
}
