import SwiftUI

enum NativeBackdrop {
    static let available = true
    @MainActor static func make(_ image: UIImage?) -> AnyView { AnyView(EmptyView()) }
}
