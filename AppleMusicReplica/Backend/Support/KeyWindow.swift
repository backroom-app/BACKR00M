import UIKit

extension UIApplication {
    var appKeyWindow: UIWindow? {
        connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    }
}
