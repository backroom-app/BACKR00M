import SwiftUI

final class WarningToast: ObservableObject {
    static let shared = WarningToast()
    @Published var message: Notice?
}

func playFailed() {
    WarningToast.shared.message = "Couldn't play this song."
}
