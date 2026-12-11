import UIKit

enum GrabberSheet {
    static func present(_ host: UIViewController) {
        host.sheetPresentationController?.prefersGrabberVisible = true
    }
}
