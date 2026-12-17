import SwiftUI
import UIKit

extension Image {
    init(ownBarIcon name: String) {
        if let asset = HandIcons.asset(name), let symbol = UIImage(named: asset) {
            self.init(uiImage: symbol)
        } else {
            self.init(icon: name)
        }
    }
}
