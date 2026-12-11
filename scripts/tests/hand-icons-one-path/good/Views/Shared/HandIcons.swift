import SwiftUI

extension Image {
    init(icon name: String) {
        self.init(systemName: name)
    }
}

extension Label where Title == Text, Icon == Image {
    init(_ title: String, icon name: String) {
        self.init(title, systemImage: name)
    }
}
