import Combine
import Foundation

@MainActor
final class WarningToast: ObservableObject {
    static let shared = WarningToast()

    struct Message: Identifiable, Equatable {
        let id = UUID()
        let text: String
    }

    @Published private(set) var message: Message?

    func show(_ text: String) {
        message = Message(text: text)
    }

    func dismiss(_ id: Message.ID) {
        if message?.id == id { message = nil }
    }
}
