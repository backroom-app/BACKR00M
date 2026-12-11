import UIKit

final class UIKitMenuMaker {
    func make() -> UIMenu {
        UIMenu(children: [UIAction(title: "Play") { _ in }])
    }
}
